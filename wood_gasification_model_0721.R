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
#sectors  = c(trucks       = "food_transport",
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
#   0. Configuration
#   1. load_data()
#   2. compute_sector_ramps()   -- internal, called by simulate()
#   3. build_tool_capacity()    -- internal, T0 per-tool diagnostic only
#   4. build_component_pools()  -- internal, the pooled engine's shared-
#                                  component stock ledger
#  4b. fleet state              -- the two stock engines simulate() drives:
#                                  make_fleet_engine() (fleet attrition,
#                                  default) and make_pooled_engine()
#   5. build_combos()           -- internal, called by simulate()
#   6. rank_combos()            -- internal, called each combo selection
#                                  (+ build_combo_matrices(), the per-step
#                                  views it works on)
#   7. simulate()               -- main entry point
#   8. shared plotting helpers  -- palette/theme/subtitle/x-axis truncation,
#                                  reused by the companion scripts' charts
#   9. plot_results()
#  9b. plot_scenario_demand()   -- final demand of several scenarios
# =============================================================================

library(tidyverse)
library(ggrepel)

# =============================================================================
# 0. CONFIGURATION — edit these before running
# =============================================================================

DATA_DIR              <- "."               # folder containing the four CSVs
INPUT_FILE_PREFIX     <- "Chipping_V6R - "  # CSV names = prefix + "R_Input_<Tab>.csv" (the
                                            # names Google Sheets gives per-tab CSV downloads)
MAX_MONTHS            <- 120               # simulation horizon (120 = 10 years)
FIG_DPI               <- 300               # resolution of every PNG chart (the PDFs are vector)
HOURS_PER_MONTH       <- 300               # 10 hrs/day x 30 days
PRODUCTION_MULTIPLIER <- 1.00              # monthly target = demand x this
RAMP_DELAY_MONTHS     <- 2                 # months before any chunk demand begins
FLOAT_TOL             <- 1e-9              # relative tolerance for "target met" checks --
                                            # guards against double-precision rounding in
                                            # the production loop's chained arithmetic
                                            # tripping a false shortfall at exact equality

# Fleet attrition (see section 4b). simulate(attrition = TRUE) tracks every
# tool fleet shrinking as parts wear out and spares run dry; attrition = FALSE
# runs the pooled-hours engine, which keeps every fleet constant.
ATTRITION             <- TRUE
N_BINS                <- 50                # health cells per component (resolution of
                                            # the wear profile; 25-100 give the same results)
CANNIBALIZE           <- TRUE              # when a shared spare pool is empty, a tool may
                                            # take the part off a tool of another type
                                            # sharing it (the donor leaves the fleet)
BATTERY_COMPONENTS    <- "battery"         # components treated as shared, charge-limited packs

# Okabe-Ito colourblind-safe palette, used throughout this project's charts.
# The stock palette's pale yellow (#F0E442) is swapped for a darker
# goldenrod -- same hue family (still reads as "yellow", stays distinct from
# the orange), but legible for small text/thin lines on a white background.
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
# pathway_name column in the Pathways CSV is not read anywhere; these are the
# prose descriptions. P1b is built by load_data() (see STRIP_PATHWAYS). P1a
# only labels inputs that split P1 into P1a (chunks) and P1b (strips).
PATHWAY_LABELS <- c(
  P1  = "Ringing, Splitting, then Cross-Cutting",
  P1a = "Bucking, Splitting, then Cross-Cutting",
  P1b = "Bucking, then Splitting",
  P2  = "Bucking into Discs, then Chopping",
  P3  = "Slabbing, then Finishing",
  P4  = "Slabbing, Splitting, then Cross-Cutting",
  P5  = "Chipping"
)

# Strips-only pathways derived from a longer pathway's first steps. Every
# pathway in the Pathways CSV ends in chunks, but the heat sector needs strips,
# so load_data() builds P1b from P1's first two steps (ringing -> splitting).
# Skipped when the source pathway is absent or the target already exists.
STRIP_PATHWAYS <- list(P1b = list(from = "P1", last_step = 2L))

# Sector display metadata: colours shared across all plot functions.
# Deployment order within a run is determined at runtime by ramp slope
# (trucks always first, then steepest slope); SECTOR_META only controls colours.
SECTOR_META <- tibble::tibble(
  sector       = c("trucks", "electricity", "water", "farm_gate"),
  display_name = c("Food transport", "Electricity", "Water", "Food production"),
  fill_col     = OKABE_ITO[1:4],
  line_col     = OKABE_ITO[1:4]
)

# =============================================================================
# 1. LOAD DATA
# =============================================================================
# Call once, then pass the result to simulate().

load_data <- function(data_dir = DATA_DIR, prefix = INPUT_FILE_PREFIX) {

  path <- function(tab) file.path(data_dir, paste0(prefix, "R_Input_", tab, ".csv"))

  # Numbers can arrive as text: a Google Sheets CSV download writes displayed
  # values, so a cell formatted with a thousands separator comes through as
  # "1,281.24" and read_csv() guesses the whole column as character. Strip the
  # separators and coerce; columns that already parsed as numbers are left
  # untouched. Blank cells (e.g. eroi on the manual axe/hatchet steps) become
  # NA_real_, which eroi_model.R reads as "no powered energy input".
  as_num <- function(x) {
    if (is.numeric(x)) return(x)
    suppressWarnings(as.numeric(str_remove_all(as.character(x), ",")))
  }

  params <- read_csv(path("Global_Parameters"), show_col_types = FALSE) %>%
    transmute(param = str_trim(param), value = as_num(value)) %>%
    deframe()

  # HOURS_PER_MONTH, RAMP_DELAY_MONTHS and the 30-day month in
  # compute_sector_ramps() are set in this script, not read from the CSV.
  # Flag it if the workbook's values have moved away from them.
  hard_coded <- c(hours_per_month   = HOURS_PER_MONTH,
                  ramp_delay_months = RAMP_DELAY_MONTHS,
                  days_per_month    = 30)
  from_csv   <- c(hours_per_month   = unname(params["hours_per_day"] * params["days_per_month"]),
                  ramp_delay_months = unname(params["ramp_delay_months"]),
                  days_per_month    = unname(params["days_per_month"]))
  off <- !is.na(from_csv) & abs(from_csv - hard_coded) > 1e-9
  if (any(off))
    warning("Global_Parameters CSV disagrees with constants set in this script: ",
            paste0(names(hard_coded)[off], " = ", from_csv[off], " in the CSV vs ",
                   hard_coded[off], " here", collapse = "; "))

  pathways <- read_csv(path("Pathways"), show_col_types = FALSE) %>%
    mutate(gross_kg_hr = as_num(gross_kg_hr),
           eroi        = as_num(eroi),
           step        = as.integer(step)) %>%
    # Blank step numbers are inferred from the process for P4 and P5.
    # P4 step 2 produces strips as an intermediate, but these are NOT heating fuel.
    mutate(step = if_else(is.na(step), case_when(
      pathway_id == "P4" & process == "slabbing"     ~ 1L,
      pathway_id == "P4" & process == "splitting"    ~ 2L,
      pathway_id == "P4" & process == "crosscutting" ~ 3L,
      pathway_id == "P5"                             ~ 1L
    ), step))
  if (anyNA(pathways$step) || anyNA(pathways$gross_kg_hr))
    stop("Pathways CSV has blank or non-numeric step / gross_kg_hr values.")
  pathways <- derive_strip_pathways(pathways)

  # The Pathways CSV also carries labour_hours_per_tonne. The workbook states it per
  # NET tonne of each tool on its own -- after that tool's own fuel use, 1000 /
  # (gross_kg_hr x (1 - 1/eroi)). This model nets fuel per combo instead
  # (build_combos(): every step's fuel comes out of the same flow), so the
  # column is not used; this only confirms the export is internally consistent.
  if ("labour_hours_per_tonne" %in% names(pathways)) {
    lh      <- as_num(pathways$labour_hours_per_tonne)
    net_tph <- pathways$gross_kg_hr * if_else(is.na(pathways$eroi), 1, 1 - 1 / pathways$eroi)
    off     <- abs(lh - 1000 / net_tph) > 1e-4 * lh
    if (any(off, na.rm = TRUE))
      warning("labour_hours_per_tonne disagrees with 1000 / net kg/hr for: ",
              paste(unique(paste(pathways$pathway_id, pathways$tool_id)[which(off)]), collapse = ", "))
  }

  scenarios <- read_csv(path("Scenarios"), show_col_types = FALSE) %>%
    rename(kg_yr_chunks = kg_yr_chips) %>%
    mutate(kg_yr_chunks = as_num(kg_yr_chunks), kg_yr_strips = as_num(kg_yr_strips))

  tools <- read_csv(path("Tools"), show_col_types = FALSE)
  num_cols <- intersect(c("installed_base_med", "labour_multiplier", "total_stock_units",
                          "component_life_hrs", "total_component_hours", "units_per_tool",
                          "spare_units", "non_binding", "wear_applies"), names(tools))
  tools <- tools %>% mutate(across(all_of(num_cols), as_num))
  bad   <- tools %>% filter(if_any(all_of(num_cols), is.na))
  if (nrow(bad) > 0)
    stop("Blank or non-numeric values (e.g. #REF!) in the Tools CSV for: ",
         paste(unique(paste(bad$tool_id, bad$component)), collapse = ", "))
  check_tool_pools(tools, params)

  list(params = params, pathways = pathways, scenarios = scenarios, tools = tools)
}

# Rebuilds strips-only pathways from a longer pathway's first steps (see
# STRIP_PATHWAYS in the configuration). The new rows are placed directly after
# the source pathway, which fixes the combo order that rank_combos() falls back
# on to break ties.
derive_strip_pathways <- function(pathways, spec = STRIP_PATHWAYS) {
  for (new_id in names(spec)) {
    s <- spec[[new_id]]
    if (new_id %in% pathways$pathway_id || !(s$from %in% pathways$pathway_id)) next
    rows <- pathways %>%
      filter(pathway_id == s$from, step <= s$last_step) %>%
      mutate(pathway_id = new_id)
    end_form <- unique(rows$output_form[rows$step == s$last_step])
    if (!identical(end_form, "strips"))
      stop(new_id, ": step ", s$last_step, " of ", s$from, " does not output strips.")
    at <- max(which(pathways$pathway_id == s$from))
    pathways <- bind_rows(pathways[seq_len(at), ], rows, pathways[-seq_len(at), ])
  }
  pathways
}

