# =============================================================================
# Effective Kerf Model — standalone
# =============================================================================
# Works out the paper's sawdust figures (Section 2.3, Appendix D): the effective kerf
# width of every chunk-making tool combination, the sawdust it implies, and
# the smallest and largest across the pathways. Needs one input CSV only
# (kerf_input_template.csv); it does not source the main model.
#
# THE FORMULA
#   A chunk is a cube of edge c (5 cm). Every saw cut removes a slot w_kerf
#   wide and leaves a face on each of the two pieces either side of it. So a
#   chunk owns half of each slot along its faces, a quarter of each crossing
#   of two slots along its edges, and an eighth of each crossing of three at
#   its corners. Its share of the sawn lattice is a box c + w_axis long on each
#   axis, with w_axis half the summed kerf of its two faces on that axis (a
#   split face carries 0):
#
#       V_dust = (c + w_x)(c + w_y)(c + w_z) - c^3
#              = c^2 (w_x + w_y + w_z)              6 face slabs
#              + c (w_x w_y + w_y w_z + w_z w_x)    12 edge bars
#              + w_x w_y w_z                        8 corner cubes
#
#   With one kerf k on every face (every w_axis = k), the half-kerf h = k/2:
#       V_dust = 6 c^2 h + 12 c h^2 + 8 h^3 = (c + k)^3 - c^3
#   dust_pct is V_dust / c^3, split into dust_faces_pct, dust_edges_pct and
#   dust_corners_pct.
#
#   The face term alone is the first-order formula,
#       V_dust = 6 c^2 w_eff / 2,   w_eff = sum(w_kerf,tool x n_faces,tool) / 6
#   (6% per mm of w_eff at c = 5 cm). w_eff is still reported as the mean kerf
#   per face, but the sawdust needs the kerf per axis. Where every sawn face
#   is parallel (P1, P2) the edge and corner terms are 0, since a split face
#   adds no width.
#
# FACE RULES (FACE_RULES below)
#   The six faces of an interior chunk of a large log sit on three axes: the
#   two ends (across the grain) and two pairs of sides. Each process takes
#   faces in pathway order:
#     ringing       ends, 2c/L of them (rounds of length L)
#     discing       both ends (discs one chunk thick)
#     slabbing      one pair of sides (slabs one chunk thick), and ends 2c/L:
#                   the radial cuts that free each slab of length L. Made
#                   after the slab cuts, they cross only the slab, not the
#                   slots between slabs, which the per-axis product respects
#     splitting     both pairs of sides       (rounds -> sticks)
#     chopping      both pairs of sides       (discs  -> chunks)
#     ripping       the remaining pair of sides (slabs -> sticks)
#     crosscutting  the remaining ends
#     finishing     the remaining sides and ends (a saw cuts the slab to cubes)
#   A face carries the kerf of the tool on its step's row. Riving tools
#   (axes, hatchet, splitter) carry 0 in the CSV: they pull the wood apart.
#   A pathway with a process that has no rule (chipping) is skipped.
#
# ROUND LENGTH
#   Taken from the round_length param row if given. Otherwise derived per
#   chainsaw: the saw cuts the same cross-section per second whether ringing
#   or discing, so L = c x (ringing kg/hr) / (discing kg/hr), with discs one
#   chunk thick. Slabs are cut to the same length L (Section 2.2: 300 mm
#   slabs), so slabbing takes the slabbing chainsaw's L.
#
# RANGES (of w_eff and of the sawdust, each on its own)
#   low  = min over round lengths {central, alternatives} with every row at
#          its low kerf (or its central kerf where no low is given)
#   high = max over round lengths with every row at its high kerf
#
# INPUT CSV (one row per record; blank cells allowed where not used)
#   record           "param" or "step"
#   name             param rows: chunk_size (required), round_length (optional)
#   pathway_id, step, process, tool_id, gross_kg_hr
#                    step rows: as in R_Input_Pathways
#   value            param value, or the step's kerf (central)
#   low, high        alternatives for the range, same unit as value
#   unit             mm, cm or in
#   source_id        workbook Sources ID for value
#   range_source_id  Sources ID for low/high
#   note             free text, not read
#
# STRUCTURE
#   1. load_kerf_inputs()         -- read, convert units, check the CSV
#   2. derive_round_lengths()     -- L per chainsaw from ringing / discing
#   3. step_faces()               -- faces each process takes (FACE_RULES)
#   4. compute_effective_kerf()   -- every combo: w_eff, sawdust, range
#   5. summarise_kerf_pathways()  -- least / most sawdust per pathway
#   6. print_kerf_record()        -- the arithmetic for the extremes, with sources
#   7. run_effective_kerf()       -- all of the above; writes two CSVs
#
# USAGE
#   Rscript effective_kerf_model.R kerf_input_template.csv
#
#   source("effective_kerf_model.R")
#   out <- run_effective_kerf("kerf_input_template.csv")
#   out$pathways
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(stringr)
})

