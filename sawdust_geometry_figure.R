# =============================================================================
# Sawdust geometry figure — standalone
# =============================================================================
# Draws the manuscript diagram for the sawdust method (Section 2.3): sawdust
# per chunk = the sum over saws of cuts x kerf x cross-sectional area cut,
# divided by the chunks produced, on the paper's example of bucking a stem
# into discs and chopping the discs into chunks.
#   (a) Side view of the stem. Each chainsaw cut of kerf k crosses the stem's
#       full cross-section A and frees one disc of thickness c, so each cut
#       makes k x A of sawdust. Dashed lines: where chopping will split the
#       discs along the grain.
#   (b) End view of one disc. Chopping on a grid of pitch c gives full chunks
#       and, at the surface of the stem, partial chunks, counted by volume,
#       so a disc yields A / c^2 chunks and each chunk carries k c^2 of
#       sawdust, k / c of its volume.
# The kerf is drawn far wider than it is: k = 0.3c here, while the model's
# kerfs are 0.02-0.18c (1.0-9.0 mm on a 5 cm chunk). The stem is 4.7c across.
#
# Base graphics only. Writes sawdust_geometry.pdf (vector) and
# sawdust_geometry.png (600 dpi), 17 x 7.5 cm.
#   Rscript sawdust_geometry_figure.R
# =============================================================================

C_SIDE  <- 1          # chunk edge c
KERF    <- 0.3        # kerf k, exaggerated
RADIUS  <- 2.35       # stem radius, in chunk edges
N_DISCS <- 5          # discs drawn in (a)

COL <- c(wood    = "#F4EBD9",   # side of the stem
         endgrain = "#E8D5B0",  # cut faces and full chunks
         partial = "#FAF5EC",   # partial chunks
         sawdust = "#E69F00",   # Okabe-Ito orange
         line    = "#3A3A3A",
         grid    = "#8C8C8C",
         text    = "#1A1A1A",
         dim     = "#555555")

TEXT_CEX <- 0.78     # ~8 pt at the 10 pt base size

# Horizontal dimension line with the label above it
dim_line <- function(x0, x1, y, label, offset = 0.22) {
  arrows(x0, y, x1, y, code = 3, length = 0.04, angle = 22, col = COL["dim"], lwd = 0.7)
  text((x0 + x1) / 2, y + offset, label, cex = TEXT_CEX, col = COL["text"], font = 3)
}

panel_letter <- function(label) {
  usr <- par("usr")
  text(usr[1], usr[4], label, adj = c(0, 1), font = 2, cex = 0.9, col = COL["text"], xpd = NA)
}

# =============================================================================
# (a) Side view
# =============================================================================
draw_side <- function() {
  pitch <- C_SIDE + KERF
  x_end <- N_DISCS * pitch + 1.1                  # uncut stem beyond the last cut
  plot.new()
  plot.window(xlim = c(-0.6, x_end + 0.25), ylim = c(-RADIUS - 1.3, RADIUS + 1.0), asp = 1)

  # Discs, the sawdust slots between them, and the uncut stem beyond
  for (i in seq_len(N_DISCS) - 1) {
    x0 <- i * pitch
    rect(x0, -RADIUS, x0 + C_SIDE, RADIUS, col = COL["wood"], border = COL["line"], lwd = 0.7)
    segments(x0, seq(-2, 2), x0 + C_SIDE, seq(-2, 2), col = COL["grid"], lty = 2, lwd = 0.5)
    rect(x0 + C_SIDE, -RADIUS, x0 + pitch, RADIUS, col = COL["sawdust"], border = NA)
  }
  x_rest <- N_DISCS * pitch
  rect(x_rest, -RADIUS, x_end, RADIUS, col = COL["wood"], border = NA)
  segments(x_rest, c(-RADIUS, RADIUS), x_end, c(-RADIUS, RADIUS), col = COL["line"], lwd = 0.7)
  segments(x_rest, -RADIUS, x_rest, RADIUS, col = COL["line"], lwd = 0.7)
  # break marks at the uncut end
  zig <- seq(-RADIUS, RADIUS, length.out = 9)
  lines(x_end + rep(c(0, 0.12), length.out = 9), zig, col = COL["line"], lwd = 0.7)

  # End face of the stem: the cross-section A
  t <- seq(0, 2 * pi, length.out = 200)
  polygon(0.42 * cos(t), RADIUS * sin(t), col = COL["endgrain"], border = COL["line"], lwd = 0.7)
  text(0, 0, "A", cex = TEXT_CEX + 0.1, col = COL["text"], font = 3)

  # Dimensions: one disc and one cut
  dim_line(pitch, pitch + C_SIDE, RADIUS + 0.35, "c")
  dim_line(pitch + C_SIDE, 2 * pitch, RADIUS + 0.35, "k", offset = 0.22)

  # Leader to one slot
  xs <- 3 * pitch - KERF / 2
  segments(xs, -RADIUS, xs, -RADIUS - 0.55, col = COL["dim"], lwd = 0.6)
  text(xs, -RADIUS - 0.8, quote("Sawdust, " * italic(k) %*% italic(A) * " per cut"),
       cex = TEXT_CEX, col = COL["text"])
  panel_letter("(a)")
}

