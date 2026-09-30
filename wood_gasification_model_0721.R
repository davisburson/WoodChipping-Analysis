# =============================================================================
# Wood Gasification Feasibility Model
# =============================================================================
# Estimates how long tool stocks can meet wood energy demand under a global
# catastrophe scenario, across multiple production pathways and strategies.
#
# USAGE:
#   source("wood_gasification_model_0721.R")
#   dat <- load_data()
#   result <- simulate(
#sectors  = c(transport    = "food_transport",
#             farm_gate    = "farm_gate",
#             electricity  = "electricity_5",
#             water        = "water",
#             heat         = "heat"),
#     strategy = "chain_preserving_labour_first",
#     data     = dat
# )
#   plot_results(result)
#
# See the if (FALSE) block at the bottom for runnable examples.
#
# STRUCTURE:
#   1. Configuration
#   2. load_data()
#   3. compute_sector_ramps()   -- internal, called by simulate()
#   4. build_tool_capacity()    -- internal, T0 per-tool diagnostic only
#   5. build_component_pools()  -- internal, called by simulate() (shared-
#                                  component stock ledger; see note below)
#   6. build_combos()           -- internal, called by simulate()
#   7. rank_combos()            -- internal, called each combo selection
#   8. simulate()               -- main entry point
#   9. shared plotting helpers  -- palette/theme/subtitle/x-axis truncation,
#                                  reused by plot_results() below AND by
#                                  wear_sensitivity_model.R's charts
#  10. plot_results()
# =============================================================================

library(tidyverse)
library(ggrepel)

# =============================================================================
# 0. CONFIGURATION — edit these before running
# =============================================================================

DATA_DIR              <- "."               # folder containing the four CSVs
MAX_MONTHS            <- 120               # simulation horizon (120 = 10 years)
HOURS_PER_MONTH       <- 300               # 10 hrs/day x 30 days
PRODUCTION_MULTIPLIER <- 1.00              # monthly target = demand x this
RAMP_DELAY_MONTHS     <- 2                 # months before any chunk demand begins
FLOAT_TOL             <- 1e-9              # relative tolerance for "target met" checks --
                                            # guards against double-precision rounding in
                                            # the production loop's chained arithmetic
                                            # tripping a false shortfall at exact equality

# Okabe-Ito colourblind-safe palette, used throughout this project's charts.
# The stock palette's pale yellow (#F0E442) is swapped for a darker
# goldenrod -- same hue family (still reads as "yellow", stays distinct from
# the orange), but legible for small text/thin lines on a white background,
# where the original was not.
OKABE_ITO <- c("#0072B2", "#E69F00", "#009E73", "#B8860B",
               "#56B4E9", "#CC79A7", "#000000")

# Short code legend (used in combo column names):
#   csp = chainsaw_petrol       csb = chainsaw_battery
#   csc = chainsaw_corded       axs = axe_splitting
#   axf = axe_felling           axh = axe_and_hatchet
#   hat = hatchet               wsp = woodsplitter
#   bwi = bandsaw_industrial    bwr = bandsaw_residential
#   skl = skillsaw              drs = dropsaw
#   tbi = tablesaw_industrial   tbr = tablesaw_residential
#   wcp = woodchipper

# The three chainsaw tool_ids, all of which draw on the shared "chain" pool
# (see build_component_pools()). Used by rank_combos()'s chain_preserving_
# first strategy to identify which step of a combo (if any) is a chainsaw
# step.
CHAIN_TOOL_IDS <- c("chainsaw_petrol", "chainsaw_battery", "chainsaw_corded")

TOOL_SHORT_CODES <- c(
  chainsaw_petrol      = "csp",
  chainsaw_battery     = "csb",
  chainsaw_corded      = "csc",
  axe_splitting        = "axs",
  axe_felling          = "axf",
  axe_and_hatchet      = "axh",
  hatchet              = "hat",
  woodsplitter         = "wsp",
  bandsaw_industrial   = "bwi",
  bandsaw_residential  = "bwr",
  skillsaw             = "skl",
  dropsaw              = "drs",
  tablesaw_industrial  = "tbi",
  tablesaw_residential = "tbr",
  woodchipper          = "wcp"
)

# Human-readable pathway descriptions, used for table/chart labelling. The
# pathway_name column in the Pathways CSV holds only internal names ("one_a",
# "two", ...) and is not read anywhere; these are the prose descriptions.
PATHWAY_LABELS <- c(
  P1a = "Bucking, Splitting, then Cross-Cutting",
  P1b = "Bucking, then Splitting",
  P2  = "Bucking into Discs, then Chopping",
  P3  = "Slabbing, then Finishing",
  P4  = "Slabbing, Splitting, then Cross-Cutting",
  P5  = "Chipping"
)

# Sector display metadata: colours shared across all plot functions.
# Deployment order within a run is determined at runtime by ramp slope
# (trucks always first, then steepest slope); SECTOR_META only controls colours.
SECTOR_META <- tibble::tibble(
  sector       = c("trucks", "electricity", "water", "farm_gate"),
  display_name = c("Trucks", "Electricity", "Water", "Farm gate"),
  fill_col     = OKABE_ITO[1:4],
  line_col     = OKABE_ITO[1:4]
)

# =============================================================================
# 1. LOAD DATA
# =============================================================================
# Call once, then pass the result to simulate().

load_data <- function(data_dir = DATA_DIR) {
  
  params <- read_csv(
    file.path(data_dir, "Chipping V6 - R_Input_Global_Parameters.csv"),
    show_col_types = FALSE
  ) %>%
    select(param, value) %>%
    deframe()
  
  pathways <- read_csv(
    file.path(data_dir, "Chipping V6 - R_Input_Pathways.csv"),
    show_col_types = FALSE
  ) %>%
    mutate(step = case_when(
      pathway_id == "P4" & process == "slabbing"     ~ 1L,
      pathway_id == "P4" & process == "splitting"    ~ 2L,
      pathway_id == "P4" & process == "crosscutting" ~ 3L,
      pathway_id == "P5"                             ~ 1L,
      TRUE                                           ~ step
    )) %>%
    # eroi arrives as character because one cell in the source CSV carries a
    # thousands separator ("1,281.24"). Strip it and coerce to numeric. Cells
    # left blank (the axe/hatchet steps) become NA_real_, which eroi_model.R
    # reads as "no powered energy input at this step".
    mutate(eroi = as.numeric(str_remove_all(as.character(eroi), ",")))
  # P4 step numbers were missing in the source CSV and are inferred above.
  # P4 step 2 produces strips as an intermediate, but these are NOT heating fuel.
  
  scenarios <- read_csv(
    file.path(data_dir, "Chipping V6 - R_Input_Scenarios.csv"),
    show_col_types = FALSE
  ) %>%
    rename(kg_yr_chunks = kg_yr_chips)
  
  tools <- read_csv(
    file.path(data_dir, "Chipping V6 - R_Input_Tools.csv"),
    show_col_types = FALSE
  )
  
  list(params = params, pathways = pathways, scenarios = scenarios, tools = tools)
}

