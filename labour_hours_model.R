# =============================================================================
# Labour Hours Model — companion to wood_gasification_model.R
# =============================================================================
# Computes tool-assisted and manual operator hours per tonne of output for
# every tool combination defined in the pathway data, and (given simulation
# output) tracks how the fleet-average hours per tonne changes over time as
# fast combos are retired by blade/component depletion.
#
# DEPENDS ON: wood_gasification_model.R must be sourced first.
#
# DEFINITIONS
#   Manual hours:        steps where human muscular effort is the sole cutting
#                        force (axe and hatchet variants).
#   Tool-assisted hours: all other steps; the operator guides powered equipment.
#   Both are calculated as 1000 / gross_kg_hr per step, summed across steps
#   in the combo. These are per-unit, single-operator figures independent of
#   fleet size.
#
# STRUCTURE
#   1. Configuration
#   2. compute_combo_hours()         -- per-combo manual/powered/total hr/t
#   3. summarise_pathway_hours()     -- min/max range per pathway
#   4. compute_effective_hours_over_time()  -- monthly op-hrs & realised hr/t from sim
#   5. plot_hours_over_time()        -- chart for point 3
#
# USAGE
#   source("wood_gasification_model (8).R")
#   source("labour_hours_model.R")
#   dat <- load_data()
#
#   # Points 1 & 2 — static per-combo and pathway-level ranges
#   combo_hrs  <- compute_combo_hours(dat)
#   pathway_hr <- summarise_pathway_hours(combo_hrs)
#   print(pathway_hr)
#   write.csv(combo_hrs,  "combo_hours.csv",   row.names = FALSE)
#   write.csv(pathway_hr, "pathway_hours.csv", row.names = FALSE)
#
#   # Point 3 — effective hr/t over time (requires a simulate() result)
#   result <- simulate(
#     sectors  = c(transport = "food_transport", farm_gate = "farm_gate", electricity = "electricity_5", water = "water", heat = "heat"),
#     strategy = "labour_hours_first",
#     data     = dat
#   )
#   eff_hrs <- compute_effective_hours_over_time(result, dat)
#   plot_hours_over_time(eff_hrs)
# =============================================================================

library(tidyverse)

# =============================================================================
# 1. CONFIGURATION
# =============================================================================

MANUAL_TOOL_IDS <- c(
  "axe_splitting",
  "axe_felling",
  "axe_and_hatchet",
  "hatchet"
)
# NOTE: woodsplitter and woodchipper are powered despite their names.
# Only axe/hatchet variants are classified manual here.

# FTE conversion: 40 hours/week, converted to an average hours-per-month
# figure via 52 weeks/year. Used only for the *monthly total operator-hours*
# chart -- FTE (a headcount concept) is not meaningful for the realised
# hr/tonne chart, which stays in hours/tonne regardless of this setting.
HOURS_PER_WEEK          <- 40
HOURS_PER_MONTH_PER_FTE <- HOURS_PER_WEEK * 52 / 12  # ~173.33 hr/month

# =============================================================================
# 2. COMPUTE COMBO HOURS
# =============================================================================
# Returns one row per combo with:
#   manual_hr_per_tonne   — sum of (1000/kg_hr) for manual steps only
#   powered_hr_per_tonne  — sum of (1000/kg_hr) for powered steps only
#   total_hr_per_tonne    — sum across all steps