# =============================================================================
# (b) End view of one disc
# =============================================================================
draw_end <- function() {
  plot.new()
  plot.window(xlim = c(-RADIUS - 0.2, RADIUS + 3.2), ylim = c(-RADIUS - 1.3, RADIUS + 1.0), asp = 1)
  t <- seq(0, 2 * pi, length.out = 400)
  # partial chunks: the whole disc first, full chunks drawn over it
  polygon(RADIUS * cos(t), RADIUS * sin(t), col = COL["partial"], border = NA)
  g <- seq(-ceiling(RADIUS), ceiling(RADIUS) - 1)
  for (x0 in g) for (y0 in g) {
    corners <- expand.grid(x = c(x0, x0 + 1), y = c(y0, y0 + 1))
    if (all(sqrt(corners$x^2 + corners$y^2) <= RADIUS))
      rect(x0, y0, x0 + 1, y0 + 1, col = COL["endgrain"], border = NA)
  }
  # chop lines, clipped to the disc
  for (v in seq(-floor(RADIUS), floor(RADIUS))) {
    h <- sqrt(RADIUS^2 - v^2)
    segments(v, -h, v, h, col = COL["grid"], lty = 2, lwd = 0.5)
    segments(-h, v, h, v, col = COL["grid"], lty = 2, lwd = 0.5)
  }
  polygon(RADIUS * cos(t), RADIUS * sin(t), col = NA, border = COL["line"], lwd = 0.7)

  # Labels at the right, with leaders
  lab_x <- RADIUS + 0.55
  segments(0.5, 0.5, lab_x - 0.1, 1.3, col = COL["dim"], lwd = 0.6)
  text(lab_x, 1.3, "Full chunk", adj = c(0, 0.5), cex = TEXT_CEX, col = COL["text"])
  px <- 1.5; py <- -1.6                            # inside a partial chunk
  segments(px, py, lab_x - 0.1, -1.3, col = COL["dim"], lwd = 0.6)
  text(lab_x, -1.3, "Partial chunk,", adj = c(0, 0.5), cex = TEXT_CEX, col = COL["text"])
  text(lab_x, -1.75, "counted by volume", adj = c(0, 0.5), cex = TEXT_CEX, col = COL["text"])
  panel_letter("(b)")
}

# =============================================================================
# DRAW
# =============================================================================

draw_figure <- function() {
  par(mar = c(0.2, 0.2, 0.2, 0.2), oma = c(0, 0, 0, 0), family = "sans")
  layout(matrix(1:2, nrow = 1), widths = c(1.3, 1.25))   # same scale in both panels
  draw_side()
  draw_end()
}

save_figure <- function(stem = "sawdust_geometry", width_cm = 17, height_cm = 7.5) {
  w <- width_cm / 2.54; h <- height_cm / 2.54
  pdf(paste0(stem, ".pdf"), width = w, height = h, pointsize = 10, useDingbats = FALSE)
  draw_figure(); dev.off()
  if (requireNamespace("ragg", quietly = TRUE)) {
    ragg::agg_png(paste0(stem, ".png"), width = w, height = h, units = "in", res = 600, pointsize = 10)
  } else {
    png(paste0(stem, ".png"), width = w, height = h, units = "in", res = 600, pointsize = 10, type = "cairo")
  }
  draw_figure(); dev.off()
  invisible(paste0(stem, c(".pdf", ".png")))
}

if (sys.nframe() == 0L) {
  files <- save_figure()
  cat("Wrote", paste(files, collapse = " and "), "\n")
}
