# Wood Gasification Feasibility Model — Project Handoff

## Project Purpose

This project evaluates the feasibility of using wood gasification to produce
energy in a global catastrophe scenario. The core question is: given the world's
existing stock of wood-processing tools, how long can those tools meet energy
demand before they wear out?

The model is built in R and lives in `wood_gasification_model.R`. It takes four
CSV input files and produces a wide audit tibble (one row per month) for a
given scenario and strategy combination.

---

## Input Data (four CSVs)

### 1. Global Parameters (`Chipping_V6_-_R_Input_Global_Parameters.csv`)
Key constants: 10 working hours/day, 30 days/month (300 hrs/month), energy
conversion factors (16 MJ/kg wood, 10% electrical efficiency, etc.).

### 2. Pathways (`Chipping_V6_-_R_Input_Pathways.csv`)
Defines production methods as sequential steps. Each step specifies a tool,
its throughput in `gross_kg_hr` (per-unit rate), and the intermediate output
form. The pathways are:

- **P1a**: Chainsaw (bucking) → Axe/splitter (splitting) → Saw (crosscutting) → **chunks**
- **P1b**: Chainsaw (bucking) → Axe/splitter (splitting) → **strips** (stops after step 2)
- **P2**: Chainsaw (bucking into discs) → Hatchet (chopping) → **chunks**
- **P3**: Chainsaw (slabbing) → Finishing saw → **chunks**
- **P4**: Chainsaw (slabbing) → Axe+hatchet (splitting) → Saw (crosscutting) → **chunks**
- **P5**: Wood chipper (single step) → **chunks**

Key point: **chunks** = gasification fuel; **strips** = heating fuel (burned
directly in stoves). Scenarios specify demand for both separately. The CSV
uses `kg_yr_chips` to mean chunks — the model renames this to `kg_yr_chunks`
on load.

**P4 notes:**
- Step numbers were missing in the source CSV and are inferred: slabbing=1,
  splitting=2, crosscutting=3.
- P4 step 2 produces strips as an intermediate, but these are NOT suitable
  as heating fuel. The final output of P4 is always chunks (step 3).

Each pathway step has multiple tool options (e.g. petrol/battery/corded
chainsaw). The model takes the Cartesian product of tool choices across steps
to form all possible fully-specified **combos** (79 total across all pathways).

### 3. Scenarios (`Chipping_V6_-_R_Input_Scenarios.csv`)
Nine scenarios of increasing energy demand (kg/year of chunks and strips):

- `food_transport_only`: chunk demand for food transportation only (trucks);
  no strip demand. **This scenario is required by the ramp logic** — it
  anchors the ramp rate. See Demand Ramp below.
- `food_only` / `food_water`: chunks only, no heating
- `food_water_heat`, `food_heat`: adds strip demand (~847 billion kg/yr strips)
- `*_5elec` / `*_10elec` variants: marginally more chunks for partial electricity

Chunk demand is ~531 billion kg/yr across the main scenarios (barely varies).
Strip demand is either 0 or ~847 billion kg/yr.

### 4. Tools (`Chipping_V6_-_R_Input_Tools.csv`)
For each tool: installed base (global count), and one or more components with
`total_component_hours` (aggregate hours across all units of that component
worldwide) and `component_life_hrs` (hours per unit before replacement needed).

**Important**: `tool_id` is not unique in this table — each tool has multiple
rows, one per component. `build_tool_capacity()` collapses these to one row
per tool_id. The binding component (shortest effective life) is fixed at
initialisation; all components deplete at the same rate since they run together.

Manual tools (axes, hatchets) have `total_component_hours = 1e22` — effectively
infinite. They also have `labour_multiplier = 2` (two workers per tool) which
is stored but not yet used as a constraint.

---

## Model Architecture

### Core Concept
A monthly time-step simulation. Each month, the model:
1. Computes ramped chunk demand for this month (see Demand Ramp)
2. Sets a production target = `monthly_demand × production_multiplier`
3. Runs production pathways to meet the target, depleting tool fleets
4. Updates the stockpile (accumulates freely, no cap)
5. Records a full audit row

