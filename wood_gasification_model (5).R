# =============================================================================
# Wood Gasification Feasibility Model
# =============================================================================
# Estimates how long tool stocks can meet wood energy demand under a global
# catastrophe scenario, across multiple production pathways and strategies.
#
# USAGE:
#   source("wood_gasification_model(5).R")
#   dat    <- load_data()
#   result <- simulate("food_only", "throughput_first", dat)
#   plot_results(result, data = dat)   # pass data for the ramp chart
#
# See the if (FALSE) block at the bottom of this file for runnable examples.
#
# STRUCTURE:
#   1. Configuration
#   2. load_data()
#   3. build_tool_capacity()    -- internal, called by simulate()
#   4. build_combos()           -- internal, called by simulate()
#   5. rank_combos()            -- internal, called each combo selection
#   6. simulate()               -- main entry point
#   7. plot_results()
# =============================================================================

library(tidyverse)

# =============================================================================
# 0. CONFIGURATION — edit these before running
# =============================================================================

DATA_DIR              <- "."          # folder containing the four CSVs
MAX_MONTHS            <- 120          # simulation horizon (120 = 10 years)
HOURS_PER_MONTH       <- 300          # 10 hrs/day x 30 days
PRODUCTION_MULTIPLIER <- 1.00            # monthly target = demand x this
STRATEGY              <- "throughput_first"
# Options: "throughput_first" | "longevity_first" | "proportional"

# ---------------------------------------------------------------------------
# Demand ramp parameters (chunks only — strips are not ramp-limited)
#
# Rationale: gasifier capacity must be built before wood chunks can be
# consumed. Demand therefore starts at zero and ramps linearly to the
# scenario ceiling. Parameters are grounded in Nelson et al. (2024).
#
# Deployment order: TRUCKS first (paper-derived fixed duration), then
# remaining sectors by steepest slope (highest kg/month ramp rate first).
# Conservative for tool longevity: front-loading heavy consumers stresses
# the tool fleet earliest, giving a lower bound on longevity.
# Sectors are ramped sequentially — each begins only after the previous
# sector has fully ramped.
#
# Sector scenarios (each a single-sector ceiling in the scenarios CSV):
#   TRANSPORT_SCENARIO   — trucks only  (paper: 2-month ramp)
#   FARM_GATE_SCENARIO   — farm/tractor equipment (paper: 9-month ramp)
#   ELECTRICITY_SCENARIO — stationary electricity generation
#   WATER_SCENARIO       — water treatment / pumping
#
# Ramp durations for electricity and water are DERIVED inside
# compute_sector_ramps() from the gasifier build rate and sector HP demand.
# Trucks and farm_gate use paper-derived durations read from global params.
#
# Conversion chain for electricity / water (Type 2 sectors):
#   1. kg_wood/yr ceiling → useful electrical output (TWh/yr equivalent)
#      via: kg/yr * wood_mj_per_kg * elec_efficiency / unit conversions
#   2. Useful output / duty_cycle → nameplate electrical capacity needed
#   3. * (1 / stationary_derating_factor) → vehicle nameplate HP needed
#      (stationary engines derate to stationary_derating_factor of vehicle HP
#       due to lack of cooling airflow; default 0.10)
#   4. HP / gasifier_build_rate_hp_per_day → ramp days → ramp months
#
# NOTE: elec_water_duty_cycle = 0.75 is a PLACEHOLDER. Review before
# using results for publication.
# ---------------------------------------------------------------------------

RAMP_DELAY_MONTHS    <- 2                      # ~60 days before any chunk demand
TRANSPORT_SCENARIO   <- "food_transport_only"  # trucks: paper-derived ramp
FARM_GATE_SCENARIO   <- "sector_farm_gate"     # farm gate: paper-derived ramp
ELECTRICITY_SCENARIO <- "sector_electricity"   # electricity: derived ramp
WATER_SCENARIO       <- "sector_water"         # water: derived ramp

# Short code legend (used in combo column names):
#   csp = chainsaw_petrol       csb = chainsaw_battery
#   csc = chainsaw_corded       axs = axe_splitting
#   axf = axe_felling           axh = axe_and_hatchet
#   hat = hatchet               wsp = woodsplitter
#   bwi = bandsaw_industrial    bwr = bandsaw_residential
#   skl = skillsaw              drs = dropsaw
#   tbi = tablesaw_industrial   tbr = tablesaw_residential
#   wcp = woodchipper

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

# Sector display metadata: colours shared across all plot functions.
# Row order matches the deployment sequence (trucks always first).
SECTOR_META <- tibble::tibble(
  sector       = c("trucks", "electricity", "water", "farm_gate"),
  display_name = c("Trucks", "Electricity", "Water", "Farm gate"),
  fill_col     = c("#378ADD", "#7F77DD", "#1D9E75", "#BA7517"),
  line_col     = c("#185FA5", "#534AB7", "#0F6E56", "#854F0B")
)

# =============================================================================
# 1. LOAD DATA
# =============================================================================
# Call once, then pass the result to simulate().

load_data <- function(data_dir = DATA_DIR) {
  # NOTE on filenames: the CSV filenames below use underscores.
  # If your local files use spaces (e.g. "Chipping V6 - R_Input_Pathways.csv")
  # update the filenames below to match.
  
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
    ))
  # Note: P4 step numbers were missing in source CSV and are inferred here.
  # P4 strips (step 2) are intermediate only — not suitable as heating fuel.
  
  scenarios <- read_csv(
    file.path(data_dir, "Chipping V6 - R_Input_Scenarios.csv"),
    show_col_types = FALSE
  ) %>%
    rename(kg_yr_chunks = kg_yr_chips)   # kg_yr_chips == chunks (gasification fuel)
  
  tools <- read_csv(
    file.path(data_dir, "Chipping V6 - R_Input_Tools.csv"),
    show_col_types = FALSE
  )
  
  list(params = params, pathways = pathways, scenarios = scenarios, tools = tools)
}