# Cross-checks the fleet columns against the workbook's own pool totals:
# for every component, spares + fitted units x wear state must reproduce
# total_stock_units (SpareParts: N = E + H + L + F x P042 x R). A mismatch means
# the Tools CSV was exported from an inconsistent sheet.
check_tool_pools <- function(tools, params) {
  if (!all(c("units_per_tool", "spare_units", "wear_applies") %in% names(tools)))
    return(invisible(NULL))
  wear_state <- param_or(params, "wear_state_installed", 0.5)
  off <- tools %>%
    group_by(component) %>%
    summarise(stock  = first(total_stock_units),
              spares = first(spare_units),
              fitted = sum(installed_base_med * units_per_tool * wear_applies) * wear_state,
              .groups = "drop") %>%
    filter(abs(spares + fitted - stock) > 1e-4 * stock)
  if (nrow(off) > 0)
    warning("spare_units + fitted units x wear state does not reproduce total_stock_units for: ",
            paste(off$component, collapse = ", "))
  invisible(off)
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
# elec_water_duty_cycle = 0.75 (Parameters P056, source S024) is anchored on the
# grid's average-to-peak demand ratio: GB 2025, 323.0 TWh / 8,760 h / 51.5 GW
# peak = 0.72 (DESNZ, DUKES 2026 ch. 5, pp. 1 and 7). A higher value ramps
# faster and brings the shortfall earlier, so 0.75 errs on that side.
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
  if (nrow(result) == 0)   # heat only: no chunk sector ramps
    result <- tibble(sector = character(), scenario_id = character(), type = character(),
                     ceiling_kg_yr = numeric(), ramp_rate_kg_month = numeric())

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

# Chunk demand from the ramped sectors in a given month. Sectors deploy one
# after another once the delay is over, each ramping linearly from 0 to its
# ceiling over its ramp_months. Returns the demand (kg/month), the sector
# ramping that month ("delay" before any has started, "complete" once all
# have) and its progress (0-1). Shared by simulate() and
# scenario_demand_over_time().
ramp_chunk_demand <- function(month, sector_ramps, ramp_delay_months = RAMP_DELAY_MONTHS) {
  months_since_delay <- max(0L, month - ramp_delay_months)
  if (months_since_delay == 0) return(list(kg = 0, sector = "delay", progress = 0))

  ceiling_monthly <- sum(sector_ramps$ceiling_kg_yr) / 12
  cumulative <- 0
  remaining  <- months_since_delay
  for (i in seq_len(nrow(sector_ramps))) {
    sr <- sector_ramps[i, ]
    sector_monthly <- sr$ceiling_kg_yr / 12

    if (remaining >= sr$ramp_months) {
      cumulative <- cumulative + sector_monthly
      remaining  <- remaining - sr$ramp_months
    } else {
      fraction <- remaining / sr$ramp_months
      return(list(kg = min(cumulative + sector_monthly * fraction, ceiling_monthly),
                  sector = sr$sector, progress = fraction))
    }
  }
  list(kg = min(cumulative, ceiling_monthly), sector = "complete", progress = 1)
}

# Demand that comes with the heat sector, flat from month 1 rather than
# ramped: strips, plus the chunk fuel for felling and hauling the heating wood
# (the heat row's kg_yr_chunks, the workbook's harvest/transport uplift on
# strips). kg/month; zero without a heat sector.
heat_demand <- function(sectors, scenarios) {
  if (!"heat" %in% names(sectors)) return(c(strips = 0, chunks = 0))
  row <- scenarios %>% filter(scenario_id == sectors[["heat"]]) %>% slice(1)
  if (nrow(row) == 0)
    stop("Heat scenario '", sectors[["heat"]], "' not found in scenarios CSV.")
  c(strips = row$kg_yr_strips / 12, chunks = coalesce(row$kg_yr_chunks, 0) / 12)
}

# Final demand per month (kg, before tool fuel) for several sector sets,
# without running the production loop -- the same ramp and heat demand
# simulate() uses. `scenarios` is a named list of sector vectors, as passed to
# simulate(); its names label the result, in that order. ramp_end is the
# (fractional) month the last sector finishes ramping; 0 for heat alone.
scenario_demand_over_time <- function(scenarios, data, max_months = MAX_MONTHS,
                                      ramp_delay_months = RAMP_DELAY_MONTHS) {
  bind_rows(lapply(names(scenarios), function(lab) {
    s      <- scenarios[[lab]]
    sr     <- compute_sector_ramps(s, data$scenarios, data$params)
    heat   <- heat_demand(s, data$scenarios)
    chunks <- vapply(seq_len(max_months),
                     function(m) ramp_chunk_demand(m, sr, ramp_delay_months)$kg,
                     numeric(1)) + heat[["chunks"]]
    tibble(scenario  = lab,
           month     = seq_len(max_months),
           kg_chunks = chunks,
           kg_strips = heat[["strips"]],
           kg_total  = chunks + heat[["strips"]],
           ramp_end  = if (nrow(sr) > 0) ramp_delay_months + sum(sr$ramp_months) else 0)
  })) %>%
    mutate(scenario = factor(scenario, levels = names(scenarios)))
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
# total_component_hours = total_stock_units * component_life_hrs, where
# total_stock_units counts spares as new and fitted parts at the workbook's
# wear state (half worn on average).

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
# independent stockpile, as the build_tool_capacity() diagnostic does, would
# multiply the true available stock by however many tool_ids share it.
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
# 4b. FLEET STATE  (internal — the two stock "engines" simulate() can drive)
# =============================================================================
# simulate() talks to the tool stock only through a small engine interface,
# so the production loop is identical whichever stock model is in use:
#
#   start_month()          reset this month's hours tallies
#   tool_rem()             per tool: hours of life left (> 0 = alive)
#   month_rem()            per tool: fleet-hours it can still run this month
#   fleet_units()          per tool: units effectively running in parallel
#   deliverable(tid, hrs)  how many of `hrs` fleet-hours tid could deliver
#                          right now (a dry run -- changes nothing)
#   run(tid, hrs)          run tid for hrs fleet-hours; returns hours delivered
#   audit()                named vectors for the start-of-month audit columns
#   check()                internal consistency asserts (fleet engine only)
#
# make_pooled_engine()  -- constant fleets (attrition = FALSE). Each
#   component is one global pool of hours; every fleet stays at
#   installed_base_med for the whole run, and fleet size only enters as the
#   monthly cap hours_per_month * installed_base.
#
# make_fleet_engine()   -- fleet attrition (attrition = TRUE, the default).
#   Tools wear parts from day 1, and a tool whose worn-out part can't be
#   replaced leaves the fleet for good. See the long comment above
#   make_fleet_engine() for the mechanics.
#
# Component classes (classify_components(), from the Tools CSV flags):
#   wear_part    chain, blades, knives, mech_* -- fitted to one tool each,
#                worn by that tool's running hours, replaced from spares
#   battery      battery packs -- shared among the battery tools, worn one
#                pack-hour per tool-hour, and limit how much of the time a
#                tool can run (charging; see fleet_duty below)
#   consumable   two-stroke oil (wear_applies = 0) -- a plain hours pool;
#                when it runs out every tool that needs it stops for good
#   non_binding  axe/hatchet handles -- never limit anything; tools whose
#                only component is non-binding carry no wear state at all

classify_components <- function(tools) {
  if (!"non_binding"  %in% names(tools)) tools$non_binding  <- 0
  if (!"wear_applies" %in% names(tools)) tools$wear_applies <- 1
  tools %>%
    mutate(component_class = case_when(
      non_binding == 1                  ~ "non_binding",
      component %in% BATTERY_COMPONENTS ~ "battery",
      wear_applies == 0                 ~ "consumable",
      TRUE                              ~ "wear_part"
    ))
}

# Wear parts are consumed in sets of units_per_tool (a chipper runs on 2
# knives at once, so one chipper-hour wears 2 knife-hours). Batteries are the
# exception: units_per_tool there is packs *owned* per tool, and only one pack
# runs at a time, so it is not a wear multiplier.
wear_set_size <- function(tools) {
  tools <- classify_components(tools)
  if (!"units_per_tool" %in% names(tools)) tools$units_per_tool <- 1
  if_else(tools$component_class == "wear_part", tools$units_per_tool, 1)
}

param_or <- function(params, name, default) {
  if (name %in% names(params) && !is.na(params[[name]])) as.numeric(params[[name]]) else default
}

make_pooled_engine <- function(tools, hours_per_month) {
  pools          <- build_component_pools(tools)
  tool_pool_map  <- build_tool_pool_map(tools)
  pool_state     <- setNames(pools$remaining_pool_hrs, pools$component)
  installed_base <- tools %>% distinct(tool_id, installed_base_med) %>% deframe()
  used           <- setNames(rep(0, length(installed_base)), names(installed_base))

  # Sets of parts: a tool-hour drains set_size component-hours from the pool
  # (2 for chipper knives, 1 for everything else), so the tool's remaining
  # life is pool / set_size.
  set_size <- split(setNames(wear_set_size(tools), tools$component), tools$tool_id)

  tool_life <- function(tid) {
    comps <- tool_pool_map[[tid]]
    if (is.null(comps)) return(0)
    min(pool_state[comps] / set_size[[tid]][comps], na.rm = TRUE)
  }

  list(
    start_month = function() used[] <<- 0,
    tool_rem    = function() vapply(names(tool_pool_map), tool_life, numeric(1)),
    month_rem   = function() hours_per_month * installed_base - used,
    fleet_units = function() installed_base,
    deliverable = function(tid, hrs)
      min(hrs, hours_per_month * installed_base[[tid]] - used[[tid]], tool_life(tid)),
    run = function(tid, hrs) {
      comps <- tool_pool_map[[tid]]
      # Every component a tool depends on wears simultaneously when the tool
      # runs -- including shared pools also drawn on by other tool_ids,
      # which is exactly the point of pooling them.
      pool_state[comps] <<- pmax(0, pool_state[comps] - hrs * set_size[[tid]][comps])
      used[tid]         <<- used[[tid]] + hrs
      hrs
    },
    audit = function() list(
      remaining_hrs_      = vapply(names(tool_pool_map), tool_life, numeric(1)),
      remaining_hrs_pool_ = pool_state,
      n_active_           = installed_base,
      capacity_hrs_       = hours_per_month * installed_base,
      duty_               = setNames(rep(1, length(installed_base)), names(installed_base))
    ),
    check = function() invisible(TRUE)
  )
}

# --- Fleet-attrition engine ----------------------------------------------------
#
# HEALTH CELLS. Every (tool_id, wear component) pair keeps a count of fitted
# parts in n_bins health cells. A part's remaining life is measured in cells
# of life_hrs / n_bins hours each, and a part in cell j has j - offset cells
# left, where `offset` (0..1) is how far the whole cohort has worn since it
# last moved down a cell. Day 0: parts are spread evenly over the cells with
# offset 0.5, i.e. at the cell midpoints, so average health is exactly 0.5 --
# the workbook's wear state (P042) -- and day-0 hours equal the workbook's
# "installed x wear state" figure. (If P042 is changed from 0.5, a linear
# day-0 health profile with that mean is used instead.)
#
# EVEN WEAR. A tool type's running hours are spread evenly over its active
# units, so all of a type's fitted parts of one component wear at the same
# rate. Wearing is therefore an exact shift of the whole cohort: offset grows,
# and each time it reaches 1 the bottom cell's parts reach zero life (they
# fail) and every other cell moves down one. No smearing, and a cohort can
# actually reach zero. A tool type's hours are run event by event -- up to the
# next part failure on any of its components -- so failures are handled at the
# moment they happen and the tools that leave mid-month stop contributing from
# that moment (the survivors pick up the slack, up to their own monthly cap).
#
# WHEN A PART FAILS, in this order:
#   1. fit a spare from that component's spare pool -- salvaged part-worn
#      spares first, then fresh ones. Spare pools are kept in health cells
#      too; fresh spares start at full life, salvaged ones keep their health.
#   2. if the pool is empty and cannibalize = TRUE, take the part off a tool
#      of another type that shares the pool (e.g. a corded saw's chain for a
#      petrol saw), least-used type last month first. The donor leaves the
#      fleet and its other parts go to their spare pools.
#   3. otherwise the tool leaves the fleet, and its other fitted parts go to
#      their spare pools (salvage) -- e.g. a saw whose motor dies gives its
#      half-worn chain back to the chain pool.
#   A part moved between tools/pools keeps its exact remaining life: it is
#   split across the two neighbouring cells of its new home, so hours are
#   conserved exactly. Salvaged parts carry the current health distribution of
#   the (tool, component) they came from -- i.e. a tool's parts are assumed to
#   wear independently of one another.
#
# BATTERIES. Packs are shared among the battery tools (community charging):
# one pooled cohort of fitted packs, worn one pack-hour per tool-hour, spread
# evenly over the packs. A worn-out pack is replaced from spare packs; packs
# never cause a tool to leave the fleet until none are left at all. Charging
# limits how much of the time a tool can run (fleet_duty):
#   duty = min(1, packs * r / ((r + c) * tools), chargers_per_tool * r / c)
# where r = runtime per charge and c = charge time: each pack runs r hours per
# r + c hour cycle, and each charger turns a pack round every c hours. Because
# packs are shared, operators of running saws never wait for a charge, so
# labour per tonne is unchanged -- only capacity falls.
#
# CONSUMABLES (two-stroke oil): a plain hours pool drained one hour per
# tool-hour; when it empties, every tool that needs it leaves the fleet.
#
# Conservation: for every component, hours fitted + hours in spares + hours
# worn away stays equal to the day-0 total (check()). Hours in a pool that no
# live tool uses any more are reported as stranded.

day0_weights <- function(n_bins, wear_state) {
  stopifnot("wear_state_installed must be between 1/3 and 2/3" =
              wear_state >= 1/3 && wear_state <= 2/3)
  mid <- (seq_len(n_bins) - 0.5) / n_bins
  b   <- 12 * (wear_state - 0.5)
  w   <- (1 - b / 2 + b * mid)
  w / sum(w)
}

# Parts in cells j with cohort offset u have j - u cells of life. Re-expresses
# them on an offset-0 grid (cell k = exactly k cells of life) by splitting each
# cell between k = j - 1 and k = j; whatever lands on k = 0 has no life left
# ("dead on arrival") and is returned separately.
realign_cells <- function(v, u) {
  if (u <= 0) return(list(cells = v, doa = 0))
  list(cells = v * (1 - u) + c(v[-1] * u, 0), doa = v[1] * u)
}

# Takes up to k parts from a pool, lowest health first.
take_lowest <- function(s, k) {
  before <- cumsum(s) - s
  taken  <- pmin(s, pmax(0, k - before))
  list(s = s - taken, taken = taken)
}

make_fleet_engine <- function(tools, params, hours_per_month,
                              n_bins = N_BINS, cannibalize = CANNIBALIZE) {
  need <- c("units_per_tool", "spare_units", "non_binding", "wear_applies")
  if (!all(need %in% names(tools)))
    stop("attrition = TRUE needs the fleet columns ", paste(need, collapse = ", "),
         " in the Tools CSV (V6R exports). Use attrition = FALSE for older inputs.")

  B     <- n_bins
  TINY  <- 1e-6                       # tools/parts below this count are zero
  tools <- classify_components(tools)

  wear_state <- param_or(params, "wear_state_installed", 0.5)
  r_run      <- param_or(params, "battery_runtime_hr", NA)
  c_charge   <- param_or(params, "battery_charge_hr", 0)
  chargers   <- param_or(params, "battery_chargers_per_tool", Inf)
  if (is.na(r_run) && any(tools$component_class == "battery"))
    message("No battery_runtime_hr parameter: battery tools run without a charging limit.")
  w0 <- day0_weights(B, wear_state)

  tool_ids  <- unique(tools$tool_id)
  comp_rows <- tools %>% distinct(component, .keep_all = TRUE)
  cls       <- setNames(comp_rows$component_class, comp_rows$component)
  cell_hrs  <- setNames(comp_rows$component_life_hrs / B, comp_rows$component)

  comp_tools <- split(tools$tool_id, tools$component)
  tool_comps <- split(tools$component, tools$tool_id)[tool_ids]
  of_class   <- function(k) lapply(tool_comps, function(cs) cs[cls[cs] == k])
  wear_of    <- of_class("wear_part")
  batt_of    <- of_class("battery")
  cons_of    <- of_class("consumable")
  stateless  <- vapply(tool_comps, function(cs) all(cls[cs] == "non_binding"), logical(1))
  stopifnot("at most one battery component per tool" = all(lengths(batt_of) <= 1))

  sets <- tools %>% filter(component_class == "wear_part") %>%
    group_by(component) %>%
    summarise(set_size = first(units_per_tool), n_sizes = n_distinct(units_per_tool),
              spare_units = first(spare_units), .groups = "drop")
  if (any(sets$n_sizes > 1))
    stop("Tools sharing a wear component must use the same units_per_tool: ",
         paste(sets$component[sets$n_sizes > 1], collapse = ", "))
  set_size <- setNames(sets$set_size, sets$component)

  # ---- mutable state ----------------------------------------------------------
  N         <- (tools %>% distinct(tool_id, installed_base_med) %>% deframe())[tool_ids]
  h_used    <- setNames(rep(0, length(tool_ids)), tool_ids)   # per-unit hours this month
  util_prev <- setNames(rep(0, length(tool_ids)), tool_ids)

  key  <- function(t, c) if (length(c)) paste(t, c, sep = "__") else character(0)
  inst <- list(); off <- numeric(0)                 # fitted wear parts, per (tool, comp)
  for (t in tool_ids) for (c in wear_of[[t]]) {
    inst[[key(t, c)]] <- N[[t]] * w0
    off[key(t, c)]    <- 0.5
  }
  spare <- list()                                   # spare pools (sets / packs), offset 0
  for (c in sets$component) {
    spare[[c]] <- numeric(B)
    spare[[c]][B] <- sets$spare_units[sets$component == c] / set_size[[c]]
  }
  batt <- list(); boff <- numeric(0)                # fitted packs, pooled per battery comp
  for (c in names(cls)[cls == "battery"]) {
    rows <- tools %>% filter(component == c)
    batt[[c]]  <- sum(rows$installed_base_med * rows$units_per_tool) * w0
    boff[c]    <- 0.5
    spare[[c]] <- numeric(B); spare[[c]][B] <- rows$spare_units[1]
  }
  oil <- comp_rows %>% filter(component_class == "consumable") %>%
    transmute(component, hrs = spare_units * component_life_hrs) %>% deframe()
  static_hrs <- comp_rows %>% filter(component_class == "non_binding") %>%
    select(component, total_component_hours) %>% deframe()
  consumed <- setNames(rep(0, length(cls)), names(cls))

  get_state <- function() list(N = N, h_used = h_used, inst = inst, off = off, spare = spare,
                               batt = batt, boff = boff, oil = oil, consumed = consumed)
  set_state <- function(s) {
    N <<- s$N; h_used <<- s$h_used; inst <<- s$inst; off <<- s$off; spare <<- s$spare
    batt <<- s$batt; boff <<- s$boff; oil <<- s$oil; consumed <<- s$consumed
  }

  # ---- hours bookkeeping --------------------------------------------------------
  cohort_hrs <- function(v, u, c) sum(v * (seq_along(v) - u)) * cell_hrs[[c]]
  spare_hrs  <- function(c) sum(spare[[c]] * seq_len(B)) * cell_hrs[[c]]
  comp_hrs <- function(c) {
    switch(cls[[c]],
      wear_part   = spare_hrs(c) + sum(vapply(comp_tools[[c]], function(t)
                      cohort_hrs(inst[[key(t, c)]], off[[key(t, c)]], c), numeric(1))),
      battery     = cohort_hrs(batt[[c]], boff[[c]], c) + spare_hrs(c),
      consumable  = oil[[c]],
      non_binding = static_hrs[[c]])
  }

  fleet_duty <- function(t) {
    bc <- batt_of[[t]]
    if (!length(bc) || is.na(r_run)) return(1)
    packs <- sum(batt[[bc]]); units <- sum(N[comp_tools[[bc]]])
    if (units < TINY || packs < TINY) return(0)
    min(1, packs * r_run / ((r_run + c_charge) * units), chargers * r_run / c_charge)
  }

  tool_life <- function(t) {
    if (N[[t]] < TINY) return(0)
    hrs <- c(vapply(wear_of[[t]], function(c)
               cohort_hrs(inst[[key(t, c)]], off[[key(t, c)]], c) + spare_hrs(c), numeric(1)),
             vapply(c(batt_of[[t]], cons_of[[t]], tool_comps[[t]][cls[tool_comps[[t]]] == "non_binding"]),
                    comp_hrs, numeric(1)))
    if (length(hrs) == 0) Inf else min(hrs)
  }

  # ---- leaving the fleet, failures ------------------------------------------------
  # Removes k units of tool t. Their fitted wear parts (except `except`, which
  # the caller has already dealt with) go to the spare pools, keeping their
  # remaining life. Shared battery packs stay with the pack pool.
  remove_tools <- function(t, k, except = NULL) {
    k <- min(k, N[[t]])
    if (k <= 0) return(invisible())
    frac <- k / N[[t]]
    for (c in setdiff(wear_of[[t]], except)) {
      kk   <- key(t, c)
      part <- inst[[kk]] * frac
      inst[[kk]] <<- inst[[kk]] - part
      spare[[c]] <<- spare[[c]] + realign_cells(part, off[[kk]])$cells
    }
    N[t] <<- N[[t]] - k
    if (N[[t]] > 0 && N[[t]] < TINY) remove_tools(t, N[[t]])
  }

  replace_parts <- function(t, c, n_fail) {
    kk <- key(t, c)
    short <- n_fail
    # 1. spares, part-worn first
    tk <- take_lowest(spare[[c]], short)
    spare[[c]] <<- tk$s
    inst[[kk]] <<- inst[[kk]] + tk$taken
    short <- short - sum(tk$taken)
    # 2. strip a tool of another type sharing this component
    if (short > TINY && cannibalize) {
      donors <- setdiff(comp_tools[[c]], t)
      donors <- donors[N[donors] >= TINY]
      for (d in donors[order(util_prev[donors])]) {
        while (short > TINY && N[[d]] >= TINY) {
          k    <- min(short, N[[d]])
          dk   <- key(d, c)
          part <- inst[[dk]] * (k / sum(inst[[dk]]))
          inst[[dk]] <<- inst[[dk]] - part
          moved <- realign_cells(part, off[[dk]])
          inst[[kk]] <<- inst[[kk]] + moved$cells
          remove_tools(d, k, except = c)
          short <- short - (k - moved$doa)
        }
        if (short <= TINY) break
      }
    }
    # 3. no part to be had: these units leave the fleet (however few -- the
    # fitted-part count must always match the fleet count)
    if (short > 0) remove_tools(t, short, except = c)
  }

  # The cohort's offset is carried as offset - 1 (within ~1e-9 of 0) rather
  # than reset to exactly 0, so the event tolerance never creates or loses
  # hours on the parts that stay fitted.
  wear_event <- function(t, c) {
    kk     <- key(t, c)
    v      <- inst[[kk]]
    n_fail <- v[1]
    inst[[kk]] <<- c(v[-1], 0)
    off[kk]    <<- off[[kk]] - 1
    if (n_fail > 0) replace_parts(t, c, n_fail)
  }

  battery_event <- function(c) {
    v      <- batt[[c]]
    n_fail <- v[1]
    tk     <- take_lowest(spare[[c]], n_fail)
    spare[[c]] <<- tk$s
    batt[[c]]  <<- c(v[-1], 0) + tk$taken
    boff[c]    <<- boff[[c]] - 1
    if (sum(batt[[c]]) < TINY)
      for (t in comp_tools[[c]]) remove_tools(t, N[[t]])
  }

  consumable_event <- function(c) {
    oil[c] <<- 0
    for (t in comp_tools[[c]]) remove_tools(t, N[[t]])
  }

  # ---- running a tool ----------------------------------------------------------------
  # Runs tool t for up to `hours` fleet-hours this month, event by event.
  # Returns the fleet-hours actually delivered (less than asked only if the
  # monthly cap or the fleet itself runs out first).
  age_tool <- function(t, hours) {
    delivered <- 0
    if (stateless[[t]]) {
      d <- min(hours, max(0, N[[t]] * (hours_per_month - h_used[[t]])))
      if (N[[t]] > 0) h_used[t] <<- h_used[[t]] + d / N[[t]]
      return(d)
    }
    wc <- wear_of[[t]]; ks <- key(t, wc); bc <- batt_of[[t]]; cc <- cons_of[[t]]
    repeat {
      n_t <- N[[t]]
      if (n_t < TINY || delivered >= hours * (1 - 1e-12)) break
      h_cap <- hours_per_month * fleet_duty(t) - h_used[[t]]
      if (h_cap <= 1e-12) break
      need  <- (hours - delivered) / n_t
      # A request too small to register per unit underflows to 0 here (a
      # round-off residual of a month's target, halved ~16 orders of magnitude
      # per combo pick, can reach ~1e-319 h). It is met as far as the
      # arithmetic can tell; without this, dt = 0 and the loop never ends.
      if (need <= 0) { delivered <- hours; break }

      e_w <- (1 - off[ks]) * cell_hrs[wc]
      e_b <- if (length(bc)) (1 - boff[[bc]]) * cell_hrs[[bc]] * sum(batt[[bc]]) / n_t else Inf
      e_c <- if (length(cc)) oil[[cc]] / n_t else Inf
      e   <- min(e_w, e_b, e_c)
      dt  <- min(need, h_cap, e)

      off[ks] <<- off[ks] + dt / cell_hrs[wc]
      if (length(bc)) boff[bc] <<- boff[[bc]] + dt * n_t / (sum(batt[[bc]]) * cell_hrs[[bc]])
      if (length(cc)) oil[cc]  <<- oil[[cc]] - dt * n_t
      consumed[c(wc, bc, cc)] <<- consumed[c(wc, bc, cc)] + dt * n_t
      h_used[t] <<- h_used[[t]] + dt
      delivered <- delivered + dt * n_t

      if (dt >= e * (1 - 1e-12)) {
        for (i in seq_along(ks)) if (off[[ks[i]]] >= 1 - 1e-9) wear_event(t, wc[i])
        if (length(bc) && boff[[bc]] >= 1 - 1e-9)                battery_event(bc)
        if (length(cc) && oil[[cc]] <= dt * n_t * 1e-9)          consumable_event(cc)
      }
    }
    delivered
  }

  initial_hrs <- vapply(names(cls), comp_hrs, numeric(1))

  list(
    start_month = function() {
      cap <- hours_per_month * vapply(tool_ids, fleet_duty, numeric(1))
      util_prev <<- ifelse(cap > 0, h_used / cap, 1)
      h_used[]  <<- 0
    },
    tool_rem    = function() vapply(tool_ids, tool_life, numeric(1)),
    month_rem   = function() N * pmax(0, hours_per_month * vapply(tool_ids, fleet_duty, numeric(1)) - h_used),
    fleet_units = function() N * vapply(tool_ids, fleet_duty, numeric(1)),
    deliverable = function(tid, hrs) {
      s <- get_state(); on.exit(set_state(s))
      age_tool(tid, hrs)
    },
    run = function(tid, hrs) age_tool(tid, hrs),
    audit = function() {
      duty  <- vapply(tool_ids, fleet_duty, numeric(1))
      alive <- N >= TINY
      comps <- names(cls)[cls != "non_binding"]
      list(
        remaining_hrs_      = vapply(tool_ids, tool_life, numeric(1)),
        remaining_hrs_pool_ = vapply(names(cls), comp_hrs, numeric(1)),
        n_active_           = N,
        capacity_hrs_       = N * hours_per_month * duty,
        duty_               = duty,
        spare_units_        = vapply(comps, function(c) switch(cls[[c]],
                                consumable = oil[[c]] / (cell_hrs[[c]] * B),
                                battery    = sum(spare[[c]]),
                                sum(spare[[c]]) * set_size[[c]]), numeric(1)),
        stranded_hrs_       = vapply(comps, function(c)
                                if (any(alive[comp_tools[[c]]])) 0 else comp_hrs(c), numeric(1))
      )
    },
    check = function() {
      comps <- names(cls)[cls != "non_binding"]
      now   <- vapply(comps, comp_hrs, numeric(1)) + consumed[comps]
      bad   <- abs(now - initial_hrs[comps]) > 1e-7 * pmax(1, initial_hrs[comps])
      if (any(bad)) stop("Fleet hours not conserved for: ", paste(comps[bad], collapse = ", "))
      for (t in tool_ids) for (c in wear_of[[t]]) {
        n_parts <- sum(inst[[key(t, c)]])
        if (abs(n_parts - N[[t]]) > 1e-6 * max(1, N[[t]]))
          stop("Fitted ", c, " count (", n_parts, ") differs from active ", t, " (", N[[t]], ")")
      }
      invisible(TRUE)
    },
    initial_hrs = initial_hrs
  )
}

# =============================================================================
# 5. BUILD COMBOS  (internal — called by simulate())
# =============================================================================
# Cartesian product of tool choices across steps for each pathway.
# Each combo is one fully-specified production chain from log to output form.
# 79 combos total across all pathways.
#
# Tool self-consumption. Every powered tool runs on gasified chunks, burning
# 1/eroi kg of chunk fuel per kg of wood it processes. Every step of a combo
# processes the same mass, so the combo burns fuel_per_kg = sum(1/eroi_i) over
# its powered steps (manual steps, eroi NA, burn none) -- a closed form, no
# iteration needed: delivering D net needs D / (1 - fuel_per_kg) gross, the sum
# of the fuel-for-the-fuel series. Chunk combos draw that fuel from their own
# output, so their step_tputs and bottleneck_kg_hr are NET: per-unit kg/hr x
# (1 - fuel_per_kg), i.e. kg delivered per tool-hour. Strip combos stay gross;
# simulate() charges their fuel to chunk demand instead (strips aren't
# gasifier fuel).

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
        fuel_per_kg      = sum(1 / c_across(all_of(eroi_cols)), na.rm = TRUE),
        net_factor       = if (output_form == "chunks") 1 - fuel_per_kg else 1,
        tool_ids         = paste(c_across(all_of(tool_cols)), collapse = "|"),
        step_tputs       = paste(round(c_across(all_of(tput_cols)) * net_factor, 2), collapse = "|"),
        # Not rounded (unlike step_tputs) so eroi_model.R can round once at the
        # end; NA steps render as the literal "NA", which as.numeric() reads back.
        step_erois       = paste(c_across(all_of(eroi_cols)), collapse = "|"),
        bottleneck_kg_hr = min(c_across(all_of(tput_cols))) * net_factor,
        short_codes      = paste(TOOL_SHORT_CODES[c_across(all_of(tool_cols))],
                                 collapse = "_"),
        global_combo_id  = paste0(pid, "_", short_codes),
        pathway_id       = pid,
        output_form      = output_form
      ) %>%
      ungroup() %>%
      select(global_combo_id, pathway_id, output_form,
             tool_ids, step_tputs, step_erois, bottleneck_kg_hr, fuel_per_kg, net_factor)
  })

  combos <- bind_rows(combo_list)
  if (any(combos$net_factor <= 0))
    stop("Combo(s) burn at least as much fuel as they produce: ",
         paste(combos$global_combo_id[combos$net_factor <= 0], collapse = ", "))
  combos
}