### Usage

```r
source("wood_gasification_model.R")

dat    <- load_data()       # reads the four CSVs; set DATA_DIR at top of file
result <- simulate("food_only", "throughput_first", dat)

plot_results(result)        # saves chunks and strips PNGs to working directory
```

Note: avoid naming your loaded data `data` — that shadows R's built-in `data()`
function and causes a cryptic error inside `simulate()`.

`simulate()` is the main entry point. It accepts a `scenario_id` string and
a `strategy` string, plus the pre-loaded data list. All other parameters
(max_months, hours_per_month, production_multiplier, ramp_delay_months,
transport_scenario) default to the constants defined at the top of the file
and can be overridden per call.

### Demand Ramp

Chunk demand is ramped from zero up to the scenario ceiling over time, rather
than applying full demand from month 1. This reflects the real-world constraint
that gasifier capacity must be built before wood chunks can be consumed.

**Rationale** (grounded in Nelson et al. 2024, *Biomass* 4):
- Days 0–60 (~2 months): no chunk demand. Gasifier designs are being
  disseminated globally.
- Day 60–106 (~1.5 months): trucks are converted to gasification. Demand
  climbs from zero to the `food_transport_only` scenario ceiling.
- Day 106 onward: remaining demand categories (tractors, water, heating,
  electricity) are progressively converted. The model assumes all subsequent
  demand tiers climb at the same rate established during truck conversion.

**Implementation:**

```
ramp_rate_kg_month = transport_ceiling_kg_yr / 12 / (46/30)
monthly_demand_chunks = min(scenario_ceiling, ramp_rate_kg_month × months_into_ramp)
```

where `months_into_ramp = max(0, month - ramp_delay_months)`.

Strips are **not** ramped — full scenario strip demand applies from month 1
(heating demand is assumed to begin immediately at catastrophe).

**Parameters** (set at top of file, overridable per `simulate()` call):

| Parameter | Default | Meaning |
|-----------|---------|---------|
| `RAMP_DELAY_MONTHS` | 2 | Months of zero chunk demand before ramp begins |
| `TRANSPORT_SCENARIO` | `"food_transport_only"` | Scenario whose chunk ceiling anchors the ramp rate |

The `food_transport_only` scenario **must exist** in the scenarios CSV. If it
is missing, `simulate()` will error with a descriptive message.

### Key Design Decisions

**Production target is fixed, not reactive to stockpile.**
Each month the model targets `demand × production_multiplier` (default 3×),
regardless of how much is in the stockpile. The stockpile accumulates as
a buffer and draws down when tools can no longer produce. During the ramp
period, the target grows with ramped demand, so early months do not
massively over-produce relative to what gasifiers can actually consume.

**Fleet-scale throughput determines the bottleneck.**
Throughputs are assessed at fleet scale (per-unit rate × installed base),
not per unit. A bandsaw with 12M units running at 105 kg/hr each contributes
1.3 billion kg/hr to the fleet — potentially more than a faster but rarer tool.

**Constraint resolution is a single-pass ratio check.**
For each combo, ideal fleet-hours per step are computed from the production
target. Each step is checked simultaneously against two ceilings:
the 300hr/month cap and remaining fleet hours. The most restrictive step
(highest ratio of ideal/ceiling) scales all steps down proportionally.

**Combos are re-ranked after every run (Option B).**
Tool state changes as each combo runs. Re-ranking before each combo selection
ensures the ranking always reflects current depletion — more defensible for
audit purposes than ranking once per month.

**Proportional depletion across steps.**
Steps in a pathway run sequentially, not in parallel. A chainsaw feeding a
slow bandsaw only needs to run a fraction of the time. Each step's fleet hours
are depleted proportionally: `actual_fleet_hrs[step] = ideal_fleet_hrs[step]
/ max_constraint_ratio`, where ideal hours already encode the proportional
relationship via `target / fleet_tput_per_step × installed_base`.

### Key Data Structures

