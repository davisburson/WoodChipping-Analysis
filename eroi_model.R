# =============================================================================
# EROI Model — companion to wood_gasification_model_0721.R
# =============================================================================
# Computes the energy return on energy invested (EROI) of every tool
# combination defined in the pathway data, and rolls that up to a best/worst
# range per pathway. This is the energy-side counterpart to
# labour_hours_model.R, which answers the same question for operator hours.
#
# DEPENDS ON: wood_gasification_model_0721.R must be sourced first (uses its
# build_combos(), PATHWAY_LABELS), then labour_hours_model.R (uses its
# MANUAL_TOOL_IDS).
#
# HOW COMBO EROI IS BUILT
#   Each step in the Pathways CSV carries its own eroi: the wood energy that
#   step delivers divided by the energy that step's tool consumes. Those
#   ratios do NOT average or take a minimum across a chain -- the energy
#   *inputs* add while the wood energy out stays fixed, so they combine like
#   parallel resistors:
#
#       combo_eroi = 1 / sum(1 / eroi_step)
#
#   Equivalently, in mass terms: to deliver 1000 kg of output, a step with
#   EROI 40 burns 25 kg, a step with EROI 5 burns 200 kg and a step with
#   EROI 2 burns 500 kg, so 725 kg are consumed in total and the chain
#   returns 1000/725 = 1.38. A combo is therefore always worse than its worst
#   single step. The wood_mj_per_kg basis cancels out, so no global parameter
#   is needed here.
#
# MANUAL STEPS ARE SKIPPED
#   The axe/hatchet steps (MANUAL_TOOL_IDS) have a blank eroi in the source
#   CSV and are treated as zero energy input, contributing 0 to the reciprocal
#   sum. combo_eroi therefore measures fuel and electricity only -- human
#   metabolic energy is NOT counted.
#
#   Read the best-EROI combos with that in mind: because manual steps are
#   free by construction, an axe combo will generally out-rank the equivalent
#   woodsplitter combo even though the woodsplitter is ~39x faster. This is
#   why n_manual_steps is reported alongside every EROI figure.
#
# EROI IS KEYED ON (pathway, step, tool), NOT ON THE TOOL ALONE
#   The same tool at the same throughput can carry a different eroi in
#   different pathways (chainsaw_petrol bucks at 1898.16 kg/hr in both P1a and
#   P1b, but at eroi 1281.24 vs 832.97). Do not build a per-tool EROI lookup
#   from this data; always go through the pathway/step row.
#
# STRUCTURE
#   1. compute_combo_eroi()           -- per-combo EROI, one row per combo
#   2. summarise_pathway_eroi()       -- best/worst range per pathway
#   3. compute_tool_fuel_over_time()  -- wood the tools burn, per month and
#                                        pathway, in a simulate() run
#   4. plot_tool_fuel()               -- chart for point 3
#
# USAGE
#   source("wood_gasification_model_0721.R")
#   source("labour_hours_model.R")
#   source("eroi_model.R")
#   dat <- load_data()
#
#   combo_eroi   <- compute_combo_eroi(dat)
#   pathway_eroi <- summarise_pathway_eroi(combo_eroi)
#   print(pathway_eroi)
#   write.csv(combo_eroi,   "combo_eroi.csv",   row.names = FALSE)
#   write.csv(pathway_eroi, "pathway_eroi.csv", row.names = FALSE)
#
#   # Points 3 & 4 -- requires a simulate() result
#   fuel_df <- compute_tool_fuel_over_time(result, dat)
#   plot_tool_fuel(fuel_df)
#   write.csv(fuel_df, "tool_fuel_monthly.csv", row.names = FALSE)
# =============================================================================

library(tidyverse)

# =============================================================================
# 1. COMPUTE COMBO EROI
# =============================================================================
# Returns one row per combo with:
#   combo_eroi        -- 1 / sum(1/eroi) across powered steps
#   kg_in_per_kg_out  -- sum(1/eroi), i.e. 1/combo_eroi. The wood-equivalent
#                        mass consumed per unit of output; this is the
#                        additive quantity across steps, so it is the one to
#                        reason with when combining or comparing chains.
#   n_manual_steps    -- steps skipped as zero-energy (see header)