# =============================================================================
# 6. RANK COMBOS  (internal — called each combo selection within simulate())
# =============================================================================
# Filters to viable combos and sorts by strategy. Called after every combo run
# with the engine's current figures. A combo is viable only if, for every
# step's tool: (a) tool_rem > 0 -- it still has hours of life left (permanent,
# until "dead"); AND (b) month_rem > 0 -- its fleet hasn't already used its
# full monthly budget THIS MONTH (temporary -- resets every month).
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
# consumed (see CHAIN_TOOL_IDS). P1/P1b's plain bucking is far more
# chain-efficient than P2's disc-bucking or P3/P4's slabbing, and combos
# with no chainsaw step (P5) rank above all of them since they don't touch
# the chain pool at all. For chunk combos it is net of the combo's tool fuel,
# so combos sharing a chainsaw type also differ by their downstream tools'
# fuel: axes rank above the woodsplitter, and bandsaws above table saws. Exact
# ties remain between combos with equal fuel (the axe/hatchet variants) and
# between strip combos sharing a chainsaw type, whose rates are gross.
# chain_preserving_first breaks ties by combo order;
# chain_preserving_labour_first breaks them by lowest total_hr_per_tonne.

# Per-step views of the 79 combos, built once per simulate() call so that
# rank_combos() and the dead-combo check can work on whole columns at once
# rather than splitting every combo's pipe-joined strings on each call.
#
#   tool   n_combos x max_steps character matrix of tool_ids (NA where a
#          combo has fewer steps than the longest pathway)
#   tput   same shape, per-unit gross_kg_hr at each step (as rounded in
#          step_tputs -- the same figures the production loop uses)
#   has_step  logical mask of the real (non-padding) cells
#   total_hr_per_tonne, chain_kg_per_hr  -- static per-combo ranking
#          metrics (see rank_combos() below); neither depends on fleet state
build_combo_matrices <- function(combos) {
  ids     <- str_split(combos$tool_ids, "\\|")
  tputs   <- lapply(str_split(combos$step_tputs, "\\|"), as.numeric)
  n_steps <- max(lengths(ids))
  pad     <- function(x, fill) c(x, rep(fill, n_steps - length(x)))

  tool <- do.call(rbind, lapply(ids,   pad, fill = NA_character_))
  tput <- do.call(rbind, lapply(tputs, pad, fill = NA_real_))

  list(
    tool               = tool,
    tput               = tput,
    has_step           = !is.na(tool),
    total_hr_per_tonne = vapply(tputs, function(t) sum(1000 / t), numeric(1)),
    chain_kg_per_hr    = vapply(seq_along(ids), function(i) {
      chainsaw_idx <- which(ids[[i]] %in% CHAIN_TOOL_IDS)
      if (length(chainsaw_idx) == 0) Inf else tputs[[i]][chainsaw_idx[1]]
    }, numeric(1))
  )
}

