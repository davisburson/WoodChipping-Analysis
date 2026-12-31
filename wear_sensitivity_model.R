# =============================================================================
# Component Wear & Life-Sensitivity Model — companion to wood_gasification_model_0721.R
# =============================================================================
# Four questions this script answers, all driven off data the primary model
# already computes (or can compute with a scaled copy of the Tools CSV):
#
#   1. How do individual wearable components (not just each tool's binding
#      component) deplete over the course of a simulate() run, and how does
#      that cascade into combos/pathways going dead?
#   2. How sensitive is "how long the tool stock lasts" (first month
#      production_sufficient == FALSE) to the component_life_hrs estimates
#      in the Tools CSV, which are estimates rather than measured values?
#   3. Is any tool's monthly fleet-hours cap actually being respected? A
#      validation check on simulate()'s hours_used_<tool_id> columns against
#      its capacity_hrs_<tool_id> columns (hours_per_month x active units x
#      battery duty), not a wear/sensitivity question, but it lives here since
#      it reads the same simulate() output.
#   4. With fleet attrition (simulate(attrition = TRUE), the default), how
#      fast does each tool's fleet shrink, and how do runs compare side by
#      side (e.g. attrition vs. constant fleets, or stripping
#      idle tools allowed vs. not)?
#
# DEPENDS ON: wood_gasification_model_0721.R must be sourced first (uses its
# build_combos(), simulate(), HOURS_PER_MONTH, MAX_MONTHS, OKABE_ITO,
# theme_chart(), scenario_subtitle(), ramp_complete_month()). simulate()
# pools components that are shared physical stock across multiple tool_ids
# (e.g. "chain" fits every chainsaw type).
#
# All charts here follow the shared style defined in the primary script's
# "SHARED PLOTTING HELPERS" section: colourblind-safe palette, no chart
# titles, a small subtitle naming only the sectors/strategy shown, no
# legends (lines are labelled directly instead, with leader lines used only
# when a plain label would overlap something), and axes truncated a few
# months past peak demand rather than running the full horizon.
#
# STRUCTURE
#   1. compute_component_wear_over_time()  -- per-(tool,component) remaining
#                                              life per month, read straight
#                                              from simulate()'s pool columns
#   2. plot_component_wear()
#   3. summarise_combo_survival()          -- surviving combo counts per
#                                              pathway per month
#   4. plot_combo_survival()
#   5. scale_component_life()              -- returns a multiplier-scaled
#                                              copy of load_data() output
#   6. run_life_sensitivity_sweep()        -- reruns simulate() across a
#                                              range of life multipliers
#   7. plot_life_sensitivity_sweep()
#   8. summarise_tool_hours_monthly()      -- per-(pathway,tool) monthly
#                                              fleet-hours used vs. capacity,
#                                              straight from simulate()'s
#                                              hours_used_<tool_id> columns
#   9. scale_spares()                      -- returns a copy of load_data()
#                                              output with spare stocks scaled
#  10. plot_fleet_attrition()              -- active units per tool over time
#  11. compare_runs()                      -- one-row-per-run summary table
#
# The sweep and comparison helpers pass any extra arguments (attrition,
# cannibalize, n_bins, ...) straight through to simulate(). compare_runs()
# also uses compute_effective_hours_over_time() from labour_hours_model.R
# when that script is sourced, adding the labour columns.
#
# USAGE
#   source("wood_gasification_model_0721.R")
#   source("wear_sensitivity_model.R")
#   dat <- load_data()
#
#   result <- simulate(
#     sectors  = c(trucks = "food_transport", farm_gate = "farm_gate",
#                  electricity = "electricity_5", water = "water", heat = "heat"),
#     strategy = "labour_hours_first",
#     data     = dat
#   )
#
#   wear_df <- compute_component_wear_over_time(result, dat)
#   plot_component_wear(wear_df)
#
#   survival_df <- summarise_combo_survival(result, dat)
#   plot_combo_survival(survival_df)
#
#   sweep_df <- run_life_sensitivity_sweep(
#     data     = dat,
#     sectors  = c(trucks = "food_transport", farm_gate = "farm_gate",
#                  electricity = "electricity_5", water = "water", heat = "heat"),
#     strategy = "labour_hours_first"
#   )
#   plot_life_sensitivity_sweep(sweep_df)
# =============================================================================