# =============================================================================
# 2. COMPUTE SECTOR RAMPS  (internal — called by simulate())
# =============================================================================
# Returns one row per demand sector with a scenario-independent ramp_rate_kg_month.
# Sectors are ordered trucks-first, then descending by ramp_rate_kg_month
# (steepest slope first — most conservative for tool longevity).
#
# Two sector types:
#
#   Type 1 — Direct drive (trucks, farm_gate):
#     Paper-derived ramp durations and reference ceilings from the sector
#     scenario CSVs. Ramp rate = reference_ceiling / 12 / paper_ramp_months.
#     This rate is fixed regardless of the active scenario ceiling.
#
#   Type 2 — Electrical output (electricity, water):
#     Ramp rate is a physical constant derived entirely from global params —
#     the ceiling cancels out of the algebra, so the same kg/month slope
#     applies to any scenario. The ceiling only determines when the ramp stops.
#
#     Derivation (ceiling C cancels at step e):
#       a. C * wood_mj_per_kg * elec_efficiency → useful electrical MJ/yr
#       b. / duty_cycle                         → nameplate electrical MJ/yr
#       c. / stationary_derating_factor         → vehicle-equivalent MJ/yr
#          (stationary engines derate to stationary_derating_factor of vehicle
#           nameplate HP due to cooling constraints; default 0.10)
#       d. * 1e6 / (365*24*3600) / 745.7        → HP of vehicle capacity needed
#       e. / gasifier_build_rate_hp_per_day / 30 → ramp_months_per_unit_ceiling
#          ramp_rate = C / 12 / ramp_months = C / 12 / (C * K) = 1 / (12 * K)
#          where K = all physical constants; C cancels entirely.
#
#     ramp_months for a given scenario = active_ceiling / 12 / ramp_rate
#     This is computed in simulate(), not here.
#
# NOTE: elec_water_duty_cycle = 0.75 is a PLACEHOLDER. See config section.
#
# Returns a tibble with one row per sector, columns:
#   sector, type, reference_ceiling_kg_yr, ramp_rate_kg_month
# ceiling_kg_yr and ramp_months are scenario-dependent and NOT stored here
# for Type 2 sectors — simulate() derives ramp_months from the active ceiling.
# Ordered: trucks first, then remaining sectors descending by ramp_rate_kg_month.

compute_sector_ramps <- function(scenarios, params,
                                 transport_scenario   = TRANSPORT_SCENARIO,
                                 farm_gate_scenario   = FARM_GATE_SCENARIO,
                                 electricity_scenario = ELECTRICITY_SCENARIO,
                                 water_scenario       = WATER_SCENARIO) {

  # ---- Helper: pull ceiling from scenarios tibble -------------------------
  get_ceiling_kg_yr <- function(scen_id) {
    row <- scenarios %>% filter(scenario_id == scen_id) %>% slice(1)
    if (nrow(row) == 0)
      stop("Scenario '", scen_id, "' not found in scenarios CSV.")
    row$kg_yr_chunks
  }

  # ---- Global params needed -----------------------------------------------
  wood_mj_per_kg             <- as.numeric(params["wood_mj_per_kg"])
  elec_efficiency            <- as.numeric(params["elec_efficiency"])
  stationary_derating_factor <- as.numeric(params["stationary_derating_factor"])
  duty_cycle                 <- as.numeric(params["elec_water_duty_cycle"])
  build_rate_hp_per_day      <- as.numeric(params["gasifier_build_rate_hp_per_day"])
  truck_ramp_months          <- as.numeric(params["truck_ramp_months"])
  farm_gate_ramp_months      <- as.numeric(params["farm_gate_ramp_months"])

  # ---- Type 1: trucks (paper-derived, always first) -----------------------
  truck_ceiling <- get_ceiling_kg_yr(transport_scenario)
  truck_row <- tibble(
    sector                  = "trucks",
    type                    = "direct_drive",
    reference_ceiling_kg_yr = truck_ceiling,
    ramp_rate_kg_month      = truck_ceiling / 12 / truck_ramp_months
  )

  # ---- Type 1: farm_gate (paper-derived) ----------------------------------
  fg_ceiling <- get_ceiling_kg_yr(farm_gate_scenario)
  farm_gate_row <- tibble(
    sector                  = "farm_gate",
    type                    = "direct_drive",
    reference_ceiling_kg_yr = fg_ceiling,
    ramp_rate_kg_month      = fg_ceiling / 12 / farm_gate_ramp_months
  )

  # ---- Type 2: physical ramp rate (ceiling-independent) -------------------
  # Derive rate for 1 kg/yr of ceiling — ceiling cancels, giving a pure
  # physical constant in kg/month per kg/yr, then scale to kg/month.
  # We compute via unit_ceiling = 1 and multiply out to show the algebra,
  # but in practice any ceiling value gives the same rate_per_unit_ceiling.
  unit_ceiling    <- 1  # placeholder; cancels in ratio below
  useful_mj_yr    <- unit_ceiling * wood_mj_per_kg * elec_efficiency
  nameplate_mj_yr <- useful_mj_yr / duty_cycle
  vehicle_mj_yr   <- nameplate_mj_yr / stationary_derating_factor
  watts           <- vehicle_mj_yr * 1e6 / (365 * 24 * 3600)
  hp_per_unit     <- watts / 745.7
  ramp_months_per_unit <- (hp_per_unit / build_rate_hp_per_day) / 30
  # rate = ceiling / 12 / ramp_months = ceiling / 12 / (ceiling * ramp_months_per_unit)
  #      = 1 / (12 * ramp_months_per_unit)   [ceiling cancels]
  type2_rate_kg_month <- 1 / (12 * ramp_months_per_unit)

  # ---- Type 2: electricity ------------------------------------------------
  elec_row <- tibble(
    sector                  = "electricity",
    type                    = "electrical_output",
    reference_ceiling_kg_yr = get_ceiling_kg_yr(electricity_scenario),
    ramp_rate_kg_month      = type2_rate_kg_month
  )

  # ---- Type 2: water -------------------------------------------------------
  water_row <- tibble(
    sector                  = "water",
    type                    = "electrical_output",
    reference_ceiling_kg_yr = get_ceiling_kg_yr(water_scenario),
    ramp_rate_kg_month      = type2_rate_kg_month
  )

  # ---- Order: trucks always first, rest by descending ramp_rate_kg_month --
  # "Steepest" = highest kg/month slope = most conservative for tool longevity
  # (front-loads heaviest consumers, stressing the fleet earliest).
  # Ties broken by sort stability (insertion order).
  non_truck <- bind_rows(farm_gate_row, elec_row, water_row) %>%
    arrange(desc(ramp_rate_kg_month))

  bind_rows(truck_row, non_truck)
}

# =============================================================================
# 3. BUILD TOOL CAPACITY  (internal — called by simulate())
# =============================================================================
# Collapses multi-row tools CSV to one row per tool_id.
# All components on a tool run simultaneously; the binding component
# (shortest effective life) determines when the fleet fails.
#
# LIMITATION — Installed component wear not modelled:
#   total_component_hours = total_stock_units * component_life_hrs assumes
#   every component is brand new. Installed components are at various stages
#   of wear at catastrophe time. Results are an optimistic upper bound.
#   Future fix: apply avg_remaining_fraction to installed portion per tool.

