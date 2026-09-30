# =============================================================================
# Component Wear & Life-Sensitivity Model — companion to wood_gasification_model_0721.R
# =============================================================================
# Three questions this script answers, all driven off data the primary model
# already computes (or can compute with a scaled copy of the Tools CSV):
#
#   1. How do individual wearable components (not just each tool's binding
#      component) deplete over the course of a simulate() run, and how does
#      that cascade into combos/pathways going dead?
#   2. How sensitive is "how long the tool stock lasts" (first month
#      production_sufficient == FALSE) to the component_life_hrs estimates
#      in the Tools CSV, which are estimates rather than measured values?
#   3. Is any tool's monthly fleet-hours cap (hours_per_month *
#      installed_base_med) actually being respected? A validation check on
#      simulate()'s hours_used_<tool_id> columns, not a wear/sensitivity
#      question, but it lives here since it reads the same simulate() output.
#
# DEPENDS ON: wood_gasification_model_0721.R must be sourced first (uses its
# build_combos(), simulate(), HOURS_PER_MONTH, MAX_MONTHS, OKABE_ITO,
# theme_chart(), scenario_subtitle(), ramp_complete_month()). Requires the
# version of wood_gasification_model_0721.R with build_component_pools() --
# simulate() pools components that are shared physical stock across multiple
# tool_ids (e.g. "chain" fits every chainsaw type), rather than giving each
# sharing tool_id an independent copy of the same stock.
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
#
# USAGE
#   source("wood_gasification_model_0721.R")
#   source("wear_sensitivity_model.R")
#   dat <- load_data()
#
#   result <- simulate(
#     sectors  = c(transport = "food_transport", farm_gate = "farm_gate",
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
#     sectors  = c(transport = "food_transport", farm_gate = "farm_gate",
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
# Returns a long tibble: month, tool_id, tool_name, component, is_binding,
# total_component_hours, remaining_hrs, remaining_fraction. run_label,
# strategy, and ramp_complete_month are attached as attributes for the
# plot function to build its subtitle and x-axis range from.

compute_component_wear_over_time <- function(sim_result, data) {

  tool_components <- data$tools %>% distinct(tool_id, tool_name, component)
  pool_totals      <- data$tools %>% distinct(component, total_component_hours)

  pool_cols <- names(sim_result) %>% keep(~ str_starts(.x, "remaining_hrs_pool_"))

  pool_remaining <- sim_result %>%
    select(month, all_of(pool_cols)) %>%
    pivot_longer(-month, names_to = "component", values_to = "remaining_hrs") %>%
    mutate(component = str_remove(component, "^remaining_hrs_pool_"))

  out <- tool_components %>%
    left_join(pool_remaining, by = "component", relationship = "many-to-many") %>%
    left_join(pool_totals, by = "component") %>%
    mutate(remaining_fraction = remaining_hrs / total_component_hours) %>%
    group_by(month, tool_id) %>%
    mutate(is_binding = remaining_hrs == min(remaining_hrs)) %>%
    ungroup() %>%
    select(month, tool_id, tool_name, component, is_binding,
           total_component_hours, remaining_hrs, remaining_fraction) %>%
    arrange(tool_id, component, month)

  attr(out, "run_label")           <- sim_result$run_label[1]
  attr(out, "strategy")            <- sim_result$strategy[1]
  attr(out, "ramp_complete_month") <- ramp_complete_month(sim_result)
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

  x_max    <- attr(wear_df, "ramp_complete_month") %||% max(wear_df$month)
  subtitle <- scenario_subtitle(attr(wear_df, "run_label"), attr(wear_df, "strategy"))

  plot_df <- wear_df %>%
    filter(month <= x_max) %>%
    group_by(tool_id, component) %>%
    filter(min(remaining_fraction) < 0.999) %>%
    ungroup()

  # Label each line at its own last plotted month/value -- its actual end,
  # not an earlier "elbow" point -- so the label reads as belonging to that
  # specific line. Right-aligned and nudged left so the text ends just
  # before the point instead of running off to the right; a short leader
  # line only appears if ggrepel has to separate labels that end up at (or
  # near) the same point, e.g. several components hitting 0% together.
  end_labels <- plot_df %>%
    filter(month == max(month)) %>%
    mutate(
      label   = str_replace_all(component, "_", " "),
      # Small vertical clearance off the line itself, toward panel centre,
      # so an isolated label doesn't sit printed directly on top of its own
      # (thin) line.
      label_y = pmin(0.9, pmax(0.1, remaining_fraction + if_else(remaining_fraction > 0.5, -0.12, 0.12)))
    ) %>%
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
    geom_text_repel(
      data = end_labels, aes(y = label_y, label = label),
      hjust = 1, direction = "y", nudge_x = -x_max * 0.02, force = 1,
      segment.size = 0.3, size = 3, box.padding = 0.25, seed = 1
    ) +
    facet_wrap(~ tool_name, scales = "free_y") +
    scale_colour_manual(values = line_colours) +
    scale_x_continuous(expand = expansion(mult = c(0.02, 0.08))) +
    scale_y_continuous(labels = scales::label_percent(), limits = c(0, 1)) +
    labs(subtitle = subtitle, x = "Month", y = "Remaining Life (%)") +
    theme_chart()

  fname <- file.path(out_dir, "component_wear.png")
  ggsave(fname, p, width = 11, height = 7, dpi = 150)
  message("Saved: ", fname)
  fname
  
  fname <- file.path(out_dir, "component_wear.pdf")
  ggsave(fname, p, width = 11, height = 7, dpi = 150)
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
  attr(out, "ramp_complete_month") <- ramp_complete_month(sim_result)
  out
}