library(tidyverse)
library(ggrepel)

# OKABE_ITO, theme_chart(), scenario_subtitle(), and ramp_complete_month()
# all come from wood_gasification_model_0721.R's "SHARED PLOTTING HELPERS"
# section -- not redefined here so every chart in the project stays in sync.

# =============================================================================
# 1. COMPONENT WEAR OVER TIME
# =============================================================================
# simulate() tracks remaining hours for every unique *component pool*
# directly (remaining_hrs_pool_<component> columns -- see
# build_component_pools() in the primary script), including components
# shared across multiple tool_ids (e.g. "chain" fits every chainsaw type,
# and all chainsaw usage draws down the SAME pool). This just reshapes
# those columns to long form and joins each component back to every
# tool_id that depends on it.
#
# Because pools can be shared, which component is a given tool's *current*
# binding constraint can shift month to month (e.g. if chain gets hammered
# by other chainsaw types faster than a tool's own dedicated component
# wears) -- so is_binding is computed fresh per (month, tool_id) rather than
# fixed at T0.
#
# remaining_fraction is measured against each pool's own month-1 (day-0)
# snapshot rather than total_component_hours: with fleet attrition, wear
# parts used in sets (chipper knives, 2 per chipper) are counted in
# set-hours, half the CSV's knife-hours figure. Under fleet attrition a pool
# figure is fitted hours on every tool sharing it plus spares -- not all of
# which a given tool can reach until the tools holding them leave the fleet.
#
# Returns a long tibble: month, tool_id, tool_name, component, is_binding,
# total_component_hours, remaining_hrs, remaining_fraction. run_label,
# strategy, and x_end_month (see analysis_end_month()) are attached as attributes for the
# plot function to build its subtitle and x-axis range from.

compute_component_wear_over_time <- function(sim_result, data) {

  tool_components <- data$tools %>% distinct(tool_id, tool_name, component)
  pool_totals      <- data$tools %>% distinct(component, total_component_hours)

  pool_cols <- names(sim_result) %>% keep(~ str_starts(.x, "remaining_hrs_pool_"))

  pool_remaining <- sim_result %>%
    select(month, all_of(pool_cols)) %>%
    pivot_longer(-month, names_to = "component", values_to = "remaining_hrs") %>%
    mutate(component = str_remove(component, "^remaining_hrs_pool_")) %>%
    group_by(component) %>%
    mutate(day0_hrs = remaining_hrs[which.min(month)]) %>%
    ungroup()

  out <- tool_components %>%
    left_join(pool_remaining, by = "component", relationship = "many-to-many") %>%
    left_join(pool_totals, by = "component") %>%
    # pmax(0, ...): an exhausted pool can read a few 1e-16 below zero from
    # floating-point round-off; the plot's 0-100% axis would drop those rows
    # and cut the line off before it reaches 0%.
    mutate(remaining_fraction = if_else(day0_hrs > 0, pmax(0, remaining_hrs / day0_hrs), 0)) %>%
    group_by(month, tool_id) %>%
    mutate(is_binding = remaining_hrs == min(remaining_hrs)) %>%
    ungroup() %>%
    select(month, tool_id, tool_name, component, is_binding,
           total_component_hours, remaining_hrs, remaining_fraction) %>%
    arrange(tool_id, component, month)

  attr(out, "run_label")           <- sim_result$run_label[1]
  attr(out, "strategy")            <- sim_result$strategy[1]
  attr(out, "x_end_month")         <- analysis_end_month(sim_result)
  out
}

# =============================================================================
# 2. PLOT COMPONENT WEAR
# =============================================================================
# Small-multiples line chart, one facet per tool. Components that never
# measurably deplete within the plotted window (flat 100% lines, allowing
# for floating-point noise) are dropped entirely -- they carry no
# information -- which also drops any tool for which every component is
# flat. Each line is labelled at its own true end point (right-aligned, so
# the text sits flush against where the line actually finishes rather than
# at some earlier point in the middle of the panel); no legend.