# Looks up a named per-tool vector at every (combo, step) cell of the combo
# matrices. Padding cells come back NA; a real step whose tool is missing
# from `v` gets `missing_as` instead.
by_step <- function(cm, v, missing_as = 0) {
  out <- matrix(unname(v[cm$tool]), nrow = nrow(cm$tool))
  out[cm$has_step & is.na(out)] <- missing_as
  out
}

# Row-wise minimum over the real steps of a combo matrix.
row_min <- function(m) {
  out <- m[, 1]
  for (j in seq_len(ncol(m))[-1]) out <- pmin(out, m[, j], na.rm = TRUE)
  out
}

# Per-tool inputs (all named by tool_id), computed fresh by simulate() before
# every call so they reflect the current fleet/pool state:
#   tool_rem     hours of life the tool can still deliver (> 0 = alive)
#   month_rem    fleet-hours the tool can still run THIS month
#   fleet_units  effective number of units running in parallel -- used only
#                to size each step's fleet throughput for throughput_first /
#                longevity_first (installed_base in the pooled engine; active
#                units x battery duty in the fleet-attrition engine)

rank_combos <- function(combos, cm, tool_rem, month_rem, fleet_units, strategy) {
  remaining         <- by_step(cm, tool_rem)
  monthly_remaining <- by_step(cm, month_rem)
  units             <- by_step(cm, fleet_units)

  viable <- rowSums(cm$has_step & !(remaining > 0 & monthly_remaining > 0)) == 0

  # Fleet throughput: bottleneck is the step with the lowest
  # (per-unit throughput * units in service). This accounts for fleet size
  # when choosing which combo to run first.
  fleet_tputs            <- cm$tput * units
  fleet_bottleneck_kg_hr <- row_min(fleet_tputs)

  # min_remaining_life expressed in bottleneck-fleet-equivalent hours:
  # remaining_hrs[step] * (fleet_bottleneck / fleet_tput[step])
  # A step with higher fleet throughput runs proportionally fewer hours
  # to produce the same output, so its remaining life is scaled down.
  min_remaining_life <- row_min(remaining * (fleet_bottleneck_kg_hr / fleet_tputs))
  min_remaining_life[!viable] <- 0

  # total_hr_per_tonne: operator-hours per tonne summed across all steps
  # (manual + powered combined -- see labour_hours_model.R for the split).
  # Per-unit and fleet-independent: it never changes as stock depletes, only
  # the set of *viable* combos does.
  #
  # chain_kg_per_hr: kg produced per hour of "chain" pool consumed. A
  # chain-hour is wear regardless of how much wood that hour cuts, so this is
  # just the chainsaw step's own kg/hr -- net of the combo's fuel for chunk
  # combos, see build_combos() (plain bucking is ~5-13x faster
  # per chain-hour than disc-bucking or slabbing -- milling boards with a
  # chainsaw is slow). Combos with no chainsaw step at all (P5, wood chipper)
  # consume zero chain-hours and rank above everything else, since Inf sorts
  # first under desc().
  scored <- combos %>%
    mutate(viable                 = viable,
           fleet_bottleneck_kg_hr = fleet_bottleneck_kg_hr,
           min_remaining_life     = min_remaining_life,
           total_hr_per_tonne     = cm$total_hr_per_tonne,
           chain_kg_per_hr        = cm$chain_kg_per_hr) %>%
    filter(viable)

  if (nrow(scored) == 0)
    return(scored %>% select(-viable, -fleet_bottleneck_kg_hr, -total_hr_per_tonne, -chain_kg_per_hr))

  ranked <- switch(strategy,
                   throughput_first              = scored %>% arrange(desc(fleet_bottleneck_kg_hr)),
                   longevity_first               = scored %>% arrange(desc(min_remaining_life)),
                   labour_hours_first            = scored %>% arrange(total_hr_per_tonne),
                   chain_preserving_first        = scored %>% arrange(desc(chain_kg_per_hr)),
                   chain_preserving_labour_first = scored %>% arrange(desc(chain_kg_per_hr), total_hr_per_tonne),
                   proportional = {
                     # STUB: true proportional allocation not yet implemented.
                     message("'proportional' strategy not yet implemented; using throughput_first")
                     scored %>% arrange(desc(fleet_bottleneck_kg_hr))
                   },
                   stop("Unknown strategy: '", strategy, "'. ",
                        "Use 'throughput_first', 'longevity_first', 'labour_hours_first', ",
                        "'chain_preserving_first', 'chain_preserving_labour_first', or 'proportional'.")
  )

  ranked %>% select(-viable, -fleet_bottleneck_kg_hr, -total_hr_per_tonne, -chain_kg_per_hr)
}

