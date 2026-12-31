# =============================================================================
# Paper figures — the manuscript's model figures, numbered, in figures/
# =============================================================================
# Regenerates every figure in the paper that comes from the model, as PNG
# (FIG_DPI, 300 dpi) and PDF, named by figure number:
#   fig08_sawdust_geometry   Figure 8, the bucking example of the sawdust method
#   fig09_demand_ramp        Figure 9, S04 chunk demand by sector, with tool fuel
#   fig10_scenario_demand    Figure 10, chunk demand per scenario, dashed after
#                            the first shortfall
#   fig11_component_wear     Figure 11, remaining life of each component, S04
#   fig12_operators          Figure 12, operators (FTE) per month, S04
# Figures 1-7 are photographs and the methods diagram, not model output.
# Reference strategy throughout (chain_preserving_labour_first). Six simulate()
# runs, about a minute. Run from the repo root:
#   Rscript paper_figures.R
# =============================================================================

suppressMessages({
  source("wood_gasification_model_0721.R")
  source("labour_hours_model.R")
  source("wear_sensitivity_model.R")
})

dat      <- load_data()
strategy <- "chain_preserving_labour_first"
out      <- "figures"
tmp      <- file.path(out, "tmp")
dir.create(tmp, recursive = TRUE, showWarnings = FALSE)

# Copy a chart's PNG and PDF from tmp/ to figures/ under its figure name.
save_figure <- function(stem, name) {
  for (ext in c(".png", ".pdf")) {
    from <- file.path(tmp, paste0(stem, ext))
    if (!file.exists(from)) stop("missing ", from)
    if (!file.copy(from, file.path(out, paste0(name, ext)), overwrite = TRUE)) stop("couldn't copy ", from)
  }
  message("Figure: ", file.path(out, name))
}

food <- c(trucks = "food_transport", farm_gate = "farm_gate")
s04  <- c(food, electricity = "electricity_5", water = "water", heat = "heat")
r    <- simulate(s04, strategy, dat)

# Figure 8: drawn by its own script
local({
  source("sawdust_geometry_figure.R", local = TRUE)   # brings its own save_figure()
  save_figure(file.path(tmp, "sawdust_geometry"))
})
save_figure("sawdust_geometry", "fig08_sawdust_geometry")

# Figure 9: S04 demand ramp by sector, tool fuel on top
plot_results(r, out_dir = tmp)
save_figure(paste0(run_file_label(r$run_label[1]), "_", strategy, "_ramp"), "fig09_demand_ramp")

# Figure 10: chunk demand per scenario, dashed from the last month met
ladder <- list(
  "S01: food production & transport" = food,
  "S02: S01 + heating"               = c(food, heat = "heat"),
  "S03: S02 + water treatment"       = c(food, water = "water", heat = "heat"),
  "S04: S03 + 5% electricity"        = s04,
  "S05: S03 + 10% electricity"       = c(food, electricity = "electricity_10", water = "water", heat = "heat"))
shortfall <- vapply(ladder, function(s) {
  x <- if (identical(s, s04)) r else simulate(s, strategy, dat)
  if (any(!x$production_sufficient)) min(x$month[!x$production_sufficient]) else NA_real_
}, numeric(1))
print(shortfall)
plot_scenario_demand(scenario_demand_over_time(ladder, dat), "chunks", out_dir = tmp,
                     first_shortfall = shortfall)
save_figure("scenario_demand_chunks", "fig10_scenario_demand")

# Figure 11: component wear, S04
plot_component_wear(compute_component_wear_over_time(r, dat), out_dir = tmp)
save_figure("component_wear", "fig11_component_wear")

# Figure 12: operators per month, S04
plot_hours_over_time(compute_effective_hours_over_time(r, dat), out_dir = tmp)
save_figure("effective_hours_monthly", "fig12_operators")

unlink(tmp, recursive = TRUE)