KERF_INPUT_CSV <- "Chipping_V6R - R_Input_Kerf.csv"
KERF_COLS      <- c("record", "name", "pathway_id", "step", "process", "tool_id",
                    "gross_kg_hr", "value", "low", "high", "unit",
                    "source_id", "range_source_id")
MM_PER_UNIT    <- c(mm = 1, cm = 10, `in` = 25.4)
AXES           <- c("ends", "side_a", "side_b")

# Faces each process takes from those still uncut, by axis. `left` is the
# faces left on each axis; `edge` the chunk edge and `L` the round length (cm).
FACE_RULES <- list(
  ringing      = function(left, edge, L) c(ends = 2 * edge / L),
  discing      = function(left, edge, L) c(ends = 2),
  slabbing     = function(left, edge, L) c(side_a = 2, ends = 2 * edge / L),
  splitting    = function(left, edge, L) left[c("side_a", "side_b")],
  chopping     = function(left, edge, L) left[c("side_a", "side_b")],
  ripping      = function(left, edge, L) left["side_b"],
  crosscutting = function(left, edge, L) left["ends"],
  finishing    = function(left, edge, L) left[c("side_b", "ends")]
)

# =============================================================================
# 1. LOAD
# =============================================================================

load_kerf_inputs <- function(path = KERF_INPUT_CSV) {
  if (!file.exists(path)) stop("Kerf input CSV not found: ", path)
  raw <- read_csv(path, col_types = cols(.default = col_character()),
                  na = c("", "NA"), trim_ws = TRUE, show_col_types = FALSE)
  missing <- setdiff(KERF_COLS, names(raw))
  if (length(missing)) stop("Kerf input CSV lacks columns: ", paste(missing, collapse = ", "))

  num <- function(x) suppressWarnings(as.numeric(str_remove_all(x, ",")))
  raw <- raw %>%
    mutate(record = str_to_lower(record),
           across(c(step, gross_kg_hr, value, low, high), num))
  bad <- setdiff(na.omit(raw$record), c("param", "step"))
  if (length(bad)) stop("Unknown record type(s): ", paste(bad, collapse = ", "))
  bad <- setdiff(na.omit(raw$unit), names(MM_PER_UNIT))
  if (length(bad)) stop("Unknown unit(s): ", paste(bad, collapse = ", "), " (use mm, cm or in)")

  params <- raw %>% filter(record == "param")
  param  <- function(nm) params %>% filter(name == nm)
  in_cm  <- function(x, unit) x * MM_PER_UNIT[unit] / 10

  chunk <- param("chunk_size")
  if (nrow(chunk) != 1 || is.na(chunk$value) || is.na(chunk$unit))
    stop("Need exactly one chunk_size param row with a value and a unit.")
  chunk_cm <- unname(in_cm(chunk$value, chunk$unit))

  rl       <- param("round_length")
  round_cm <- if (nrow(rl) == 1 && !is.na(rl$value)) unname(in_cm(rl$value, rl$unit)) else NA_real_
  round_alt_cm <- if (nrow(rl) == 1) unname(na.omit(in_cm(c(rl$low, rl$high), rl$unit))) else numeric(0)

  steps <- raw %>%
    filter(record == "step") %>%
    mutate(kerf_mm      = value * MM_PER_UNIT[unit],
           kerf_low_mm  = coalesce(low,  value) * MM_PER_UNIT[unit],
           kerf_high_mm = coalesce(high, value) * MM_PER_UNIT[unit]) %>%
    arrange(pathway_id, step)
  if (any(is.na(steps$pathway_id) | is.na(steps$step) | is.na(steps$process) | is.na(steps$tool_id)))
    stop("Every step row needs pathway_id, step, process and tool_id.")

  list(steps = steps, params = params, chunk_cm = chunk_cm,
       round_cm = round_cm, round_alt_cm = round_alt_cm,
       round_source = if (nrow(rl) == 1) rl$range_source_id else NA_character_,
       chunk_source = chunk$source_id)
}