# A combo is dead once any of its tools has no life left (tool_rem <= 0).
dead_combos <- function(cm, tool_rem) {
  rowSums(cm$has_step & by_step(cm, tool_rem) <= 0, na.rm = TRUE) > 0
}

# =============================================================================
# 7. SIMULATE  (main entry point)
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
#                           c(trucks      = "food_transport",
#                             farm_gate   = "farm_gate",
#                             electricity = "electricity_5",
#                             water       = "water",
#                             heat        = "heat")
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
#                         alive, then P1/P1b (plain bucking), then P3/P4
#                         (slabbing) and P2 (disc-bucking) as those die off.
#                         See rank_combos()'s chain_kg_per_hr for the metric.
#                         Combos with equal chain efficiency are taken in
#                         combo order, whatever their labour cost.
#                         chain_preserving_labour_first (the paper's reference
#                         strategy) uses the same ranking but breaks ties by
#                         lowest total_hr_per_tonne.
#   data                  list returned by load_data()
#   run_label             optional string for audit table and plot titles;
#                         defaults to a paste of the sector scenario IDs
#   hours_per_month       numeric (default HOURS_PER_MONTH)
#   max_months            integer (default MAX_MONTHS)
#   production_multiplier numeric (default PRODUCTION_MULTIPLIER)
#   ramp_delay_months     integer (default RAMP_DELAY_MONTHS)
#   attrition             TRUE (default, ATTRITION): fleet-attrition engine --
#                         parts wear from day 1, units leave the fleet for good
#                         when a worn part can't be replaced, battery tools are
#                         limited by packs and charging (section 4b). FALSE:
#                         the pooled-hours engine with constant fleets.
#   n_bins                health cells per component (default N_BINS)
#   cannibalize           allow stripping a part off a tool of another type
#                         sharing it when the spare pool is empty (default
#                         CANNIBALIZE). FALSE = parts only move when the tool
#                         carrying them leaves the fleet.
#   check_every_month     run the engine's conservation / fleet-count asserts
#                         at the end of every month (default TRUE)
#
# Demand model:
#   Chunks: ramped from zero. Sectors deploy sequentially after the delay,
#     trucks first then steepest-slope first. Each ramps linearly to its
#     ceiling, then the next begins.
#   Strips: full "heat" sector demand from month 1 (not ramp-limited).
#     Zero if "heat" is not in sectors. The heat row's own chunk demand (fuel
#     for felling and hauling the heating wood) is added to chunk demand,
#     flat from month 1.
#   Tool fuel: chunk output is net of the fuel the chunk combos' own tools
#     burn (see build_combos()). The fuel strip combos burn is made as extra
#     chunks after the month's strips, and counts toward chunk sufficiency.
#
# Returns a wide tibble (one row per month) with:
#   month, run_label, strategy
#   kg_ceiling_chunks               — total chunk ceiling (constant)
#   kg_target_chunks, kg_target_strips  (final demand; excludes tool fuel)
#   kg_stockpiled_chunks, kg_stockpiled_strips  (start-of-month carry-in)
#   kg_produced_chunks, kg_produced_strips  (chunks net of their own tools'
#                                     fuel, including the strip-fuel chunks)
#   kg_tool_fuel_chunks, kg_tool_fuel_strips  (chunk fuel burned by chunk /
#                                     strip combos' tools)
#   production_sufficient
#   n_dead_combos
#   active_ramp_sector    — sector currently ramping ("delay" / "complete")
#   ramp_progress         — fraction 0-1 through the active sector's ramp
#   state_<combo_id>      — "idle" | "contributing" | "dead"
#   kg_<combo_id>         — kg produced by this combo this month
#   remaining_hrs_<tool>       — tool's current binding constraint, i.e.
#                                min remaining hours across the components
#                                that tool depends on (start-of-month
#                                snapshot). Pooled engine: the shared pool
#                                hours (identical across every tool_id that
#                                draws on a pool). Fleet engine: hours on the
#                                tool's own fitted parts plus the shared
#                                spares; 0 once the fleet is gone.
#   remaining_hrs_pool_<component> — remaining hours in the component's
#                                stock as a whole (start-of-month snapshot):
#                                fitted on any tool plus spares. One column per
#                                unique component name. Wear parts used in
#                                sets (chipper knives) count set-hours.
#   hours_used_<tool_id>      — that tool's total fleet-hours actually run
#                                THIS month, pooled across every pathway that
#                                used it (end-of-month tally, resets to 0
#                                every month). Never exceeds capacity_hrs_ for
#                                that tool_id -- see the viability check in
#                                rank_combos().
#   hours_used_path_<pathway_id>__<tool_id> — the same tool's fleet-hours
#                                this month, broken out by which pathway's
#                                combo consumed them. Sums back to
#                                hours_used_<tool_id> across every pathway
#                                that used that tool_id this month -- a
#                                breakdown of the one shared pool above, not
#                                a separate budget per pathway.
#   n_active_<tool_id>        — units in service at the start of the month
#                                (constant installed_base_med when attrition
#                                = FALSE)
#   capacity_hrs_<tool_id>    — fleet-hours the tool could run this month:
#                                hours_per_month x n_active x duty
#   duty_<tool_id>            — share of the time a unit can run (below 1 only
#                                for battery tools limited by packs/charging)
#   spare_units_<component>   — spare stock left (fleet engine only; litres
#                                for two-stroke oil, packs for batteries)
#   stranded_hrs_<component>  — hours left in a component no live tool can
#                                use any more (fleet engine only)
#
# The resolved sector_ramps tibble is attached as attr(result, "sector_ramps"),
# and the engine used as attr(result, "attrition").