plot_component_wear <- function(wear_df, out_dir = ".") {

  x_max    <- attr(wear_df, "x_end_month") %||% max(wear_df$month)
  subtitle <- scenario_subtitle(attr(wear_df, "run_label"), attr(wear_df, "strategy"))

  plot_df <- wear_df %>%
    filter(month <= x_max) %>%
    group_by(tool_id, component) %>%
    filter(min(remaining_fraction) < 0.999) %>%
    ungroup() %>%
    # The paper calls the Skillsaw a circular saw.
    mutate(tool_name = recode(tool_name, Skillsaw = "Circular Saw"))

  # Label each line at its own last plotted month/value -- its actual end,
  # not an earlier "elbow" point -- so the label reads as belonging to that
  # specific line. Right-aligned and nudged left so the text ends just
  # before the point instead of running off to the right; a short leader
  # line only appears if ggrepel has to separate labels that end up at (or
  # near) the same point, e.g. several components hitting 0% together.
  end_labels <- plot_df %>%
    filter(month == max(month)) %>%
    mutate(
      # Each panel is one tool, so the part's kind is enough: "mechanicals"
      # for mech_*, "blades" for blade_*, and so on.
      label   = case_when(str_starts(component, "mech_")   ~ "mechanicals",
                          str_starts(component, "blade_")  ~ "blades",
                          str_starts(component, "knives_") ~ "knives",
                          component == "two_stroke_oil"    ~ "two-stroke oil",
                          TRUE ~ str_replace_all(component, "_", " ")),
      # Small vertical clearance off the line itself, toward panel centre,
      # so an isolated label doesn't sit printed directly on top of its own
      # (thin) line.
      label_y = pmin(0.9, pmax(0.1, remaining_fraction + if_else(remaining_fraction > 0.5, -0.12, 0.12)))
    ) %>%
    # If that spot falls on another line's end in the same panel, put the
    # label just above its own line instead.
    group_by(tool_id) %>%
    mutate(label_y = {
      y <- label_y
      for (i in seq_along(y)) {
        others <- remaining_fraction[-i]
        if (any(abs(others - y[i]) < 0.05)) y[i] <- min(0.97, remaining_fraction[i] + 0.07)
      }
      y
    }) %>%
    ungroup() %>%
    # Deterministically stagger labels that land close together within the
    # same facet (e.g. two components both hitting 0%) rather than relying
    # on ggrepel's physics to fully separate an identical starting position
    # -- guarantees a minimum readable gap instead of a best-effort one.
    group_by(tool_id) %>%
    arrange(desc(label_y), .by_group = TRUE) %>%
    mutate(label_y = {
      y <- label_y
      min_gap <- 0.13
      if (length(y) > 1) for (i in 2:length(y)) if (y[i - 1] - y[i] < min_gap) y[i] <- y[i - 1] - min_gap
      y
    }) %>%
    ungroup() %>%
    mutate(label_y = pmin(0.97, pmax(0.02, label_y)))

  n_colours <- n_distinct(plot_df$component)
  line_colours <- rep(OKABE_ITO, length.out = n_colours)

  p <- ggplot(plot_df, aes(x = month, y = remaining_fraction, colour = component)) +
    geom_line(linewidth = 0.7) +
    # Plain text at the staggered positions: the stagger above already
    # guarantees the gap, and ggrepel's pull toward each label's own point
    # could draw two close labels back over each other.
    geom_text(
      data = end_labels, aes(y = label_y, label = label),
      hjust = 1, position = position_nudge(x = -x_max * 0.02), size = 3
    ) +
    facet_wrap(~ tool_name, scales = "free_y") +
    scale_colour_manual(values = line_colours) +
    scale_x_continuous(expand = expansion(mult = c(0.02, 0.08))) +
    scale_y_continuous(labels = scales::label_percent(), limits = c(0, 1)) +
    labs(subtitle = subtitle, x = "Month", y = "Remaining Life (%)") +
    theme_chart()

  fname <- file.path(out_dir, "component_wear.png")
  ggsave(fname, p, width = 11, height = 7, dpi = FIG_DPI)
  message("Saved: ", fname)
  fname
  
  fname <- file.path(out_dir, "component_wear.pdf")
  ggsave(fname, p, width = 11, height = 7, dpi = FIG_DPI)
  message("Saved: ", fname)
  fname
}

# =============================================================================
# 3. SUMMARISE COMBO SURVIVAL
# =============================================================================
# Reshapes state_<combo_id> to long form, joins pathway_id/output_form from
# build_combos(), and counts surviving (non-dead) combos per pathway per month.