# =============================================================================
# 2. COMPUTE SECTOR RAMPS  (internal — called by simulate())
# =============================================================================
# Builds one row per chunk-demand sector with a ceiling and ramp rate.
# The "heat" sector (strips) is excluded here — it is not ramp-limited.
#
# Two sector types:
#
#   Type 1 — Direct drive (trucks, farm_gate):
#     Ramp duration is paper-derived (Nelson et al. 2024).
#     Ramp rate = sector_ceiling / 12 / paper_ramp_months.
#
#   Type 2 — Stationary electrical output (electricity, water):
#     Ramp rate is a physical constant derived from global params. The ceiling
#     cancels algebraically, so the same kg/month slope applies regardless of
#     ceiling size — the ceiling only determines when the ramp stops.
#
#     Derivation (ceiling C cancels):
#       useful_mj_yr    = C * wood_mj_per_kg * elec_efficiency
#       nameplate_mj_yr = useful_mj_yr / elec_water_duty_cycle
#       vehicle_mj_yr   = nameplate_mj_yr / stationary_derating_factor
#         (stationary engines produce only ~10% of vehicle nameplate HP
#          due to cooling constraints when not in motion)
#       hp_needed       = vehicle_mj_yr * 1e6 / (365*24*3600) / 745.7
#       ramp_months     = hp_needed / gasifier_build_rate_hp_per_day / 30
#       rate            = C / 12 / ramp_months = 1 / (12 * K)  [C cancels]
#
# NOTE: elec_water_duty_cycle = 0.75 is a PLACEHOLDER. Review before publication.
#
# Returns a tibble ordered trucks-first, then by descending ramp_rate_kg_month
# (steepest slope first — most conservative for tool longevity).
# Columns: sector, type, ceiling_kg_yr, ramp_rate_kg_month

compute_sector_ramps <- function(sectors, scenarios, params) {
  
  get_ceiling <- function(scen_id) {
    row <- scenarios %>% filter(scenario_id == scen_id) %>% slice(1)
    if (nrow(row) == 0)
      stop("Scenario '", scen_id, "' not found in scenarios CSV.")
    row$kg_yr_chunks
  }
  
  truck_ramp_months     <- as.numeric(params["truck_ramp_months"])
  farm_gate_ramp_months <- as.numeric(params["farm_gate_ramp_months"])
  
  # Type 2 ramp rate (physical constant — ceiling cancels)
  wood_mj_per_kg             <- as.numeric(params["wood_mj_per_kg"])
  elec_efficiency            <- as.numeric(params["elec_efficiency"])
  stationary_derating_factor <- as.numeric(params["stationary_derating_factor"])
  duty_cycle                 <- as.numeric(params["elec_water_duty_cycle"])
  build_rate_hp_per_day      <- as.numeric(params["gasifier_build_rate_hp_per_day"])
  
  useful_mj_yr         <- 1 * wood_mj_per_kg * elec_efficiency
  nameplate_mj_yr      <- useful_mj_yr / duty_cycle
  vehicle_mj_yr        <- nameplate_mj_yr / stationary_derating_factor
  watts                <- vehicle_mj_yr * 1e6 / (365 * 24 * 3600)
  hp_per_unit          <- watts / 745.7
  ramp_months_per_unit <- hp_per_unit / build_rate_hp_per_day / 30
  type2_rate           <- 1 / (12 * ramp_months_per_unit)
  
  chunk_sectors <- sectors[names(sectors) != "heat"]
  
  rows <- lapply(names(chunk_sectors), function(role) {
    scen_id <- chunk_sectors[[role]]
    ceiling <- get_ceiling(scen_id)
    
    type <- if (role == "trucks")    "direct_drive" else
      if (role == "farm_gate") "direct_drive" else
        "electrical_output"
    
    rate <- if (role == "trucks")    ceiling / 12 / truck_ramp_months     else
      if (role == "farm_gate") ceiling / 12 / farm_gate_ramp_months else
        type2_rate
    
    tibble(
      sector             = role,
      scenario_id        = scen_id,
      type               = type,
      ceiling_kg_yr      = ceiling,
      ramp_rate_kg_month = rate
    )
  })
  
  result <- bind_rows(rows)
  
  # Order: trucks first (paper-mandated), then descending ramp_rate_kg_month.
  # Steepest slope first is conservative for tool longevity: front-loading
  # the heaviest consumers stresses the fleet earliest, giving a lower bound.
  truck_row    <- result %>% filter(sector == "trucks")
  non_truck    <- result %>% filter(sector != "trucks") %>%
    arrange(desc(ramp_rate_kg_month))
  
  bind_rows(truck_row, non_truck) %>%
    mutate(
      ramp_months  = ceiling_kg_yr / 12 / ramp_rate_kg_month,
      sector_start = RAMP_DELAY_MONTHS + cumsum(lag(ramp_months, default = 0))
    )
}

# =============================================================================
# 3. BUILD TOOL CAPACITY  (internal — T0 diagnostic only, NOT what simulate()
#    uses for its live ledger — see build_component_pools() below)
# =============================================================================
# Collapses multi-row tools CSV to one row per tool_id, picking the component
# with the lowest effective_life_hrs as that tool's binding component AT T0,
# considered in isolation.
#
# CAVEAT: several components (e.g. "chain") are shared physical stock across
# multiple tool_ids — see build_component_pools() below. This function treats
# every tool_id as if it had exclusive access to its own copy of each
# component, so for a shared component its total_fleet_hrs/remaining_fleet_hrs
# overstate what that one tool_id actually has available once other tool_ids
# drawing on the same pool are accounted for. Useful for eyeballing each
# tool's weakest link at T0; simulate() uses build_component_pools() instead.
#
# LIMITATION: total_component_hours = total_stock_units * component_life_hrs
# assumes every component is brand new at catastrophe time. Results are an
# optimistic upper bound. Future fix: apply avg_remaining_fraction per tool.

build_tool_capacity <- function(tools) {
  tools %>%
    group_by(tool_id, tool_name, installed_base_med, labour_multiplier) %>%
    mutate(effective_life_hrs = total_component_hours / installed_base_med) %>%
    slice_min(effective_life_hrs, n = 1, with_ties = FALSE) %>%
    ungroup() %>%
    transmute(
      tool_id             = tool_id,
      tool_name           = tool_name,
      installed_base_med  = installed_base_med,
      labour_multiplier   = labour_multiplier,
      binding_component   = component,
      effective_life_hrs  = effective_life_hrs,
      total_fleet_hrs     = effective_life_hrs * installed_base_med,
      remaining_fleet_hrs = total_fleet_hrs
    )
}

# =============================================================================
# 4. BUILD COMPONENT POOLS  (internal — called by simulate())
# =============================================================================
# Several components are shared physical stock across multiple tool_ids --
# e.g. "chain" fits chainsaw_petrol, chainsaw_battery, and chainsaw_corded
# alike, and the Tools CSV encodes this by repeating an IDENTICAL
# total_component_hours value on every sharing tool_id's row (the CSV
# schema requires one row per (tool_id, component), but the underlying
# stock is the same physical inventory). Treating each of those rows as an
# independent stockpile -- which build_tool_capacity() does -- multiplies
# the true available stock by however many tool_ids share it, and also
# silently drops any tool_id for which the shared component isn't its own
# binding one (e.g. petrol chainsaws wear chains too, but chain is never
# petrol's binding component, so its chain usage was never tracked at all).
#
# This collapses the Tools CSV to one row per unique *component name* --
# the real unit of shared physical stock -- taking total_component_hours
# once (warning if sharing rows disagree, which would indicate a data
# error). simulate() decrements a component's single remaining_pool_hrs
# value every time ANY tool_id that uses that component runs, however many
# tool_ids draw on it, and a tool_id's current binding constraint is
# min(remaining_pool_hrs) across all components it depends on -- which can
# shift over time as shared pools deplete unevenly.

build_component_pools <- function(tools) {
  inconsistent <- tools %>%
    group_by(component) %>%
    summarise(n_distinct_hours = n_distinct(round(total_component_hours, 2)),
              .groups = "drop") %>%
    filter(n_distinct_hours > 1)

  if (nrow(inconsistent) > 0)
    warning("Component(s) with inconsistent total_component_hours across ",
            "the tool_ids that share them (using the first value found): ",
            paste(inconsistent$component, collapse = ", "))

  tools %>%
    distinct(component, .keep_all = TRUE) %>%
    transmute(component,
              total_pool_hrs     = total_component_hours,
              remaining_pool_hrs = total_component_hours)
}