simulate <- function(sectors,
                     strategy,
                     data,
                     run_label             = NULL,
                     hours_per_month       = HOURS_PER_MONTH,
                     max_months            = MAX_MONTHS,
                     production_multiplier = PRODUCTION_MULTIPLIER,
                     ramp_delay_months     = RAMP_DELAY_MONTHS,
                     attrition             = ATTRITION,
                     n_bins                = N_BINS,
                     cannibalize           = CANNIBALIZE,
                     check_every_month     = TRUE) {

  if (is.null(run_label))
    run_label <- paste(names(sectors), unname(sectors), sep = "=", collapse = " | ")

  # --------------------------------------------------------------------------
  # Build sector ramps and demand ceilings
  # --------------------------------------------------------------------------

  sector_ramps <- compute_sector_ramps(sectors, data$scenarios, data$params)

  chunks_ceiling_kg_yr   <- sum(sector_ramps$ceiling_kg_yr)
  chunks_ceiling_monthly <- chunks_ceiling_kg_yr / 12

  # Strip demand, plus the heat row's chunk demand (fuel for felling and
  # hauling the heating wood), both flat from month 1: see heat_demand().
  heat <- heat_demand(sectors, data$scenarios)
  monthly_demand_strips <- heat[["strips"]]
  monthly_heat_chunks   <- heat[["chunks"]]

  # --------------------------------------------------------------------------
  # Initialise state
  # --------------------------------------------------------------------------

  # The tool stock (see section 4b): either the fleet-attrition engine or the
  # pooled-hours ledger. Everything below talks to it only through
  # the engine interface, so both run through the identical production loop.
  eng <- if (attrition) {
    make_fleet_engine(data$tools, data$params, hours_per_month,
                      n_bins = n_bins, cannibalize = cannibalize)
  } else {
    make_pooled_engine(data$tools, hours_per_month)
  }

  combos   <- build_combos(data$pathways)
  cm       <- build_combo_matrices(combos)
  tool_ids <- unique(data$tools$tool_id)

  # Every (pathway_id, tool_id) pair a tool_id can be selected under -- a tool
  # shared across pathways (e.g. chainsaw_battery in P1/P1b/P2/P3/P4) gets one
  # slot per pathway here, purely so usage can be *attributed* by pathway for
  # reporting. The cap itself is still enforced once per tool_id, pooled
  # across all of them (tool_hours_used below) -- these per-pathway slots are
  # a breakdown of that single pool, not additional independent budget.
  tool_pathway_pairs <- data$pathways %>% distinct(pathway_id, tool_id)
  tool_pathway_keys  <- paste(tool_pathway_pairs$pathway_id, tool_pathway_pairs$tool_id, sep = "__")

  stockpile_chunks <- 0
  stockpile_strips <- 0
  results          <- vector("list", max_months)
  short_commits    <- 0

  # --------------------------------------------------------------------------
  # Monthly loop
  # --------------------------------------------------------------------------

  for (month in seq_len(max_months)) {

    # ---- 1. Snapshot stock state (start of month) ----------------------------

    eng$start_month()
    audit_som <- eng$audit()

    # ---- 2. Chunk demand this month (ramped; see ramp_chunk_demand()) -------

    ramp <- ramp_chunk_demand(month, sector_ramps, ramp_delay_months)
    active_ramp_sector_val <- ramp$sector
    ramp_progress_val      <- ramp$progress
    monthly_demand_chunks  <- ramp$kg + monthly_heat_chunks

    # ---- 3. Production targets ---------------------------------------------

    target_chunks <- monthly_demand_chunks * production_multiplier
    target_strips <- monthly_demand_strips  * production_multiplier

    # ---- 4. Initialise monthly accumulators --------------------------------

    produced_chunks  <- 0
    produced_strips  <- 0
    fuel_chunk_tools <- 0   # chunk fuel burned by chunk combos (already netted out)
    fuel_strip_tools <- 0   # chunk fuel burned by strip combos (produced in pass 3)
    combo_states     <- setNames(rep("idle", nrow(combos)), combos$global_combo_id)
    combo_kg         <- setNames(rep(0,      nrow(combos)), combos$global_combo_id)

    # Fleet-hours each tool has used so far THIS month, shared across the
    # chunks and strips loops below (same physical fleet either way). Resets
    # to 0 every month -- a reporting tally; the engine enforces the cap.
    tool_hours_used <- setNames(rep(0, length(tool_ids)), tool_ids)

    # Same tally, broken down by which pathway's combo the hours came from --
    # for reporting only (see tool_pathway_keys above). Entries for the same
    # tool_id under different pathways sum back to tool_hours_used[tid]; they
    # are shares of that one pool, not separate budgets.
    tool_pathway_hours_used <- setNames(rep(0, length(tool_pathway_keys)), tool_pathway_keys)

    # Tools that turned out unable to deliver any hours this month despite
    # looking viable (guards the loop against re-picking them forever).
    blocked <- character(0)

    # ---- 5. Production loop (chunks, strips, then the strips' tool fuel) ----
    # Every tool runs on gasified chunks. Chunk combos' rates are already net
    # of their own fuel (build_combos()); the chunks the strip combos burn are
    # only known once this month's strips are made, so a third pass produces
    # them, after the month's chunk and strip targets have had the tools.

    for (pass in c("chunks", "strips", "strip_fuel")) {
      output_type      <- if (pass == "strips") "strips" else "chunks"
      target_remaining <- switch(pass, chunks = target_chunks, strips = target_strips,
                                 strip_fuel = fuel_strip_tools)
      if (target_remaining <= 0) next

      while (target_remaining > 0) {
        month_rem <- eng$month_rem()
        month_rem[blocked] <- 0
        ranked <- rank_combos(combos, cm, eng$tool_rem(), month_rem, eng$fleet_units(), strategy) %>%
          filter(output_form == output_type)
        if (nrow(ranked) == 0) break

        combo          <- ranked %>% slice(1)
        cid            <- combo$global_combo_id
        tool_ids_vec   <- str_split(combo$tool_ids,   "\\|")[[1]]
        step_tputs_vec <- str_split(combo$step_tputs, "\\|")[[1]] %>% as.numeric()

        # Fleet-hours each step would need to cover the whole remaining
        # target (every step processes the same mass).
        ideal_fleet_hrs <- target_remaining / step_tputs_vec

        # How much of that each step's tool can actually deliver right now --
        # capped by its remaining hours_per_month budget for the month (see
        # rank_combos() comment above) and by its remaining life. In the fleet
        # engine this is a dry run of the real wear, so units that would leave
        # the fleet part-way are accounted for.
        step_ceilings <- vapply(seq_along(tool_ids_vec), function(i)
          eng$deliverable(tool_ids_vec[i], ideal_fleet_hrs[i]), numeric(1))

        # The tightest step scales the whole combo down; kg follows directly
        # (= target / max_ratio, since every step handles the same mass).
        max_ratio        <- max(1, ideal_fleet_hrs / step_ceilings)
        actual_fleet_hrs <- ideal_fleet_hrs / max_ratio
        kg_this_combo    <- max(0, min(target_remaining / max_ratio, target_remaining))

        if (!(kg_this_combo > 0)) {
          blocked <- union(blocked, tool_ids_vec[!(step_ceilings > 0)])
          next
        }

        pathway_tool_key <- paste(combo$pathway_id, tool_ids_vec, sep = "__")

        delivered <- numeric(length(tool_ids_vec))
        for (i in seq_along(tool_ids_vec)) {
          tid <- tool_ids_vec[i]
          delivered[i] <- eng$run(tid, actual_fleet_hrs[i])
          tool_hours_used[tid] <- tool_hours_used[tid] + delivered[i]

          key <- pathway_tool_key[i]
          tool_pathway_hours_used[key] <- tool_pathway_hours_used[key] + delivered[i]
        }

        # The dry run above should make delivery exact; if a step ever falls
        # short, scale this combo's output to its weakest step and count it.
        shortfall <- min(delivered / actual_fleet_hrs)
        if (shortfall < 1 - 1e-9) {
          short_commits <- short_commits + 1
          kg_this_combo <- kg_this_combo * shortfall
        }

        if (output_type == "chunks") {
          produced_chunks  <- produced_chunks  + kg_this_combo
          fuel_chunk_tools <- fuel_chunk_tools + kg_this_combo * combo$fuel_per_kg / combo$net_factor
        } else {
          produced_strips  <- produced_strips  + kg_this_combo
          fuel_strip_tools <- fuel_strip_tools + kg_this_combo * combo$fuel_per_kg
        }

        target_remaining  <- target_remaining - kg_this_combo
        combo_states[cid] <- "contributing"
        combo_kg[cid]     <- combo_kg[cid] + kg_this_combo
      }
    }

    # ---- 6. Mark dead combos (end-of-month tool state) ---------------------

    dead_mask <- dead_combos(cm, eng$tool_rem())

    combo_states[combos$global_combo_id[dead_mask]] <- "dead"
    n_dead_combos <- sum(dead_mask)

    if (check_every_month) eng$check()

    # ---- 7. Update stockpile -----------------------------------------------

    stockpile_chunks_som <- stockpile_chunks
    stockpile_strips_som <- stockpile_strips

    # Chunks needed this month: final demand plus the strip combos' fuel.
    chunk_need <- monthly_demand_chunks + fuel_strip_tools

    stockpile_chunks <- stockpile_chunks + produced_chunks -
      min(stockpile_chunks + produced_chunks, chunk_need)
    stockpile_strips <- stockpile_strips  + produced_strips -
      min(stockpile_strips  + produced_strips,  monthly_demand_strips)

    # ---- 8. Production sufficient? -----------------------------------------

    # FLOAT_TOL guards against double-precision rounding in the chained
    # multiply/divide/subtract arithmetic above (a handful of ULPs on a ~1e11+
    # magnitude value) tripping a false "insufficient" a hair below exact
    # equality, when production actually met (or is meant to be read as
    # having met) demand.
    production_sufficient <-
      (stockpile_chunks_som + produced_chunks >= chunk_need * (1 - FLOAT_TOL)) &&
      (stockpile_strips_som  + produced_strips  >= monthly_demand_strips  * (1 - FLOAT_TOL))

    # ---- 9. Assemble audit row ---------------------------------------------

    wide <- function(v, prefix) as_tibble(as.list(v)) %>% rename_with(~ paste0(prefix, .x))

    results[[month]] <- bind_cols(
      tibble(
        month                 = month,
        run_label             = run_label,
        strategy              = strategy,
        kg_ceiling_chunks     = chunks_ceiling_monthly + monthly_heat_chunks,
        kg_target_chunks      = monthly_demand_chunks,
        kg_target_strips      = monthly_demand_strips,
        kg_stockpiled_chunks  = stockpile_chunks_som,
        kg_stockpiled_strips  = stockpile_strips_som,
        kg_produced_chunks    = produced_chunks,
        kg_produced_strips    = produced_strips,
        kg_tool_fuel_chunks   = fuel_chunk_tools,
        kg_tool_fuel_strips   = fuel_strip_tools,
        production_sufficient = production_sufficient,
        n_dead_combos         = n_dead_combos,
        active_ramp_sector    = active_ramp_sector_val,
        ramp_progress         = ramp_progress_val
      ),
      wide(combo_states, "state_"),
      wide(combo_kg,     "kg_"),
      wide(audit_som$remaining_hrs_,      "remaining_hrs_"),
      wide(audit_som$remaining_hrs_pool_, "remaining_hrs_pool_"),
      wide(tool_hours_used,               "hours_used_"),
      wide(tool_pathway_hours_used,       "hours_used_path_"),
      !!!imap(audit_som[setdiff(names(audit_som), c("remaining_hrs_", "remaining_hrs_pool_"))],
              ~ wide(.x, .y))
    )
  }

  if (short_commits > 0)
    warning(short_commits, " combo run(s) delivered fewer hours than planned; ",
            "their output was scaled down to match.")

  out <- bind_rows(results)
  attr(out, "sector_ramps") <- sector_ramps
  attr(out, "attrition")    <- attrition
  out
}

