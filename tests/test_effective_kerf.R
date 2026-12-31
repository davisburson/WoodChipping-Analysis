# =============================================================================
# Unit tests for the sawdust formula in effective_kerf_model.R, on cases whose
# answers can be worked out by hand. Run from the repo root:
#   Rscript tests/test_effective_kerf.R
# Plain stopifnot() checks -- no test framework needed. Prints "All effective
# kerf tests passed." on success; stops at the first failure otherwise.
# =============================================================================

if (!exists("dust_terms")) source("effective_kerf_model.R")

near  <- function(a, b, tol = 1e-12) abs(a - b) <= tol * max(1, abs(b))
c_cm  <- 5
k_mm  <- 4                       # one kerf for the uniform cases
k     <- k_mm / 10               # cm
h     <- k / 2                   # each chunk's half of a slot
faces <- function(ends, side_a, side_b) matrix(c(ends, side_a, side_b), nrow = 1,
                                               dimnames = list("cut", AXES))

# --- 1. One kerf on all six faces: (c + k)^3 - c^3 = 6c^2 h + 12c h^2 + 8h^3 ---
t <- dust_terms(faces(2, 2, 2), k_mm, c_cm) * c_cm^3
stopifnot(near(t[["total"]],   (c_cm + k)^3 - c_cm^3),
          near(t[["faces"]],   6 * c_cm^2 * h),
          near(t[["edges"]],   12 * c_cm * h^2),
          near(t[["corners"]], 8 * h^3))

# --- 2. Only the ends sawn (P1, P2): no edges or corners, first-order is exact -
t <- dust_terms(faces(2, 0, 0), k_mm, c_cm) * c_cm^3
stopifnot(near(t[["total"]], 2 * c_cm^2 * h), t[["edges"]] == 0, t[["corners"]] == 0)

# --- 3. Unequal kerf per axis equals a voxel count of the sawn lattice ---------
# Slab slots 1.8 mm, rip and crosscut slots 0.6 mm, on a 5 mm cube (10 voxels
# per mm). Every voxel in any slot is sawdust; the count per chunk must equal
# the product formula, whatever order the cuts were made in.
cv <- 50; wv <- c(ends = 6, side_a = 18, side_b = 6); n <- 3
in_slot <- function(w) ((seq_len(n * (cv + w)) - 1) %% (cv + w)) < w
removed <- outer(outer(in_slot(wv[["ends"]]), in_slot(wv[["side_a"]]), "|"), in_slot(wv[["side_b"]]), "|")
fm <- matrix(c(2, 0, 0, 0, 2, 0, 0, 0, 2), nrow = 3, dimnames = list(NULL, AXES))
stopifnot(near(dust_frac(fm, kerf = wv / 10, edge = cv / 100) * cv^3, sum(removed) / n^3, 1e-9),
          sum(removed) / n^3 > cv^2 * sum(wv))   # more than the face term alone

# --- 4. The paper's extremes: P1 3.741% (faces only), P3 36.017% = 32.735 + 3.186 + 0.096 -
# P3's slabbing chainsaw also makes the radial cuts that free each 30 cm slab:
# 1/3 of the end faces (2c/L), the finishing saw the other 5/3.
p1 <- dust_terms(matrix(c(1/3, 0, 0, 0, 2, 2, 5/3, 0, 0), nrow = 3, byrow = TRUE,
                        dimnames = list(NULL, AXES)), c(5, 0, 1.2446), c_cm) * 100
p3 <- dust_terms(matrix(c(1/3, 2, 0, 5/3, 0, 2), nrow = 2, byrow = TRUE,
                        dimnames = list(NULL, AXES)), c(9, 3.2004), c_cm) * 100
stopifnot(abs(p1[["total"]] - 3.741) < 5e-4, p1[["edges"]] == 0,
          abs(p3[["total"]] - 36.017) < 5e-4, abs(p3[["faces"]] - 32.735) < 5e-4,
          abs(p3[["edges"]] - 3.186) < 5e-4, abs(p3[["corners"]] - 0.096) < 5e-4)

# --- 5. P3 cut by cut, in processing order, equals the per-axis product --------
# One column of 6 chunks along the grain (cm). Each cut's sawdust is its kerf
# times the area of the piece it actually crosses at that stage:
#   slab cuts (chainsaw, along the grain) cross uncut wood: (c + ke) x Z
#   the radial cut that frees the slab crosses the slab only, c x (c + ke):
#     the slots between slabs are already empty, so nothing is counted twice
#   rip cuts (saw) cross the 30 cm slab: c x (6c + 5 ke)
#   5 cross-cuts (saw) cross a c x c strip
# Z, the column's length, holds 6 chunks, 1 chainsaw cut and 5 saw cuts.
kc <- 0.9; ke <- 0.32004; Z <- 6 * c_cm + kc + 5 * ke
by_cut <- kc * (c_cm + ke) * Z + kc * c_cm * (c_cm + ke) +
          ke * c_cm * (6 * c_cm + 5 * ke) + 5 * ke * c_cm^2
stopifnot(near(by_cut / (6 * c_cm^3) * 100, p3[["total"]], 1e-9))

# --- 6. The rules themselves give those faces and that number ------------------
# Slabbing takes the slab faces and the radial cuts that free each 30 cm slab
# (2c/L of the ends); the finishing saw takes the rest.
fm <- step_faces(c("slabbing", "finishing"), edge = c_cm, L = 30)
stopifnot(near(fm["slabbing", "side_a"], 2), near(fm["slabbing", "ends"], 1/3),
          near(fm["finishing", "side_b"], 2), near(fm["finishing", "ends"], 5/3))
all_combos <- suppressMessages(compute_effective_kerf(load_kerf_inputs("kerf_input_template.csv")))
top <- all_combos[all_combos$tool_ids == "chainsaw_petrol|tablesaw_industrial", ]
stopifnot(nrow(top) == 1, near(top$dust_pct, p3[["total"]], 1e-9),
          near(top$round_cm, 30, 1e-6))

cat("All effective kerf tests passed.\n")