compute_combo_eroi <- function(data) {
  combos <- build_combos(data$pathways)

  if (!exists("MANUAL_TOOL_IDS"))
    stop("MANUAL_TOOL_IDS not found -- source labour_hours_model.R first.")

  # A blank eroi is only expected on the manual axe/hatchet steps. A blank on
  # any powered tool would be a genuinely missing figure that silently
  # inflates every combo containing it, so flag it rather than absorb it.
  unexpected <- data$pathways %>%
    filter(is.na(eroi), !tool_id %in% MANUAL_TOOL_IDS)
  if (nrow(unexpected) > 0)
    warning("Missing eroi on non-manual tool(s): ",
            paste(unique(unexpected$tool_id), collapse = ", "),
            " -- these steps are being treated as zero energy input.")

  combos %>%
    rowwise() %>%
    mutate(
      .tool_ids  = list(str_split(tool_ids, fixed("|"))[[1]]),
      # A skipped step arrives from build_combos() as the literal string "NA";
      # na_if() turns it into a real NA without a coercion warning.
      .erois     = list(as.numeric(na_if(str_split(step_erois, fixed("|"))[[1]], "NA"))),
      .is_manual = list(.tool_ids %in% MANUAL_TOOL_IDS),

      # Skipped steps contribute nothing. If every step were manual this would
      # be 1/0 = Inf; no such combo exists (every pathway has a powered step).
      kg_in_per_kg_out = sum(1 / .erois, na.rm = TRUE),
      combo_eroi       = 1 / kg_in_per_kg_out,

      n_steps        = length(.erois),
      n_manual_steps = sum(.is_manual),

      step_eroi_breakdown = paste(
        ifelse(.is_manual, "M", "P"),
        round(.erois, 2),
        sep = "=", collapse = "|"
      )
    ) %>%
    ungroup() %>%
    mutate(pathway_label = unname(PATHWAY_LABELS[pathway_id])) %>%
    select(
      global_combo_id, pathway_id, pathway_label, output_form,
      tool_ids, step_erois, bottleneck_kg_hr,
      combo_eroi, kg_in_per_kg_out,
      n_steps, n_manual_steps, step_eroi_breakdown
    ) %>%
    arrange(output_form, desc(combo_eroi), desc(bottleneck_kg_hr))
}

# =============================================================================
# 2. PATHWAY-LEVEL SUMMARY
# =============================================================================
# For each pathway, reports:
#   best_eroi / worst_eroi  -- the highest- and lowest-return combo in the
#                              pathway. Each corresponds to one real,
#                              traceable combo (tool list included), so these
#                              are directly usable.
#   mean_eroi               -- average combo_eroi across the pathway's combos,
#                              each combo weighted equally.
#   best_n_manual /         -- manual-step counts for the two named combos, so
#   worst_n_manual             a reader can see whether a high EROI is being
#                              carried by steps that were skipped as free.
#   n_tied_best /           -- how many combos share that exact EROI. Greater
#   n_tied_worst               than 1 means the named combo is one of several
#                              equally-good ones (see tie-break note below).
#
# TIE-BREAKING
#   Because manual steps contribute zero energy, combos differing only in
#   which axe/hatchet variant they use are exactly equal on EROI -- all three
#   P1a splitting options tie, for instance. Naming one of them as "the" best
#   combo would otherwise depend on nothing but row order, so ties are broken
#   by highest bottleneck_kg_hr: among energy-equivalent chains, the faster
#   one is reported. n_tied_best / n_tied_worst say when this happened.
#
# Design note (same reasoning as summarise_pathway_hours() in
# labour_hours_model.R): min/max of sub-components are deliberately NOT
# reported side by side, since the combo achieving one need not be the combo
# achieving another, and a table invites a reader to combine them as if they
# were co-achievable. Every figure here is either tied to one named combo or
# is an explicitly independent average. Use compute_combo_eroi() directly if
# the full per-combo detail is needed.