**`tool_capacity`** (one row per tool_id, built internally by simulate()):
- `installed_base_med`: global unit count
- `effective_life_hrs`: hours per unit until binding component fails
- `total_fleet_hrs`: `effective_life_hrs × installed_base`
- `remaining_fleet_hrs`: depleted each month (the simulation state variable)
- `binding_component`: name of the first-to-fail component

**`combos`** (one row per fully-specified pathway + tool selection, 79 rows):
- `global_combo_id`: human-readable short-code ID, e.g. `P1a_csp_wsp_bwi`
- `tool_ids`: pipe-delimited tool_ids in step order
- `step_tputs`: pipe-delimited per-unit throughputs (parallel to tool_ids)
- `bottleneck_kg_hr`: `min(step_tputs)` — per-unit throughput of slowest step
- `output_form`: `"chunks"` or `"strips"`

**Short code legend** (used in combo column names):

| Code | Tool |
|------|------|
| csp | chainsaw_petrol |
| csb | chainsaw_battery |
| csc | chainsaw_corded |
| axs | axe_splitting |
| axf | axe_felling |
| axh | axe_and_hatchet |
| hat | hatchet |
| wsp | woodsplitter |
| bwi | bandsaw_industrial |
| bwr | bandsaw_residential |
| skl | skillsaw |
| drs | dropsaw |
| tbi | tablesaw_industrial |
| tbr | tablesaw_residential |
| wcp | woodchipper |

### Audit Tibble Schema (output of simulate())

One row per month. Columns in order:

**Summary (12 columns):**
- `month`, `scenario_id`, `strategy`
- `kg_ceiling_chunks` — scenario ceiling (constant; the eventual full demand)
- `kg_target_chunks`, `kg_target_strips` — ramped monthly demand
- `kg_stockpiled_chunks`, `kg_stockpiled_strips` — carry-in stockpile (start of month)
- `kg_produced_chunks`, `kg_produced_strips` — produced this month
- `production_sufficient` — boolean: `(stockpile_start + produced) >= demand` for both types
- `n_dead_combos` — combos with at least one exhausted tool (end of month)

**Per-combo state (79 columns):** `state_<global_combo_id>`
- `"idle"` — viable but not selected this month
- `"contributing"` — ran and produced output this month
- `"dead"` — at least one step tool has no remaining fleet hours

**Per-combo production (79 columns):** `kg_<global_combo_id>`
- kg produced by this combo this month (0 if idle or dead)

**Per-tool remaining hours (15 columns):** `remaining_hrs_<tool_id>`
- Remaining fleet hours at **start of month** (the state used for ranking decisions)

### Strategies

- **`throughput_first`**: rank combos by `bottleneck_kg_hr` descending — maximise
  production rate; burns the most capable tools first
- **`longevity_first`**: rank by `min_remaining_life` descending — prefer combos
  whose most-constrained tool is least worn; protects fresh tools
- **`proportional`**: STUB — currently falls back to `throughput_first`

`min_remaining_life` is in bottleneck-equivalent hours: each step's remaining
fleet hours scaled by `(bottleneck_kg_hr / step_tput)` before taking the minimum.
This ensures longevity ranking is consistent with actual depletion rates.

### Pathway Blocking

A combo is blocked (filtered from the ranked list) when any step tool has
`remaining_fleet_hrs == 0`. This propagates correctly: if all chainsaws die,
every combo in P1a, P1b, P2, P3, and P4 becomes unavailable even if their
downstream tools still have life.

This is expected behaviour, not a bug. Tools like `bandsaw_residential`,
`dropsaw`, `tablesaw_industrial`, and `tablesaw_residential` may never deplete
under `throughput_first` simply because their combos are always outranked —
and once chainsaws die, those combos become unavailable regardless. Their
remaining hours represent stranded capacity, which is an interesting
real-world finding: downstream tool lifetime is wasted when upstream tools
(chainsaws) are exhausted first.

---

## Functions