# =============================================================================
# 8. SHARED PLOTTING HELPERS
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

# The scenario_ids in a run_label ("role=scenario_id | ...")
run_scenario_ids <- function(run_label) {
  ids <- str_extract_all(run_label, "(?<==)[^|]+")[[1]] %>% str_trim()
  if (length(ids) == 0) run_label else ids
}

# The paper's scenario ID (Table 7), matched on the set of scenario_ids; NA for
# any other combination.
paper_scenario_id <- function(run_label) {
  food <- c("food_transport", "farm_gate")
  ladder <- list(S01 = food, S02 = c(food, "heat"), S03 = c(food, "water", "heat"),
                 S04 = c(food, "electricity_5", "water", "heat"),
                 S05 = c(food, "electricity_10", "water", "heat"))
  hit <- names(ladder)[vapply(ladder, function(s) setequal(s, run_scenario_ids(run_label)), logical(1))]
  if (length(hit)) hit[1] else NA_character_
}

# Start of a run's chart file names: the paper's ID where there is one, else the
# run_label made safe for a file name. The full label of a five-sector run is
# about 110 characters, which can pass Windows' 260-character path limit (the
# file is then saved under a cut-off name).
run_file_label <- function(run_label) {
  id <- paper_scenario_id(run_label)
  if (is.na(id)) gsub("[^A-Za-z0-9_-]", "_", run_label) else id
}

# Subtitle text naming only the scenario shown (sectors + strategy) -- no
# chart-methodology description. run_label defaults (in simulate()) to
# "role=scenario_id | role=scenario_id | ..."; this extracts the scenario_id
# values out of that and falls back to the raw run_label for custom labels.
scenario_subtitle <- function(run_label, strategy) {
  paper_id     <- paper_scenario_id(run_label)
  scenario_txt <- if (!is.na(paper_id)) paper_id else
    run_scenario_ids(run_label) %>% str_replace_all("_", " ") %>% str_to_title() %>% paste(collapse = " + ")

  strategy_names <- c(chain_preserving_labour_first = "Chain Preserving, then Labour Minimising",
                      chain_preserving_first        = "Chain Preserving",
                      labour_hours_first            = "Labour Minimising",
                      throughput_first              = "Throughput First",
                      longevity_first               = "Longevity First")
  strategy_txt <- if (strategy %in% names(strategy_names)) strategy_names[[strategy]] else
    strategy %>% str_replace_all("_", " ") %>% str_to_title()

  paste0("Scenario: ", scenario_txt, "\nStrategy: ", strategy_txt)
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

# End of the x-axis for charts that follow the tool stock wearing out
# (component wear, combo survival, effective labour hours): a few months past
# the first shortfall -- the same rule as the production chart -- or past ramp
# completion if that is later, since either can come first. Runs that never
# fall short show the full horizon.
analysis_end_month <- function(sim_result, buffer_months = 5) {
  fail <- sim_result$month[!sim_result$production_sufficient]
  end  <- if (length(fail) > 0) min(fail) + buffer_months else max(sim_result$month)
  min(max(end, ramp_complete_month(sim_result)), max(sim_result$month))
}

# Approximate width of one character of geom_text() at `size` (mm), in x-axis
# data units, on a panel `panel_width_in` inches wide spanning `x_span` units
# -- close enough to tell whether two labels would overlap without opening a
# graphics device.
text_units_per_char <- function(size, x_span, panel_width_in) {
  0.62 * size / 25.4 * x_span / panel_width_in
}

# Row (0 = top) for each of a set of labels centred at x, so that labels whose
# text would overlap drop to the next row down instead of printing on top of
# each other -- the ramp bands are often far narrower than the sector names
# written over them. x is nudged right where needed to keep the first label
# inside the panel. Returns a tibble of x and tier, in input order.
label_tiers <- function(x, label, units_per_char, x_min = 0) {
  half    <- (nchar(label) + 1) * units_per_char / 2
  x       <- pmax(x, x_min + half)
  tier    <- integer(length(x))
  row_end <- numeric(0)
  for (i in order(x)) {
    free    <- which(row_end <= x[i] - half[i])
    t       <- if (length(free) > 0) free[1] else length(row_end) + 1
    row_end[t] <- x[i] + half[i]
    tier[i] <- t - 1L
  }
  tibble(x = x, tier = tier)
}

# =============================================================================
# 9. PLOT RESULTS
# =============================================================================
# Saves up to four PNGs:
#
#   (<run_label> is S01-S05 for the paper's scenarios, see run_file_label())
#   <run_label>_<strategy>_production.png      monthly production, ramp bands
#   <run_label>_<strategy>_ramp.png            stacked sector demand chart, with
#                                              the simulated tool fuel as a wedge
#                                              on top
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
                         production_multiplier = PRODUCTION_MULTIPLIER,
                         show_phases = FALSE) {

  run_label <- result$run_label[1]
  strategy  <- result$strategy[1]
  safe_label <- run_file_label(run_label)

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
        label = coalesce(display_name, str_to_sentence(str_replace_all(sector, "_", " ")))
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

    # Direct label instead of a legend, above the middle of each series'
    # plateau (months within 1% of its peak) rather than its first peak month:
    # strips peak from month 1, which put their label among the band labels.
    series_labels <- prod_data %>%
      group_by(type) %>%
      filter(kg >= 0.99 * max(kg, na.rm = TRUE)) %>%
      slice(ceiling(n() / 2)) %>%
      ungroup() %>%
      mutate(label = recode(type, Chunks = "Chunks", Strips_scaled = "Strips"))

    # Ramp-band labels, stacked into rows where they would overlap (the early
    # bands are only a few months wide); the top margin grows by
    # one text row per extra row so the stack stays clear of the bars.
    band_labels <- NULL
    n_tiers     <- 1
    if (!is.null(bands)) {
      band_labels <- bands %>%
        filter(label != "Complete") %>%
        mutate(mid = pmin((xmin + xmax) / 2, plot_end))
      tiers <- label_tiers(band_labels$mid, band_labels$label,
                           text_units_per_char(3, plot_end, panel_width_in = 9.5))
      band_labels <- band_labels %>% mutate(mid = tiers$x, tier = tiers$tier)
      n_tiers     <- max(band_labels$tier) + 1
    }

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
        name   = "Chunks Produced (Mt/Month)",
        labels = scales::label_number(scale = 1e-9),
        expand = expansion(mult = c(0, 0.12 + 0.07 * (n_tiers - 1))),
        sec.axis = if (has_strips && sf != 1)
          sec_axis(~ . / sf,
                   name   = "Strips Produced (Mt/Month)",
                   labels = scales::label_number(scale = 1e-9))
        else
          waiver()
      ) +
      labs(subtitle = scenario_subtitle(run_label, strategy), x = "Month") +
      theme_chart() +
      theme(axis.title.y.right = element_text(colour = COL_STRIPS),
            axis.text.y.right  = element_text(colour = COL_STRIPS))

    if (!is.null(band_labels)) {
      p <- p + geom_text(
        data = band_labels,
        aes(x = mid, y = Inf, label = label, vjust = 1.4 + 1.3 * tier),
        inherit.aes = FALSE, hjust = 0.5,
        size = 3, colour = "grey30", fontface = "bold")
    }

    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_production.png"))
    ggsave(fname, p, width = 11, height = 6, dpi = FIG_DPI)
    message("Saved: ", fname)
    fname
    
    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_production.pdf"))
    ggsave(fname, p, width = 11, height = 6, dpi = FIG_DPI)
    message("Saved: ", fname)
    fname
  }
  
  # ---------------------------------------------------------------------------
  # Helper: stacked sector demand (ramp) chart
  # ---------------------------------------------------------------------------
  
  save_ramp_chart <- function() {
    if (is.null(sector_ramps)) return(NULL)

    # Truncate a few months past ramp completion -- demand is flat from there
    # to the end of the horizon.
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
          str_to_sentence(str_replace_all(sector, "_", " "))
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

    # Tool fuel (self-consumption, see build_combos()) as a wedge on top of
    # final demand: the chunks the chunk and strip combos' tools burned, as
    # simulated. It ends with production after the first shortfall, so that
    # month is marked. The dark line is then final demand plus tool fuel.
    COL_FUEL   <- OKABE_ITO[6]
    COL_FAIL   <- "#D55E00"   # vermillion, as on the production chart
    fuel <- NULL
    if (all(c("kg_tool_fuel_chunks", "kg_tool_fuel_strips") %in% names(result))) {
      fuel <- result %>%
        filter(month <= max_month) %>%
        transmute(month,
                  base = kg_target_chunks,
                  top  = kg_target_chunks + kg_tool_fuel_chunks + kg_tool_fuel_strips)
      total_demand <- fuel %>% transmute(month, total = top)
    }
    fuel_label <- if (!is.null(fuel) && any(fuel$top > fuel$base))
      fuel %>% slice_max(top - base, n = 1, with_ties = FALSE)
    first_fail <- if (any(!result$production_sufficient))
      min(result$month[!result$production_sufficient]) else NA

    phase_starts <- sector_ramps %>%
      mutate(
        display_name = coalesce(
          SECTOR_META$display_name[match(sector, SECTOR_META$sector)],
          str_to_sentence(str_replace_all(sector, "_", " "))
        ),
        line_col = sector_colours[sector],
        label_x  = sector_start + ramp_months / 2
      )

    # Stack labels into rows where they would overlap; see label_tiers().
    tiers        <- label_tiers(phase_starts$label_x, phase_starts$display_name,
                                text_units_per_char(3.2, max_month, panel_width_in = 10))
    phase_starts <- phase_starts %>% mutate(label_x = tiers$x, tier = tiers$tier)
    n_tiers      <- max(phase_starts$tier) + 1

    fill_vals <- ramp_long %>%
      mutate(display_name = as.character(display_name)) %>%
      distinct(display_name, fill_col) %>%
      { setNames(.$fill_col, .$display_name) }
    
    # Sectors stack in deployment order, the first at the bottom, so each
    # new sector adds on top of the ones already running.
    p <- ggplot() +
      geom_area(
        data    = ramp_long,
        mapping = aes(x = month, y = demand_kg_month,
                      fill = display_name, colour = display_name),
        position = position_stack(reverse = TRUE), alpha = 0.55, linewidth = 0.4)
    # Each band is named at its right-hand end, in the margin, so the chart
    # needs no legend. Bands stack in deployment order, so the midpoints are
    # cumulative sums in that order at the last month shown.
    band_ends <- ramp_long %>%
      filter(month == max_month) %>%
      arrange(sector_start) %>%
      mutate(top = cumsum(demand_kg_month), mid = top - demand_kg_month / 2,
             display_name = as.character(display_name))
    p <- p +
      geom_text_repel(data = band_ends,
                      mapping = aes(x = max_month, y = mid, label = display_name),
                      hjust = 0, direction = "y", nudge_x = 0.02 * max_month,
                      xlim = c(max_month + 0.01 * max_month, Inf),
                      size = 3.2, colour = "grey20", segment.colour = "grey60",
                      segment.size = 0.3, seed = 1)
    if (!is.null(fuel))
      p <- p +
        geom_ribbon(data = fuel, mapping = aes(x = month, ymin = base, ymax = top),
                    fill = COL_FUEL, alpha = 0.85)
    # The wedge is thin, so its label sits up and to the left, in the empty
    # space above the curve, with a leader to the wedge's thickest month.
    y_top <- max(total_demand$total)
    if (!is.null(fuel_label))
      p <- p +
        geom_text_repel(data = fuel_label, mapping = aes(x = month, y = (base + top) / 2),
                        label = "Tool fuel", colour = COL_FUEL, size = 3.2,
                        fontface = "bold", nudge_x = -0.08 * max_month,
                        nudge_y = 0.15 * y_top, segment.colour = COL_FUEL,
                        segment.size = 0.3, seed = 1)
    # Shortfall marker stops just above the curve, below the sector labels
    if (!is.na(first_fail) && first_fail <= max_month)
      p <- p +
        annotate("segment", x = first_fail, xend = first_fail, y = 0, yend = 1.03 * y_top,
                 colour = COL_FAIL, linewidth = 0.8, linetype = "dashed") +
        annotate("text", x = first_fail, y = 1.03 * y_top, label = "First shortfall",
                 colour = COL_FAIL, size = 3, fontface = "bold", vjust = -0.4)
    # Phase lines and labels (which sector is ramping, and the initial delay)
    # are off by default: the bands are named at their right-hand ends, and
    # the paper's figure leaves them out.
    if (show_phases) p <- p +
      annotate("rect", xmin = 0, xmax = ramp_delay,
               ymin = -Inf, ymax = Inf, fill = "grey80", alpha = 0.25)
    p <- p +
      geom_line(
        data    = total_demand,
        mapping = aes(x = month, y = total),
        colour = "grey20", linewidth = 1)
    if (show_phases) p <- p +
      geom_vline(
        data    = phase_starts,
        mapping = aes(xintercept = sector_start),
        colour = "grey50", linetype = "dashed", linewidth = 0.5) +
      # A white backing keeps the phase lines from striking through a label
      # wider than its phase (food transport ramps over only two months).
      geom_label(
        data    = phase_starts,
        mapping = aes(x = label_x, y = Inf, label = display_name,
                      vjust = 1.4 + 1.3 * tier),
        colour = "grey30", fill = "white", border.colour = NA,
        label.padding = unit(0.1, "lines"), hjust = 0.5,
        size = 3.2, fontface = "bold", show.legend = FALSE)
    if (!show_phases) n_tiers <- 1
    p <- p +
      scale_fill_manual(values = fill_vals, name = NULL) +
      scale_colour_manual(values = fill_vals, name = NULL) +
      scale_x_continuous(breaks = seq(0, max_month, by = 6), expand = c(0, 0)) +
      scale_y_continuous(labels = scales::label_number(scale = 1e-9),
                         expand = expansion(mult = c(0, 0.16 + 0.07 * (n_tiers - 1)))) +
      labs(subtitle = scenario_subtitle(run_label, strategy),
           x = "Month", y = "Chunk Demand (Mt/Month)") +
      expand_limits(x = 0) +
      coord_cartesian(clip = "off") +
      theme_chart() +
      theme(plot.margin = margin(5.5, 95, 5.5, 5.5))

    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_ramp.png"))
    ggsave(fname, p, width = 11, height = 6, dpi = FIG_DPI)
    message("Saved: ", fname)
    fname
    
    fname <- file.path(out_dir, paste0(safe_label, "_", strategy, "_ramp.pdf"))
    ggsave(fname, p, width = 11, height = 6, dpi = FIG_DPI)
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
    stock_label <- if (type_label == "chunks") "Chunks Stockpile (Mt)" else "Strips Stockpile (Mt)"
    prod_label  <- if (type_label == "chunks") "Chunks Production / Demand (Mt)" else "Strips Production / Demand (Mt)"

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
        labels   = scales::label_number(scale = 1e-9),
        name     = stock_label,
        expand   = expansion(mult = c(0, 0.15)),
        sec.axis = sec_axis(~ . / sf, name = prod_label, labels = scales::label_number(scale = 1e-9))) +
      labs(subtitle = scenario_subtitle(run_label, strategy), x = "Month") +
      theme_chart() +
      theme(axis.title.y.left  = element_text(colour = COL_STOCK),
            axis.text.y.left   = element_text(colour = COL_STOCK),
            axis.title.y.right = element_text(colour = "grey30"),
            axis.text.y.right  = element_text(colour = "grey30"))

    fname <- file.path(out_dir,
                       paste0(safe_label, "_", strategy, "_", type_label, "_stockpile.png"))
    ggsave(fname, p, width = 10, height = 6, dpi = FIG_DPI)
    message("Saved: ", fname)
    fname
    
    fname <- file.path(out_dir,
                       paste0(safe_label, "_", strategy, "_", type_label, "_stockpile.pdf"))
    ggsave(fname, p, width = 10, height = 6, dpi = FIG_DPI)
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
# 9b. PLOT SCENARIO DEMAND
# =============================================================================
# Line chart of final demand for several scenarios (from
# scenario_demand_over_time()), one directly labelled line each: chunk demand
# (form = "chunks") or all wood, chunks + strips (form = "total"). Saves
# scenario_demand_<form>.png/.pdf. The month axis stops six months after the
# last scenario finishes ramping.
#
# first_shortfall (optional): named by scenario, the first month simulate()
# could not meet that scenario's demand (NA = never). Each line is solid while
# demand is met and dashed from the last month met onwards.