summarise_pathway_eroi <- function(combo_eroi_df) {
  combo_eroi_df %>%
    # Re-applied rather than assumed, so the which.max()/which.min() lookups
    # below resolve ties to the fastest combo regardless of how the caller
    # happened to sort the input.
    arrange(output_form, desc(combo_eroi), desc(bottleneck_kg_hr)) %>%
    group_by(pathway_id, pathway_label, output_form) %>%
    summarise(
      n_combos         = n(),
      best_eroi        = max(combo_eroi),
      best_eroi_combo  = global_combo_id[which.max(combo_eroi)],
      best_eroi_tools  = tool_ids[which.max(combo_eroi)],
      best_n_manual    = n_manual_steps[which.max(combo_eroi)],
      n_tied_best      = sum(abs(combo_eroi - max(combo_eroi)) <= 1e-9 * max(combo_eroi)),
      worst_eroi       = min(combo_eroi),
      worst_eroi_combo = global_combo_id[which.min(combo_eroi)],
      worst_eroi_tools = tool_ids[which.min(combo_eroi)],
      worst_n_manual   = n_manual_steps[which.min(combo_eroi)],
      n_tied_worst     = sum(abs(combo_eroi - min(combo_eroi)) <= 1e-9 * min(combo_eroi)),
      mean_eroi        = mean(combo_eroi),
      .groups = "drop"
    ) %>%
    arrange(output_form, desc(best_eroi))
}

# =============================================================================
# 3. TOOL FUEL OVER TIME
# =============================================================================
# The wood the tools themselves burn, month by month, in a simulate() run:
# the extra demand self-consumption adds on top of final demand. Every powered
# tool runs on gasified chunks (see build_combos()), so a combo burns
# fuel_per_kg / net_factor kg of chunks per kg it delivers -- net chunks for a
# chunk combo, strips for a strip combo (whose net_factor is 1). The fuel is
# attributed to the pathway whose tools burned it.
#
# Returns one row per month per pathway:
#   month, pathway_id, output_form
#   kg_produced   -- the pathway's output that month (net, for chunk pathways)
#   kg_tool_fuel  -- chunk fuel its tools burned
#   kg_delivered  -- wood delivered to final demand that month across all
#                    pathways (chunks net of the strip tools' fuel, plus
#                    strips); repeated on every row of the month, for shares

compute_tool_fuel_over_time <- function(sim_result, data) {
  combos <- build_combos(data$pathways) %>%
    select(global_combo_id, pathway_id, output_form, fuel_per_kg, net_factor)

  delivered <- sim_result %>%
    transmute(month,
              kg_delivered = kg_produced_chunks - kg_tool_fuel_strips + kg_produced_strips)

  out <- sim_result %>%
    select(month, all_of(paste0("kg_", combos$global_combo_id))) %>%
    pivot_longer(-month, names_to = "global_combo_id", values_to = "kg",
                 names_prefix = "kg_") %>%
    left_join(combos, by = "global_combo_id") %>%
    group_by(month, pathway_id, output_form) %>%
    summarise(kg_produced  = sum(kg),
              kg_tool_fuel = sum(kg * fuel_per_kg / net_factor),
              .groups = "drop") %>%
    left_join(delivered, by = "month") %>%
    arrange(month, pathway_id)

  attr(out, "run_label")   <- sim_result$run_label[1]
  attr(out, "strategy")    <- sim_result$strategy[1]
  attr(out, "x_end_month") <- analysis_end_month(sim_result)
  out
}

# =============================================================================
# 4. PLOT TOOL FUEL
# =============================================================================
# Saves tool_fuel.png / .pdf, two panels sharing the month axis:
#   top     chunk fuel the tools burned (Mt/month), stacked by pathway in the
#           order the strategy first used them, each band labelled at its
#           thickest month (inside the band where it is thick enough, beside
#           it otherwise)
#   bottom  all tool fuel as a share of the wood delivered to final demand,
#           with its peak labelled
# Pathway colours follow combo_survival.png (OKABE_ITO in pathway_id order);
# no legend.