| Function | Arguments | Purpose |
|---|---|---|
| `load_data(data_dir)` | path to CSV folder | Reads all 4 CSVs, infers P4/P5 step numbers, renames kg_yr_chips → kg_yr_chunks. Returns named list. |
| `build_tool_capacity(tools)` | tools tibble | Collapses to one row per tool_id, computes effective_life_hrs, binding_component, total/remaining fleet hrs. Internal to simulate(). |
| `build_combos(pathways)` | pathways tibble | Cartesian product of tool choices across steps. 79 combos. Stores tool_ids, step_tputs, bottleneck_kg_hr. Internal to simulate(). |
| `rank_combos(combos, tool_state, strategy)` | combos tibble, named vector, string | Filters to viable combos, computes min_remaining_life, sorts by strategy. Called after every combo run. |
| `simulate(scenario_id, strategy, data, ...)` | strings, data list, optional params | Main entry point. Runs monthly loop, returns wide audit tibble. Optional params: hours_per_month, max_months, production_multiplier, ramp_delay_months, transport_scenario. |
| `plot_results(result, title, out_dir)` | audit tibble, optional string, optional path | Saves one PNG per active output type to out_dir. Each plot: bars = monthly production, dashed line = monthly demand (right axis), solid line = stockpile (left axis). Right axis is exact (not scaled). |

---

## Known Limitations and Open Items

1. **`proportional` strategy not implemented** — falls back to `throughput_first`.
   True proportional allocation would split tool-hours across pathways in
   proportion to stockpile deficit. Marked for future work.

2. **Installed component wear not modelled** — `total_component_hours` is
   computed as `total_stock_units × component_life_hrs`, assuming every
   component is brand new. In reality, installed components are at various
   stages of wear at catastrophe time. Results are an optimistic upper bound.
   Future fix: apply a per-tool `avg_remaining_fraction` to the installed
   portion only (e.g. 0.5 = average unit half worn).

3. **Labour constraint not modelled** — `labour_multiplier` is stored (manual
   tools require 2 workers per unit) but no global labour supply is checked.
   Could be added as a global parameter.

4. **No repair or restocking** — pure depletion model. Once a component stock
   is exhausted it's gone. Appropriate for the catastrophe assumption.

5. **Ramp is linear and uniform above the transport tier** — the model assumes
   all demand categories beyond food transport deploy gasifiers at the same
   rate as the truck conversion phase. In reality, agricultural, water, and
   electricity applications may deploy faster or slower. The ramp parameters
   (`ramp_delay_months`, `transport_scenario`) are exposed for sensitivity
   analysis.

6. **`run_all()` not yet built** — to run all scenario × strategy combinations,
   currently call `simulate()` in a loop manually. `run_all()` is the obvious
   next step.

---

## Bugs Fixed During Development

- **Fleet scaling missing from production**: `kg_produced` was computed as
  `hrs_run × bottleneck_kg_hr` (single unit) instead of fleet-scale.
  Fixed by multiplying by `installed_base`.

- **`ideal_fleet_hrs` computed as per-unit hours**: `target / fleet_tput`
  gives per-unit hours since `fleet_tput` already has installed base baked in.
  Fixed: `(target / fleet_tputs) × installed_base` gives fleet hours throughout.

- **Uniform step depletion**: All tools in a combo were depleted by the same
  hours, massively over-depleting fast upstream tools. Fixed with proportional
  depletion via the constraint ratio scaling.

- **`case_when` eager evaluation** (earlier prototype): R evaluates all branches
  before testing conditions. References to `tput_3` in a 2-step pathway crashed
  the combo builder. Resolved by restructuring with `crossing()` and
  `rowwise()` mutates instead.

- **Loose top-level calls**: `data <- load_data()`, `simulate()`, and
  `plot_results()` were executing at source-time, causing errors if CSVs
  were absent. A recursive `source("wood_gasification_model.R")` call was
  also present. All removed; runnable examples are now in an `if (FALSE)`
  block at the bottom of the file.

- **`data` variable name clash**: naming the loaded data list `data` shadows
  R's built-in `data()` function. After `rm(list = ls())`, `simulate()` would
  receive the base R function instead of the data list, producing the error
  `object of type 'closure' is not subsettable`. Convention is now to use
  `dat` for the loaded data list.