plot_scenario_demand <- function(demand_df, form = c("chunks", "total"), out_dir = ".",
                                 first_shortfall = NULL) {
  form  <- match.arg(form)
  x_max <- ceiling(max(demand_df$ramp_end)) + 6
  scen  <- levels(demand_df$scenario)
  if (is.null(first_shortfall)) first_shortfall <- setNames(rep(NA_real_, length(scen)), scen)
  if (!all(scen %in% names(first_shortfall)))
    stop("first_shortfall has no entry for: ", paste(setdiff(scen, names(first_shortfall)), collapse = ", "))
  df    <- demand_df %>%
    filter(month <= x_max) %>%
    mutate(kg = if (form == "chunks") kg_chunks else kg_total,
           ff = unname(first_shortfall[as.character(scenario)]))
  # Blue, orange, green, reddish purple, goldenrod: no two neighbours share a hue
  pal   <- OKABE_ITO[c(1, 2, 3, 6, 4, 5, 7)]
  cols  <- setNames(pal[seq_along(levels(df$scenario))], levels(df$scenario))

  # Labels sit in one column in the right margin, each level with its line's
  # end. Where two lines end closer than a text row, the upper label moves up
  # just far enough to clear the one below, with a leader back to its line.
  gap  <- 0.045 * max(df$kg)
  ends <- df %>% filter(month == x_max) %>% arrange(kg) %>%
    mutate(label_y = accumulate(kg, function(prev, y) max(y, prev + gap)),
           moved   = label_y - kg > 1e-9 * gap)

  # The dashed part starts at the last month met, so each line stays joined
  p <- ggplot(df, aes(x = month, y = kg, colour = scenario)) +
    geom_line(data = filter(df, is.na(ff) | month < ff), linewidth = 0.9) +
    geom_line(data = filter(df, !is.na(ff), month >= ff - 1), linewidth = 0.9, linetype = "22") +
    geom_segment(data = filter(ends, moved),
                 mapping = aes(x = x_max + 0.2, xend = x_max + 0.7, y = kg, yend = label_y),
                 linewidth = 0.3) +
    geom_text(data = ends, mapping = aes(x = x_max + 0.8, y = label_y, label = scenario),
              hjust = 0, size = 3.2, fontface = "bold") +
    scale_colour_manual(values = cols) +
    scale_x_continuous(breaks = seq(0, x_max, by = 6), expand = c(0, 0)) +
    scale_y_continuous(labels = scales::label_number(scale = 1e-9, big.mark = ","),
                       limits = c(0, NA), expand = expansion(mult = c(0, 0.05))) +
    coord_cartesian(clip = "off") +
    labs(x = "Month",
         y = if (form == "chunks") "Chunk Demand (Mt/Month)"
             else "Wood Demand, Chunks + Strips (Mt/Month)") +
    theme_chart() +
    theme(plot.margin = margin(10, 190, 10, 10))

  fnames <- file.path(out_dir, paste0("scenario_demand_", form, c(".png", ".pdf")))
  for (f in fnames) {
    ggsave(f, p, width = 10, height = 6, dpi = FIG_DPI)
    message("Saved: ", f)
  }
  invisible(fnames)
}

# =============================================================================
# EXAMPLES
# =============================================================================
# if (FALSE) {
#
#   dat <- load_data()
#
#   # The paper's reference run (S04) with fleet attrition (the default), the
#   # same run with constant fleets, and with no stripping of idle tools for
#   # parts (see section 4b)
#   sectors <- c(trucks = "food_transport", farm_gate = "farm_gate",
#                electricity = "electricity_5", water = "water", heat = "heat")
#   fleet  <- simulate(sectors, "chain_preserving_labour_first", dat)
#   pooled <- simulate(sectors, "chain_preserving_labour_first", dat, attrition = FALSE)
#   strict <- simulate(sectors, "chain_preserving_labour_first", dat, cannibalize = FALSE)
#
#   # Chunks + strips + 5% electricity
#   result <- simulate(
#     sectors  = c(trucks      = "food_transport",
#                  farm_gate   = "farm_gate",
#                  electricity = "electricity_5",
#                  water       = "water",
#                  heat        = "heat"),
#     strategy = "throughput_first",
#     data     = dat,
#     run_label = "5elec_heat"
#   )
#   plot_results(result)
#
#   # Chunks only, no heating, no electricity
#   result2 <- simulate(
#     sectors  = c(trucks    = "food_transport",
#                  farm_gate = "farm_gate"),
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