plot_tool_fuel <- function(fuel_df, out_dir = ".") {

  subtitle <- scenario_subtitle(attr(fuel_df, "run_label"), attr(fuel_df, "strategy"))
  # Stop one month after the last fuel is burned (the fleets are gone by
  # then), rather than run on to the end of the demand ramp
  x_max    <- min(attr(fuel_df, "x_end_month") %||% max(fuel_df$month),
                  max(fuel_df$month[fuel_df$kg_tool_fuel > 0]) + 1)
  panels   <- c("Tool Fuel Burned (Mt/Month)", "Tool Fuel (% of Wood Delivered)")

  pathways <- sort(unique(fuel_df$pathway_id))
  colours  <- setNames(rep(OKABE_ITO, length.out = length(pathways)), pathways)
  # Dark text on light fills, white on dark ones
  ink      <- setNames(if_else(colSums(col2rgb(colours) * c(0.299, 0.587, 0.114)) < 140,
                               "white", "grey15"), pathways)

  used <- fuel_df %>%
    filter(month <= x_max) %>%
    group_by(pathway_id) %>%
    filter(any(kg_tool_fuel > 0)) %>%
    mutate(first_used = min(month[kg_tool_fuel > 0])) %>%
    ungroup()
  stack_order <- used %>% distinct(pathway_id, first_used) %>%
    arrange(first_used, pathway_id) %>% pull(pathway_id)

  stacked <- used %>%
    mutate(pathway_id = factor(pathway_id, levels = stack_order)) %>%
    arrange(month, pathway_id) %>%
    group_by(month) %>%
    mutate(ymax = cumsum(kg_tool_fuel) / 1e9, ymin = ymax - kg_tool_fuel / 1e9) %>%
    ungroup() %>%
    mutate(panel = factor(panels[1], levels = panels))

  # Label month: the middle of the run of months where the band is thickest
  y_span <- max(stacked$ymax)
  band_labels <- stacked %>%
    mutate(thick = ymax - ymin) %>%
    group_by(pathway_id) %>%
    filter(thick >= 0.98 * max(thick)) %>%
    slice(ceiling(n() / 2)) %>%
    ungroup() %>%
    mutate(y      = (ymin + ymax) / 2,
           label  = if_else(output_form == "strips", paste0(pathway_id, " (strips)"),
                            as.character(pathway_id)),
           inside = thick >= 0.08 * y_span)

  share <- fuel_df %>%
    filter(month <= x_max) %>%
    group_by(month) %>%
    summarise(pct = 100 * sum(kg_tool_fuel) / first(kg_delivered), .groups = "drop") %>%
    filter(is.finite(pct)) %>%
    mutate(panel = factor(panels[2], levels = panels))
  peak <- share %>% slice_max(pct, n = 1, with_ties = FALSE) %>%
    mutate(label = sprintf("Peak %.1f%%, month %d", pct, month))

  p <- ggplot(mapping = aes(x = month)) +
    geom_ribbon(data = stacked, aes(ymin = ymin, ymax = ymax, fill = pathway_id), alpha = 0.9) +
    geom_text(data = filter(band_labels, inside),
              aes(y = y, label = label, colour = I(ink[as.character(pathway_id)])),
              size = 3.2, fontface = "bold") +
    geom_text_repel(data = filter(band_labels, !inside),
                    aes(y = y, label = label, colour = pathway_id),
                    size = 3.2, fontface = "bold", nudge_y = 0.12 * y_span,
                    direction = "y", segment.size = 0.3, seed = 1) +
    geom_line(data = share, aes(y = pct), colour = "grey25", linewidth = 0.8) +
    geom_point(data = peak, aes(y = pct), colour = "grey25", size = 2) +
    geom_text(data = peak, aes(y = pct, label = label), colour = "grey25",
              size = 3.2, hjust = -0.08, vjust = -0.3) +
    facet_wrap(~ panel, ncol = 1, scales = "free_y") +
    expand_limits(y = 0) +
    scale_fill_manual(values = colours) +
    scale_colour_manual(values = colours) +
    scale_x_continuous(breaks = seq(0, x_max, by = 6),
                       expand = expansion(mult = c(0, 0.04))) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
    labs(subtitle = subtitle, x = "Month", y = NULL) +
    theme_chart()

  for (ext in c("png", "pdf")) {
    fname <- file.path(out_dir, paste0("tool_fuel.", ext))
    ggsave(fname, p, width = 10, height = 7, dpi = 150)
    message("Saved: ", fname)
  }
  invisible(fname)
}
