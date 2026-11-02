# =============================================================================
# Unit tests for the fleet-attrition engine (section 4b of
# wood_gasification_model_0721.R), on small synthetic fleets whose answers
# can be worked out by hand. Run from the repo root:
#   Rscript tests/test_fleet_engine.R
# Plain stopifnot() checks -- no test framework needed. Prints "All fleet
# engine tests passed." on success; stops at the first failure otherwise.
# =============================================================================

if (!exists("make_fleet_engine")) source("wood_gasification_model_0721.R")

# One row per (tool, component), with the V6R fleet columns. installed_base
# fitted parts start evenly worn (average health 0.5), so day-0 fitted hours
# are installed_base x units x life x 0.5.
fleet_tools <- function(...) {
  tibble(...) %>%
    mutate(
      tool_name             = tool_id,
      energy_type           = "Test",
      labour_multiplier     = 1,
      units_per_tool        = if ("units_per_tool" %in% names(.)) units_per_tool else 1,
      non_binding           = if ("non_binding"    %in% names(.)) non_binding    else 0,
      wear_applies          = if ("wear_applies"   %in% names(.)) wear_applies   else 1,
      total_stock_units     = spare_units + installed_base_med * units_per_tool * wear_applies * 0.5,
      total_component_hours = total_stock_units * component_life_hrs
    )
}

PARAMS     <- c(wear_state_installed = 0.5)
BIG_MONTH  <- 1e9          # a monthly cap that never binds
near       <- function(a, b, tol = 1e-9) abs(a - b) <= tol * max(1, abs(b))

# --- 1. One tool, one part, no spares: delivers exactly its fitted hours ------
tools <- fleet_tools(tool_id = "t1", component = "part", installed_base_med = 100,
                     component_life_hrs = 10, spare_units = 0)
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH)
stopifnot(near(eng$initial_hrs[["part"]], 500))
stopifnot(near(eng$run("t1", Inf), 500))
stopifnot(eng$audit()$n_active_[["t1"]] == 0)
eng$check()

# --- 2. Same with 50 fresh spares: +500 hours -----------------------------------
tools$spare_units <- 50
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH)
stopifnot(near(eng$run("t1", Inf), 1000))
stopifnot(eng$audit()$n_active_[["t1"]] == 0)
eng$check()

# --- 3. Fleet shrinks gradually once spares are gone (not all at once) ---------
tools$spare_units <- 0
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH)
eng$run("t1", 250)                       # half the hours: about 30% of units gone
n_left <- eng$audit()$n_active_[["t1"]]
stopifnot(n_left > 50, n_left < 90)
eng$check()

# --- 4. Monthly cap: 300 h per unit, and it shrinks with the fleet ---------------
tools <- fleet_tools(tool_id = "t1", component = "part", installed_base_med = 10,
                     component_life_hrs = 1e6, spare_units = 0)
eng <- make_fleet_engine(tools, PARAMS, 300)
stopifnot(near(eng$deliverable("t1", 1e9), 3000))   # dry run: 10 units x 300 h
stopifnot(near(eng$month_rem()[["t1"]], 3000))       # ...and it changed nothing
stopifnot(near(eng$run("t1", 1e9), 3000))
stopifnot(near(eng$month_rem()[["t1"]], 0))
eng$start_month()
stopifnot(near(eng$month_rem()[["t1"]], 3000))

# --- 5. Salvage: a tool dying of its chain gives its motor back ----------------
tools <- fleet_tools(tool_id   = "saw", component = c("chain", "motor"),
                     installed_base_med = 100, component_life_hrs = c(10, 100),
                     spare_units = 0)
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH)
stopifnot(near(eng$run("saw", Inf), 500))            # chain hours bind
a <- eng$audit()
# Saws run up to 10 h before their chains go, so ~10% of motors (those with
# under 10 h left) wear out on the way and are swapped for salvaged ones:
# about 90 motors end up back in the spare pool.
stopifnot(a$n_active_[["saw"]] == 0, a$spare_units_[["motor"]] > 85, a$spare_units_[["motor"]] < 95)
stopifnot(a$stranded_hrs_[["motor"]] > 0)            # nobody left to use them
eng$check()

# --- 6. Salvaged parts are reused by the surviving tools ------------------------
# Motors (life 10) bind before chains (life 100); each saw that dies of its
# motor returns its part-worn chain, but chains never run short, so total
# hours = motor hours. The chains salvaged must equal the dead saws' chains.
tools <- fleet_tools(tool_id = "saw", component = c("chain", "motor"),
                     installed_base_med = 100, component_life_hrs = c(100, 10),
                     spare_units = c(0, 20))
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH)
stopifnot(near(eng$run("saw", Inf), 500 + 200))
eng$check()

