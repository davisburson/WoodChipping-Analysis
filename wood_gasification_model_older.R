# =============================================================================
# Wood Gasification Feasibility Model
# =============================================================================
# Estimates how long tool stocks can meet wood energy demand under a global
# catastrophe scenario, across multiple production pathways and strategies.
#
# USAGE:
#   source("wood_gasification_model.R")
#   data   <- load_data()
#   result <- simulate("food_only", "throughput_first", data)
#   plot_results(result)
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
PRODUCTION_MULTIPLIER <- 1.00000001            # monthly target = demand x this
STRATEGY              <- "throughput_first"
# Options: "throughput_first" | "longevity_first" | "proportional"

# ---------------------------------------------------------------------------
# Demand ramp parameters (chunks only — strips are not ramp-limited)
#
# Rationale: gasifier capacity must be built before wood chunks can be
# consumed. Demand therefore starts at zero and ramps linearly to the
# scenario ceiling. Parameters are grounded in Nelson et al. (2024):
#
#   RAMP_DELAY_MONTHS  — months before any chunk demand begins.
#                        Paper: ~60 days (~2 months) for design dissemination.
#
#   TRANSPORT_SCENARIO — scenario_id whose kg_yr_chunks ceiling represents
#                        food-transport-only demand (the first deployment
#                        phase: trucks). This fixes the ramp rate:
#                        ramp_rate_kg_month = transport_ceiling / 46 days
#                        * 30 days/month  (paper: trucks fully converted by
#                        day 106, i.e. 46 days after the delay ends).
#                        All subsequent demand tiers climb at this same rate.
#
# The ramp rate is computed once inside simulate() from TRANSPORT_SCENARIO
# and applies uniformly until the active scenario ceiling is reached.
# ---------------------------------------------------------------------------

RAMP_DELAY_MONTHS  <- 2             # ~60 days before any chunk demand
TRANSPORT_SCENARIO <- "food_transport_only"  # scenario defining ramp rate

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
# 2. BUILD TOOL CAPACITY  (internal — called by simulate())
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
# 3. BUILD COMBOS  (internal — called by simulate())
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
# 4. RANK COMBOS  (internal — called each combo selection within simulate())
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
# 5. SIMULATE  (main entry point)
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
#                         scenario_id whose chunk ceiling defines the ramp rate;
#                         must exist in data$scenarios
#
# Demand ramp (chunks only):
#   Months 1..ramp_delay_months        : chunk demand = 0
#   Months ramp_delay_months+1 onward  : chunk demand increases by
#                                        ramp_rate_kg_month each month,
#                                        capped at the scenario ceiling.
#   ramp_rate_kg_month = transport_ceiling_kg_yr / 12 / 1.533
#     (1.533 months = 46 days, the truck conversion window from Nelson 2024)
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
                     transport_scenario    = TRANSPORT_SCENARIO) {
  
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
  # Ramp rate is anchored to the transport_scenario ceiling divided by the
  # truck conversion window (46 days = 1.533 months, Nelson et al. 2024).
  # All demand above that baseline climbs at the same rate.
  # --------------------------------------------------------------------------
  
  transport_scen <- data$scenarios %>%
    filter(scenario_id == !!transport_scenario) %>%
    slice(1)
  
  if (nrow(transport_scen) == 0)
    stop("transport_scenario '", transport_scenario,
         "' not found in data$scenarios. ",
         "Add a 'food_transport_only' row to the scenarios CSV, or set ",
         "transport_scenario to a valid scenario_id.")
  
  chunks_ceiling_kg_yr  <- scenario$kg_yr_chunks
  transport_ceiling_monthly <- transport_scen$kg_yr_chunks / 12
  
  # Ramp rate: transport ceiling reached in 46 days (1.533 months)
  ramp_rate_kg_month <- transport_ceiling_monthly / (46 / 30)
  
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
    # Chunk demand is zero during the delay period, then climbs by
    # ramp_rate_kg_month each month until it hits the scenario ceiling.
    # The production target is demand * production_multiplier, so the
    # model still builds a buffer above current demand as the ramp climbs.
    
    months_into_ramp  <- max(0L, month - ramp_delay_months)
    monthly_demand_chunks <- min(
      chunks_ceiling_monthly,
      ramp_rate_kg_month * months_into_ramp
    )
    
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
        n_dead_combos         = n_dead_combos
      ),
      as_tibble(as.list(combo_states)) %>% rename_with(~ paste0("state_", .x)),
      as_tibble(as.list(combo_kg))     %>% rename_with(~ paste0("kg_",    .x)),
      as_tibble(as.list(tool_state_som)) %>% rename_with(~ paste0("remaining_hrs_", .x))
    )
    
  }  # end for month
  
  bind_rows(results)
}