# tool_id -> character vector of component names that tool depends on.
build_tool_pool_map <- function(tools) {
  split(tools$component, tools$tool_id)
}

# A tool_id's current remaining life = the minimum remaining hours across
# every pool it draws on (its current binding constraint). Returns 0 for an
# unrecognised tool_id.
tool_remaining_hrs <- function(tool_id, pool_state, tool_pool_map) {
  comps <- tool_pool_map[[tool_id]]
  if (is.null(comps)) return(0)
  min(pool_state[comps], na.rm = TRUE)
}

# =============================================================================
# 5. BUILD COMBOS  (internal — called by simulate())
# =============================================================================
# Cartesian product of tool choices across steps for each pathway.
# Each combo is one fully-specified production chain from log to output form.
# 79 combos total across all pathways.

build_combos <- function(pathways) {
  pathway_ids <- unique(pathways$pathway_id)
  
  combo_list <- lapply(pathway_ids, function(pid) {
    pw    <- pathways %>% filter(pathway_id == pid)
    steps <- sort(unique(pw$step))
    
    step_frames <- lapply(steps, function(s) {
      pw %>%
        filter(step == s) %>%
        select(tool_id, gross_kg_hr, eroi) %>%
        rename(!!paste0("tool_", s) := tool_id,
               !!paste0("tput_", s) := gross_kg_hr,
               !!paste0("eroi_", s) := eroi)
    })
    
    combos_pw <- step_frames[[1]]
    if (length(step_frames) > 1) {
      for (i in 2:length(step_frames))
        combos_pw <- crossing(combos_pw, step_frames[[i]])
    }
    
    final_step  <- max(steps)
    output_form <- pw %>% filter(step == final_step) %>%
      pull(output_form) %>% unique()
    stopifnot(length(output_form) == 1)
    
    tool_cols <- paste0("tool_", steps)
    tput_cols <- paste0("tput_", steps)
    eroi_cols <- paste0("eroi_", steps)
    
    combos_pw %>%
      rowwise() %>%
      mutate(
        tool_ids         = paste(c_across(all_of(tool_cols)), collapse = "|"),
        step_tputs       = paste(round(c_across(all_of(tput_cols)), 2), collapse = "|"),
        # Not rounded (unlike step_tputs) so eroi_model.R can round once at the
        # end; NA steps render as the literal "NA", which as.numeric() reads back.
        step_erois       = paste(c_across(all_of(eroi_cols)), collapse = "|"),
        bottleneck_kg_hr = min(c_across(all_of(tput_cols))),
        short_codes      = paste(TOOL_SHORT_CODES[c_across(all_of(tool_cols))],
                                 collapse = "_"),
        global_combo_id  = paste0(pid, "_", short_codes),
        pathway_id       = pid,
        output_form      = output_form
      ) %>%
      ungroup() %>%
      select(global_combo_id, pathway_id, output_form,
             tool_ids, step_tputs, step_erois, bottleneck_kg_hr)
  })
  
  bind_rows(combo_list)
}

# =============================================================================
# 7. RANK COMBOS  (internal — called each combo selection within simulate())
# =============================================================================
# Filters to viable combos and sorts by strategy. Called after every combo run
# so pool_state and tool_hours_used are current. A combo is viable only if,
# for every step's tool: (a) tool_remaining_hrs() > 0 -- every pool it depends
# on still has lifetime hours left (permanent, until "dead"); AND (b) the
# tool's fleet hasn't already used its full hours_per_month budget THIS MONTH
# (temporary -- resets to 0 every month, see simulate()'s tool_hours_used).
# Without (b), a combo that can't singlehandedly cover a month's target would
# get reselected again and again by the same still-top-ranked combo, each
# pass allowing its fleet another full hours_per_month block on top of what
# it already ran that month -- i.e. running a fleet for multiple *months'*
# worth of hours crammed into one calendar month. (b) caps any one tool's
# contribution at one hours_per_month block per month and forces the loop to
# move on to the next-ranked combo for the remainder instead.
#
# min_remaining_life is in bottleneck-equivalent hours:
#   remaining_hrs[step] * (bottleneck_kg_hr / step_tput)
# A fast upstream step runs proportionally fewer hours, so its remaining
# life is scaled down before taking the minimum across steps.
#
# chain_kg_per_hr backs the chain_preserving_first and chain_preserving_
# labour_first strategies: kg produced per hour of the shared "chain" pool
# consumed (see CHAIN_TOOL_IDS). P1a/P1b's plain bucking is far more
# chain-efficient than P2's disc-bucking or P3/P4's slabbing, and combos
# with no chainsaw step (P5) rank above all of them since they don't touch
# the chain pool at all. chain_kg_per_hr only depends on the chainsaw step,
# so every combo in a pathway that shares a chainsaw type ties on it --
# chain_preserving_first breaks that tie by whatever order combos happen to
# appear in (arbitrary; can skip a much cheaper downstream tool choice like
# the woodsplitter purely by chance), while chain_preserving_labour_first
# breaks it deliberately by total_hr_per_tonne instead.

rank_combos <- function(combos, pool_state, tool_pool_map, installed_base, strategy,
                        tool_hours_used, hours_per_month) {
  combo_scores <- combos %>%
    rowwise() %>%
    mutate(
      viable = {
        ids               <- str_split(tool_ids, "\\|")[[1]]
        remaining         <- vapply(ids, tool_remaining_hrs, numeric(1),
                                     pool_state = pool_state, tool_pool_map = tool_pool_map)
        monthly_remaining <- hours_per_month * installed_base[ids] - tool_hours_used[ids]
        all(remaining > 0) && all(monthly_remaining > 0)
      },
      # Fleet throughput: bottleneck is the step with the lowest
      # (per-unit throughput * installed_base).  This correctly accounts for
      # fleet size when choosing which combo to run first.
      fleet_bottleneck_kg_hr = {
        ids   <- str_split(tool_ids,   "\\|")[[1]]
        tputs <- str_split(step_tputs, "\\|")[[1]] %>% as.numeric()
        bases <- installed_base[ids]
        bases[is.na(bases)] <- 0
        min(tputs * bases)
      },
      # min_remaining_life expressed in bottleneck-fleet-equivalent hours:
      # remaining_hrs[step] * (fleet_bottleneck / fleet_tput[step])
      # A step with higher fleet throughput runs proportionally fewer hours
      # to produce the same output, so its remaining life is scaled down.
      min_remaining_life = {
        ids   <- str_split(tool_ids,   "\\|")[[1]]
        tputs <- str_split(step_tputs, "\\|")[[1]] %>% as.numeric()
        bases <- installed_base[ids]
        bases[is.na(bases)] <- 0
        remaining <- vapply(ids, tool_remaining_hrs, numeric(1),
                             pool_state = pool_state, tool_pool_map = tool_pool_map)
        fleet_tputs <- tputs * bases
        if (!viable) 0 else min(remaining * (fleet_bottleneck_kg_hr / fleet_tputs))
      },
      # Total operator-hours per tonne of output for this combo, summed
      # across all steps (manual + powered combined -- see labour_hours_
      # model.R for a manual/powered split of the same underlying figure).
      # This is a per-unit, fleet-independent figure: it does not change
      # as pool_state depletes, only the set of *viable* combos does.
      total_hr_per_tonne = {
        tputs <- str_split(step_tputs, "\\|")[[1]] %>% as.numeric()
        sum(1000 / tputs)
      },
      # Chain-preservation metric: kg produced per hour of "chain" pool
      # consumed. A chain-hour is wear regardless of how much wood that hour
      # cuts, so this is just the chainsaw step's own gross_kg_hr (P1's plain
      # bucking is ~5-13x faster per chain-hour than P2's disc-bucking or
      # P3/P4's slabbing -- milling boards with a chainsaw is slow). Combos
      # with no chainsaw step at all (P5, wood chipper) consume zero
      # chain-hours and rank above everything else, since Inf sorts first
      # under desc().
      chain_kg_per_hr = {
        ids          <- str_split(tool_ids,   "\\|")[[1]]
        tputs        <- str_split(step_tputs, "\\|")[[1]] %>% as.numeric()
        chainsaw_idx <- which(ids %in% CHAIN_TOOL_IDS)
        if (length(chainsaw_idx) == 0) Inf else tputs[chainsaw_idx[1]]
      }
    ) %>%
    ungroup()

  viable <- combo_scores %>% filter(viable)
  if (nrow(viable) == 0)
    return(viable %>% select(-viable, -fleet_bottleneck_kg_hr, -total_hr_per_tonne, -chain_kg_per_hr))

  ranked <- switch(strategy,
                   throughput_first              = viable %>% arrange(desc(fleet_bottleneck_kg_hr)),
                   longevity_first               = viable %>% arrange(desc(min_remaining_life)),
                   labour_hours_first            = viable %>% arrange(total_hr_per_tonne),
                   chain_preserving_first        = viable %>% arrange(desc(chain_kg_per_hr)),
                   chain_preserving_labour_first = viable %>% arrange(desc(chain_kg_per_hr), total_hr_per_tonne),
                   proportional = {
                     # STUB: true proportional allocation not yet implemented.
                     message("'proportional' strategy not yet implemented; using throughput_first")
                     viable %>% arrange(desc(fleet_bottleneck_kg_hr))
                   },
                   stop("Unknown strategy: '", strategy, "'. ",
                        "Use 'throughput_first', 'longevity_first', 'labour_hours_first', ",
                        "'chain_preserving_first', 'chain_preserving_labour_first', or 'proportional'.")
  )
  
  ranked %>% select(-viable, -fleet_bottleneck_kg_hr, -total_hr_per_tonne, -chain_kg_per_hr)
}