# --- 7. Cannibalising: a working type strips an idle type sharing the part ------
tools <- fleet_tools(tool_id = c("a", "a", "b", "b"), component = c("chain", "motor_a", "chain", "motor_b"),
                     installed_base_med = c(100, 100, 100, 100),
                     component_life_hrs = c(10, 1e6, 10, 1e6), spare_units = 0)
stopifnot(near(make_fleet_engine(tools, PARAMS, BIG_MONTH, cannibalize = FALSE)$run("a", Inf), 500))
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH, cannibalize = TRUE)
stopifnot(near(eng$run("a", Inf), 1000))             # a's chains + b's chains
stopifnot(eng$audit()$n_active_[["b"]] == 0)         # every b was stripped
eng$check()

# --- 8. Knife sets: 2 knives per chipper means half the chipper-hours -------------
tools <- fleet_tools(tool_id = "chipper", component = "knives", installed_base_med = 100,
                     units_per_tool = 2, component_life_hrs = 10, spare_units = 0)
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH)
stopifnot(near(eng$run("chipper", Inf), 500))         # 200 knives x 10 h x 0.5 / 2
pooled <- make_pooled_engine(tools, BIG_MONTH)
stopifnot(near(pooled$tool_rem()[["chipper"]], 500))  # the pooled engine agrees

# --- 9. Battery charging limit ----------------------------------------------------
tools <- fleet_tools(tool_id = "bsaw", component = "battery", installed_base_med = 100,
                     units_per_tool = 2.5, component_life_hrs = 1e6, spare_units = 0)
duty <- function(r, c, chargers) {
  make_fleet_engine(tools, c(PARAMS, battery_runtime_hr = r, battery_charge_hr = c,
                             battery_chargers_per_tool = chargers), 300)$audit()$duty_[["bsaw"]]
}
stopifnot(near(duty(0.25, 1e-12, 1e9), 1))                 # instant charging: no limit
stopifnot(near(duty(0.25, 1, 1), 0.25))                    # 1 charger: r / c
stopifnot(near(duty(0.25, 1, 10), 2.5 * 0.25 / 1.25))      # packs bind: 2.5 r / (r + c)

# Packs wear one pack-hour per saw-hour; saws stop when packs are gone.
tools$component_life_hrs <- 4
eng <- make_fleet_engine(tools, c(PARAMS, battery_runtime_hr = 0.25, battery_charge_hr = 1e-12,
                                  battery_chargers_per_tool = 1e9), BIG_MONTH)
stopifnot(near(eng$run("bsaw", Inf), 500))                 # 250 packs x 4 h x 0.5
stopifnot(eng$audit()$n_active_[["bsaw"]] == 0)
eng$check()

# --- 10. Consumable stock-out stops every tool that needs it --------------------
tools <- fleet_tools(tool_id = "psaw", component = c("chain", "oil"),
                     installed_base_med = 100, component_life_hrs = c(1e6, 1),
                     spare_units = c(0, 300), wear_applies = c(1, 0))
eng <- make_fleet_engine(tools, PARAMS, BIG_MONTH)
stopifnot(near(eng$run("psaw", Inf), 300))
a <- eng$audit()
# All 100 chains are salvaged with their hours intact. Moving parts onto the
# spare pool's grid splits each across two neighbouring cells; for parts in
# the bottom cell part of that split lands on zero life and is dropped, so up
# to ~1/(2 x n_bins) of the *count* goes while the hours are kept exactly.
stopifnot(a$n_active_[["psaw"]] == 0, a$spare_units_[["chain"]] > 98.5)
eng$check()

# --- 11. Bin count only changes resolution, not totals ----------------------------
tools <- fleet_tools(tool_id = "saw", component = c("chain", "motor"),
                     installed_base_med = 1000, component_life_hrs = c(7, 61),
                     spare_units = c(300, 50))
totals <- vapply(c(10, 25, 50, 100), function(b)
  make_fleet_engine(tools, PARAMS, BIG_MONTH, n_bins = b)$run("saw", Inf), numeric(1))
stopifnot(all(abs(totals / totals[4] - 1) < 1e-9))

# --- 12. A request that underflows per unit returns instead of looping ----------
# 1e-319 h over 70M units is 0 h each in double precision; this used to spin
# forever (it hung simulate() on food + transport + heat in month 22).
tools <- fleet_tools(tool_id = "saw", component = "chain", installed_base_med = 7e7,
                     component_life_hrs = 10, spare_units = 0)
eng <- make_fleet_engine(tools, PARAMS, 300)
stopifnot(eng$deliverable("saw", 1e-319) == 1e-319, eng$run("saw", 1e-319) == 1e-319)
eng$check()

cat("All fleet engine tests passed.\n")