# =============================================================================
# 6. PLOT RESULTS
# =============================================================================
# Two-panel chart: monthly production (bars) and cumulative stockpile (line).
# One panel for chunks, one for strips.
#
# Arguments:
#   result   tibble returned by simulate()
#   title    optional string — defaults to "scenario_id | strategy"

plot_results <- function(result, title = NULL, out_dir = ".") {
  # Produces one PNG per active output type (chunks, strips).
  # Files are written to out_dir:
  #   <scenario_id>_<strategy>_chunks.png
  #   <scenario_id>_<strategy>_strips.png  (only if strip demand > 0)
  #
  # Returns the file paths invisibly.
  
  scenario <- result$scenario_id[1]
  strategy <- result$strategy[1]
  
  if (is.null(title)) {
    title <- paste0(scenario, "  |  ", strategy)
  }
  
  # Helper: build and save one panel for a given output type.
  # type_label : "chunks" or "strips"
  # produced   : numeric vector (monthly production, kg)
  # stockpile  : numeric vector (start-of-month stockpile, kg)
  # demand     : numeric vector (monthly demand, kg)
  # Returns file path or NULL if nothing to plot.
  
  save_panel <- function(type_label, produced, stockpile, demand) {
    
    if (all(produced == 0) && all(stockpile == 0)) return(NULL)
    
    months <- result$month
    
    # Scale factor: map production/demand onto the stockpile axis.
    # sec_axis divides by sf so the right axis labels show true kg.
    mx_stock <- max(stockpile, na.rm = TRUE)
    mx_prod  <- max(c(produced, demand), na.rm = TRUE)
    sf <- if (mx_prod == 0 || !is.finite(mx_stock / mx_prod)) 1
    else mx_stock / mx_prod
    
    panel_data <- tibble(
      month            = months,
      stockpile        = stockpile,
      produced_scaled  = produced * sf,
      demand_scaled    = demand   * sf
    )
    
    subtitle_type <- if (type_label == "chunks") "Chunks (gasification fuel)"
    else                         "Strips (heating fuel)"
    
    p <- ggplot(panel_data, aes(x = month)) +
      geom_col(aes(y = produced_scaled),
               fill = "#90CAF9", alpha = 0.6, width = 0.8) +
      geom_line(aes(y = demand_scaled, colour = "Monthly demand"),
                linewidth = 0.8, linetype = "dashed") +
      geom_line(aes(y = stockpile, colour = "Stockpile"),
                linewidth = 1) +
      geom_point(aes(y = stockpile, colour = "Stockpile"),
                 size = 1.2) +
      scale_colour_manual(
        name   = NULL,
        values = c("Stockpile" = "#0D47A1", "Monthly demand" = "#E65100")
      ) +
      scale_y_continuous(
        labels   = scales::label_scientific(),
        name     = "Stockpile (kg)",
        sec.axis = sec_axis(
          ~ . / sf,
          name   = "Monthly production / demand (kg)",
          labels = scales::label_scientific()
        )
      ) +
      labs(
        title    = paste0(title, " — ", subtitle_type),
        subtitle = "Bars = monthly production   |   Lines = stockpile (left axis) and demand (right axis)",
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
    
    fname <- file.path(
      out_dir,
      paste0(scenario, "_", strategy, "_", type_label, ".png")
    )
    ggsave(fname, p, width = 10, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }
  
  paths <- list(
    save_panel("chunks",
               result$kg_produced_chunks,
               result$kg_stockpiled_chunks,
               result$kg_target_chunks),
    save_panel("strips",
               result$kg_produced_strips,
               result$kg_stockpiled_strips,
               result$kg_target_strips)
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
#   data <- load_data()   # reads CSVs from DATA_DIR
#
#   # Single run
#   results <- simulate("food_water_heat", "throughput_first", data)
#   # Plot and save PNGs to working directory
#   plot_results(results)
#
#   # Save to a specific folder
#   plot_results(results, out_dir = "plots")
#
#   # Override ramp parameters
#   results <- simulate("food_water_heat", "throughput_first", data,
#                       ramp_delay_months  = 0,
#                       transport_scenario = "food_transport_only")
#
#   # Save audit tibble
#   write.csv(results, "woodgas_results.csv", row.names = FALSE)
#
# }