summarise_combo_survival <- function(sim_result, data) {

  combos <- build_combos(data$pathways) %>%
    select(global_combo_id, pathway_id, output_form)

  state_cols <- names(sim_result) %>% keep(~ str_starts(.x, "state_"))

  out <- sim_result %>%
    select(month, all_of(state_cols)) %>%
    pivot_longer(-month, names_to = "global_combo_id", values_to = "state") %>%
    mutate(global_combo_id = str_remove(global_combo_id, "^state_")) %>%
    left_join(combos, by = "global_combo_id") %>%
    group_by(month, pathway_id, output_form) %>%
    summarise(
      n_combos_total = n(),
      n_combos_alive = sum(state != "dead"),
      .groups = "drop"
    ) %>%
    arrange(output_form, pathway_id, month)

  attr(out, "run_label")           <- sim_result$run_label[1]
  attr(out, "strategy")            <- sim_result$strategy[1]
  attr(out, "x_end_month")         <- analysis_end_month(sim_result)
  out
}

# =============================================================================
# 4. PLOT COMBO SURVIVAL
# =============================================================================
# Each pathway's line is labelled directly at its start (where the pathway
# counts are best separated -- they converge toward each other, and often
# toward zero, later on); no legend.

plot_combo_survival <- function(survival_df, out_dir = ".") {

  x_max    <- attr(survival_df, "x_end_month") %||% max(survival_df$month)
  subtitle <- scenario_subtitle(attr(survival_df, "run_label"), attr(survival_df, "strategy"))

  plot_df <- survival_df %>%
    filter(month <= x_max) %>%
    mutate(output_form = str_to_title(output_form))

  start_labels <- plot_df %>%
    group_by(output_form, pathway_id) %>%
    filter(month == min(month)) %>%
    ungroup()

  n_colours <- n_distinct(plot_df$pathway_id)

  p <- ggplot(plot_df, aes(x = month, y = n_combos_alive, colour = pathway_id)) +
    geom_step(linewidth = 0.8) +
    geom_text_repel(
      data = start_labels, aes(label = pathway_id),
      hjust = 1, direction = "y", nudge_x = -x_max * 0.02, force = 1,
      segment.size = 0.3, size = 3.2, fontface = "bold",
      box.padding = 0.15, seed = 1
    ) +
    facet_wrap(~ output_form, ncol = 1, scales = "free_y") +
    scale_colour_manual(values = rep(OKABE_ITO, length.out = n_colours)) +
    scale_x_continuous(expand = expansion(mult = c(0.12, 0.04))) +
    labs(subtitle = subtitle, x = "Month", y = "Combos Still Viable") +
    theme_chart()

  fname <- file.path(out_dir, "combo_survival.png")
  ggsave(fname, p, width = 9, height = 7, dpi = FIG_DPI)
  message("Saved: ", fname)
  fname
  
  fname <- file.path(out_dir, "combo_survival.pdf")
  ggsave(fname, p, width = 9, height = 7, dpi = FIG_DPI)
  message("Saved: ", fname)
  fname
}

# =============================================================================
# 5. SCALE COMPONENT LIFE
# =============================================================================
# Returns a copy of load_data() output with every component's life scaled by
# `multiplier`. total_component_hours is recomputed from total_stock_units so
# it stays internally consistent (total_component_hours = total_stock_units *
# component_life_hrs). Does not mutate the input.

scale_component_life <- function(data, multiplier) {
  data$tools <- data$tools %>%
    mutate(
      component_life_hrs   = component_life_hrs * multiplier,
      total_component_hours = total_stock_units * component_life_hrs
    )
  data
}

# =============================================================================
# 6. RUN LIFE SENSITIVITY SWEEP
# =============================================================================
# Reruns simulate() once per multiplier (data loaded once, a few seconds per
# run) and extracts first_fail_month -- the first month production_sufficient
# == FALSE, censored at max_months if the run never fails within the horizon
# -- plus total chunks/strips produced as secondary context. run_label and
# strategy are attached as attributes for the plot's subtitle. Extra
# arguments (e.g. attrition = FALSE, cannibalize = FALSE) go to simulate().
# `scale_fn` picks what is scaled: scale_component_life (default) or
# scale_spares.

