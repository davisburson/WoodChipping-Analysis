# Wood Gasification / Chipping Feasibility Model

Estimates how long the world's existing wood-processing tool stock could meet
wood-energy demand (gasifier "chunks" + heating "strips") after a global
catastrophe, across production pathways, demand scenarios, and combo-selection
strategies.

## File map

### Active R scripts (source in this order)
| File | Role |
|---|---|
| [wood_gasification_model_0721.R](wood_gasification_model_0721.R) | **Primary model.** Loads data, builds tool/pathway combos, runs the monthly simulation, plots results. |
| [labour_hours_model.R](labour_hours_model.R) | **Companion.** Requires `wood_gasification_model_0721.R` sourced first (uses its `build_combos()`). Computes manual vs. tool-assisted operator-hours per tonne, statically and over the course of a `simulate()` run. |
| [eroi_model.R](eroi_model.R) | **Companion.** Requires `wood_gasification_model_0721.R` and `labour_hours_model.R` sourced first (uses `build_combos()`, `PATHWAY_LABELS`, `MANUAL_TOOL_IDS`). Computes energy return on energy invested per combo and the best/worst EROI range per pathway. |
| [wear_sensitivity_model.R](wear_sensitivity_model.R) | **Companion.** Requires `wood_gasification_model_0721.R` sourced first (uses its `build_combos()`, `simulate()`). Visualizes per-component wear over time and surviving combos per pathway from a `simulate()` result, and re-runs `simulate()` across a range of `component_life_hrs` multipliers to show how sensitive tool-stock longevity is to that estimate. |

### Archival R scripts — do not use for new work
- `wood_gasification_model_fixed.R`, `wood_gasification_model_older.R` — earlier iterations superseded by `_0721.R`. Only consult if diffing history.

### Input CSVs (read by `load_data()` in `wood_gasification_model_0721.R`)
| File | Contents |
|---|---|
| `Chipping V6 - R_Input_Global_Parameters.csv` | Named constants: hours/day, days/month, wood MJ/kg, electrical efficiency, stationary-engine derating, gasifier build rate, ramp delay/duration params. Read as a `param → value` lookup. |
| `Chipping V6 - R_Input_Pathways.csv` | Production pathways as ordered steps. Each row = one tool option for one step of one pathway: throughput (`gross_kg_hr`), `eroi`, and the step's `output_form`. `eroi` is the step's energy-return ratio; it arrives as *character* (one cell is written `"1,281.24"`, with a thousands separator) and `load_data()` strips the comma and coerces to numeric. Blank on the four manual axe/hatchet tools. Note `eroi` is keyed on (pathway, step, tool), **not** on the tool alone — `chainsaw_petrol` bucks at the same 1898.16 kg/hr in P1a and P1b but carries eroi 1281.24 vs 832.97, so a per-tool EROI lookup would be wrong. Cartesian product of tool choices per pathway step forms all **combos**. |
| `Chipping V6 - R_Input_Scenarios.csv` | Demand scenarios: `kg_yr_chips` (renamed `kg_yr_chunks` on load) and `kg_yr_strips` per scenario_id, e.g. `food_transport`, `farm_gate`, `water`, `electricity_5`/`electricity_10`, `heat`, and combined scenarios like `food_water_heat_5elec`. |
| `Chipping V6 - R_Input_Tools.csv` | One row per (tool, wearable component): `installed_base_med` (fleet size), `component_life_hrs`, `total_stock_units`, `total_component_hours`. Multiple components per tool; the shortest-lived one is that tool's current binding constraint. **Some component names are shared physical stock across multiple tool_ids** — `chain` (all 3 chainsaw types), `mechanicals_electric_chainsaw` (battery + corded), `blade_bandsaw` (industrial + residential), `blade_tablesaw` (residential + industrial), `handle` (all 4 axe/hatchet variants) — identifiable by identical `total_stock_units`/`component_life_hrs` repeated verbatim across the sharing rows. `build_component_pools()` pools these into one shared ledger rather than letting each sharing tool_id draw an independent copy. |
| `Chipping V6 - R_Input_Tools_old.csv` | **Superseded** — earlier stock/component-life figures for the same tools (different `total_stock_units` and `component_life_hrs` values). Not read by any script. Keep only for provenance comparisons. |