# =============================================================================
# 4. PLOT COMBO SURVIVAL
# =============================================================================
# Each pathway's line is labelled directly at its start (where the pathway
# counts are best separated -- they converge toward each other, and often
# toward zero, later on); no legend.

plot_combo_survival <- function(survival_df, out_dir = ".") {

  x_max    <- attr(survival_df, "ramp_complete_month") %||% max(survival_df$month)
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
  ggsave(fname, p, width = 9, height = 7, dpi = 150)
  message("Saved: ", fname)
  fname
  
  fname <- file.path(out_dir, "combo_survival.pdf")
  ggsave(fname, p, width = 9, height = 7, dpi = 150)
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
# Reruns simulate() once per multiplier (data loaded once, ~10s/run) and
# extracts first_fail_month -- the first month production_sufficient ==
# FALSE, censored at max_months if the run never fails within the horizon --
# plus total chunks/strips produced as secondary context. run_label and
# strategy are attached as attributes for the plot's subtitle.

run_life_sensitivity_sweep <- function(data,
                                       sectors,
                                       strategy,
                                       multipliers = c(0.25, 0.5, 0.75, 1, 1.25, 1.5, 2, 3),
                                       max_months  = MAX_MONTHS) {

  rows <- lapply(multipliers, function(m) {
    scaled_data <- scale_component_life(data, m)
    result <- simulate(sectors = sectors, strategy = strategy, data = scaled_data,
                       max_months = max_months)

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
  ggsave(fname, p, width = 9, height = 6, dpi = 150)
  message("Saved: ", fname)
  fname
  
  fname <- file.path(out_dir, "life_sensitivity_sweep.pdf")
  ggsave(fname, p, width = 9, height = 6, dpi = 150)
  message("Saved: ", fname)
  fname
}

# =============================================================================
# 8. SUMMARISE TOOL HOURS MONTHLY
# =============================================================================
# Validation check for the monthly fleet-hours cap added to rank_combos()/
# simulate() (see tool_hours_used and the "Fixed" entry in CHANGELOG.md).
#
# A tool_id shared across pathways (e.g. chainsaw_battery appears in
# P1a/P1b/P2/P4) has exactly ONE hours_per_month budget, pooled across every
# pathway that draws on it that month -- NOT one budget per pathway. Earlier
# versions of this report joined the pooled hours_used_<tool_id> total onto
# every pathway that *could* use that tool_id, which repeated the identical
# number/percentage on each of that tool's rows -- correct (it's genuinely
# one shared total, so P1a using 60% of it and P1b using 37% of it both
# leave the shared pool at 97%, not 194%), but easy to misread as if each
# pathway independently used that percentage. This version instead reads
# simulate()'s hours_used_path_<pathway>__<tool_id> columns, which break the
# pooled total down by which pathway's combo actually consumed each hour, so
# hours_used_this_pathway sums back to hours_used_total across the pathways
# that used that tool_id in a given month -- rather than repeating it.
#
# hours_cap = hours_per_month * installed_base_med is still one figure per
# tool_id (there's only one physical fleet), and pct_of_cap is checked
# against hours_used_total, not the per-pathway share -- that total is the
# real constraint. over_cap should always be FALSE; if not, the monthly cap
# isn't being enforced.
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

  hours_by_pathway %>%
    left_join(hours_total, by = c("month", "tool_id")) %>%
    left_join(tool_meta, by = "tool_id") %>%
    mutate(
      hours_cap        = hours_per_month * installed_base_med,
      pct_of_cap       = hours_used_total / hours_cap,
      pct_from_pathway = if_else(hours_used_total > 0,
                                 hours_used_this_pathway / hours_used_total, 0),
      over_cap         = hours_used_total > hours_cap
    ) %>%
    select(month, pathway_id, tool_id, tool_name,
           hours_used_this_pathway, hours_used_total, hours_cap,
           pct_of_cap, pct_from_pathway, over_cap) %>%
    arrange(month, tool_id, pathway_id)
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
#   sectors <- c(transport = "food_transport", farm_gate = "farm_gate",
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
# }