# =============================================================================
# 8. SIMULATE  (main entry point)
# =============================================================================
# Runs a monthly simulation for one sector configuration + strategy combination.
#
# Arguments:
#   sectors               named character vector of scenario_ids, one per sector.
#                         Names must be drawn from: "trucks", "farm_gate",
#                         "electricity", "water", "heat".
#                         "heat" is the only source of strip demand; omit it
#                         for chunk-only runs. All other named sectors contribute
#                         chunk demand and are ramp-limited.
#                         Example:
#                           c(transport   = "food_transport_only",
#                             farm_gate   = "sector_farm_gate",
#                             electricity = "sector_electricity_5elec",
#                             water       = "sector_water",
#                             heat        = "sector_heat")
#   strategy              "throughput_first" | "longevity_first" |
#                         "labour_hours_first" | "chain_preserving_first" |
#                         "chain_preserving_labour_first" | "proportional"
#                         labour_hours_first selects, among currently viable
#                         combos, the one with the lowest total operator-hours
#                         per tonne (manual + powered combined), recomputed
#                         fresh each selection as combos are retired by
#                         component depletion. It ignores fleet size and
#                         remaining component life entirely, so it can select
#                         a combo with a very small installed base if that
#                         combo is the most labour-efficient per unit.
#                         chain_preserving_first selects the combo with the
#                         highest kg produced per hour of the shared "chain"
#                         pool consumed -- P5 (no chainsaw) ranks first while
#                         alive, then P1a/P1b (plain bucking), then P3/P4
#                         (slabbing) and P2 (disc-bucking) as those die off.
#                         See rank_combos()'s chain_kg_per_hr for the metric.
#                         Ties are common (every combo sharing a chainsaw type
#                         within a pathway has identical chain_kg_per_hr,
#                         since it only depends on the chainsaw step), and
#                         chain_preserving_first breaks them by whatever order
#                         combos happen to appear in -- it can go a whole run
#                         without ever picking a much cheaper downstream tool
#                         (e.g. the woodsplitter) purely by chance.
#                         chain_preserving_labour_first uses the identical
#                         chain-efficiency ranking but breaks ties by lowest
#                         total_hr_per_tonne instead, so it still preserves
#                         chains first but no longer wastes labour on whichever
#                         downstream tool happens to sort first.
#   data                  list returned by load_data()
#   run_label             optional string for audit table and plot titles;
#                         defaults to a paste of the sector scenario IDs
#   hours_per_month       numeric (default HOURS_PER_MONTH)
#   max_months            integer (default MAX_MONTHS)
#   production_multiplier numeric (default PRODUCTION_MULTIPLIER)
#   ramp_delay_months     integer (default RAMP_DELAY_MONTHS)
#
# Demand model:
#   Chunks: ramped from zero. Sectors deploy sequentially after the delay,
#     trucks first then steepest-slope first. Each ramps linearly to its
#     ceiling, then the next begins.
#   Strips: full "heat" sector demand from month 1 (not ramp-limited).
#     Zero if "heat" is not in sectors.
#
# Returns a wide tibble (one row per month) with:
#   month, run_label, strategy
#   kg_ceiling_chunks               — total chunk ceiling (constant)
#   kg_target_chunks, kg_target_strips
#   kg_stockpiled_chunks, kg_stockpiled_strips  (start-of-month carry-in)
#   kg_produced_chunks, kg_produced_strips
#   production_sufficient
#   n_dead_combos
#   active_ramp_sector    — sector currently ramping ("delay" / "complete")
#   ramp_progress         — fraction 0-1 through the active sector's ramp
#   state_<combo_id>      — "idle" | "contributing" | "dead"
#   kg_<combo_id>         — kg produced by this combo this month
#   remaining_hrs_<tool>       — tool's current binding constraint, i.e.
#                                min remaining hours across the pools that
#                                tool depends on (start-of-month snapshot).
#                                Shared pools (e.g. "chain") are reflected
#                                identically across every tool_id that draws
#                                on them.
#   remaining_hrs_pool_<component> — remaining hours in the underlying
#                                component pool itself (start-of-month
#                                snapshot). One column per unique component
#                                name; see build_component_pools().
#   hours_used_<tool_id>      — that tool's total fleet-hours actually run
#                                THIS month, pooled across every pathway that
#                                used it (end-of-month tally, resets to 0
#                                every month). Should never exceed
#                                hours_per_month * installed_base_med for that
#                                tool_id -- see tool_hours_used in the monthly
#                                loop and the viability check in rank_combos().
#   hours_used_path_<pathway_id>__<tool_id> — the same tool's fleet-hours
#                                this month, broken out by which pathway's
#                                combo consumed them. Sums back to
#                                hours_used_<tool_id> across every pathway
#                                that used that tool_id this month -- a
#                                breakdown of the one shared pool above, not
#                                a separate budget per pathway.
#
# The resolved sector_ramps tibble is attached as attr(result, "sector_ramps").