### Pathways at a glance (from Pathways CSV, see also comments in `load_data()`)
- **P1a**: chainsaw (bucking) → axe/splitter (splitting) → saw (crosscutting) → *chunks*
- **P1b**: chainsaw (bucking) → axe/splitter (splitting) → *strips* (stops at step 2)
- **P2**: chainsaw (bucking into discs) → hatchet (chopping) → *chunks*
- **P3**: chainsaw (slabbing) → finishing saw → *chunks*
- **P4**: chainsaw (slabbing) → axe+hatchet (splitting) → saw (crosscutting) → *chunks* (step numbers inferred in `load_data()`, not present in source CSV)
- **P5**: wood chipper (single step) → *chunks*

`chunks` = gasifier fuel; `strips` = heating fuel. 79 total tool combos across all pathways (`build_combos()`).

### Output / generated files (not inputs — regenerate via the scripts, don't hand-edit)
- `combo_hours.csv`, `pathway_hours.csv` — output of `compute_combo_hours()` / `summarise_pathway_hours()` in `labour_hours_model.R`.
- `combo_eroi.csv`, `pathway_eroi.csv` — output of `compute_combo_eroi()` / `summarise_pathway_eroi()` in `eroi_model.R`.
- `life_sensitivity_sweep.csv` — output of `run_life_sensitivity_sweep()` in `wear_sensitivity_model.R`.
- `woodgas_longevity_results.csv` — an old (`month`/`scenario_id` schema) audit export from a prior version of `simulate()`; current `simulate()` output uses `sectors`/`run_label` naming instead (see column list in the header comment of `simulate()`). Treat as historical, not a current schema reference.
- `*.png` — plots from `plot_results()` and `plot_hours_over_time()`. Filenames encode the `run_label` + `strategy` (or `effective_hours_*` for labour-hours-model charts, or `component_wear.png` / `combo_survival.png` / `life_sensitivity_sweep.png` for wear-sensitivity-model charts).

### Other docs
- [CHANGELOG.md](CHANGELOG.md) — dated log of substantive changes to the model/scripts. Check it for *why* something changed and what the numeric impact was; this file (CLAUDE.md) stays a snapshot of current state, not history.
- [project_handoff_woodchipping.md](project_handoff_woodchipping.md) — an earlier handoff writeup. **Likely stale**: it references a plain `wood_gasification_model.R` and scenario IDs (`food_transport_only`, etc.) that don't match the current CSVs/scripts. Useful for background intent, not as an API reference — trust the code and this file over it.

## `wood_gasification_model_0721.R` — key sections