compute_combo_hours <- function(data) {
  combos <- build_combos(data$pathways)
  
  combos %>%
    rowwise() %>%
    mutate(
      .tool_ids  = list(str_split(tool_ids, "\\|")[[1]]),
      .tputs     = list(as.numeric(str_split(step_tputs, "\\|")[[1]])),
      .hr_per_t  = list(1000 / .tputs),
      .is_manual = list(.tool_ids %in% MANUAL_TOOL_IDS),
      
      manual_hr_per_tonne  = sum(.hr_per_t[.is_manual]),
      powered_hr_per_tonne = sum(.hr_per_t[!.is_manual]),
      total_hr_per_tonne   = manual_hr_per_tonne + powered_hr_per_tonne,
      
      step_hr_breakdown = paste(
        ifelse(.is_manual, "M", "P"),
        round(.hr_per_t, 3),
        sep = "=", collapse = "|"
      )
    ) %>%
    ungroup() %>%
    select(
      global_combo_id, pathway_id, output_form,
      tool_ids, step_tputs, bottleneck_kg_hr,
      manual_hr_per_tonne, powered_hr_per_tonne, total_hr_per_tonne,
      step_hr_breakdown
    ) %>%
    arrange(output_form, total_hr_per_tonne)
}

# =============================================================================
# 3. PATHWAY-LEVEL SUMMARY
# =============================================================================
# For each pathway, reports:
#   min_total_hr / max_total_hr   — the cheapest and most expensive combo on
#                                   a total-hours basis. Each corresponds to
#                                   one real, traceable combo (tool list
#                                   included), so these are directly usable.
#   mean_total_hr                 — average total hr/t across all combos in
#                                   the pathway (each combo weighted equally).
#   mean_pct_manual                — average, across combos, of
#                                   (manual_hr / total_hr) for that combo.
#                                   This is a separate statistic from the
#                                   min/max total figures above and is not
#                                   paired with them -- the combo achieving
#                                   min_total_hr will not generally be the
#                                   combo whose %manual equals mean_pct_manual.
#
# Design note: min/max/mean of manual_hr_per_tonne and powered_hr_per_tonne
# are deliberately NOT reported as separate columns here, since (as raised
# in review) the combo achieving min_powered_hr need not be the same combo
# achieving min_manual_hr, and presenting them side by side in a table
# invites a reader to add them as if they were co-achievable. Total hr/t
# (unambiguous, one real combo) and %manual (an independent average
# statistic) avoid that trap. Use compute_combo_hours() directly if the
# full per-combo powered/manual breakdown is needed.

summarise_pathway_hours <- function(combo_hrs) {
  combo_hrs %>%
    mutate(pct_manual = manual_hr_per_tonne / total_hr_per_tonne) %>%
    group_by(pathway_id, output_form) %>%
    summarise(
      n_combos        = n(),
      min_total_hr    = min(total_hr_per_tonne),
      min_total_combo = global_combo_id[which.min(total_hr_per_tonne)],
      min_total_tools = tool_ids[which.min(total_hr_per_tonne)],
      max_total_hr    = max(total_hr_per_tonne),
      max_total_combo = global_combo_id[which.max(total_hr_per_tonne)],
      max_total_tools = tool_ids[which.max(total_hr_per_tonne)],
      mean_total_hr   = mean(total_hr_per_tonne),
      mean_pct_manual = mean(pct_manual),
      .groups = "drop"
    ) %>%
    arrange(output_form, min_total_hr)
}

# =============================================================================
# 4. EFFECTIVE HOURS PER TONNE OVER TIME
# =============================================================================
# Takes the result tibble from simulate() and the combo_hrs table from
# compute_combo_hours(). For each month, identifies which combos were still
# active (state == "contributing" or "idle" — i.e. not "dead"), and computes
# the throughput-weighted mean of their total_hr_per_tonne values.
#
# Weighting by bottleneck_kg_hr (the combo's per-unit throughput) gives the
# effective hr/t that would be observed if all surviving combos were used in
# proportion to their capacity — i.e. faster combos contribute more output
# and should carry more weight.
#
# As fast combos are retired by component depletion, the weighted average
# shifts toward slower (higher hr/t) combos, producing an upward trend.
#
# Returns a tibble with one row per month per output_form, columns:
#   month, output_form, n_active_combos,
#   wtd_mean_total_hr, wtd_mean_powered_hr, wtd_mean_manual_hr

