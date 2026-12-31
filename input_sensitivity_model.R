# =============================================================================
# Input sensitivity — how the headline results move with the uncertain inputs
# =============================================================================
# Requires wood_gasification_model_0721.R, labour_hours_model.R
# (compute_effective_hours_over_time()) and wear_sensitivity_model.R
# (scale_component_life()). Reruns simulate() for S03, S04 and S05 with one
# input changed at a time, and records the two headline results: the first
# month demand can't be met and the peak labour force while it is met.
#
#   elec_efficiency   wood-to-electricity efficiency (P028, 0.10). It enters in
#                     three places, all scaled here:
#                     - electricity and water demand: the workbook converts
#                       their kWh to wood at 1 / (LHV x eta), so their
#                       Scenarios rows scale by 0.10 / eta;
#                     - electric and battery tools' wood use, also 1 / eta, so
#                       their EROI scales by eta / 0.10;
#                     - the electrical ramp (compute_sector_ramps() reads
#                       params["elec_efficiency"]). The gasifier build-out in
#                       kW is fixed, so the ramp takes the same months while
#                       each month needs more wood.
#   duty_cycle        elec_water_duty_cycle (P056, 0.75): the electrical ramp only.
#   hours_pool        every component's pool of hours, scaled through its service
#                     life (scale_component_life()). A pool is units x life, so
#                     this also stands for the spare stock: no owner spare chains
#                     would leave 46% of the chain pool, double would give 154%.
#
# Usage (from the repo root; about 3 minutes on 4 cores):
#   Rscript input_sensitivity_model.R
# Writes input_sensitivity.csv: one row per (input, value, scenario).
# =============================================================================

ELEC_EFF_BASE    <- 0.10
ELEC_SECTOR_ROWS <- c("water", "electricity_5", "electricity_10")

set_elec_efficiency <- function(data, eta) {
  k <- ELEC_EFF_BASE / eta
  r <- data$scenarios$scenario_id %in% ELEC_SECTOR_ROWS
  data$scenarios$kg_yr_chunks[r] <- data$scenarios$kg_yr_chunks[r] * k
  elec_tools <- unique(data$tools$tool_id[data$tools$energy_type == "Electricity"])
  p <- data$pathways$tool_id %in% elec_tools
  data$pathways$eroi[p] <- data$pathways$eroi[p] / k
  data$params["elec_efficiency"] <- eta
  data
}

set_duty_cycle <- function(data, duty) {
  data$params["elec_water_duty_cycle"] <- duty
  data
}

# Functions by name: scale_component_life() is defined in
# wear_sensitivity_model.R, which may be sourced after this file.
SENSITIVITY_CASES <- list(
  elec_efficiency = list(fn = "set_elec_efficiency",  values = c(0.05, 0.075, 0.125, 0.15)),
  duty_cycle      = list(fn = "set_duty_cycle",       values = c(0.50, 0.60, 0.90, 1.00)),
  hours_pool      = list(fn = "scale_component_life", values = c(0.5, 0.75, 1.5, 2)))

sensitivity_scenarios <- function() {
  food <- c(trucks = "food_transport", farm_gate = "farm_gate")
  list(S03 = c(food, water = "water", heat = "heat"),
       S04 = c(food, electricity = "electricity_5",  water = "water", heat = "heat"),
       S05 = c(food, electricity = "electricity_10", water = "water", heat = "heat"))
}

# One run: first shortfall (NA = never within max_months), peak operators (FTE,
# summed over chunks and strips) over the months demand is met and the month
# of that peak, and peak chunk demand (final, Mt/month) and its month.
sensitivity_run <- function(job, data, strategy) {
  d <- if (is.na(job$input)) data else match.fun(SENSITIVITY_CASES[[job$input]]$fn)(data, job$value)
  r <- suppressMessages(simulate(sensitivity_scenarios()[[job$scenario]], strategy, d))
  fail  <- r$month[!r$production_sufficient]
  first <- if (length(fail)) min(fail) else NA_integer_
  fte <- compute_effective_hours_over_time(r, d) %>%
    group_by(month) %>% summarise(fte = sum(total_operator_fte), .groups = "drop") %>%
    filter(month < if (is.na(first)) Inf else first)
  pk <- max(r$kg_target_chunks)
  tibble(input = if (is.na(job$input)) "base" else job$input,
         value = if (is.na(job$input)) NA_real_ else job$value,
         scenario = job$scenario,
         first_shortfall = first,
         peak_fte_M = max(fte$fte) / 1e6,
         peak_fte_month = fte$month[which.max(fte$fte)],
         peak_chunks_Mt_month = pk / 1e9,
         peak_month = min(r$month[r$kg_target_chunks >= pk * (1 - 1e-9)]))
}

source_sensitivity_deps <- function() {
  suppressMessages(suppressWarnings({
    source("wood_gasification_model_0721.R")
    source("labour_hours_model.R")
    source("wear_sensitivity_model.R")
  }))
}

run_input_sensitivity <- function(data, strategy = "chain_preserving_labour_first", cores = 4) {
  jobs <- c(lapply(names(sensitivity_scenarios()), function(s) list(input = NA, value = NA, scenario = s)),
            unlist(lapply(names(SENSITIVITY_CASES), function(i)
              unlist(lapply(SENSITIVITY_CASES[[i]]$values, function(v)
                lapply(names(sensitivity_scenarios()), function(s) list(input = i, value = v, scenario = s))),
                recursive = FALSE)), recursive = FALSE))
  cl <- parallel::makeCluster(cores)
  on.exit(parallel::stopCluster(cl))
  parallel::clusterCall(cl, function(dir) {
    setwd(dir)
    source("input_sensitivity_model.R")
    source_sensitivity_deps()
    NULL
  }, getwd())
  out <- bind_rows(parallel::parLapplyLB(cl, jobs, sensitivity_run, data = data, strategy = strategy))
  base <- out %>% filter(input == "base") %>%
    select(scenario, base_shortfall = first_shortfall, base_fte_M = peak_fte_M)
  out %>% left_join(base, by = "scenario") %>%
    mutate(change_months = first_shortfall - base_shortfall,
           change_fte_pct = 100 * (peak_fte_M / base_fte_M - 1))
}

if (sys.nframe() == 0) {
  source_sensitivity_deps()
  dat  <- suppressWarnings(load_data())
  sens <- run_input_sensitivity(dat)
  write.csv(sens, "input_sensitivity.csv", row.names = FALSE)
  print(as.data.frame(sens %>%
                        select(input, value, scenario, first_shortfall, change_months, peak_fte_M,
                               peak_fte_month, change_fte_pct, peak_chunks_Mt_month, peak_month) %>%
                        mutate(across(c(peak_fte_M, change_fte_pct, peak_chunks_Mt_month), ~ round(.x, 1)))),
        row.names = FALSE)
}