1. **Configuration** — `DATA_DIR`, `MAX_MONTHS` (120), `HOURS_PER_MONTH` (300), `RAMP_DELAY_MONTHS`, `FLOAT_TOL` (1e-9 — tolerance on "target met" checks; see `simulate()` below), `TOOL_SHORT_CODES` (used to build human-readable combo IDs), `PATHWAY_LABELS` (prose pathway descriptions for table/chart labelling — the CSV's `pathway_name` column holds only internal names like `one_a` and is read by nothing), `SECTOR_META` (plot colours).
2. **`load_data()`** — reads the four input CSVs, applies the P4 step-number fix and the `kg_yr_chips → kg_yr_chunks` rename.
3. **`compute_sector_ramps()`** *(internal)* — builds ramp-up rate/ceiling per demand sector. Two physical models: "direct drive" sectors (trucks, farm_gate) ramp over a paper-derived number of months; "electrical output" sectors (electricity, water) ramp at a rate derived from physical constants where the ceiling cancels out algebraically. Orders sectors trucks-first, then steepest-slope-first (conservative for tool longevity).
4. **`build_tool_capacity()`** *(internal)* — **T0 diagnostic only, not what `simulate()` uses for its live ledger.** Collapses the multi-component Tools CSV to one row per tool, keyed on the shortest-lived component *considered in isolation*. For a tool whose binding component is shared with other tool_ids (see Tools CSV row above), this overstates what that tool actually has available — use it only for eyeballing a tool's weakest link at T0. **Known limitation** (documented in-file): also assumes every component is brand-new at T0, so results are an optimistic upper bound.
5. **`build_component_pools()`** *(internal, called by `simulate()`)* — the actual live ledger. Collapses the Tools CSV to one row per unique *component name* (the real unit of shared physical stock), taking `total_component_hours` once per component rather than once per tool_id that shares it. `simulate()` decrements a component's pool every time any tool_id using it runs, so usage by any one chainsaw type depletes the same `chain` pool felt by the other two. A tool's current binding constraint (`tool_remaining_hrs()`) is the min across all pools it depends on, which can shift over time as shared pools deplete unevenly.
6. **`build_combos()`** *(internal)* — Cartesian product of tool choices per pathway step → 79 fully-specified combos with bottleneck throughput and a short combo ID (e.g. `P1a_csp_axs_tbi`). Carries `step_tputs` and `step_erois` as pipe-joined per-step strings; `step_erois` is deliberately *not* rounded (unlike `step_tputs`) and renders a manual step's missing value as the literal `"NA"`.
7. **`rank_combos()`** *(internal, called every combo selection)* — filters to combos with remaining tool life **and** unused monthly fleet-hours (see `simulate()`'s `tool_hours_used` below), ranks by the active `strategy`: `throughput_first`, `longevity_first`, `labour_hours_first`, `chain_preserving_first`, `chain_preserving_labour_first`, or `proportional` (stub — falls back to `throughput_first` with a message). `chain_preserving_first` ranks by kg produced per hour of the shared `chain` pool consumed (`chain_kg_per_hr`, via `CHAIN_TOOL_IDS`) — P5 (no chainsaw) first while alive, then P1a/P1b (plain bucking, 5-13x more chain-efficient than the alternatives per the Pathways CSV), falling back to P3/P4 (slabbing) and P2 (disc-bucking) only once faster options can't cover demand. `chain_kg_per_hr` only depends on the chainsaw step, so combos within a pathway that share a chainsaw type tie on it; `chain_preserving_first` breaks ties by whatever order combos happen to appear in (can skip a much cheaper downstream tool, e.g. the woodsplitter, purely by chance), while `chain_preserving_labour_first` uses the identical chain-efficiency ranking but breaks ties by lowest `total_hr_per_tonne`.
8. **`simulate()`** — main entry point. Monthly loop: ramps chunk demand in by sector, produces chunks then strips by repeatedly picking the top-ranked viable combo and running it until each month's target is met or fleets are exhausted, retires "dead" combos, tracks stockpile and `production_sufficient`. Returns a wide per-month audit tibble (with `remaining_hrs_<tool>` **and** `remaining_hrs_pool_<component>` columns) and the resolved `sector_ramps` attached as an attribute. Tracks `tool_hours_used`, a per-tool fleet-hours tally that resets to 0 every month (unlike `pool_state`, which is a lifetime tally) — once a tool's fleet has used its full `hours_per_month * installed_base` budget for the month, `rank_combos()` excludes any combo depending on it for the rest of that month, rather than letting the same still-top-ranked combo get reselected and run multiple months' worth of hours in one calendar month. `production_sufficient` compares against `monthly_demand * (1 - FLOAT_TOL)` rather than a bare `>=`, since the chained floating-point arithmetic in the production loop can land a few ULPs below an exact target that was in fact met.
9. **Shared plotting helpers** (`OKABE_ITO`, `theme_chart()`, `scenario_subtitle()`, `ramp_complete_month()`) — the project-wide chart style convention, defined here (sourced first) and reused as-is by `labour_hours_model.R` and `wear_sensitivity_model.R` rather than being redefined. See "Chart style convention" below.
10. **`plot_results()`** — saves up to 4 PNGs per run: monthly production (with ramp-phase bands, a directly-labelled failure marker, and direct Chunks/Strips labels instead of a legend), stacked sector demand ramp (truncated past ramp completion), and (only if `production_multiplier > 1`) chunks/strips stockpile panels.
11. **Examples** — runnable usage at the bottom inside `if (FALSE) { ... }`.

Known placeholder flagged in-file: `elec_water_duty_cycle = 0.75` in the global-parameters CSV is called out as provisional — "review before publication."

## `labour_hours_model.R` — key sections

Depends on `build_combos()` from the primary script, so **source `wood_gasification_model_0721.R` first**.

1. **Configuration** — `MANUAL_TOOL_IDS` (axe/hatchet variants only; note woodsplitter/woodchipper are powered despite the name), `HOURS_PER_MONTH_PER_FTE` (~173.33, from 40 hr/week).
2. **`compute_combo_hours()`** — per-combo manual / powered / total operator-hours per tonne, static (independent of fleet size or simulation state). Writes to `combo_hours.csv`.
3. **`summarise_pathway_hours()`** — per-pathway min/max/mean total hr/t (each tied to one real, traceable combo) plus mean `%manual`. Deliberately does *not* report separate min/max manual vs. powered hours, since the combo achieving one need not achieve the other. Writes to `pathway_hours.csv`.
4. **`compute_effective_hours_over_time()`** — takes a `simulate()` result and computes, per month and output_form, realised operator-hours per tonne from combos actually producing that month (as opposed to the static per-combo figures in step 2). Reflects how efficiency degrades as fast combos are retired by component depletion. This is distinct from `total_hr_per_tonne`-based ranking, since `simulate()`'s default strategies are throughput- or longevity-driven, not labour-driven, unless `strategy = "labour_hours_first"` is used.
5. **`plot_hours_over_time()`** — saves `effective_hours_monthly.png` (FTE workers/month, manual+powered stacked) and `effective_hours_per_tonne.png` (realised hr/t; FTE is not meaningful per-tonne, stays in hours). Bands are stacked explicitly (`geom_ribbon`, not `geom_area(position="stack")`) so each band's vertical midpoint is known for direct labelling instead of a legend.

## `eroi_model.R` — key sections

Depends on `build_combos()`/`PATHWAY_LABELS` from the primary script and `MANUAL_TOOL_IDS` from `labour_hours_model.R`, so **source both first**. No plots — CSV/console output only.

1. **`compute_combo_eroi()`** — per-combo EROI, static (independent of fleet size or simulation state). Per-step EROIs combine as `1 / sum(1 / eroi_step)`: energy *inputs* add across steps while the wood energy out is fixed, so the ratios compose like parallel resistors and a combo is always worse than its worst single step. The `wood_mj_per_kg` basis cancels, so no global parameter is involved. Also reports `kg_in_per_kg_out` (= `1/combo_eroi`), the additive quantity. Writes to `combo_eroi.csv`.
2. **`summarise_pathway_eroi()`** — per-pathway best/worst/mean EROI, each extreme tied to one real, traceable combo. Same design restraint as `summarise_pathway_hours()`: no side-by-side min/max of sub-components that different combos achieve. Writes to `pathway_eroi.csv`.

**Manual steps are skipped.** The four `MANUAL_TOOL_IDS` have blank `eroi` and count as zero energy input, so `combo_eroi` measures fuel and electricity only — human metabolic energy is not counted. Consequence worth remembering when reading the table: manual steps are free by construction, so an axe combo generally out-ranks the equivalent `woodsplitter` combo on EROI despite the woodsplitter being ~39x faster. `n_manual_steps` is reported next to every EROI figure for this reason. `compute_combo_eroi()` warns if a *non*-manual tool is ever missing an `eroi`, since that would silently inflate every combo containing it.

**Ties.** Combos differing only in which axe/hatchet variant they use are exactly equal on EROI. Ties are broken by highest `bottleneck_kg_hr` (among energy-equivalent chains, report the faster one), and `n_tied_best`/`n_tied_worst` disclose when the named combo is one of several equals — P1a's best is one of 3, since its bottleneck is the downstream bandsaw either way and no tie-break can separate the three axes.

## `wear_sensitivity_model.R` — key sections

Depends on `wood_gasification_model_0721.R`, so **source it first**. Requires the `ggrepel` package (used for direct line/point labels — see style note below).

1. **`compute_component_wear_over_time()`** — reshapes `simulate()`'s `remaining_hrs_pool_<component>` columns to long form and joins each component back to every tool_id that depends on it. `is_binding` is recomputed per (month, tool_id) rather than fixed at T0, since which component is a tool's binding constraint can shift over time when it shares a pool with other tool_ids. Attaches `run_label`/`strategy`/`ramp_complete_month` as attributes for the plot function.
2. **`plot_component_wear()`** — saves `component_wear.png`: one facet per tool, one directly-labelled line per component (right-aligned at its own end value; labels that would otherwise land on top of each other are deterministically staggered rather than left to `ggrepel` alone). Components/tools that never drop below 99.9% remaining within the plotted window are dropped entirely (flat lines carry no information).
3. **`summarise_combo_survival()`** — reshapes `simulate()`'s `state_<combo_id>` columns to long form and counts surviving (non-dead) combos per pathway per month. Same attributes as above.
4. **`plot_combo_survival()`** — saves `combo_survival.png`: surviving-combo counts by pathway over time, faceted by `output_form` (chunks vs strips) — shows which pathways run out of viable combos first.
5. **`scale_component_life()`** — returns a copy of `load_data()` output with every component's `component_life_hrs` (and dependent `total_component_hours`) scaled by a multiplier. Non-mutating.
6. **`run_life_sensitivity_sweep()`** — reruns `simulate()` once per multiplier (data loaded once; ~10s/run) and records `first_fail_month` (first month `production_sufficient == FALSE`, censored at `max_months` if never triggered) plus total chunks/strips produced. Writes to `life_sensitivity_sweep.csv`. Attaches `run_label`/`strategy` as attributes.
7. **`plot_life_sensitivity_sweep()`** — saves `life_sensitivity_sweep.png`: `first_fail_month` vs. life multiplier (log-x), directly labelled with the month value at each point.

## Chart style convention

Defined once in `wood_gasification_model_0721.R` section 9 (`OKABE_ITO`, `theme_chart()`, `scenario_subtitle()`, `ramp_complete_month()`) and reused — not redefined — by every chart in all three scripts:
- No plot titles.
- No legends — lines/points/bars are labelled directly. `ggrepel` is used for this, but tuned so a leader line only appears when a label actually collides with something else (`min.segment.length` left at its default rather than forced to 0); an isolated label gets no line at all.
- A subtle grey subtitle naming only the sectors + strategy shown (`scenario_subtitle()`) — never chart-methodology text. Where a specific panel needs disambiguating (e.g. which fuel a stockpile panel is for), that goes in the axis title instead, not the subtitle.
- Okabe-Ito colourblind-safe palette (`OKABE_ITO`).
- Title Case axis labels with units, e.g. `"First Month Demand Can't Be Met (Month)"`.
- No vertical gridlines — `theme_chart()` uses tick marks instead — **except** on a log-scaled axis (`theme_chart(log_x = TRUE)`), where gridlines are kept because they meaningfully aid reading the non-linear spacing.
- Month-axis charts truncated to `ramp_complete_month() + buffer` rather than run out to the full 120-month horizon (the production chart in `plot_results()` instead truncates to first-shortfall-month + 5, which suits its own content better; the stockpile panels are not truncated).

## Typical workflow

```r
source("wood_gasification_model_0721.R")
source("labour_hours_model.R")
source("eroi_model.R")
dat <- load_data()

result <- simulate(
  sectors  = c(transport = "food_transport", farm_gate = "farm_gate",
               electricity = "electricity_5", water = "water", heat = "heat"),
  strategy = "labour_hours_first",
  data     = dat
)
plot_results(result)

eff_hrs <- compute_effective_hours_over_time(result, dat)
plot_hours_over_time(eff_hrs)

pathway_eroi <- summarise_pathway_eroi(compute_combo_eroi(dat))
```

`sectors` names must be drawn from `trucks`, `farm_gate`, `electricity`, `water`,
`heat` (heat is the only strip-demand source; all others are ramp-limited chunk
demand). Values are `scenario_id`s from the Scenarios CSV.