# =============================================================================
# 4. EFFECTIVE HOURS OVER TIME
# =============================================================================
# Takes the result tibble from simulate() and the pathway data to compute,
# for each month:
#
#   - Total operator-hours (manual and powered separately): for each combo,
#     each step's hours = kg_produced_by_combo / gross_kg_hr_of_that_step.
#     Every step processes the same mass, so this gives the true hours run
#     at each stage. Summed across all steps and all combos.
#
#   - Realised hr/t: total operator-hours divided by total kg produced
#     that month. This reflects how the efficiency of the surviving fleet
#     changes as faster combos are retired by component depletion.
#
# Note: the simulation's combo selection is throughput-first (fleet-scale
# kg/month), which is independent of hr/t. A combo with a large installed
# base of slow tools may be selected ahead of a small fleet of fast tools,
# so realised hr/t is a distinct metric from the static per-combo ranking
# in compute_combo_hours().
#
# Returns a tibble with one row per month per output_form:
#   month, output_form,
#   total_powered_hr, total_manual_hr, total_operator_hr,
#   kg_produced,
#   realised_powered_hr_per_t, realised_manual_hr_per_t, realised_hr_per_t

compute_effective_hours_over_time <- function(sim_result, data) {
  
  # Build step-level lookup: combo_id -> list of (tool_id, gross_kg_hr)
  combos_raw <- build_combos(data$pathways)
  
  # Build per-combo step detail from the pathways data
  combo_step_detail <- combos_raw %>%
    rowwise() %>%
    mutate(
      .tool_ids  = list(str_split(tool_ids,   "\\|")[[1]]),
      .tputs     = list(as.numeric(str_split(step_tputs, "\\|")[[1]])),
      .is_manual = list(.tool_ids %in% MANUAL_TOOL_IDS)
    ) %>%
    ungroup()
  
  # Identify kg columns for each combo
  kg_cols <- names(sim_result) %>% keep(~ str_starts(.x, "kg_P"))
  
  results <- sim_result %>%
    select(month, all_of(kg_cols)) %>%
    pivot_longer(
      cols      = all_of(kg_cols),
      names_to  = "kg_col",
      values_to = "kg_produced"
    ) %>%
    mutate(global_combo_id = str_remove(kg_col, "^kg_")) %>%
    filter(kg_produced > 0) %>%
    left_join(
      combo_step_detail %>%
        select(global_combo_id, output_form, .tool_ids, .tputs, .is_manual),
      by = "global_combo_id"
    ) %>%
    rowwise() %>%
    mutate(
      # Hours at each step = kg_produced / step_tput
      step_hrs     = list(kg_produced / .tputs),
      powered_hr   = sum(step_hrs[!.is_manual]),
      manual_hr    = sum(step_hrs[.is_manual])
    ) %>%
    ungroup() %>%
    group_by(month, output_form) %>%
    summarise(
      total_powered_hr  = sum(powered_hr),
      total_manual_hr   = sum(manual_hr),
      total_operator_hr = total_powered_hr + total_manual_hr,
      kg_produced       = sum(kg_produced),
      realised_powered_hr_per_t = total_powered_hr / kg_produced * 1000,
      realised_manual_hr_per_t  = total_manual_hr  / kg_produced * 1000,
      realised_hr_per_t         = total_operator_hr / kg_produced * 1000,
      # FTE equivalents (headcount), assuming HOURS_PER_MONTH_PER_FTE per
      # full-time worker. Meaningful only for the absolute monthly totals --
      # there is no FTE-equivalent of an hours/tonne figure.
      total_powered_fte  = total_powered_hr  / HOURS_PER_MONTH_PER_FTE,
      total_manual_fte   = total_manual_hr   / HOURS_PER_MONTH_PER_FTE,
      total_operator_fte = total_operator_hr / HOURS_PER_MONTH_PER_FTE,
      .groups = "drop"
    ) %>%
    arrange(output_form, month)
  
  results
}