simulate <- function(sectors,
                     strategy,
                     data,
                     run_label             = NULL,
                     hours_per_month       = HOURS_PER_MONTH,
                     max_months            = MAX_MONTHS,
                     production_multiplier = PRODUCTION_MULTIPLIER,
                     ramp_delay_months     = RAMP_DELAY_MONTHS) {
  
  if (is.null(run_label))
    run_label <- paste(names(sectors), unname(sectors), sep = "=", collapse = " | ")
  
  # --------------------------------------------------------------------------
  # Build sector ramps and demand ceilings
  # --------------------------------------------------------------------------
  
  sector_ramps <- compute_sector_ramps(sectors, data$scenarios, data$params)
  
  chunks_ceiling_kg_yr   <- sum(sector_ramps$ceiling_kg_yr)
  chunks_ceiling_monthly <- chunks_ceiling_kg_yr / 12
  
  # Strip demand: from the "heat" scenario if supplied, else zero.
  monthly_demand_strips <- if ("heat" %in% names(sectors)) {
    heat_row <- data$scenarios %>%
      filter(scenario_id == sectors[["heat"]]) %>% slice(1)
    if (nrow(heat_row) == 0)
      stop("Heat scenario '", sectors[["heat"]], "' not found in scenarios CSV.")
    heat_row$kg_yr_strips / 12
  } else {
    0
  }
  
  # --------------------------------------------------------------------------
  # Initialise state
  # --------------------------------------------------------------------------
  
  pools          <- build_component_pools(data$tools)
  tool_pool_map  <- build_tool_pool_map(data$tools)
  combos         <- build_combos(data$pathways)
  pool_state     <- setNames(pools$remaining_pool_hrs, pools$component)
  installed_base <- data$tools %>% distinct(tool_id, installed_base_med) %>% deframe()

  # Every (pathway_id, tool_id) pair a tool_id can be selected under -- a tool
  # shared across pathways (e.g. chainsaw_battery in P1a/P1b/P2/P4) gets one
  # slot per pathway here, purely so usage can be *attributed* by pathway for
  # reporting. The cap itself is still enforced once per tool_id, pooled
  # across all of them (tool_hours_used below) -- these per-pathway slots are
  # a breakdown of that single pool, not additional independent budget.
  tool_pathway_pairs <- data$pathways %>% distinct(pathway_id, tool_id)
  tool_pathway_keys  <- paste(tool_pathway_pairs$pathway_id, tool_pathway_pairs$tool_id, sep = "__")

  stockpile_chunks <- 0
  stockpile_strips <- 0
  results          <- vector("list", max_months)
  
  # --------------------------------------------------------------------------
  # Monthly loop
  # --------------------------------------------------------------------------
  
  for (month in seq_len(max_months)) {
    
    # ---- 1. Snapshot pool state (start of month) ----------------------------

    pool_state_som <- pool_state
    
    # ---- 2. Chunk demand this month (ramped) --------------------------------
    # Sectors deploy sequentially after the delay period: trucks first, then
    # remaining sectors in order of steepest ramp slope. Each ramps linearly
    # from 0 to its ceiling over ramp_months, then the next begins.
    
    months_since_delay     <- max(0L, month - ramp_delay_months)
    active_ramp_sector_val <- "delay"
    ramp_progress_val      <- 0
    
    monthly_demand_chunks <- if (months_since_delay == 0) {
      0
    } else {
      cumulative  <- 0
      remaining   <- months_since_delay
      found       <- FALSE
      
      for (i in seq_len(nrow(sector_ramps))) {
        sr <- sector_ramps[i, ]
        sector_monthly <- sr$ceiling_kg_yr / 12
        
        if (remaining >= sr$ramp_months) {
          cumulative <- cumulative + sector_monthly
          remaining  <- remaining - sr$ramp_months
        } else {
          fraction   <- remaining / sr$ramp_months
          cumulative <- cumulative + sector_monthly * fraction
          remaining  <- 0
          
          active_ramp_sector_val <- sr$sector
          ramp_progress_val      <- fraction
          found                  <- TRUE
          break
        }
      }
      
      if (!found) {
        active_ramp_sector_val <- "complete"
        ramp_progress_val      <- 1
      }
      
      min(cumulative, chunks_ceiling_monthly)
    }
    
    # ---- 3. Production targets ---------------------------------------------
    
    target_chunks <- monthly_demand_chunks * production_multiplier
    target_strips <- monthly_demand_strips  * production_multiplier
    
    # ---- 4. Initialise monthly accumulators --------------------------------
    
    produced_chunks <- 0
    produced_strips <- 0
    combo_states    <- setNames(rep("idle", nrow(combos)), combos$global_combo_id)
    combo_kg        <- setNames(rep(0,      nrow(combos)), combos$global_combo_id)

    # Fleet-hours each tool has used so far THIS month, shared across the
    # chunks and strips loops below (same physical fleet either way). Resets
    # to 0 every month -- unlike pool_state, this is not a lifetime tally.
    tool_hours_used <- setNames(rep(0, length(installed_base)), names(installed_base))

    # Same tally, broken down by which pathway's combo the hours came from --
    # for reporting only (see tool_pathway_keys above). Entries for the same
    # tool_id under different pathways sum back to tool_hours_used[tid]; they
    # are shares of that one pool, not separate budgets.
    tool_pathway_hours_used <- setNames(rep(0, length(tool_pathway_keys)), tool_pathway_keys)

    # ---- 5. Production loop (chunks then strips) ---------------------------
    
    for (output_type in c("chunks", "strips")) {
      target_remaining <- if (output_type == "chunks") target_chunks else target_strips
      if (target_remaining <= 0) next
      
      while (target_remaining > 0) {
        ranked <- rank_combos(combos, pool_state, tool_pool_map, installed_base, strategy,
                              tool_hours_used, hours_per_month) %>%
          filter(output_form == output_type)
        if (nrow(ranked) == 0) break

        combo          <- ranked %>% slice(1)
        cid            <- combo$global_combo_id
        tool_ids_vec   <- str_split(combo$tool_ids,   "\\|")[[1]]
        step_tputs_vec <- str_split(combo$step_tputs, "\\|")[[1]] %>% as.numeric()

        fleet_tputs   <- step_tputs_vec * installed_base[tool_ids_vec]
        fleet_btn_idx <- which.min(fleet_tputs)

        # Ideal fleet-hours per step: (target / fleet_tput) * installed_base
        ideal_fleet_hrs <- (target_remaining / fleet_tputs) *
          installed_base[tool_ids_vec]

        # Each step's ceiling is capped by whichever binds tighter: hours left
        # in this tool's hours_per_month budget for the month (see rank_combos()
        # comment above), or hours left in the pool(s) it depends on.
        monthly_hrs_remaining <- hours_per_month * installed_base[tool_ids_vec] -
          tool_hours_used[tool_ids_vec]

        step_ceilings <- pmin(
          monthly_hrs_remaining,
          vapply(tool_ids_vec, tool_remaining_hrs, numeric(1),
                 pool_state = pool_state, tool_pool_map = tool_pool_map)
        )

        max_ratio <- max(ideal_fleet_hrs / step_ceilings)
        
        if (max_ratio <= 1) {
          actual_fleet_hrs <- ideal_fleet_hrs
          kg_this_combo    <- target_remaining
        } else {
          actual_fleet_hrs <- ideal_fleet_hrs / max_ratio
          btn_per_unit_hrs <- actual_fleet_hrs[fleet_btn_idx] /
            installed_base[tool_ids_vec[fleet_btn_idx]]
          kg_this_combo    <- btn_per_unit_hrs * fleet_tputs[fleet_btn_idx]
        }
        
        kg_this_combo <- max(0, min(kg_this_combo, target_remaining))
        
        pathway_tool_key <- paste(combo$pathway_id, tool_ids_vec, sep = "__")

        for (i in seq_along(tool_ids_vec)) {
          tid   <- tool_ids_vec[i]
          comps <- tool_pool_map[[tid]]
          # Every component a tool depends on wears simultaneously when the
          # tool runs -- including shared pools also drawn on by other
          # tool_ids, which is exactly the point of pooling them.
          pool_state[comps]      <- pmax(0, pool_state[comps] - actual_fleet_hrs[i])
          tool_hours_used[tid]   <- tool_hours_used[tid] + actual_fleet_hrs[i]

          key <- pathway_tool_key[i]
          tool_pathway_hours_used[key] <- tool_pathway_hours_used[key] + actual_fleet_hrs[i]
        }
        
        if (output_type == "chunks") produced_chunks <- produced_chunks + kg_this_combo
        else                         produced_strips  <- produced_strips  + kg_this_combo
        
        target_remaining  <- target_remaining - kg_this_combo
        combo_states[cid] <- "contributing"
        combo_kg[cid]     <- combo_kg[cid] + kg_this_combo
      }
    }
    
    # ---- 6. Mark dead combos (end-of-month tool state) ---------------------
    
    dead_mask <- combos %>%
      rowwise() %>%
      mutate(dead = {
        ids       <- str_split(tool_ids, "\\|")[[1]]
        remaining <- vapply(ids, tool_remaining_hrs, numeric(1),
                             pool_state = pool_state, tool_pool_map = tool_pool_map)
        any(remaining <= 0)
      }) %>%
      pull(dead)
    
    combo_states[combos$global_combo_id[dead_mask]] <- "dead"
    n_dead_combos <- sum(dead_mask)
    
    # ---- 7. Update stockpile -----------------------------------------------
    
    stockpile_chunks_som <- stockpile_chunks
    stockpile_strips_som <- stockpile_strips
    
    stockpile_chunks <- stockpile_chunks + produced_chunks -
      min(stockpile_chunks + produced_chunks, monthly_demand_chunks)
    stockpile_strips <- stockpile_strips  + produced_strips -
      min(stockpile_strips  + produced_strips,  monthly_demand_strips)
    
    # ---- 8. Production sufficient? -----------------------------------------
    
    # FLOAT_TOL guards against double-precision rounding in the chained
    # multiply/divide/subtract arithmetic above (a handful of ULPs on a ~1e11+
    # magnitude value) tripping a false "insufficient" a hair below exact
    # equality, when production actually met (or is meant to be read as
    # having met) demand.
    production_sufficient <-
      (stockpile_chunks_som + produced_chunks >= monthly_demand_chunks * (1 - FLOAT_TOL)) &&
      (stockpile_strips_som  + produced_strips  >= monthly_demand_strips  * (1 - FLOAT_TOL))
    
    # ---- 9. Assemble audit row ---------------------------------------------

    tool_remaining_som <- vapply(names(tool_pool_map), tool_remaining_hrs, numeric(1),
                                 pool_state = pool_state_som, tool_pool_map = tool_pool_map)

    results[[month]] <- bind_cols(
      tibble(
        month                 = month,
        run_label             = run_label,
        strategy              = strategy,
        kg_ceiling_chunks     = chunks_ceiling_monthly,
        kg_target_chunks      = monthly_demand_chunks,
        kg_target_strips      = monthly_demand_strips,
        kg_stockpiled_chunks  = stockpile_chunks_som,
        kg_stockpiled_strips  = stockpile_strips_som,
        kg_produced_chunks    = produced_chunks,
        kg_produced_strips    = produced_strips,
        production_sufficient = production_sufficient,
        n_dead_combos         = n_dead_combos,
        active_ramp_sector    = active_ramp_sector_val,
        ramp_progress         = ramp_progress_val
      ),
      as_tibble(as.list(combo_states)) %>% rename_with(~ paste0("state_", .x)),
      as_tibble(as.list(combo_kg))     %>% rename_with(~ paste0("kg_",    .x)),
      as_tibble(as.list(tool_remaining_som)) %>% rename_with(~ paste0("remaining_hrs_", .x)),
      as_tibble(as.list(pool_state_som))     %>% rename_with(~ paste0("remaining_hrs_pool_", .x)),
      as_tibble(as.list(tool_hours_used))    %>% rename_with(~ paste0("hours_used_", .x)),
      as_tibble(as.list(tool_pathway_hours_used)) %>% rename_with(~ paste0("hours_used_path_", .x))
    )
  }
  
  out <- bind_rows(results)
  attr(out, "sector_ramps") <- sector_ramps
  out
}