# =============================================================================
# 2. ROUND LENGTH
# =============================================================================
# L per chainsaw = chunk edge x ringing rate / discing rate. Returns a named
# vector (cm) by tool_id; the round_length param row, if it has a value,
# overrides it for every saw.

derive_round_lengths <- function(inp) {
  ring_tools <- unique(inp$steps$tool_id[inp$steps$process == "ringing"])
  if (!is.na(inp$round_cm)) return(setNames(rep(inp$round_cm, length(ring_tools)), ring_tools))

  rate <- function(p) inp$steps %>% filter(process == p) %>%
    distinct(tool_id, gross_kg_hr) %>% { setNames(.$gross_kg_hr, .$tool_id) }
  ring <- rate("ringing"); disc <- rate("discing")
  gap  <- setdiff(names(ring), names(disc))
  if (length(gap))
    stop("No discing rate to derive the round length for: ", paste(gap, collapse = ", "),
         ". Give a round_length param value instead.")
  L <- inp$chunk_cm * ring / disc[names(ring)]
  if (length(L) > 1 && diff(range(L)) > 1e-6 * max(L))
    message("Round length differs by chainsaw: ",
            paste(sprintf("%s %.2f cm", names(L), L), collapse = ", "))
  L
}

# =============================================================================
# 3. FACES
# =============================================================================
# Faces each step of one combo takes, as a steps x axes matrix. `L` is the
# round length (cm) for this combo's ringing saw.

step_faces <- function(processes, edge, L) {
  left  <- setNames(c(2, 2, 2), AXES)
  faces <- matrix(0, nrow = length(processes), ncol = 3, dimnames = list(processes, AXES))
  for (i in seq_along(processes)) {
    take <- FACE_RULES[[processes[i]]](left, edge, L)
    if (any(take > left[names(take)] + 1e-9))
      stop("Step '", processes[i], "' takes more faces than are left uncut.")
    faces[i, names(take)] <- take
    left[names(take)]     <- left[names(take)] - take
  }
  if (abs(sum(faces) - 6) > 1e-9)
    stop("Faces do not sum to 6 for steps: ", paste(processes, collapse = " > "))
  faces
}

# w_eff (mm), the mean kerf per face, for one face matrix and kerf vector (mm)
weff_mm <- function(faces, kerf) sum(rowSums(faces) * kerf) / 6

# Width (cm) the chunk's share of the slots adds on each axis: half the summed
# kerf of the faces on that axis
w_axis_cm <- function(faces, kerf) colSums(faces * kerf) / 10 / 2

# Sawdust as fractions of chunk volume: faces, edges, corners and their sum,
# (c + w_x)(c + w_y)(c + w_z) / c^3 - 1
dust_terms <- function(faces, kerf, edge) {
  w <- unname(w_axis_cm(faces, kerf))
  t <- c(faces   = edge^2 * sum(w),
         edges   = edge * (w[1] * w[2] + w[2] * w[3] + w[3] * w[1]),
         corners = prod(w)) / edge^3
  c(t, total = sum(t))
}
dust_frac <- function(faces, kerf, edge) dust_terms(faces, kerf, edge)[["total"]]

# =============================================================================
# 4. EVERY COMBO
# =============================================================================
# One row per tool combination: the Cartesian product of tool options per
# step, within each pathway whose processes all have a face rule.