run_life_sensitivity_sweep <- function(data,
                                       sectors,
                                       strategy,
                                       multipliers = c(0.25, 0.5, 0.75, 1, 1.25, 1.5, 2, 3),
                                       max_months  = MAX_MONTHS,
                                       scale_fn    = scale_component_life,
                                       ...) {

  rows <- lapply(multipliers, function(m) {
    scaled_data <- scale_fn(data, m)
    result <- simulate(sectors = sectors, strategy = strategy, data = scaled_data,
                       max_months = max_months, ...)

    fail_months <- result$month[!result$production_sufficient]
    censored    <- length(fail_months) == 0
    first_fail  <- if (censored) max_months else min(fail_months)

    tibble(
      multiplier       = m,
      first_fail_month = first_fail,
      censored         = censored,
      total_kg_chunks  = sum(result$kg_produced_chunks),
      total_kg_strips  = sum(result$kg_produced_strips)
    )
  })

  out <- bind_rows(rows)
  attr(out, "run_label") <- paste(names(sectors), unname(sectors), sep = "=", collapse = " | ")
  attr(out, "strategy")  <- strategy
  out
}

# =============================================================================
# 7. PLOT LIFE SENSITIVITY SWEEP
# =============================================================================
# Each point is labelled directly with its month value; no legend. If any
# multiplier never fails within the horizon (open-circle point), a small
# caption explains it -- otherwise the caption is omitted entirely.

plot_life_sensitivity_sweep <- function(sweep_df, out_dir = ".") {

  subtitle <- scenario_subtitle(attr(sweep_df, "run_label"), attr(sweep_df, "strategy"))

  p <- ggplot(sweep_df, aes(x = multiplier, y = first_fail_month)) +
    geom_line(colour = OKABE_ITO[1], linewidth = 0.8) +
    geom_point(aes(shape = censored), size = 2.6, colour = OKABE_ITO[1]) +
    geom_text_repel(
      aes(label = first_fail_month), size = 3, colour = "grey30",
      nudge_y = max(sweep_df$first_fail_month) * 0.06, segment.size = 0, seed = 1
    ) +
    scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 1)) +
    scale_x_log10(breaks = sweep_df$multiplier,
                 labels = paste0(sweep_df$multiplier, "x")) +
    labs(subtitle = subtitle,
         x = "Component-Life Multiplier",
         y = "First Month Demand Can't Be Met (Month)") +
    theme_chart(log_x = TRUE)

  if (any(sweep_df$censored))
    p <- p + labs(caption = "Open circle = never failed within the simulation horizon")

  fname <- file.path(out_dir, "life_sensitivity_sweep.png")
  ggsave(fname, p, width = 9, height = 6, dpi = FIG_DPI)
  message("Saved: ", fname)
  fname
  
  fname <- file.path(out_dir, "life_sensitivity_sweep.pdf")
  ggsave(fname, p, width = 9, height = 6, dpi = FIG_DPI)
  message("Saved: ", fname)
  fname
}

# =============================================================================
# 8. SUMMARISE TOOL HOURS MONTHLY
# =============================================================================
# Validation check that no tool runs past its monthly fleet-hours cap.
#
# A tool_id shared across pathways (e.g. chainsaw_battery appears in
# P1/P1b/P2/P3/P4) has exactly ONE monthly budget, pooled across every
# pathway that draws on it that month -- NOT one budget per pathway.
# simulate()'s hours_used_path_<pathway>__<tool_id> columns break the pooled
# total down by which pathway's combo consumed each hour, so
# hours_used_this_pathway sums to hours_used_total across the pathways that
# used that tool_id in a given month.
#
# hours_cap is one figure per tool_id (there's only one physical
# fleet), read from simulate()'s capacity_hrs_<tool_id> columns: the
# start-of-month capacity, hours_per_month x active units x battery duty
# (with attrition = FALSE that is hours_per_month * installed_base_med, which
# is also used if those columns are missing). pct_of_cap is checked against hours_used_total, not the per-pathway
# share -- that total is the real constraint. over_cap should always be FALSE
# (units leaving the fleet mid-month can only lower what is used); if not,
# the monthly cap isn't being enforced.
#
# Returns a long tibble: month, pathway_id, tool_id, tool_name,
# hours_used_this_pathway, hours_used_total, hours_cap, pct_of_cap,
# pct_from_pathway (this pathway's share of the tool's total usage that
# month), over_cap.