# =============================================================================
# 9. SHARED PLOTTING HELPERS
# =============================================================================
# Chart style convention used throughout this project (here and in
# wear_sensitivity_model.R, which reuses these functions rather than
# redefining them): no chart titles; no legends -- lines/points/bars are
# labelled directly, with ggrepel used only when a plain label would
# otherwise overlap something (leader lines should be the exception, not
# the rule); a colourblind-safe palette (OKABE_ITO, defined in section 0);
# Title Case axis labels with units; light horizontal gridlines with no
# vertical gridlines -- tick marks carry the x-axis instead, except on
# log-scaled axes where gridlines meaningfully aid reading the non-linear
# spacing; and month-axis charts truncated a few months past peak demand
# rather than run out to the full simulation horizon.

# Base theme for every chart. Pass log_x = TRUE for a log-scaled x-axis to
# keep its vertical gridlines (all other charts omit them).
theme_chart <- function(log_x = FALSE) {
  base <- theme_minimal(base_size = 12) +
    theme(
      plot.subtitle       = element_text(colour = "grey45", size = 9, margin = margin(b = 10)),
      plot.caption        = element_text(colour = "grey55", size = 7.5, hjust = 0),
      panel.grid.minor    = element_blank(),
      panel.grid.major.x  = element_blank(),
      panel.grid.major.y  = element_line(colour = "grey90", linewidth = 0.3),
      axis.ticks.x        = element_line(colour = "grey50", linewidth = 0.3),
      axis.ticks.length.x = unit(4, "pt"),
      legend.position     = "none",
      strip.text          = element_text(face = "bold", size = 9, hjust = 0),
      axis.title          = element_text(size = 10.5),
      axis.text           = element_text(size = 9)
    )
  if (log_x)
    base <- base + theme(panel.grid.major.x = element_line(colour = "grey90", linewidth = 0.3))
  base
}

# Subtitle text naming only the scenario shown (sectors + strategy) -- no
# chart-methodology description. run_label defaults (in simulate()) to
# "role=scenario_id | role=scenario_id | ..."; this extracts the scenario_id
# values out of that and falls back to the raw run_label for custom labels.
scenario_subtitle <- function(run_label, strategy) {
  scenario_ids <- str_extract_all(run_label, "(?<==)[^|]+")[[1]] %>% str_trim()
  if (length(scenario_ids) == 0) scenario_ids <- run_label

  scenario_txt <- scenario_ids %>% str_replace_all("_", " ") %>% str_to_title() %>%
    paste(collapse = " + ")
  strategy_txt <- strategy %>% str_replace_all("_", " ") %>% str_to_title()

  paste0(scenario_txt, "  —  ", strategy_txt, " Strategy")
}

# Month at which chunk demand finishes ramping to its ceiling, plus a small
# buffer -- charts with month on the x-axis are truncated here rather than
# running the full simulation horizon, since the long flat tail after
# everything has already stabilised carries no information.
ramp_complete_month <- function(sim_result, buffer_months = 10) {
  complete_months <- sim_result$month[sim_result$active_ramp_sector == "complete"]
  base_month <- if (length(complete_months) > 0) min(complete_months) else max(sim_result$month)
  min(base_month + buffer_months, max(sim_result$month))
}

# =============================================================================
# 10. PLOT RESULTS
# =============================================================================
# Saves up to four PNGs:
#
#   <run_label>_<strategy>_production.png      monthly production, ramp bands
#   <run_label>_<strategy>_ramp.png            stacked sector demand chart
#   <run_label>_<strategy>_chunks_stockpile.png  (only if production_multiplier > 1)
#   <run_label>_<strategy>_strips_stockpile.png  (only if strips > 0 and mult > 1)
#
# Charts have no titles; each carries a small subtitle naming only the
# sectors/strategy shown (scenario_subtitle(), see SHARED PLOTTING HELPERS).
#
# Arguments:
#   result                tibble returned by simulate()
#   out_dir               directory for output PNGs
#   production_multiplier controls whether stockpile panels are emitted;
#                         pass the same value used in simulate()