compute_effective_kerf <- function(inp) {
  st   <- inp$steps
  edge <- inp$chunk_cm
  L_by_tool <- derive_round_lengths(inp)

  ruled   <- st %>% group_by(pathway_id) %>% summarise(ok = all(process %in% names(FACE_RULES)), .groups = "drop")
  skipped <- ruled$pathway_id[!ruled$ok]
  if (length(skipped))
    message("Skipped (a process has no face rule, e.g. chipping): ", paste(skipped, collapse = ", "))

  bind_rows(lapply(ruled$pathway_id[ruled$ok], function(pw) {
    rows    <- st %>% filter(pathway_id == pw)
    options <- split(seq_len(nrow(rows)), rows$step)
    grid    <- expand.grid(options, KEEP.OUT.ATTRS = FALSE)

    bind_rows(lapply(seq_len(nrow(grid)), function(g) {
      r     <- rows[unlist(grid[g, ]), ]
      # the chainsaw that cuts rounds or slabs to length L
      ring  <- r$tool_id[r$process %in% c("ringing", "slabbing")]
      L     <- if (length(ring)) unname(L_by_tool[ring]) else NA_real_
      if (length(ring) && is.na(L)) stop("No round length for ", ring, " in ", pw)
      # the 16 in alternative is a firewood round length, so it applies to
      # rounds only; slabs are the 300 mm measured (Section 2.2)
      L_all <- if (any(r$process == "ringing")) c(L, inp$round_alt_cm) else L
      if (any(is.na(c(r$kerf_mm, r$kerf_low_mm, r$kerf_high_mm))))
        stop("Missing kerf for ", pw, ": ", paste(r$tool_id[is.na(r$kerf_mm)], collapse = ", "))

      fm     <- step_faces(r$process, edge, L)
      terms  <- 100 * dust_terms(fm, r$kerf_mm, edge)
      dust_f <- function(faces, kerf) dust_frac(faces, kerf, edge)
      over_L <- function(kerf, f, g) f(vapply(L_all, function(l) g(step_faces(r$process, edge, l), kerf), 0))

      tibble(
        pathway_id       = pw,
        tool_ids         = paste(r$tool_id, collapse = "|"),
        processes        = paste(r$process, collapse = "|"),
        faces            = paste(round(rowSums(fm), 4), collapse = "|"),
        kerf_mm          = paste(round(r$kerf_mm, 4), collapse = "|"),
        sources          = paste(unique(na.omit(r$source_id)), collapse = ", "),
        round_cm         = L,
        w_eff_mm         = weff_mm(fm, r$kerf_mm),
        w_eff_low_mm     = over_L(r$kerf_low_mm,  min, weff_mm),
        w_eff_high_mm    = over_L(r$kerf_high_mm, max, weff_mm),
        w_axis_mm        = paste(round(10 * w_axis_cm(fm, r$kerf_mm), 4), collapse = "|"),
        dust_pct         = terms[["total"]],
        dust_faces_pct   = terms[["faces"]],
        dust_edges_pct   = terms[["edges"]],
        dust_corners_pct = terms[["corners"]],
        dust_low_pct     = 100 * over_L(r$kerf_low_mm,  min, dust_f),
        dust_high_pct    = 100 * over_L(r$kerf_high_mm, max, dust_f)
      )
    }))
  }))
}

# =============================================================================
# 5. PER PATHWAY
# =============================================================================
# Least and most sawdust per pathway, each tied to one real combo, with the
# number of combos tied with it (e.g. P1's minimum holds for any splitter),
# its w_eff and its face term alone (the first-order formula).

summarise_kerf_pathways <- function(eff) {
  eff %>%
    group_by(pathway_id) %>%
    summarise(
      n_combos           = n(),
      min_dust_pct       = min(dust_pct),
      min_tools          = tool_ids[which.min(dust_pct)],
      n_tied_min         = sum(abs(dust_pct - min(dust_pct)) < 1e-9),
      min_w_eff_mm       = w_eff_mm[which.min(dust_pct)],
      min_dust_faces_pct = dust_faces_pct[which.min(dust_pct)],
      max_dust_pct       = max(dust_pct),
      max_tools          = tool_ids[which.max(dust_pct)],
      n_tied_max         = sum(abs(dust_pct - max(dust_pct)) < 1e-9),
      max_w_eff_mm       = w_eff_mm[which.max(dust_pct)],
      max_dust_faces_pct = dust_faces_pct[which.max(dust_pct)],
      .groups = "drop")
}

# =============================================================================
# 6. THE RECORD
# =============================================================================
# Prints the arithmetic for the smallest and largest combos, step by step,
# with each kerf's source, so the figures can be checked against the CSV.