summarise_tool_hours_monthly <- function(sim_result, data, hours_per_month = HOURS_PER_MONTH) {

  all_hours_cols <- names(sim_result) %>% keep(~ str_starts(.x, "hours_used_"))
  path_cols      <- all_hours_cols %>% keep(~ str_starts(.x, "hours_used_path_"))
  total_cols     <- setdiff(all_hours_cols, path_cols)

  if (length(path_cols) == 0 || length(total_cols) == 0)
    stop("sim_result is missing hours_used_<tool_id> and/or ",
         "hours_used_path_<pathway>__<tool_id> columns -- it was likely computed ",
         "by an older simulate() from before that tracking was added. Re-run ",
         "simulate() with the current wood_gasification_model_0721.R and pass ",
         "that result in.")

  hours_by_pathway <- sim_result %>%
    select(month, all_of(path_cols)) %>%
    pivot_longer(-month, names_to = "key", values_to = "hours_used_this_pathway") %>%
    mutate(key = str_remove(key, "^hours_used_path_")) %>%
    separate(key, into = c("pathway_id", "tool_id"), sep = "__")

  hours_total <- sim_result %>%
    select(month, all_of(total_cols)) %>%
    pivot_longer(-month, names_to = "tool_id", values_to = "hours_used_total") %>%
    mutate(tool_id = str_remove(tool_id, "^hours_used_"))

  tool_meta <- data$tools %>% distinct(tool_id, tool_name, installed_base_med)

  cap_cols <- names(sim_result) %>% keep(~ str_starts(.x, "capacity_hrs_"))
  hours_cap <- if (length(cap_cols) > 0) {
    sim_result %>%
      select(month, all_of(cap_cols)) %>%
      pivot_longer(-month, names_to = "tool_id", values_to = "hours_cap") %>%
      mutate(tool_id = str_remove(tool_id, "^capacity_hrs_"))
  } else {
    hours_total %>% distinct(month, tool_id) %>%
      left_join(tool_meta, by = "tool_id") %>%
      transmute(month, tool_id, hours_cap = hours_per_month * installed_base_med)
  }

  hours_by_pathway %>%
    left_join(hours_total, by = c("month", "tool_id")) %>%
    left_join(hours_cap,   by = c("month", "tool_id")) %>%
    left_join(tool_meta,   by = "tool_id") %>%
    mutate(
      pct_of_cap       = if_else(hours_cap > 0, hours_used_total / hours_cap, 0),
      pct_from_pathway = if_else(hours_used_total > 0,
                                 hours_used_this_pathway / hours_used_total, 0),
      over_cap         = hours_used_total > hours_cap * (1 + FLOAT_TOL)
    ) %>%
    select(month, pathway_id, tool_id, tool_name,
           hours_used_this_pathway, hours_used_total, hours_cap,
           pct_of_cap, pct_from_pathway, over_cap) %>%
    arrange(month, tool_id, pathway_id)
}

# =============================================================================
# 9. SCALE SPARES
# =============================================================================
# Returns a copy of load_data() output with every component's spare stock
# (supply-chain + fleet + owner spares, the spare_units column) scaled by
# `multiplier`, leaving the parts fitted to tools alone. total_stock_units and
# total_component_hours are recomputed so the pooled engine (attrition =
# FALSE) sees the same change. Use with run_life_sensitivity_sweep(scale_fn =
# scale_spares) to see how much the result rests on the spares estimates.
# Does not mutate the input.

scale_spares <- function(data, multiplier) {
  if (!"spare_units" %in% names(data$tools))
    stop("scale_spares() needs the spare_units column (V6R Tools CSV).")
  data$tools <- data$tools %>%
    mutate(
      fitted_units          = total_stock_units - spare_units,
      spare_units           = spare_units * multiplier,
      total_stock_units     = fitted_units + spare_units,
      total_component_hours = total_stock_units * component_life_hrs
    ) %>%
    select(-fitted_units)
  data
}