build_tool_capacity <- function(tools) {
  
  tools %>%
    group_by(tool_id, tool_name, installed_base_med, labour_multiplier) %>%
    mutate(
      effective_life_hrs = total_component_hours / installed_base_med
    ) %>%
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
# 4. BUILD COMBOS  (internal — called by simulate())
# =============================================================================
# Cartesian product of tool choices across steps for each pathway.
# Each combo is one fully-specified production chain from log to output form.

build_combos <- function(pathways) {
  
  pathway_ids <- unique(pathways$pathway_id)
  
  combo_list <- lapply(pathway_ids, function(pid) {
    
    pw    <- pathways %>% filter(pathway_id == pid)
    steps <- sort(unique(pw$step))
    
    step_frames <- lapply(steps, function(s) {
      pw %>%
        filter(step == s) %>%
        select(tool_id, gross_kg_hr) %>%
        rename(
          !!paste0("tool_", s) := tool_id,
          !!paste0("tput_", s) := gross_kg_hr
        )
    })
    
    combos_pw <- step_frames[[1]]
    if (length(step_frames) > 1) {
      for (i in 2:length(step_frames)) {
        combos_pw <- crossing(combos_pw, step_frames[[i]])
      }
    }
    
    # Output form = form produced at the final step of this pathway
    final_step  <- max(steps)
    output_form <- pw %>% filter(step == final_step) %>% pull(output_form) %>% unique()
    stopifnot(length(output_form) == 1)
    
    tool_cols <- paste0("tool_", steps)
    tput_cols <- paste0("tput_", steps)
    
    combos_pw %>%
      rowwise() %>%
      mutate(
        tool_ids         = paste(c_across(all_of(tool_cols)), collapse = "|"),
        step_tputs       = paste(round(c_across(all_of(tput_cols)), 2), collapse = "|"),
        bottleneck_kg_hr = min(c_across(all_of(tput_cols))),
        short_codes      = paste(
          TOOL_SHORT_CODES[c_across(all_of(tool_cols))],
          collapse = "_"
        ),
        global_combo_id  = paste0(pid, "_", short_codes),
        pathway_id       = pid,
        output_form      = output_form
      ) %>%
      ungroup() %>%
      select(global_combo_id, pathway_id, output_form,
             tool_ids, step_tputs, bottleneck_kg_hr)
  })
  
  bind_rows(combo_list)
}

# =============================================================================
# 5. RANK COMBOS  (internal — called each combo selection within simulate())
# =============================================================================
# Filters to viable combos (every step has remaining_fleet_hrs > 0) and
# sorts by strategy. Called after every combo run so tool_state is current.
#
# min_remaining_life is in bottleneck-equivalent hours:
#   remaining_hrs[step] * (bottleneck_kg_hr / step_tput)
# A fast upstream step runs proportionally fewer hours, so its remaining
# life is scaled down before comparing across steps.

rank_combos <- function(combos, tool_state, strategy) {
  
  combo_scores <- combos %>%
    rowwise() %>%
    mutate(
      viable = {
        tool_ids_vec <- str_split(tool_ids, "\\|")[[1]]
        remaining    <- tool_state[tool_ids_vec]
        remaining[is.na(remaining)] <- 0
        all(remaining > 0)
      },
      min_remaining_life = {
        tool_ids_vec   <- str_split(tool_ids,   "\\|")[[1]]
        step_tputs_vec <- str_split(step_tputs, "\\|")[[1]] %>% as.numeric()
        remaining      <- tool_state[tool_ids_vec]
        remaining[is.na(remaining)] <- 0
        if (!viable) {
          0
        } else {
          btn_equiv <- remaining * (bottleneck_kg_hr / step_tputs_vec)
          min(btn_equiv)
        }
      }
    ) %>%
    ungroup()
  
  viable <- combo_scores %>% filter(viable)
  
  if (nrow(viable) == 0) return(viable %>% select(-viable))
  
  ranked <- switch(strategy,
                   
                   throughput_first = viable %>%
                     arrange(desc(bottleneck_kg_hr)),
                   
                   longevity_first = viable %>%
                     arrange(desc(min_remaining_life)),
                   
                   proportional = {
                     # STUB: true proportional allocation not yet implemented.
                     # Falls back to throughput_first.
                     warning("'proportional' not yet implemented; using throughput_first")
                     viable %>% arrange(desc(bottleneck_kg_hr))
                   },
                   
                   stop("Unknown strategy: '", strategy, "'. ",
                        "Use 'throughput_first', 'longevity_first', or 'proportional'.")
  )
  
  ranked %>% select(-viable)
}

# =============================================================================
# 6. SIMULATE  (main entry point)
# =============================================================================
# Runs a monthly simulation for one scenario + strategy combination.
#
# Arguments:
#   scenario_id           string matching a scenario_id in the scenarios CSV
#   strategy              "throughput_first" | "longevity_first" | "proportional"
#   data                  list returned by load_data()
#   hours_per_month       numeric (default HOURS_PER_MONTH)
#   max_months            integer (default MAX_MONTHS)
#   production_multiplier numeric (default PRODUCTION_MULTIPLIER)
#   ramp_delay_months     integer (default RAMP_DELAY_MONTHS)
#                         months of zero chunk demand before ramp begins
#   transport_scenario    string (default TRANSPORT_SCENARIO)
#   farm_gate_scenario    string (default FARM_GATE_SCENARIO)
#   electricity_scenario  string (default ELECTRICITY_SCENARIO)
#   water_scenario        string (default WATER_SCENARIO)
#
# Demand ramp (chunks only):
#   Months 1..ramp_delay_months        : chunk demand = 0
#   After delay: sectors deploy sequentially, trucks first, then in order of
#   steepest slope (highest kg/month rate first). Each sector ramps linearly from 0
#   to its monthly ceiling over its ramp_months window, then the next begins.
#   Total demand is capped at the active scenario ceiling.
#   Type 1 (trucks, farm_gate): ramp_months from global params (paper-derived)
#   Type 2 (electricity, water): ramp_months derived via compute_sector_ramps()
#   NOTE: elec_water_duty_cycle = 0.75 is a PLACEHOLDER.
#   Strips are NOT ramped — full scenario demand from month 1.
#
# Returns:
#   wide tibble, one row per month:
#     month, scenario_id, strategy
#     kg_ceiling_chunks               — scenario ceiling (constant)
#     kg_target_chunks, kg_target_strips — ramped demand this month
#     kg_stockpiled_chunks, kg_stockpiled_strips   (start of month carry-in)
#     kg_produced_chunks, kg_produced_strips
#     production_sufficient                         (bool)
#     n_dead_combos
#     state_<combo_id>      "idle" | "contributing" | "dead"
#     kg_<combo_id>         kg produced by this combo this month
#     remaining_hrs_<tool>  remaining fleet hours (start of month snapshot)

simulate <- function(scenario_id,
                     strategy,
                     data,
                     hours_per_month       = HOURS_PER_MONTH,
                     max_months            = MAX_MONTHS,
                     production_multiplier = PRODUCTION_MULTIPLIER,
                     ramp_delay_months     = RAMP_DELAY_MONTHS,
                     transport_scenario    = TRANSPORT_SCENARIO,
                     farm_gate_scenario    = FARM_GATE_SCENARIO,
                     electricity_scenario  = ELECTRICITY_SCENARIO,
                     water_scenario        = WATER_SCENARIO) {

  # --------------------------------------------------------------------------
  # Prepare inputs from data
  # --------------------------------------------------------------------------

  scenario <- data$scenarios %>%
    filter(scenario_id == !!scenario_id) %>%
    slice(1)

  if (nrow(scenario) == 0)
    stop("scenario_id '", scenario_id, "' not found in data$scenarios.")

  tool_capacity <- build_tool_capacity(data$tools)
  combos        <- build_combos(data$pathways)

  # --------------------------------------------------------------------------
  # Demand ramp setup (chunks only)
  #
  # Sectors are deployed sequentially by steepest slope (highest ramp_rate_kg_month
  # duration first), with trucks always first. compute_sector_ramps() derives
  # ramp_months for Type 2 sectors (electricity, water) from the gasifier
  # build rate and sector HP demand, and returns all sectors ordered correctly.
  #
  # The cumulative chunk demand at any month is:
  #   sum over completed sectors of their ceilings
  #   + partial ramp of the currently-active sector
  # capped at the scenario ceiling (so inactive sectors are ignored if their
  # scenario_id doesn't contribute to the chosen scenario).
  #
  # NOTE: elec_water_duty_cycle = 0.75 is a PLACEHOLDER. Review before
  # publishing results.
  # --------------------------------------------------------------------------

  sector_ramps <- compute_sector_ramps(
    scenarios            = data$scenarios,
    params               = data$params,
    transport_scenario   = transport_scenario,
    farm_gate_scenario   = farm_gate_scenario,
    electricity_scenario = electricity_scenario,
    water_scenario       = water_scenario
  )

  chunks_ceiling_kg_yr   <- scenario$kg_yr_chunks
  chunks_ceiling_monthly <- chunks_ceiling_kg_yr / 12

  # Compute per-sector ceilings and ramp_months for the active scenario.
  #
  # For Type 1 sectors (direct_drive), the ceiling is the reference sector
  # ceiling from the scenarios CSV — these are independent of the active
  # scenario (the paper-derived rate is fixed regardless of what scenario
  # is being run).
  #
  # For Type 2 sectors (electrical_output), the ramp rate is a physical
  # constant (ceiling cancels — see compute_sector_ramps()). The ceiling
  # for ramp purposes is whichever is smaller: the sector reference ceiling
  # or the remaining headroom in the active scenario after prior sectors are
  # accounted for. ramp_months = active_ceiling / 12 / ramp_rate.
  #
  # In practice the active scenario ceiling cap in the demand loop handles
  # overshoot — but computing ramp_months correctly here gives accurate phase
  # durations, which matters for the ramp chart and phase sequencing.
  # For Type 1 sectors the active ceiling equals the reference ceiling (paper-
  # derived, scenario-independent). For Type 2 sectors (electricity, water) we
  # cap against the headroom that remains in the active scenario *after* the
  # Type 1 sector ceilings are subtracted. Using the raw chunks_ceiling_kg_yr
  # is wrong for *_5elec scenarios: the total scenario ceiling can exceed the
  # electricity sector reference ceiling, leaving the pmin inoperative and
  # allowing electricity to draw on the 10% reference ceiling even in a 5%
  # scenario.
  type1_total_kg_yr    <- sector_ramps %>%
    filter(type == "direct_drive") %>%
    pull(reference_ceiling_kg_yr) %>%
    sum()
  type2_headroom_kg_yr <- max(0, chunks_ceiling_kg_yr - type1_total_kg_yr)

  sector_ramps <- sector_ramps %>%
    mutate(
      active_ceiling_kg_yr = if_else(
        type == "direct_drive",
        reference_ceiling_kg_yr,
        pmin(reference_ceiling_kg_yr, type2_headroom_kg_yr)
      ),
      ramp_months = active_ceiling_kg_yr / 12 / ramp_rate_kg_month
    )
  
  # --------------------------------------------------------------------------
  # Initialise state
  # --------------------------------------------------------------------------
  
  tool_state     <- setNames(tool_capacity$remaining_fleet_hrs, tool_capacity$tool_id)
  installed_base <- setNames(tool_capacity$installed_base_med,  tool_capacity$tool_id)
  
  # Strips: full scenario demand from month 1 (not ramp-limited)
  monthly_demand_strips  <- scenario$kg_yr_strips / 12
  chunks_ceiling_monthly <- chunks_ceiling_kg_yr  / 12
  
  stockpile_chunks <- 0
  stockpile_strips <- 0
  
  results <- vector("list", max_months)
  
  # --------------------------------------------------------------------------
  # Monthly loop
  # --------------------------------------------------------------------------
  
  for (month in seq_len(max_months)) {
    
    # ---- 1. Snapshot tool state (start of month) ---------------------------
    
    tool_state_som <- tool_state
    
    # ---- 2. Demand this month (chunks ramped, strips constant) -------------
    #
    # During the delay period, chunk demand = 0.
    # After the delay, sectors deploy sequentially in order of ramp steepness
    # (trucks first, then highest-ramp-rate sector next, etc.).
    # Each sector's demand ramps linearly from 0 to its ceiling over
    # ramp_months. The next sector begins immediately after.
    # Total chunk demand is the sum of fully-ramped prior sectors plus the
    # partial ramp of the active sector, capped at the scenario ceiling.

    months_since_delay <- max(0L, month - ramp_delay_months)

    # active_ramp_sector / ramp_progress: which sector is currently ramping and
    # how far along (0-1). "delay" during the initial delay period; "complete"
    # once all sectors are fully ramped.
    active_ramp_sector_val <- "delay"
    ramp_progress_val      <- 0

    monthly_demand_chunks <- if (months_since_delay == 0) {
      0
    } else {
      cumulative_kg_month <- 0
      months_remaining    <- months_since_delay
      found_active        <- FALSE

      for (i in seq_len(nrow(sector_ramps))) {
        sr <- sector_ramps[i, ]
        sector_ceiling_monthly <- sr$active_ceiling_kg_yr / 12

        if (months_remaining >= sr$ramp_months) {
          cumulative_kg_month <- cumulative_kg_month + sector_ceiling_monthly
          months_remaining    <- months_remaining - sr$ramp_months
        } else {
          fraction             <- months_remaining / sr$ramp_months
          cumulative_kg_month  <- cumulative_kg_month +
            sector_ceiling_monthly * fraction
          months_remaining     <- 0

          active_ramp_sector_val <- sr$sector
          ramp_progress_val      <- fraction
          found_active           <- TRUE
          break
        }
      }

      if (!found_active) {
        active_ramp_sector_val <- "complete"
        ramp_progress_val      <- 1
      }

      min(cumulative_kg_month, chunks_ceiling_monthly)
    }
    
    # ---- 3. Production targets ---------------------------------------------
    
    target_chunks <- monthly_demand_chunks * production_multiplier
    target_strips <- monthly_demand_strips  * production_multiplier
    
    # ---- 4. Initialise monthly accumulators --------------------------------
    
    produced_chunks <- 0
    produced_strips <- 0
    
    combo_states <- setNames(rep("idle", nrow(combos)), combos$global_combo_id)
    combo_kg     <- setNames(rep(0,      nrow(combos)), combos$global_combo_id)
    
    # ---- 5. Production loop (chunks then strips) ---------------------------
    
    for (output_type in c("chunks", "strips")) {
      
      target_remaining <- if (output_type == "chunks") target_chunks else target_strips
      
      if (target_remaining <= 0) next
      
      while (target_remaining > 0) {
        
        # Re-rank on current tool state after every combo run (Option B)
        ranked <- rank_combos(combos, tool_state, strategy) %>%
          filter(output_form == output_type)
        
        if (nrow(ranked) == 0) break
        
        combo <- ranked %>% slice(1)
        cid   <- combo$global_combo_id
        
        tool_ids_vec   <- str_split(combo$tool_ids,   "\\|")[[1]]
        step_tputs_vec <- str_split(combo$step_tputs, "\\|")[[1]] %>% as.numeric()
        
        # Fleet-scale throughput per step and overall bottleneck
        fleet_tputs   <- step_tputs_vec * installed_base[tool_ids_vec]
        fleet_btn_idx <- which.min(fleet_tputs)
        
        # Ideal fleet-hours per step to meet remaining target.
        # (target / fleet_tput) = per-unit hours; * installed_base = fleet hours.
        ideal_fleet_hrs <- (target_remaining / fleet_tputs) *
          installed_base[tool_ids_vec]
        
        # Per-step ceilings: min(300hr cap, remaining fleet hrs)
        step_ceilings <- pmin(
          hours_per_month * installed_base[tool_ids_vec],
          tool_state[tool_ids_vec]
        )
        
        # Most restrictive constraint ratio across all steps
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
        
        # Deplete each tool's fleet hours
        for (i in seq_along(tool_ids_vec)) {
          tid             <- tool_ids_vec[i]
          tool_state[tid] <- max(0, tool_state[tid] - actual_fleet_hrs[i])
        }
        
        if (output_type == "chunks") {
          produced_chunks <- produced_chunks + kg_this_combo
        } else {
          produced_strips <- produced_strips + kg_this_combo
        }
        
        target_remaining  <- target_remaining - kg_this_combo
        combo_states[cid] <- "contributing"
        combo_kg[cid]     <- combo_kg[cid] + kg_this_combo
        
      }  # end while
    }  # end for output_type
    
    # ---- 6. Mark dead combos (end-of-month tool state) ---------------------
    
    dead_mask <- combos %>%
      rowwise() %>%
      mutate(dead = {
        tids      <- str_split(tool_ids, "\\|")[[1]]
        remaining <- tool_state[tids]
        remaining[is.na(remaining)] <- 0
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
    stockpile_strips <- stockpile_strips  + produced_strips  -
      min(stockpile_strips  + produced_strips,  monthly_demand_strips)
    
    # ---- 8. Production sufficient? -----------------------------------------
    # True if carry-in stockpile + this month's production covers demand.
    
    production_sufficient <-
      (stockpile_chunks_som + produced_chunks >= monthly_demand_chunks) &&
      (stockpile_strips_som  + produced_strips  >= monthly_demand_strips)
    
    # ---- 9. Assemble audit row ---------------------------------------------
    
    results[[month]] <- bind_cols(
      tibble(
        month                 = month,
        scenario_id           = scenario_id,
        strategy              = strategy,
        kg_ceiling_chunks     = chunks_ceiling_monthly,   # scenario ceiling (constant)
        kg_target_chunks      = monthly_demand_chunks,    # ramped demand this month
        kg_target_strips      = monthly_demand_strips,
        kg_stockpiled_chunks  = stockpile_chunks_som,
        kg_stockpiled_strips  = stockpile_strips_som,
        kg_produced_chunks    = produced_chunks,
        kg_produced_strips    = produced_strips,
        production_sufficient = production_sufficient,
        n_dead_combos         = n_dead_combos,
        active_ramp_sector    = active_ramp_sector_val,   # sector currently ramping
        ramp_progress         = ramp_progress_val         # fraction 0-1 through that sector's ramp
      ),
      as_tibble(as.list(combo_states)) %>% rename_with(~ paste0("state_", .x)),
      as_tibble(as.list(combo_kg))     %>% rename_with(~ paste0("kg_",    .x)),
      as_tibble(as.list(tool_state_som)) %>% rename_with(~ paste0("remaining_hrs_", .x))
    )
    
  }  # end for month
  
  out <- bind_rows(results)
  # Attach resolved sector ramps (with sector_start and ramp_months for the
  # active scenario) so plot_results() can use them without re-deriving.
  attr(out, "sector_ramps") <- sector_ramps %>%
    mutate(sector_start = ramp_delay_months + cumsum(lag(ramp_months, default = 0)))
  out
}

# =============================================================================
# 7. PLOT RESULTS
# =============================================================================
# Two-panel chart: monthly production (bars) and cumulative stockpile (line).
# One panel for chunks, one for strips.
#
# Arguments:
#   result   tibble returned by simulate()
#   title    optional string — defaults to "scenario_id | strategy"

plot_results <- function(result, title = NULL, out_dir = ".",
                         data = NULL, production_multiplier = PRODUCTION_MULTIPLIER) {
  # Produces up to four PNGs per call:
  #
  #   <scenario>_<strategy>_chunks_stockpile.png   — production + stockpile panel
  #                                                   (only when production_multiplier > 1)
  #   <scenario>_<strategy>_strips_stockpile.png   — same, strips only if demand > 0
  #                                                   (only when production_multiplier > 1)
  #   <scenario>_<strategy>_production.png         — monthly production bars for
  #                                                   chunks and strips, with ramp-
  #                                                   phase colour bands
  #   <scenario>_<strategy>_ramp.png               — stacked sector demand chart
  #                                                   (requires data argument)
  #
  # Arguments:
  #   result                tibble returned by simulate()
  #   title                 optional string; defaults to "scenario_id | strategy"
  #   out_dir               directory for output PNGs
  #   data                  list from load_data(); required for the ramp chart
  #   production_multiplier passed through to control stockpile plot visibility;
  #                         should match the value used in simulate()

  scenario <- result$scenario_id[1]
  strategy <- result$strategy[1]

  if (is.null(title)) {
    title <- paste0(scenario, "  |  ", strategy)
  }

  # Resolved sector_ramps are attached by simulate() as an attribute.
  # Fall back to re-deriving if data is available, otherwise NULL.
  sector_ramps_resolved <- attr(result, "sector_ramps")
  if (is.null(sector_ramps_resolved) && !is.null(data)) {
    message("plot_results: sector_ramps attribute not found on result; re-deriving from data.")
    sr <- compute_sector_ramps(data$scenarios, data$params)
    active_ceiling <- data$scenarios %>%
      filter(scenario_id == scenario) %>% slice(1) %>% pull(kg_yr_chunks)
    type1_total_fb       <- sr %>% filter(type == "direct_drive") %>%
      pull(reference_ceiling_kg_yr) %>% sum()
    type2_headroom_fb    <- max(0, active_ceiling - type1_total_fb)
    sector_ramps_resolved <- sr %>%
      mutate(
        active_ceiling_kg_yr = if_else(
          type == "direct_drive",
          reference_ceiling_kg_yr,
          pmin(reference_ceiling_kg_yr, type2_headroom_fb)
        ),
        ramp_months  = active_ceiling_kg_yr / 12 / ramp_rate_kg_month,
        sector_start = RAMP_DELAY_MONTHS + cumsum(lag(ramp_months, default = 0))
      )
  }

  # ---------------------------------------------------------------------------
  # Helper: ramp band rectangles for use in production and stockpile plots
  # ---------------------------------------------------------------------------
  # Returns a tibble of xmin/xmax/fill for geom_rect(), one row per phase
  # (delay + each sector + post-ramp remainder). Returns NULL if sector_ramps
  # not available.

  make_ramp_bands <- function(max_month) {
    if (is.null(sector_ramps_resolved)) return(NULL)

    ramp_delay <- if (!is.null(attr(result, "sector_ramps"))) {
      # Recover delay as the sector_start of the first sector
      sector_ramps_resolved$sector_start[1]
    } else {
      RAMP_DELAY_MONTHS
    }

    sm <- SECTOR_META %>%
      left_join(
        sector_ramps_resolved %>% select(sector, sector_start, ramp_months),
        by = "sector"
      ) %>%
      filter(!is.na(sector_start))   # only sectors present in this scenario

    # Keep only sectors that appear in the simulation ordering
    sm <- sm %>%
      arrange(sector_start)

    # Build one band per sector (start to end of its ramp window)
    bands <- sm %>%
      transmute(
        xmin  = sector_start,
        xmax  = sector_start + ramp_months,
        fill  = fill_col,
        label = display_name
      )

    # Prepend the delay band
    delay_band <- tibble(
      xmin  = 0,
      xmax  = ramp_delay,
      fill  = "grey85",
      label = "Delay"
    )

    # Append a "complete" band for any remaining months
    last_end <- max(bands$xmax)
    complete_band <- if (last_end < max_month) {
      tibble(xmin = last_end, xmax = max_month + 0.5,
             fill = "grey95", label = "Complete")
    } else {
      tibble(xmin = double(0), xmax = double(0),
             fill = character(0), label = character(0))
    }

    bind_rows(delay_band, bands, complete_band)
  }

  # ---------------------------------------------------------------------------
  # Helper: stockpile + production panel (only emitted when multiplier > 1)
  # ---------------------------------------------------------------------------

  save_stockpile_panel <- function(type_label, produced, stockpile, demand) {

    if (!production_multiplier > 1)          return(NULL)
    if (all(produced == 0) && all(stockpile == 0)) return(NULL)

    months    <- result$month
    max_month <- max(months)
    bands     <- make_ramp_bands(max_month)

    mx_stock <- max(stockpile, na.rm = TRUE)
    mx_prod  <- max(c(produced, demand), na.rm = TRUE)
    sf <- if (mx_prod == 0 || !is.finite(mx_stock / mx_prod)) 1
          else mx_stock / mx_prod

    panel_data <- tibble(
      month           = months,
      stockpile       = stockpile,
      produced_scaled = produced * sf,
      demand_scaled   = demand   * sf
    )

    subtitle_type <- if (type_label == "chunks") "Chunks (gasification fuel)"
                     else                         "Strips (heating fuel)"

    p <- ggplot(panel_data, aes(x = month))

    # Ramp bands underneath everything
    if (!is.null(bands)) {
      p <- p + geom_rect(
        data    = bands,
        mapping = aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf, fill = I(fill)),
        inherit.aes = FALSE,
        alpha   = 0.25
      )
    }

    p <- p +
      geom_col(aes(y = produced_scaled),
               fill = "#90CAF9", alpha = 0.7, width = 0.8) +
      geom_line(aes(y = demand_scaled, colour = "Monthly demand"),
                linewidth = 0.8, linetype = "dashed") +
      geom_line(aes(y = stockpile, colour = "Stockpile"),
                linewidth = 1) +
      geom_point(aes(y = stockpile, colour = "Stockpile"), size = 1.2) +
      scale_colour_manual(
        name   = NULL,
        values = c("Stockpile" = "#0D47A1", "Monthly demand" = "#E65100")
      ) +
      scale_y_continuous(
        labels   = scales::label_scientific(),
        name     = "Stockpile (kg)",
        sec.axis = sec_axis(~ . / sf,
                            name   = "Monthly production / demand (kg)",
                            labels = scales::label_scientific())
      ) +
      labs(
        title    = paste0(title, " \u2014 ", subtitle_type, " stockpile"),
        subtitle = "Bars = production   |   Lines = stockpile (left) and demand (right)   |   Bands = ramp phase",
        x        = "Month"
      ) +
      theme_minimal(base_size = 12) +
      theme(
        plot.title         = element_text(face = "bold", size = 14),
        plot.subtitle      = element_text(colour = "grey40", size = 10),
        panel.grid.minor   = element_blank(),
        legend.position    = "bottom",
        axis.title.y.left  = element_text(colour = "#0D47A1"),
        axis.text.y.left   = element_text(colour = "#0D47A1"),
        axis.title.y.right = element_text(colour = "#444444"),
        axis.text.y.right  = element_text(colour = "#444444")
      )

    fname <- file.path(out_dir, paste0(scenario, "_", strategy,
                                       "_", type_label, "_stockpile.png"))
    ggsave(fname, p, width = 10, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }

  # ---------------------------------------------------------------------------
  # Helper: monthly production chart with ramp-phase colour bands
  # ---------------------------------------------------------------------------
  # Single chart showing chunks and strips production as bars side-by-side
  # (or stacked), with coloured background bands indicating the active ramp
  # phase. Strips are only included if there is non-zero strip demand.

  save_production_chart <- function() {

    FLATLINE_EXTRA_MONTHS <- 5L  # months to extend flat demand line past ramp end

    months    <- result$month
    max_month <- max(months)

    # ---- Determine truncation point ----------------------------------------
    # If production ever fails to meet demand, truncate the chart at:
    #   end of all ramps + FLATLINE_EXTRA_MONTHS
    # so the reader sees the failure and a short flatline but not a long empty tail.
    first_fail <- if (any(!result$production_sufficient)) {
      min(result$month[!result$production_sufficient])
    } else {
      NULL
    }

    # Last month at which any sector is still ramping (active_ramp_sector not
    # "complete" or "delay"). Falls back to max_month if column absent.
    ramp_end_month <- if ("active_ramp_sector" %in% names(result)) {
      ramping_months <- result$month[
        !result$active_ramp_sector %in% c("delay", "complete")
      ]
      if (length(ramping_months) > 0) max(ramping_months) else max_month
    } else {
      max_month
    }

    plot_end <- if (!is.null(first_fail)) {
      min(max_month, ramp_end_month + FLATLINE_EXTRA_MONTHS)
    } else {
      max_month
    }

    # Subset result to plot window
    result_plot <- result %>% filter(month <= plot_end)
    months_plot <- result_plot$month

    bands <- make_ramp_bands(plot_end)

    has_strips <- any(result$kg_produced_strips > 0) ||
                  any(result$kg_target_strips   > 0)

    prod_data <- tibble(month = months_plot) %>%
      mutate(Chunks = result_plot$kg_produced_chunks)

    if (has_strips) {
      prod_data <- prod_data %>% mutate(Strips = result_plot$kg_produced_strips)
    }

    prod_long <- prod_data %>%
      tidyr::pivot_longer(-month, names_to = "type", values_to = "kg_produced")

    type_colours <- c(Chunks = "#1565C0", Strips = "#BF360C")

    p <- ggplot(prod_long, aes(x = month))

    # Ramp bands behind bars
    if (!is.null(bands)) {
      p <- p + geom_rect(
        data    = bands,
        mapping = aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf,
                      fill = I(fill)),
        inherit.aes = FALSE,
        alpha   = 0.30
      )
    }

    p <- p +
      geom_col(
        aes(y = kg_produced, fill = type),
        position = "dodge",
        width    = 0.8,
        alpha    = 0.85
      ) +
      scale_fill_manual(values = type_colours, name = NULL)

    # ---- Failure annotation ------------------------------------------------
    # From the first failure month through ramp_end + flatline, draw a dashed
    # horizontal line at the demand level that was unmet. One line per output
    # type (chunks if chunks failed, strips if strips failed).
    if (!is.null(first_fail)) {

      fail_row <- result %>% filter(month == first_fail) %>% slice(1)

      # Chunks failure line: only if chunks demand was unmet at first_fail
      chunks_unmet <- (fail_row$kg_stockpiled_chunks + fail_row$kg_produced_chunks) <
                       fail_row$kg_target_chunks
      if (chunks_unmet && fail_row$kg_target_chunks > 0) {
        demand_level_chunks <- fail_row$kg_target_chunks
        fail_line_chunks <- tibble(
          x    = first_fail,
          xend = ramp_end_month + FLATLINE_EXTRA_MONTHS,
          y    = demand_level_chunks
        )
        p <- p + geom_segment(
          data        = fail_line_chunks,
          mapping     = aes(x = x, xend = xend, y = y, yend = y),
          inherit.aes = FALSE,
          colour      = "#1565C0",
          linewidth   = 0.8,
          linetype    = "dashed"
        )
      }

      # Strips failure line: only if strips demand was unmet at first_fail
      if (has_strips) {
        strips_unmet <- (fail_row$kg_stockpiled_strips + fail_row$kg_produced_strips) <
                         fail_row$kg_target_strips
        if (strips_unmet && fail_row$kg_target_strips > 0) {
          demand_level_strips <- fail_row$kg_target_strips
          fail_line_strips <- tibble(
            x    = first_fail,
            xend = ramp_end_month + FLATLINE_EXTRA_MONTHS,
            y    = demand_level_strips
          )
          p <- p + geom_segment(
            data        = fail_line_strips,
            mapping     = aes(x = x, xend = xend, y = y, yend = y),
            inherit.aes = FALSE,
            colour      = "#BF360C",
            linewidth   = 0.8,
            linetype    = "dashed"
          )
        }
      }
    }

    p <- p +
      scale_x_continuous(breaks = seq(0, plot_end, by = 6), expand = c(0, 0)) +
      scale_y_continuous(
        labels = scales::label_scientific(),
        expand = expansion(mult = c(0, 0.08))
      ) +
      labs(
        title    = paste0(title, " \u2014 Monthly production"),
        subtitle = {
          band_note <- if (!is.null(bands))
            "Coloured bands = active ramp phase   |   "
          else ""
          fail_note <- if (!is.null(first_fail))
            paste0("Dashed line = unmet demand from month ", first_fail, "   |   ")
          else ""
          paste0(band_note, fail_note, "Bars = monthly production (kg)")
        },
        x = "Month",
        y = "Production (kg / month)"
      ) +
      theme_minimal(base_size = 12) +
      theme(
        plot.title       = element_text(face = "bold", size = 14),
        plot.subtitle    = element_text(colour = "grey40", size = 10),
        panel.grid.minor = element_blank(),
        legend.position  = "bottom"
      )

    # Add phase labels along the top if bands available
    if (!is.null(bands)) {
      band_labels <- bands %>%
        filter(label != "Complete") %>%
        mutate(mid = pmin((xmin + xmax) / 2, plot_end))

      p <- p + geom_text(
        data        = band_labels,
        mapping     = aes(x = mid, y = Inf, label = label),
        inherit.aes = FALSE,
        vjust       = 1.4,
        hjust       = 0.5,
        size        = 3,
        colour      = "grey30",
        fontface    = "bold"
      )
    }

    fname <- file.path(out_dir, paste0(scenario, "_", strategy, "_production.png"))
    ggsave(fname, p, width = 11, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }

  # ---------------------------------------------------------------------------
  # Helper: demand ramp chart (stacked sector areas)
  # ---------------------------------------------------------------------------

  save_ramp_chart <- function() {

    if (is.null(sector_ramps_resolved)) {
      warning("plot_results: sector_ramps not available — skipping ramp chart. ",
              "Pass data = dat or use a result produced by simulate().")
      return(NULL)
    }

    max_month  <- max(result$month)
    months_seq <- seq_len(max_month)

    ramp_delay <- sector_ramps_resolved$sector_start[1]

    # Only plot sectors that are actually active in this scenario
    # (active_ceiling_kg_yr == 0 means the scenario has no demand for that sector).
    active_ramps <- sector_ramps_resolved %>%
      filter(active_ceiling_kg_yr > 0)

    if (nrow(active_ramps) == 0) {
      message("plot_results: no active sectors with demand > 0 — skipping ramp chart.")
      return(NULL)
    }

    ramp_long <- active_ramps %>%
      left_join(SECTOR_META, by = "sector") %>%
      crossing(month = months_seq) %>%
      mutate(
        months_into_sector = pmax(0, month - sector_start),
        demand_kg_month    = pmin(
          active_ceiling_kg_yr / 12,
          (active_ceiling_kg_yr / 12) * months_into_sector / ramp_months
        ),
        sector       = factor(sector,       levels = active_ramps$sector),
        display_name = factor(display_name,
                              levels = SECTOR_META$display_name[
                                match(active_ramps$sector, SECTOR_META$sector)
                              ])
      )

    total_demand <- ramp_long %>%
      group_by(month) %>%
      summarise(total_kg_month = sum(demand_kg_month), .groups = "drop")

    phase_starts <- active_ramps %>%
      left_join(SECTOR_META, by = "sector")

    fill_vals <- setNames(SECTOR_META$fill_col, SECTOR_META$display_name)
    col_vals  <- setNames(SECTOR_META$line_col, SECTOR_META$display_name)

    p <- ggplot() +
      geom_area(
        data    = ramp_long,
        mapping = aes(x = month, y = demand_kg_month,
                      fill = display_name, colour = display_name),
        position  = "stack",
        alpha     = 0.55,
        linewidth = 0.4
      ) +
      geom_line(
        data    = total_demand,
        mapping = aes(x = month, y = total_kg_month),
        colour    = "grey20",
        linewidth = 1
      ) +
      geom_vline(
        data    = phase_starts,
        mapping = aes(xintercept = sector_start, colour = display_name),
        linetype  = "dashed",
        linewidth = 0.6,
        alpha     = 0.8
      ) +
      geom_text(
        data    = phase_starts,
        mapping = aes(x     = sector_start + ramp_months / 2,
                      y     = Inf,
                      label = display_name,
                      colour = display_name),
        vjust       = 1.4,
        hjust       = 0.5,
        size        = 3.2,
        fontface    = "bold",
        show.legend = FALSE
      ) +
      annotate("rect",
               xmin = 0, xmax = ramp_delay, ymin = -Inf, ymax = Inf,
               fill = "grey80", alpha = 0.25) +
      annotate("text",
               x = ramp_delay / 2, y = Inf,
               label = "Delay", vjust = 1.4, hjust = 0.5,
               size = 3, colour = "grey50") +
      scale_fill_manual(values = fill_vals, name = NULL) +
      scale_colour_manual(values = col_vals, name = NULL) +
      scale_x_continuous(breaks = seq(0, max_month, by = 6), expand = c(0, 0)) +
      scale_y_continuous(
        labels = scales::label_scientific(),
        expand = expansion(mult = c(0, 0.12))
      ) +
      labs(
        title    = paste0(title, " \u2014 Chunk demand ramp by sector"),
        subtitle = paste0(
          "Stacked areas = per-sector demand   |   Bold line = total   |   ",
          "Dashed verticals = phase starts\n",
          "\u26a0 elec_water_duty_cycle = 0.75 is a placeholder"
        ),
        x = "Month",
        y = "Chunk demand (kg / month)"
      ) +
      guides(colour = "none") +
      theme_minimal(base_size = 12) +
      theme(
        plot.title       = element_text(face = "bold", size = 14),
        plot.subtitle    = element_text(colour = "grey40", size = 9),
        panel.grid.minor = element_blank(),
        legend.position  = "bottom"
      )

    fname <- file.path(out_dir, paste0(scenario, "_", strategy, "_ramp.png"))
    ggsave(fname, p, width = 11, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }

  # ---------------------------------------------------------------------------
  # Run all panels
  # ---------------------------------------------------------------------------

  paths <- list(
    save_stockpile_panel("chunks",
                         result$kg_produced_chunks,
                         result$kg_stockpiled_chunks,
                         result$kg_target_chunks),
    save_stockpile_panel("strips",
                         result$kg_produced_strips,
                         result$kg_stockpiled_strips,
                         result$kg_target_strips),
    save_production_chart(),
    save_ramp_chart()
  )

  invisible(Filter(Negate(is.null), paths))
}


# =============================================================================
# EXAMPLES — uncomment or copy to a separate run.R to execute
# =============================================================================
# These calls are wrapped in if (FALSE) so sourcing this file is always safe.
#
# if (FALSE) {
#
#   dat <- load_data()   # reads CSVs from DATA_DIR
#
#   # Single run
#   results <- simulate("food_water_heat", "throughput_first", dat)
#   # Plot and save PNGs to working directory
#   plot_results(results, data = dat)  # pass data for the ramp chart (fallback only;
#                                      # sector_ramps is also stored as an attribute)
#
#   # Save to a specific folder
#   plot_results(results, data = dat, out_dir = "plots")
#
#   # With production multiplier > 1: also emits stockpile panels
#   results2 <- simulate("food_water_heat", "throughput_first", dat,
#                        production_multiplier = 1.1)
#   plot_results(results2, production_multiplier = 1.1)
#
#   # Override ramp parameters
#   results3 <- simulate("food_water_heat", "throughput_first", dat,
#                        ramp_delay_months  = 0,
#                        transport_scenario = "food_transport_only")
#
#   # Save audit tibble
#   write.csv(results, "woodgas_results.csv", row.names = FALSE)
#
# }