print_kerf_record <- function(eff, inp) {
  st <- inp$steps
  L_by_tool <- derive_round_lengths(inp)
  cat(sprintf("Chunk edge c = %.2f cm (%s)\n", inp$chunk_cm, inp$chunk_source))
  if (length(L_by_tool))
    cat(sprintf("Round length L = %s%s\n",
                paste(sprintf("%.2f cm (%s)", L_by_tool, names(L_by_tool)), collapse = ", "),
                if (is.na(inp$round_cm)) ", from c x ringing / discing kg/hr" else ", from the round_length row"))
  if (length(inp$round_alt_cm))
    cat(sprintf("Alternative round length(s) for the range: %s (%s)\n",
                paste(sprintf("%.2f cm", inp$round_alt_cm), collapse = ", "), inp$round_source))

  show <- function(label, row) {
    tools <- str_split(row$tool_ids, fixed("|"))[[1]]
    procs <- str_split(row$processes, fixed("|"))[[1]]
    faces <- as.numeric(str_split(row$faces, fixed("|"))[[1]])
    r <- st %>% filter(pathway_id == row$pathway_id) %>%
      inner_join(tibble(process = procs, tool_id = tools), by = c("process", "tool_id"))
    cat(sprintf("\n%s: %s, w_eff = %.3f mm (range %.3f-%.3f)\n", label, row$pathway_id,
                row$w_eff_mm, row$w_eff_low_mm, row$w_eff_high_mm))
    for (i in seq_along(tools)) {
      k <- r[r$process == procs[i] & r$tool_id == tools[i], ][1, ]
      cat(sprintf("  %-12s %-22s %6.3f faces x %6.3f mm  (%s %s%s)\n", procs[i], tools[i], faces[i],
                  k$kerf_mm, format(k$value), k$unit,
                  if (!is.na(k$source_id)) paste0(", ", k$source_id) else ""))
      if (!is.na(k$low) || !is.na(k$high)) {
        alt <- function(x) if (is.na(x)) "-" else format(x)
        cat(sprintf("  %-35s range: low %s, high %s %s (%s)\n", "", alt(k$low), alt(k$high),
                    k$unit, k$range_source_id))
      }
    }
    cat(sprintf("  w_eff = (%s) / 6 = %.3f mm (mean kerf per face)\n",
                paste(sprintf("%.3f x %.3f", faces, as.numeric(str_split(row$kerf_mm, fixed("|"))[[1]])),
                      collapse = " + "), row$w_eff_mm))
    w <- as.numeric(str_split(row$w_axis_mm, fixed("|"))[[1]]) / 10
    cat(sprintf("  width added per axis (half the kerf of its two faces): %s\n",
                paste(sprintf("%s %.4f cm", AXES, w), collapse = ", ")))
    cat(sprintf("  sawdust = %s / %.4g - 1 = %.2f%% of chunk volume\n",
                paste(sprintf("(%.2f + %.4f)", inp$chunk_cm, w), collapse = ""), inp$chunk_cm^3,
                row$dust_pct))
    cat(sprintf("          = faces %.3f%% + edges %.3f%% + corners %.4f%% (faces alone = first-order formula)\n",
                row$dust_faces_pct, row$dust_edges_pct, row$dust_corners_pct))
    cat(sprintf("  range: %.2f-%.2f%%\n", row$dust_low_pct, row$dust_high_pct))
  }
  show("LEAST SAWDUST", eff %>% slice_min(dust_pct, n = 1, with_ties = FALSE))
  show("MOST SAWDUST",  eff %>% slice_max(dust_pct, n = 1, with_ties = FALSE))
  invisible(eff)
}

# =============================================================================
# 7. RUN
# =============================================================================

run_effective_kerf <- function(path = KERF_INPUT_CSV, out_dir = ".") {
  inp      <- load_kerf_inputs(path)
  eff      <- compute_effective_kerf(inp)
  pathways <- summarise_kerf_pathways(eff)

  old <- options(width = max(getOption("width"), 160)); on.exit(options(old))
  cat("Effective kerf from", path, "\n\n")
  print(as.data.frame(pathways %>% mutate(across(where(is.double), ~ round(.x, 3)))), row.names = FALSE)
  cat("\n")
  print_kerf_record(eff, inp)

  write.csv(eff,      file.path(out_dir, "kerf_combos.csv"),   row.names = FALSE)
  write.csv(pathways, file.path(out_dir, "kerf_pathways.csv"), row.names = FALSE)
  cat("\nWrote kerf_combos.csv and kerf_pathways.csv to", normalizePath(out_dir), "\n")
  invisible(list(inputs = inp, combos = eff, pathways = pathways))
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  run_effective_kerf(if (length(args)) args[1] else KERF_INPUT_CSV)
}
