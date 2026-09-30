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
#   1. compute_combo_eroi()      -- per-combo EROI, one row per combo
#   2. summarise_pathway_eroi()  -- best/worst range per pathway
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