plot_results <- function(result, out_dir = ".",
                         production_multiplier = PRODUCTION_MULTIPLIER) {

  run_label <- result$run_label[1]
  strategy  <- result$strategy[1]
  safe_label <- gsub("[^A-Za-z0-9_-]", "_", run_label)

  sector_ramps <- attr(result, "sector_ramps")
  if (is.null(sector_ramps))
    warning("plot_results: sector_ramps attribute missing — ramp chart unavailable.")
  
  # ---------------------------------------------------------------------------
  # Helper: ramp band rectangles (delay + one per sector + completion tail)
  # ---------------------------------------------------------------------------
  
  make_ramp_bands <- function(max_month) {
    if (is.null(sector_ramps)) return(NULL)
    
    ramp_delay <- sector_ramps$sector_start[1]
    
    bands <- sector_ramps %>%
      left_join(SECTOR_META, by = "sector") %>%
      arrange(sector_start) %>%
      transmute(
        xmin  = sector_start,
        xmax  = sector_start + ramp_months,
        fill  = coalesce(fill_col, "grey70"),
        label = coalesce(display_name, sector)
      )
    
    delay_band <- tibble(xmin = 0, xmax = ramp_delay,
                         fill = "grey85", label = "Delay")
    
    last_end <- max(bands$xmax)
    complete_band <- if (last_end < max_month)
      tibble(xmin = last_end, xmax = max_month + 0.5,
             fill = "grey95", label = "Complete")
    else
      tibble(xmin = double(0), xmax = double(0),
             fill = character(0), label = character(0))
    
    bind_rows(delay_band, bands, complete_band)
  }
  
  # ---------------------------------------------------------------------------
  # Helper: production chart with ramp bands and failure annotation
  # ---------------------------------------------------------------------------
  
  save_production_chart <- function() {
    COL_CHUNKS <- OKABE_ITO[1]
    COL_STRIPS <- OKABE_ITO[2]
    COL_FAIL   <- "#D55E00"   # vermillion, reserved for the failure marker

    max_month  <- max(result$month)
    first_fail <- if (any(!result$production_sufficient))
      min(result$month[!result$production_sufficient]) else NULL

    # Show the full simulation horizon, or stop a few months past first failure
    # so the drop-off is visible without a long empty tail.
    plot_end <- if (!is.null(first_fail))
      min(max_month, first_fail + 5L) else max_month

    result_plot <- result %>% filter(month <= plot_end)
    bands       <- make_ramp_bands(plot_end)
    has_strips  <- any(result$kg_target_strips > 0)

    # Strips share the left axis, scaled to chunks range, with a right sec_axis.
    chunks_max <- max(result_plot$kg_produced_chunks, na.rm = TRUE)
    strips_max <- if (has_strips) max(result_plot$kg_produced_strips, na.rm = TRUE) else 0
    sf <- if (has_strips && strips_max > 0) chunks_max / strips_max else 1

    prod_data <- tibble(
      month         = result_plot$month,
      Chunks        = result_plot$kg_produced_chunks,
      Strips_scaled = if (has_strips) result_plot$kg_produced_strips * sf else 0
    ) %>%
      pivot_longer(-month, names_to = "type", values_to = "kg") %>%
      filter(!(type == "Strips_scaled" & !has_strips))

    type_colours <- c(Chunks = COL_CHUNKS, Strips_scaled = COL_STRIPS)

    # Direct label at each series' tallest bar instead of a legend.
    series_labels <- prod_data %>%
      group_by(type) %>%
      slice_max(kg, n = 1, with_ties = FALSE) %>%
      ungroup() %>%
      mutate(label = recode(type, Chunks = "Chunks", Strips_scaled = "Strips"))

    p <- ggplot(prod_data, aes(x = month))

    if (!is.null(bands)) {
      p <- p + geom_rect(
        data = bands,
        aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf, fill = I(fill)),
        inherit.aes = FALSE, alpha = 0.25)
    }

    p <- p +
      geom_col(aes(y = kg, fill = type),
               position = "dodge", width = 0.8, alpha = 0.85) +
      scale_fill_manual(values = type_colours) +
      geom_text_repel(
        data = series_labels, aes(y = kg, label = label, colour = type),
        nudge_y = max(prod_data$kg, na.rm = TRUE) * 0.07, force = 1,
        fontface = "bold", size = 3.4, segment.size = 0.3, box.padding = 0.2, seed = 1
      ) +
      scale_colour_manual(values = type_colours)

    # Vertical line + direct label at first failure month
    if (!is.null(first_fail)) {
      p <- p +
        geom_vline(xintercept = first_fail,
                   colour = COL_FAIL, linewidth = 0.8, linetype = "dashed") +
        annotate("text", x = first_fail, y = Inf, label = "First shortfall",
                 colour = COL_FAIL, size = 3, fontface = "bold",
                 hjust = -0.05, vjust = 3.2)
    }

    p <- p +
      scale_x_continuous(breaks = seq(0, plot_end, by = 6), expand = c(0, 0)) +
      scale_y_continuous(
        name   = "Chunks Produced (kg/Month)",
        labels = scales::label_scientific(),
        expand = expansion(mult = c(0, 0.12)),
        sec.axis = if (has_strips && sf != 1)
          sec_axis(~ . / sf,
                   name   = "Strips Produced (kg/Month)",
                   labels = scales::label_scientific())
        else
          waiver()
      ) +
      labs(subtitle = scenario_subtitle(run_label, strategy), x = "Month") +
      theme_chart() +
      theme(axis.title.y.right = element_text(colour = COL_STRIPS),
            axis.text.y.right  = element_text(colour = COL_STRIPS))

    if (!is.null(bands)) {
      band_labels <- bands %>%
        filter(label != "Complete") %>%
        mutate(mid = pmin((xmin + xmax) / 2, plot_end))
      p <- p + geom_text(
        data = band_labels,
        aes(x = mid, y = Inf, label = label),
        inherit.aes = FALSE, vjust = 1.4, hjust = 0.5,
        size = 3, colour = "grey30", fontface = "bold")
    }

    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_production.png"))
    ggsave(fname, p, width = 11, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
    
    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_production.pdf"))
    ggsave(fname, p, width = 11, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }
  
  # ---------------------------------------------------------------------------
  # Helper: stacked sector demand (ramp) chart
  # ---------------------------------------------------------------------------
  
  save_ramp_chart <- function() {
    if (is.null(sector_ramps)) return(NULL)

    # Truncate a few months past ramp completion -- the chart is flat and
    # uninformative for the remaining ~100 months of a typical run.
    max_month  <- ramp_complete_month(result)
    months_seq <- seq_len(max_month)
    ramp_delay <- sector_ramps$sector_start[1]
    
    # Assign colourblind-safe colours by sector order
    sector_colours <- setNames(
      OKABE_ITO[seq_len(nrow(sector_ramps))],
      sector_ramps$sector
    )
    
    ramp_long <- sector_ramps %>%
      mutate(
        display_name = coalesce(
          SECTOR_META$display_name[match(sector, SECTOR_META$sector)],
          sector
        ),
        fill_col = sector_colours[sector],
        line_col = sector_colours[sector]
      ) %>%
      crossing(month = months_seq) %>%
      mutate(
        months_into     = pmax(0, month - sector_start),
        demand_kg_month = pmin(ceiling_kg_yr / 12,
                               (ceiling_kg_yr / 12) * months_into / ramp_months),
        sector       = factor(sector, levels = sector_ramps$sector),
        display_name = factor(display_name,
                              levels = unique(display_name[order(sector_start)]))
      )
    
    total_demand <- ramp_long %>%
      group_by(month) %>%
      summarise(total = sum(demand_kg_month), .groups = "drop")
    
    phase_starts <- sector_ramps %>%
      mutate(
        display_name = coalesce(
          SECTOR_META$display_name[match(sector, SECTOR_META$sector)],
          sector
        ),
        line_col = sector_colours[sector]
      )
    
    fill_vals <- ramp_long %>%
      mutate(display_name = as.character(display_name)) %>%
      distinct(display_name, fill_col) %>%
      { setNames(.$fill_col, .$display_name) }
    
    p <- ggplot() +
      geom_area(
        data    = ramp_long,
        mapping = aes(x = month, y = demand_kg_month,
                      fill = display_name, colour = display_name),
        position = "stack", alpha = 0.55, linewidth = 0.4) +
      geom_line(
        data    = total_demand,
        mapping = aes(x = month, y = total),
        colour = "grey20", linewidth = 1) +
      geom_vline(
        data    = phase_starts,
        mapping = aes(xintercept = sector_start),
        colour = "grey50", linetype = "dashed", linewidth = 0.5) +
      geom_text(
        data    = phase_starts,
        mapping = aes(x = sector_start + ramp_months / 2, y = Inf,
                      label = display_name),
        colour = "grey30", vjust = 1.4, hjust = 0.5,
        size = 3.2, fontface = "bold", show.legend = FALSE) +
      annotate("rect", xmin = 0, xmax = ramp_delay,
               ymin = -Inf, ymax = Inf, fill = "grey80", alpha = 0.25) +
      scale_fill_manual(values = fill_vals, name = NULL) +
      scale_colour_manual(values = fill_vals, name = NULL) +
      scale_x_continuous(breaks = seq(0, max_month, by = 6), expand = c(0, 0)) +
      scale_y_continuous(labels = scales::label_scientific(),
                         expand = expansion(mult = c(0, 0.12))) +
      labs(subtitle = scenario_subtitle(run_label, strategy),
           x = "Month", y = "Chunk Demand (kg/Month)") +
      theme_chart()

    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_ramp.png"))
    ggsave(fname, p, width = 11, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
    
    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_ramp.pdf"))
    ggsave(fname, p, width = 11, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }
  
  # ---------------------------------------------------------------------------
  # Helper: stockpile panel (only when production_multiplier > 1)
  # ---------------------------------------------------------------------------
  
  save_stockpile_panel <- function(type_label, produced, stockpile, demand) {
    if (production_multiplier <= 1)                  return(NULL)
    if (all(produced == 0) && all(stockpile == 0))   return(NULL)
    
    months    <- result$month
    max_month <- max(months)
    bands     <- make_ramp_bands(max_month)
    
    mx_stock <- max(stockpile, na.rm = TRUE)
    mx_prod  <- max(c(produced, demand), na.rm = TRUE)
    sf <- if (mx_prod == 0 || !is.finite(mx_stock / mx_prod)) 1
    else mx_stock / mx_prod
    
    panel_data <- tibble(month         = months,
                         stockpile     = stockpile,
                         prod_scaled   = produced * sf,
                         demand_scaled = demand   * sf)

    # Which fuel this panel is for is stated in the y-axis titles themselves
    # rather than a subtitle, which is reserved for the scenario shown.
    stock_label <- if (type_label == "chunks") "Chunks Stockpile (kg)" else "Strips Stockpile (kg)"
    prod_label  <- if (type_label == "chunks") "Chunks Production / Demand (kg)" else "Strips Production / Demand (kg)"

    COL_STOCK  <- OKABE_ITO[1]
    COL_DEMAND <- OKABE_ITO[2]

    last_row <- panel_data %>% slice_tail(n = 1)
    line_labels <- tibble(
      month  = c(last_row$month, last_row$month),
      y      = c(last_row$stockpile, last_row$demand_scaled),
      label  = c("Stockpile", "Monthly demand"),
      colour = c(COL_STOCK, COL_DEMAND)
    )

    p <- ggplot(panel_data, aes(x = month))

    if (!is.null(bands))
      p <- p + geom_rect(data = bands,
                         aes(xmin = xmin, xmax = xmax,
                             ymin = -Inf, ymax = Inf, fill = I(fill)),
                         inherit.aes = FALSE, alpha = 0.25)

    p <- p +
      geom_col(aes(y = prod_scaled), fill = "grey70", alpha = 0.6, width = 0.8) +
      geom_line(aes(y = demand_scaled), colour = COL_DEMAND,
                linewidth = 0.8, linetype = "dashed") +
      geom_line(aes(y = stockpile), colour = COL_STOCK, linewidth = 1) +
      geom_point(aes(y = stockpile), colour = COL_STOCK, size = 1.2) +
      geom_text_repel(
        data = line_labels, aes(x = month, y = y, label = label, colour = I(colour)),
        hjust = 0, direction = "y", nudge_x = max(months) * 0.02, force = 1,
        fontface = "bold", size = 3.2, segment.size = 0.3, box.padding = 0.2, seed = 1
      ) +
      scale_x_continuous(expand = expansion(mult = c(0.02, 0.12))) +
      scale_y_continuous(
        labels   = scales::label_scientific(),
        name     = stock_label,
        expand   = expansion(mult = c(0, 0.15)),
        sec.axis = sec_axis(~ . / sf, name = prod_label, labels = scales::label_scientific())) +
      labs(subtitle = scenario_subtitle(run_label, strategy), x = "Month") +
      theme_chart() +
      theme(axis.title.y.left  = element_text(colour = COL_STOCK),
            axis.text.y.left   = element_text(colour = COL_STOCK),
            axis.title.y.right = element_text(colour = "grey30"),
            axis.text.y.right  = element_text(colour = "grey30"))

    fname <- file.path(out_dir,
                       paste0(safe_label, "_", strategy, "_", type_label, "_stockpile.png"))
    ggsave(fname, p, width = 10, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
    
    fname <- file.path(out_dir,
                       paste0(safe_label, "_", strategy, "_", type_label, "_stockpile.pdf"))
    ggsave(fname, p, width = 10, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }
  
  # ---------------------------------------------------------------------------
  # Emit all plots
  # ---------------------------------------------------------------------------
  
  paths <- list(
    save_production_chart(),
    save_ramp_chart(),
    save_stockpile_panel("chunks",
                         result$kg_produced_chunks,
                         result$kg_stockpiled_chunks,
                         result$kg_target_chunks),
    save_stockpile_panel("strips",
                         result$kg_produced_strips,
                         result$kg_stockpiled_strips,
                         result$kg_target_strips)
  )
  
  invisible(Filter(Negate(is.null), paths))
}

# =============================================================================
# EXAMPLES
# =============================================================================
# if (FALSE) {
#
#   dat <- load_data()
#
#   # Chunks + strips + 5% electricity
#   result <- simulate(
#     sectors  = c(transport   = "food_transport_only",
#                  farm_gate   = "sector_farm_gate",
#                  electricity = "sector_electricity_5elec",
#                  water       = "sector_water",
#                  heat        = "sector_heat"),
#     strategy = "throughput_first",
#     data     = dat,
#     run_label = "5elec_heat"
#   )
#   plot_results(result)
#
#   # Chunks only, no heating, no electricity
#   result2 <- simulate(
#     sectors  = c(transport = "food_transport_only",
#                  farm_gate = "sector_farm_gate"),
#     strategy = "longevity_first",
#     data     = dat,
#     run_label = "food_only"
#   )
#   plot_results(result2, out_dir = "plots")
#
#   # Save audit tibble
#   write.csv(result, "woodgas_audit.csv", row.names = FALSE)
#
# }