# =============================================================================
# 10. PLOT FLEET ATTRITION
# =============================================================================
# Active units per tool over time, as a share of each tool's day-0 fleet (so
# fleets of 0.1M and 150M read on one scale), from simulate()'s
# n_active_<tool> columns. Small multiples, one panel per tool (the panel
# title names it -- no legend, no colour key): with a dozen tools, one shared
# panel needs more colours than the palette has and the lines' end labels
# pile up at 0%. Only tools whose fleet actually shrinks are drawn. Each
# panel is labelled with the day-0 fleet size and, if the fleet is gone, the
# month it reached zero. The x-axis runs a few months past the last change in
# any fleet.

plot_fleet_attrition <- function(sim_result, data, out_dir = ".") {

  active_cols <- names(sim_result) %>% keep(~ str_starts(.x, "n_active_"))
  if (length(active_cols) == 0)
    stop("sim_result has no n_active_<tool> columns -- re-run simulate() with the current model.")

  tool_names <- data$tools %>% distinct(tool_id, tool_name)
  subtitle   <- scenario_subtitle(sim_result$run_label[1], sim_result$strategy[1])

  fleet <- sim_result %>%
    select(month, all_of(active_cols)) %>%
    pivot_longer(-month, names_to = "tool_id", values_to = "n_active") %>%
    mutate(tool_id = str_remove(tool_id, "^n_active_")) %>%
    group_by(tool_id) %>%
    mutate(day0  = first(n_active),
           share = if_else(day0 > 0, n_active / day0, 0)) %>%
    filter(min(share) < 0.999) %>%
    ungroup() %>%
    left_join(tool_names, by = "tool_id")

  if (nrow(fleet) == 0) {
    message("plot_fleet_attrition: no fleet shrank in this run -- nothing to plot.")
    return(invisible(NULL))
  }

  changes <- fleet %>% group_by(tool_id) %>% filter(share != lag(share, default = 1)) %>% ungroup()
  x_max   <- min(max(sim_result$month), max(changes$month) + 3)

  # Panels ordered by when each fleet starts to shrink, so the facet grid
  # reads roughly as a timeline.
  first_drop <- changes %>% group_by(tool_name) %>% summarise(m = min(month), .groups = "drop") %>%
    arrange(m)
  plot_df <- fleet %>%
    filter(month <= x_max) %>%
    mutate(tool_name = factor(tool_name, levels = first_drop$tool_name))

  # Each panel's note goes bottom-left, under a fleet still near full strength
  # there, or else top-right, over a fleet that has already shrunk --
  # whichever corner the line stays clear of across the note's estimated
  # width.
  panel_w_in <- (10 - 0.9) / ggplot2::wrap_dims(nlevels(plot_df$tool_name))[2]
  per_char   <- text_units_per_char(2.8, x_max, panel_w_in)

  panel_labels <- plot_df %>%
    group_by(tool_name) %>%
    summarise(
      label = paste0(scales::label_number(accuracy = 0.01, scale = 1e-6, suffix = "M")(first(day0)),
                     " at day 0",
                     if (any(share <= 0)) paste0("\ngone by month ", min(month[share <= 0])) else ""),
      width       = max(nchar(str_split_1(label, "\n"))) * per_char,
      left_clear  = all(share[month <= 1 + width] >= 0.4),
      right_clear = all(share[month >= x_max - width] <= 0.6),
      .groups = "drop") %>%
    mutate(at_left = left_clear | !right_clear,
           x       = if_else(at_left, 1, x_max),
           y       = if_else(at_left, 0.08, 0.95),
           hjust   = if_else(at_left, 0, 1),
           vjust   = if_else(at_left, 0, 1))

  p <- ggplot(plot_df, aes(x = month, y = share)) +
    geom_line(colour = OKABE_ITO[1], linewidth = 0.8) +
    geom_text(data = panel_labels, aes(x = x, y = y, label = label, hjust = hjust, vjust = vjust),
              size = 2.8, colour = "grey30", lineheight = 0.95) +
    facet_wrap(~ tool_name) +
    scale_x_continuous(expand = expansion(mult = c(0.02, 0.04))) +
    scale_y_continuous(labels = scales::label_percent(), limits = c(0, 1),
                       breaks = c(0, 0.5, 1)) +
    labs(subtitle = subtitle, x = "Month", y = "Units Still in Service (% of Day-0 Fleet)") +
    theme_chart()

  fname <- file.path(out_dir, "fleet_attrition.png")
  ggsave(fname, p, width = 10, height = 6, dpi = FIG_DPI)
  message("Saved: ", fname)

  fname <- file.path(out_dir, "fleet_attrition.pdf")
  ggsave(fname, p, width = 10, height = 6, dpi = FIG_DPI)
  message("Saved: ", fname)
  fname
}