# =============================================================================
# 5. PLOT HOURS OVER TIME
# =============================================================================
# Produces two PNGs:
#   effective_hours_monthly.png    — FTE (full-time-equivalent workers) / month
#   effective_hours_per_tonne.png  — realised hr/t (not FTE-convertible; this
#                                    is a per-unit-output efficiency measure,
#                                    not a headcount, so it stays in hours)
# Both stack manual (orange) and tool-assisted (blue), faceted by output_form.

plot_hours_over_time <- function(eff_hrs, title = NULL, out_dir = ".") {
  
  if (is.null(title)) title <- "Operator demand over time"
  
  make_plot <- function(data_long, y_label, file_suffix, subtitle) {
    p <- ggplot(data_long, aes(x = month, y = value, fill = type)) +
      geom_area(alpha = 0.85, position = "stack") +
      facet_wrap(~ output_form, scales = "free_y", ncol = 1) +
      scale_fill_manual(
        values = c("Tool-assisted" = "#1565C0", "Manual" = "#E65100"),
        name   = NULL
      ) +
      scale_x_continuous(
        breaks = seq(0, max(data_long$month), by = 6), expand = c(0, 0)
      ) +
      scale_y_continuous(
        labels = scales::label_comma(),
        expand = expansion(mult = c(0, 0.08))
      ) +
      labs(
        title    = paste0(title, "  \u2014  ", y_label),
        subtitle = subtitle,
        x = "Month", y = y_label
      ) +
      theme_minimal(base_size = 12) +
      theme(
        plot.title       = element_text(face = "bold", size = 14),
        plot.subtitle    = element_text(colour = "grey40", size = 9),
        panel.grid.minor = element_blank(),
        legend.position  = "bottom",
        strip.text       = element_text(face = "bold")
      )
    
    fname <- file.path(out_dir, paste0("effective_hours_", file_suffix, ".png"))
    ggsave(fname, p, width = 10, height = 6, dpi = 150)
    message("Saved: ", fname)
    fname
  }
  
  # Monthly labour demand, in full-time-equivalent workers (40 hr/week)
  long_fte <- eff_hrs %>%
    select(month, output_form, total_powered_fte, total_manual_fte) %>%
    pivot_longer(
      cols      = c(total_powered_fte, total_manual_fte),
      names_to  = "type", values_to = "value"
    ) %>%
    mutate(type = recode(type,
                         total_powered_fte = "Tool-assisted",
                         total_manual_fte  = "Manual"
    ),
    type = factor(type, levels = c("Manual", "Tool-assisted")))
  
  # Realised hr/t (unchanged -- FTE is not a meaningful unit per tonne)
  long_hpt <- eff_hrs %>%
    select(month, output_form,
           realised_powered_hr_per_t, realised_manual_hr_per_t) %>%
    pivot_longer(
      cols      = c(realised_powered_hr_per_t, realised_manual_hr_per_t),
      names_to  = "type", values_to = "value"
    ) %>%
    mutate(type = recode(type,
                         realised_powered_hr_per_t = "Tool-assisted",
                         realised_manual_hr_per_t  = "Manual"
    ),
    type = factor(type, levels = c("Manual", "Tool-assisted")))
  
  paths <- list(
    make_plot(long_fte, "Full-time-equivalent workers (40 hr/week)", "monthly",
              paste0(
                "Stacked: tool-assisted (blue) + manual (orange). FTE = operator-hours / ",
                round(HOURS_PER_MONTH_PER_FTE, 1), " hr per month. ",
                "Rising demand reflects ramp-up; a rising trend after ramp-up reflects ",
                "retirement of faster combos as components deplete."
              )),
    make_plot(long_hpt, "Realised operator-hours per tonne", "per_tonne",
              "Weighted by actual kg produced each month. Rising trend = faster combos being retired as components deplete.")
  )
  
  invisible(Filter(Negate(is.null), paths))
}