# =============================================================================
# 11. COMPARE RUNS
# =============================================================================
# One row per simulate() result in a named list, e.g.
#   compare_runs(list(constant_fleet = r_pooled, attrition = r_fleet), dat)
# Columns: run, first_fail_month (censored at the horizon if demand is always
# met), last_alive_<pathway> (last month any combo of that pathway was still
# viable), and -- when labour_hours_model.R has been sourced -- realised
# operator-hours per tonne for chunks and strips up to the first shortfall,
# and peak FTE.

compare_runs <- function(runs, data) {
  if (is.null(names(runs)) || any(names(runs) == ""))
    stop("compare_runs() needs a *named* list of simulate() results.")

  combos <- build_combos(data$pathways) %>% select(global_combo_id, pathway_id)

  imap_dfr(runs, function(r, run_name) {
    fail       <- r$month[!r$production_sufficient]
    first_fail <- if (length(fail)) min(fail) else max(r$month)

    last_alive <- r %>%
      select(month, starts_with("state_")) %>%
      pivot_longer(-month, names_to = "global_combo_id", values_to = "state") %>%
      mutate(global_combo_id = str_remove(global_combo_id, "^state_")) %>%
      left_join(combos, by = "global_combo_id") %>%
      group_by(pathway_id, month) %>%
      summarise(alive = any(state != "dead"), .groups = "drop") %>%
      group_by(pathway_id) %>%
      summarise(last_alive = if (any(alive)) max(month[alive]) else 0L, .groups = "drop") %>%
      mutate(pathway_id = paste0("last_alive_", pathway_id)) %>%
      deframe()

    row <- tibble(run = run_name, first_fail_month = first_fail,
                  censored = length(fail) == 0, !!!as.list(last_alive))

    if (exists("compute_effective_hours_over_time")) {
      lab <- compute_effective_hours_over_time(r, data) %>%
        filter(month < first_fail | length(fail) == 0) %>%
        group_by(output_form) %>%
        summarise(hr_per_t = sum(total_operator_hr) / sum(kg_produced) * 1000,
                  peak_fte = max(total_operator_fte), .groups = "drop")
      for (f in lab$output_form) {
        row[[paste0("hr_per_t_", f)]] <- lab$hr_per_t[lab$output_form == f]
        row[[paste0("peak_fte_", f)]] <- lab$peak_fte[lab$output_form == f]
      }
    }
    row
  })
}

# =============================================================================
# EXAMPLES
# =============================================================================
# if (FALSE) {
#
#   source("wood_gasification_model_0721.R")
#   source("wear_sensitivity_model.R")
#   dat <- load_data()
#
#   sectors <- c(trucks = "food_transport", farm_gate = "farm_gate",
#                electricity = "electricity_5", water = "water", heat = "heat")
#
#   result <- simulate(sectors = sectors, strategy = "labour_hours_first", data = dat)
#
#   wear_df <- compute_component_wear_over_time(result, dat)
#   plot_component_wear(wear_df)
#
#   survival_df <- summarise_combo_survival(result, dat)
#   plot_combo_survival(survival_df)
#
#   sweep_df <- run_life_sensitivity_sweep(dat, sectors, "labour_hours_first")
#   plot_life_sensitivity_sweep(sweep_df)
#   write.csv(sweep_df, "life_sensitivity_sweep.csv", row.names = FALSE)
#
#   # Fleet attrition: who leaves the fleet when, and how the result
#   # compares with constant fleets and with the strict rule
#   # (no stripping parts off idle tools of another type)
#   plot_fleet_attrition(result, dat)
#   compare_runs(list(
#     attrition      = result,
#     constant_fleet = simulate(sectors, "labour_hours_first", dat, attrition = FALSE),
#     no_stripping   = simulate(sectors, "labour_hours_first", dat, cannibalize = FALSE)
#   ), dat)
#
#   # How much does the answer rest on the spare-stock estimates?
#   spares_df <- run_life_sensitivity_sweep(dat, sectors, "labour_hours_first",
#                                           scale_fn = scale_spares)
#
# }
