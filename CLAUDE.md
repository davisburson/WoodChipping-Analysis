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
| [wear_sensitivity_model.R](wear_sensitivity_model.R) | **Companion.** Requires `wood_gasification_model_0721.R` sourced first (uses its `build_combos()`, `simulate()`). Visualizes per-component wear over time, surviving combos per pathway and fleet attrition (units in service per tool) from a `simulate()` result; re-runs `simulate()` across a range of `component_life_hrs` (or spare-stock) multipliers to show how sensitive tool-stock longevity is to that estimate; `compare_runs()` tabulates several runs side by side. |
| [gasification_master.R](gasification_master.R) | **Driver.** Sources the four scripts in order and runs the reference scenario end to end (production, labour, EROI, wear, fleet attrition, run comparison). Part 1b also charts final demand for the S01-S05 scenario ladder: food production & transport, + heating, + water, + 5% or + 10% electricity. Each line is dashed after its first shortfall, which takes five extra `simulate()` runs (about a minute). The closing sawdust block sources `effective_kerf_model.R` and writes `sawdust_summary.csv`. Its `setwd()` points at the author's other machine. |
| [effective_kerf_model.R](effective_kerf_model.R) | **Standalone.** Records the sawdust arithmetic on [effective_kerf_cards.md](effective_kerf_cards.md). For every chunk-making combo it gives the effective kerf (faces of a 5 cm cube counted by the process that made them, see `FACE_RULES`), sawdust as a share of chunk volume (the paper's first-order formula, plus corner terms) and a range, then the smallest and largest per pathway. It needs only one CSV, `Chipping_V6R - R_Input_Kerf.csv`, and sources nothing else. `Rscript effective_kerf_model.R [csv]`. |
| [tests/test_fleet_engine.R](tests/test_fleet_engine.R) | Hand-checkable unit tests for the fleet-attrition engine. Run from the repo root: `Rscript tests/test_fleet_engine.R`. |
| [tools/build_v6r_csvs.py](tools/build_v6r_csvs.py) | Writes the four `Chipping_V6R - R_Input_*.csv` files from an .xlsx copy of the workbook, adding the fleet columns/rows from the cells listed in [workbook_changes_fleet_attrition.md](workbook_changes_fleet_attrition.md). Stop-gap until those additions are made in the sheet; needs Python + openpyxl. |

### Archival R scripts — do not use for new work
- `wood_gasification_model_fixed.R`, `wood_gasification_model_older.R` — earlier iterations superseded by `_0721.R`. Only consult if diffing history.

### Input CSVs (read by `load_data()` in `wood_gasification_model_0721.R`)
The live inputs are the **V6R** exports, `Chipping_V6R - R_Input_<Tab>.csv` — the names Google Sheets gives per-tab CSV downloads of the `Chipping_V6R` workbook (prefix set by `INPUT_FILE_PREFIX`). The workbook additions they need are listed in [workbook_changes_fleet_attrition.md](workbook_changes_fleet_attrition.md). The current CSVs match the 2026-10-29 copy of the workbook (`Chipping_V6R (4).xlsx`) exactly (rebuilt with `tools/build_v6r_csvs.py` and diffed; the sheet has the new Global_Parameters rows but not yet the Tools columns J:M, which the script computes). Every kg in the inputs is wood at 20% moisture: supply rates use the 20%-moisture density (Parameters C14, 518 kg/m³) and demand the 20%-moisture LHV (14.448 MJ/kg). The older `Chipping V6 - *.csv` files are kept for provenance and still load with `load_data(prefix = "Chipping V6 - ")` (pooled engine only — they lack the fleet columns).

| File | Contents |
|---|---|
| `Chipping_V6R - R_Input_Global_Parameters.csv` | Named constants: hours/day, days/month, wood MJ/kg, electrical efficiency, stationary-engine derating, gasifier build rate, ramp delay/duration params, plus for fleet attrition `wear_state_installed` (P29, 0.5), `battery_runtime_hr`, `battery_charge_hr` and `battery_chargers_per_tool` (the last two are placeholders, 1 h / 1 charger). Read as a `param → value` lookup (names trimmed). |
| `Chipping_V6R - R_Input_Pathways.csv` | Production pathways as ordered steps. Each row = one tool option for one step of one pathway: throughput (`gross_kg_hr`), `eroi`, the step's `output_form`, and `labour_hours_per_tonne` (per **net** tonne of each tool on its own — `1000 / (gross_kg_hr x (1 - 1/eroi))`; not used, since the model nets tool fuel per combo instead, see `build_combos()`; `load_data()` only checks it). `eroi` is blank on the manual axe/hatchet tools and is keyed on (pathway, step, tool), not on the tool alone. V6R merged the old P1a/P1b into one **P1** (ringing → splitting → crosscutting → chunks); `load_data()` rebuilds **P1b** (P1's first two steps, ending in strips) via `STRIP_PATHWAYS`, since heat demand needs a strips pathway. Cartesian product of tool choices per pathway step forms all **combos** (79). |
| `Chipping_V6R - R_Input_Scenarios.csv` | Demand scenarios: `kg_yr_chips` (renamed `kg_yr_chunks` on load) and `kg_yr_strips` per scenario_id, e.g. `food_transport`, `farm_gate`, `water`, `electricity_5`/`electricity_10`, `heat`, and combined scenarios like `food_water_heat_5elec`. Electricity and water are converted at the wood-to-electricity efficiency (P28, 2.49 kg/kWh); every chunk component carries the harvest/transport uplift (EnergyDemand E28). The `heat` row also carries chunk demand: the chunk fuel for felling and hauling the heating wood, which `simulate()` adds flat from month 1. |
| `Chipping_V6R - R_Input_Tools.csv` | One row per (tool, component): `installed_base_med` (fleet size), `component_life_hrs`, `total_stock_units`, `total_component_hours`, and the fleet columns `units_per_tool` (parts fitted per tool — 2 knives per chipper, 2.5 battery packs owned per battery saw), `spare_units` (supply-chain + fleet + owner spares, i.e. everything not fitted to a tool), `non_binding` (handles) and `wear_applies` (0 = consumable, two-stroke oil). `total_stock_units = spare_units + installed x units x wear state x wear_applies`, cross-checked on load. **Some component names are shared physical stock across multiple tool_ids** — `chain` (all 3 chainsaw types), `mech_electric_chainsaw` (battery + corded), `blade_bandsaw` and `mech_bandsaw` (industrial + residential), `blade_tablesaw` and `mech_tablesaw` (industrial + residential), `handle_manual` (all 4 axe/hatchet variants). |
| `Chipping_V6R - R_Input_Kerf.csv` | **Not yet in the workbook.** Input to `effective_kerf_model.R` only, not `load_data()`. It has `param` rows (`chunk_size`, optional `round_length`) and `step` rows: R_Input_Pathways' pathway, step, process, tool and `gross_kg_hr`, plus each step's kerf with unit, low/high alternatives and source IDs. [workbook_changes_kerf.md](workbook_changes_kerf.md) lists the sources (S71-S78), parameters (P42-P43), Productivity columns (W-AB) and tab layout to add. Until then, `kerf_input_template.csv` (hand-built, same schema) stands in. |
| `Chipping V6 - R_Input_*.csv` | **Superseded V6 exports** (P1a/P1b, 65M petrol saws, no fleet columns). Kept for provenance; `Chipping V6 - R_Input_Tools_old.csv` is older still and read by nothing. |

### Pathways at a glance (from Pathways CSV, see also comments in `load_data()`)
- **P1**: chainsaw (ringing) → axe/splitter (splitting) → saw (crosscutting) → *chunks* (V6: "P1a")
- **P1b**: chainsaw (ringing) → axe/splitter (splitting) → *strips* — rebuilt by `load_data()` from P1's first two steps
- **P2**: chainsaw (bucking into discs) → hatchet (chopping) → *chunks*
- **P3**: chainsaw (slabbing) → finishing saw → *chunks*
- **P4**: chainsaw (slabbing) → axe+hatchet (splitting) → saw (crosscutting) → *chunks* (`load_data()` infers step numbers if blank)
- **P5**: wood chipper (single step) → *chunks*

`chunks` = gasifier fuel; `strips` = heating fuel. 79 total tool combos across all pathways (`build_combos()`).

### Output / generated files (not inputs — regenerate via the scripts, don't hand-edit)
- `combo_hours.csv`, `pathway_hours.csv` — output of `compute_combo_hours()` / `summarise_pathway_hours()` in `labour_hours_model.R`.
- `combo_eroi.csv`, `pathway_eroi.csv` — output of `compute_combo_eroi()` / `summarise_pathway_eroi()` in `eroi_model.R`.
- `tool_fuel_monthly.csv` — output of `compute_tool_fuel_over_time()` in `eroi_model.R` (written by `gasification_master.R` Part 2b).
- `life_sensitivity_sweep.csv` — output of `run_life_sensitivity_sweep()` in `wear_sensitivity_model.R` (written by `gasification_master.R` Part 3).
- `woodgas_longevity_results.csv` — an old (`month`/`scenario_id` schema) audit export from a prior version of `simulate()`; current `simulate()` output uses `sectors`/`run_label` naming instead (see column list in the header comment of `simulate()`). Treat as historical, not a current schema reference.
- `run_comparison.csv` — output of `compare_runs()` in `wear_sensitivity_model.R` (written by `gasification_master.R` Part 3b).
- `tool_hours_monthly.csv` — output of `summarise_tool_hours_monthly()` (master script's sanity check).
- `kerf_combos.csv`, `kerf_pathways.csv` — output of `run_effective_kerf()` in `effective_kerf_model.R`, written next to wherever it is run.
- `sawdust_summary.csv` — written by the sawdust block at the end of `gasification_master.R`. It covers the reference run's months with demand met and gives sawdust at the smallest effective kerf, the run's gross-kg-weighted combo mix and the largest. The first-order formula and corner terms are both shown, charged on gross sawn chunks (net + the chunk tools' own fuel, chipper excluded) at 518 kg/m³.
- `*.png` — plots from `plot_results()` and `plot_hours_over_time()`. Filenames encode the `run_label` + `strategy` (or `effective_hours_*` for labour-hours-model charts, or `component_wear.png` / `combo_survival.png` / `life_sensitivity_sweep.png` / `fleet_attrition.png` for wear-sensitivity-model charts, or `tool_fuel.png` from `eroi_model.R`, or `scenario_demand_chunks.png` / `scenario_demand_total.png` from `plot_scenario_demand()`).

### Other docs
- [effective_kerf_cards.md](effective_kerf_cards.md) — calculation cards for the smallest (0.62 mm, P1) and largest (5.13 mm, P3) effective kerf in the sawdust formula, with sources. `effective_kerf_model.R` reproduces them.
- [workbook_changes_kerf.md](workbook_changes_kerf.md) — what to add to the workbook so it can export the kerf input CSV.
- [CHANGELOG.md](CHANGELOG.md) — dated log of substantive changes to the model/scripts. Check it for *why* something changed and what the numeric impact was; this file (CLAUDE.md) stays a snapshot of current state, not history.
- [project_handoff_woodchipping.md](project_handoff_woodchipping.md) — an earlier handoff writeup. **Likely stale**: it references a plain `wood_gasification_model.R` and scenario IDs (`food_transport_only`, etc.) that don't match the current CSVs/scripts. Useful for background intent, not as an API reference — trust the code and this file over it.

## `wood_gasification_model_0721.R` — key sections

1. **Configuration** — `DATA_DIR`, `INPUT_FILE_PREFIX` (`"Chipping_V6R - "`), `MAX_MONTHS` (120), `HOURS_PER_MONTH` (300), `RAMP_DELAY_MONTHS`, `FLOAT_TOL` (1e-9 — tolerance on "target met" checks; see `simulate()` below), fleet-attrition settings `ATTRITION` (TRUE), `N_BINS` (50), `CANNIBALIZE` (TRUE), `BATTERY_COMPONENTS`, `TOOL_SHORT_CODES` (used to build human-readable combo IDs), `PATHWAY_LABELS` (prose pathway descriptions for table/chart labelling — the CSV's `pathway_name` column is read by nothing), `STRIP_PATHWAYS` (P1b = P1's first two steps), `SECTOR_META` (plot colours).
2. **`load_data(data_dir, prefix)`** — reads the four input CSVs; strips thousands separators from numeric columns; stops on non-numeric Tools values (`#REF!`); fills blank P4/P5 step numbers; rebuilds strips-only pathways (`derive_strip_pathways()`); renames `kg_yr_chips → kg_yr_chunks`; cross-checks the fleet columns against `total_stock_units` (`check_tool_pools()`) and `labour_hours_per_tonne` against the net-tonne formula; warns if the script's own `HOURS_PER_MONTH`, `RAMP_DELAY_MONTHS` or 30-day month differ from the Global_Parameters values (the script uses its constants, not the CSV's).
3. **`compute_sector_ramps()`** *(internal)* — builds ramp-up rate/ceiling per demand sector. Two physical models: "direct drive" sectors (trucks, farm_gate) ramp over a paper-derived number of months; "electrical output" sectors (electricity, water) ramp at a rate derived from physical constants where the ceiling cancels out algebraically. Orders sectors trucks-first, then steepest-slope-first (conservative for tool longevity). Returns zero rows for heat alone. Next to it:
   - **`ramp_chunk_demand(month, sector_ramps)`** — one month's ramped chunk demand, plus the sector ramping and its progress.
   - **`heat_demand(sectors, scenarios)`** — the heat row's flat strips and chunks.
   - **`scenario_demand_over_time(scenarios, data)`** — final demand per month for a named list of sector sets, without the production loop. It uses the two helpers above, as `simulate()` does, so it equals `simulate()`'s `kg_target_chunks + kg_target_strips` exactly.
4. **`build_tool_capacity()`** *(internal)* — **T0 diagnostic only, not what `simulate()` uses for its live ledger.** Collapses the multi-component Tools CSV to one row per tool, keyed on the shortest-lived component *considered in isolation*. For a tool whose binding component is shared with other tool_ids (see Tools CSV row above), this overstates what that tool actually has available — use it only for eyeballing a tool's weakest link at T0. **Known limitation** (documented in-file): also assumes every component is brand-new at T0, so results are an optimistic upper bound.
5. **`build_component_pools()`** *(internal, the pooled engine's ledger)* — collapses the Tools CSV to one row per unique *component name* (the real unit of shared physical stock), taking `total_component_hours` once per component rather than once per tool_id that shares it. The pooled engine decrements a component's pool every time any tool_id using it runs, so usage by any one chainsaw type depletes the same `chain` pool felt by the other two. A tool's current binding constraint is the min across all pools it depends on (divided by its set size — see the knife fix below), which can shift over time as shared pools deplete unevenly.
5b. **Fleet state (section 4b)** — the two stock *engines* `simulate()` drives through one interface (`start_month`, `tool_rem`, `month_rem`, `fleet_units`, `deliverable` = dry run, `run`, `audit`, `check`), so the production loop is identical for both:
   - **`make_pooled_engine()`** (`attrition = FALSE`) — the original model: one global hours pool per component, fleets constant at `installed_base_med`, monthly cap `300 h x installed_base`.
   - **`make_fleet_engine()`** (`attrition = TRUE`, default) — **fleet attrition**. Components are classed by `classify_components()`: *wear_part* (chain, blades, knives, mech_*), *battery*, *consumable* (two-stroke oil, `wear_applies = 0`) and *non_binding* (handles; manual tools carry no state and keep a constant fleet).
     - **Health cells.** Fitted wear parts are tracked per (tool, component) in `N_BINS` cells, each cell `life / N_BINS` hours of remaining life. Day-0 parts are spread evenly at cell midpoints, so average health is 0.5 = P29 (`day0_weights()`).
     - **Even wear.** A type's hours are spread evenly over its active units, so its parts age in lockstep. Ageing is an exact whole-cell shift plus a carried offset, run event by event up to each failure inside `age_tool()`. There is no smearing, and cohorts really reach zero.
     - **On failure** (`replace_parts()`): fit a spare, part-worn salvage first (`take_lowest()`); else, if `cannibalize`, strip a tool of another type sharing the pool, least-used last month first (the donor leaves the fleet); else the unit leaves (`remove_tools()`).
     - **Salvage.** Leaving units return their other fitted parts to the spare pools with exact remaining life. Parts are split across neighbouring cells by `realign_cells()`, which conserves hours, though up to ~1/(2·`N_BINS`) of a bottom-cell batch's *count* lands on zero life.
     - **Batteries** are pooled across battery saws (`fleet_duty()`: `min(1, packs·r/((r+c)·saws), chargers·r/c)`). Pack exhaustion, like oil exhaustion, retires every tool that needs it.
     - **Knife sets.** Wear parts are consumed in sets of `units_per_tool` (2 knives per chipper-hour); batteries are exempt.
     - **Checks.** `check()` asserts hours conservation (fitted + spare + worn away = day 0) and that fitted-part counts equal fleet counts, every month. Hours left in a component no live tool uses are reported as `stranded_hrs_`.
     - **Underflow guard.** `age_tool()` treats a request that underflows to 0 h per unit as met. Combo picks can leave a residual target of ~1e-16 of the last one, and a run of them can reach ~1e-319 kg; without the guard the event loop never ends (it hung food + transport + heat).
     - **Assumptions to keep in mind:** even wear within a type; parts wear independently of each other; shared pools are physically interchangeable (matters most for stripping industrial ↔ residential bandsaw/tablesaw motors); battery charge time and chargers per saw are placeholders; no battery calendar ageing.
6. **`build_combos()`** *(internal)* — Cartesian product of tool choices per pathway step → 79 fully-specified combos with bottleneck throughput and a short combo ID (e.g. `P1_csp_axs_tbi`). **Tool self-consumption:** every powered tool runs on gasified chunks, burning `1/eroi` kg per kg it processes, so a combo burns `fuel_per_kg = sum(1/eroi_i)` over its powered steps (closed form; no iteration). Chunk combos' `step_tputs` and `bottleneck_kg_hr` are **net**, i.e. multiplied by `net_factor = 1 - fuel_per_kg` (0.74-0.99), so tool hours, wear, monthly caps, ranking and labour are all per net tonne. Strip combos stay gross (`net_factor = 1`); `simulate()` charges their fuel to chunk demand. Carries `step_tputs` and `step_erois` as pipe-joined per-step strings; `step_erois` is deliberately *not* rounded (unlike `step_tputs`) and renders a manual step's missing value as the literal `"NA"`. **`build_combo_matrices()`** turns them once per run into per-step tool/throughput matrices so ranking works on whole columns.
7. **`rank_combos(combos, cm, tool_rem, month_rem, fleet_units, strategy)`** *(internal, called every combo selection; vectorised)* — takes per-tool vectors from the engine; filters to combos whose every tool has life left **and** unused monthly fleet-hours (see `simulate()`'s `tool_hours_used` below), ranks by the active `strategy`: `throughput_first`, `longevity_first`, `labour_hours_first`, `chain_preserving_first`, `chain_preserving_labour_first`, or `proportional` (stub — falls back to `throughput_first` with a message). `chain_preserving_first` ranks by kg produced per hour of the shared `chain` pool consumed (`chain_kg_per_hr`, via `CHAIN_TOOL_IDS`) — P5 (no chainsaw) first while alive, then P1/P1b (plain ringing, 5-13x more chain-efficient than the alternatives per the Pathways CSV), falling back to P3/P4 (slabbing) and P2 (disc-bucking) only once faster options can't cover demand. `chain_kg_per_hr` is the chainsaw step's rate, net of the combo's tool fuel for chunk combos (the fuel wood has to be chainsawn too). So chunk combos within a pathway that share a chainsaw type differ only by their downstream tools' fuel, and the chain-preserving strategies prefer low-fuel downstream tools: axes over the woodsplitter, bandsaws over tablesaws. Exact ties remain only among combos with equal fuel: the axe/hatchet variants, and strip combos sharing a chainsaw, which aren't netted. `chain_preserving_first` breaks those ties by row order; `chain_preserving_labour_first` breaks them by lowest `total_hr_per_tonne`. Ranking on the gross chainsaw rate instead (labour breaking every within-pathway tie, as before self-consumption) gives the same reference first shortfall and chunk hr/t within 0.6%.
8. **`simulate(..., attrition = ATTRITION, n_bins = N_BINS, cannibalize = CANNIBALIZE, check_every_month = TRUE)`** — main entry point. Monthly loop: ramps chunk demand in by sector (`ramp_chunk_demand()`, plus the heat row's flat chunk demand from `heat_demand()`), produces chunks, then strips, then a third pass of chunks equal to the fuel the strip combos burned (counted toward chunk sufficiency), each by repeatedly picking the top-ranked viable combo and running it until the target is met or fleets are exhausted, retires "dead" combos (any tool with nothing left / fleet gone), tracks stockpile and `production_sufficient`. For each pick, every step's ceiling comes from a dry run of the engine (`deliverable()`), the tightest step scales the combo (`kg = target / max(1, max_ratio)`), then each tool is actually run (`run()`) — so with attrition, parts wear and units leave the fleet as combos are picked, and spares go first to the strategy's top-ranked combos. Returns a wide per-month audit tibble (`kg_target_chunks` = final demand only, `kg_produced_chunks` = net chunks including the strip-fuel pass, `kg_tool_fuel_chunks`/`kg_tool_fuel_strips` = chunk fuel burned by chunk/strip combos, `state_`, `kg_`, `remaining_hrs_<tool>`, `remaining_hrs_pool_<component>`, `hours_used_`, `hours_used_path_`, `n_active_`, `capacity_hrs_`, `duty_`, and with attrition `spare_units_`, `stranded_hrs_`) with `sector_ramps` and `attrition` attached as attributes. Tracks `tool_hours_used`, a per-tool fleet-hours tally that resets every month — once a tool has used its month's capacity (`300 h x active units x duty`), `rank_combos()` excludes any combo depending on it for the rest of that month, rather than letting the same still-top-ranked combo get reselected and run multiple months' worth of hours in one calendar month. `production_sufficient` compares against `monthly_demand * (1 - FLOAT_TOL)` rather than a bare `>=`, since the chained floating-point arithmetic in the production loop can land a few ULPs below an exact target that was in fact met.
9. **Shared plotting helpers** (`OKABE_ITO`, `theme_chart()`, `scenario_subtitle()`, `ramp_complete_month()`, `analysis_end_month()`, plus `text_units_per_char()`/`label_tiers()`, which stack labels into rows where they would overprint) — the project-wide chart style convention, defined here (sourced first) and reused as-is by `labour_hours_model.R` and `wear_sensitivity_model.R` rather than being redefined. See "Chart style convention" below.
10. **`plot_results()`** — saves up to 4 PNGs per run: monthly production (with ramp-phase bands, a directly-labelled failure marker, and direct Chunks/Strips labels instead of a legend), stacked sector demand ramp (truncated past ramp completion; sectors stacked in deployment order, the simulated tool fuel as a labelled wedge on top, the dark line = final demand + tool fuel, first shortfall marked), and (only if `production_multiplier > 1`) chunks/strips stockpile panels.
10b. **`plot_scenario_demand(demand_df, form)`** — from `scenario_demand_over_time()`, saves `scenario_demand_chunks.png/.pdf` (`form = "chunks"`) or `scenario_demand_total.png/.pdf` (`"total"`, chunks + strips): one line per scenario, labelled in a column at the right. A label moves up, with a leader, only where two lines end within a text row of each other. Final demand only, no tool fuel. With `first_shortfall` (named by scenario, NA = never), each line is solid while demand is met and dashed from the last month met; the master gets these months from one `simulate()` run per scenario.
11. **Examples** — runnable usage at the bottom inside `if (FALSE) { ... }`.

Known placeholder flagged in-file: `elec_water_duty_cycle = 0.75` in the global-parameters CSV is called out as provisional — "review before publication."

## `labour_hours_model.R` — key sections

Depends on `build_combos()` from the primary script, so **source `wood_gasification_model_0721.R` first**.

1. **Configuration** — `MANUAL_TOOL_IDS` (axe/hatchet variants only; note woodsplitter/woodchipper are powered despite the name), `HOURS_PER_MONTH_PER_FTE` (~173.33, from 40 hr/week).
2. **`compute_combo_hours()`** — per-combo manual / powered / total operator-hours per tonne (per net tonne for chunk combos, from `build_combos()`' net `step_tputs`), static (independent of fleet size or simulation state). Writes to `combo_hours.csv`.
3. **`summarise_pathway_hours()`** — per-pathway min/max/mean total hr/t (each tied to one real, traceable combo) plus mean `%manual`. Deliberately does *not* report separate min/max manual vs. powered hours, since the combo achieving one need not achieve the other. Writes to `pathway_hours.csv`.
4. **`compute_effective_hours_over_time()`** — takes a `simulate()` result and computes, per month and output_form, realised operator-hours per tonne from combos actually producing that month (as opposed to the static per-combo figures in step 2). Reflects how efficiency degrades as fast combos are retired by component depletion. This is distinct from `total_hr_per_tonne`-based ranking, since `simulate()`'s default strategies are throughput- or longevity-driven, not labour-driven, unless `strategy = "labour_hours_first"` is used.
5. **`plot_hours_over_time()`** — saves `effective_hours_monthly.png` (FTE workers/month, manual+powered stacked) and `effective_hours_per_tonne.png` (realised hr/t; FTE is not meaningful per-tonne, stays in hours). Bands are stacked explicitly (`geom_ribbon`, not `geom_area(position="stack")`) so each band's vertical midpoint is known for direct labelling instead of a legend.

## `eroi_model.R` — key sections

Depends on `build_combos()`/`PATHWAY_LABELS` from the primary script and `MANUAL_TOOL_IDS` from `labour_hours_model.R`, so **source both first**. Sections 1-2 are static (CSV/console only); sections 3-4 take a `simulate()` result.

1. **`compute_combo_eroi()`** — per-combo EROI, static (independent of fleet size or simulation state). Per-step EROIs combine as `1 / sum(1 / eroi_step)`: energy *inputs* add across steps while the wood energy out is fixed, so the ratios compose like parallel resistors and a combo is always worse than its worst single step. The `wood_mj_per_kg` basis cancels, so no global parameter is involved. Also reports `kg_in_per_kg_out` (= `1/combo_eroi`), the additive quantity. Writes to `combo_eroi.csv`.
2. **`summarise_pathway_eroi()`** — per-pathway best/worst/mean EROI, each extreme tied to one real, traceable combo. Same design restraint as `summarise_pathway_hours()`: no side-by-side min/max of sub-components that different combos achieve. Writes to `pathway_eroi.csv`.
3. **`compute_tool_fuel_over_time()`** — from a `simulate()` result, the chunk fuel the tools themselves burned per month and pathway (`kg * fuel_per_kg / net_factor` per combo, attributed to the pathway whose tools burned it), with `kg_delivered` (wood delivered to final demand that month) for shares. Matches `simulate()`'s `kg_tool_fuel_*` columns. Writes to `tool_fuel_monthly.csv`.
4. **`plot_tool_fuel()`** — saves `tool_fuel.png`/`.pdf`: top panel, tool fuel (Mt/month) stacked by pathway in order of first use, labelled in or beside each band; bottom panel, tool fuel as % of wood delivered, peak labelled. Pathway colours match `combo_survival.png`. The month axis stops one month after the last fuel is burned.

**Manual steps are skipped.** The four `MANUAL_TOOL_IDS` have blank `eroi` and count as zero energy input, so `combo_eroi` measures fuel and electricity only — human metabolic energy is not counted. Consequence worth remembering when reading the table: manual steps are free by construction, so an axe combo generally out-ranks the equivalent `woodsplitter` combo on EROI despite the woodsplitter being ~39x faster. `n_manual_steps` is reported next to every EROI figure for this reason. `compute_combo_eroi()` warns if a *non*-manual tool is ever missing an `eroi`, since that would silently inflate every combo containing it.

**Ties.** Combos differing only in which axe/hatchet variant they use are exactly equal on EROI. Ties are broken by highest `bottleneck_kg_hr` (among energy-equivalent chains, report the faster one), and `n_tied_best`/`n_tied_worst` disclose when the named combo is one of several equals — P1's best is one of 3, since its bottleneck is the downstream bandsaw either way and no tie-break can separate the three axes.

## `wear_sensitivity_model.R` — key sections

Depends on `wood_gasification_model_0721.R`, so **source it first**. Requires the `ggrepel` package (used for direct line/point labels — see style note below).

1. **`compute_component_wear_over_time()`** — reshapes `simulate()`'s `remaining_hrs_pool_<component>` columns to long form and joins each component back to every tool_id that depends on it. `remaining_fraction` is relative to each pool's own day-0 (month-1) snapshot, clamped at 0 (exhausted pools read ~-1e-16 from round-off). `is_binding` is recomputed per (month, tool_id) rather than fixed at T0, since which component is a tool's binding constraint can shift over time when it shares a pool with other tool_ids. Attaches `run_label`/`strategy`/`x_end_month` as attributes for the plot function.
2. **`plot_component_wear()`** — saves `component_wear.png`: one facet per tool, one directly-labelled line per component (right-aligned at its own end value; labels that would otherwise land on top of each other are deterministically staggered rather than left to `ggrepel` alone). Components/tools that never drop below 99.9% remaining within the plotted window are dropped entirely (flat lines carry no information).
3. **`summarise_combo_survival()`** — reshapes `simulate()`'s `state_<combo_id>` columns to long form and counts surviving (non-dead) combos per pathway per month. Same attributes as above.
4. **`plot_combo_survival()`** — saves `combo_survival.png`: surviving-combo counts by pathway over time, faceted by `output_form` (chunks vs strips) — shows which pathways run out of viable combos first.
5. **`scale_component_life()`** — returns a copy of `load_data()` output with every component's `component_life_hrs` (and dependent `total_component_hours`) scaled by a multiplier. Non-mutating.
6. **`run_life_sensitivity_sweep(..., scale_fn = scale_component_life, ...)`** — reruns `simulate()` once per multiplier (data loaded once; a few seconds per run) and records `first_fail_month` (first month `production_sufficient == FALSE`, censored at `max_months` if never triggered) plus total chunks/strips produced. `scale_fn = scale_spares` sweeps spare stock instead of life; extra arguments (`attrition`, `cannibalize`, ...) pass through to `simulate()`. Writes to `life_sensitivity_sweep.csv`. Attaches `run_label`/`strategy` as attributes.
7. **`plot_life_sensitivity_sweep()`** — saves `life_sensitivity_sweep.png`: `first_fail_month` vs. life multiplier (log-x), directly labelled with the month value at each point.
8. **`summarise_tool_hours_monthly()`** — monthly fleet-hours used per (pathway, tool) against that month's `capacity_hrs_` (start-of-month active units x duty x hours); `over_cap` should never be TRUE.
9. **`scale_spares()`** — copy of `load_data()` output with `spare_units` scaled (fitted parts untouched; `total_stock_units`/`total_component_hours` recomputed so the pooled engine sees the same change).
10. **`plot_fleet_attrition()`** — saves `fleet_attrition.png`: small multiples, one panel per tool whose fleet shrinks, units in service as % of the day-0 fleet, each panel noting the day-0 fleet and the month it reached zero.
11. **`compare_runs(runs, data)`** — one row per run in a named list: `first_fail_month`, `last_alive_<pathway>`, and (when `labour_hours_model.R` is sourced) realised hr/t and peak FTE for chunks and strips up to the first shortfall.

## Chart style convention

Defined once in `wood_gasification_model_0721.R` section 9 (`OKABE_ITO`, `theme_chart()`, `scenario_subtitle()`, `ramp_complete_month()`) and reused — not redefined — by every chart in all three scripts:
- No plot titles.
- No legends — lines/points/bars are labelled directly. `ggrepel` is used for this, but tuned so a leader line only appears when a label actually collides with something else (`min.segment.length` left at its default rather than forced to 0); an isolated label gets no line at all.
- A subtle grey subtitle naming only the sectors + strategy shown (`scenario_subtitle()`) — never chart-methodology text. Where a specific panel needs disambiguating (e.g. which fuel a stockpile panel is for), that goes in the axis title instead, not the subtitle.
- Okabe-Ito colourblind-safe palette (`OKABE_ITO`).
- Title Case axis labels with units, e.g. `"First Month Demand Can't Be Met (Month)"`.
- No vertical gridlines — `theme_chart()` uses tick marks instead — **except** on a log-scaled axis (`theme_chart(log_x = TRUE)`), where gridlines are kept because they meaningfully aid reading the non-linear spacing.
- Month-axis charts are truncated rather than run out to the full 120-month horizon: the demand-ramp chart at `ramp_complete_month()` + 10; the production chart and the charts that follow the stock wearing out (component wear, combo survival, effective labour hours) at first shortfall + 5 (`analysis_end_month()`, never earlier than ramp completion; the whole horizon if demand is always met); the fleet-attrition chart a few months past the last fleet change; the scenario-demand charts six months past the last scenario's ramp completion. The stockpile panels are not truncated.

## Typical workflow

```r
source("wood_gasification_model_0721.R")
source("labour_hours_model.R")
source("eroi_model.R")
dat <- load_data()

result <- simulate(
  sectors  = c(trucks = "food_transport", farm_gate = "farm_gate",
               electricity = "electricity_5", water = "water", heat = "heat"),
  strategy = "labour_hours_first",
  data     = dat
)
plot_results(result)

eff_hrs <- compute_effective_hours_over_time(result, dat)
plot_hours_over_time(eff_hrs)

pathway_eroi <- summarise_pathway_eroi(compute_combo_eroi(dat))

# Fleet attrition is on by default; compare against the old constant-fleet
# model and the strict no-stripping rule
source("wear_sensitivity_model.R")
plot_fleet_attrition(result, dat)
compare_runs(list(attrition      = result,
                  constant_fleet = simulate(sectors, "labour_hours_first", dat, attrition = FALSE),
                  no_stripping   = simulate(sectors, "labour_hours_first", dat, cannibalize = FALSE)),
             dat)
```

(`sectors` here is the same named vector passed to the first `simulate()` call.)

**Reference results (V6R workbook (4), 5-sector, 2026-10-29):** first shortfall month 29 (`chain_preserving_labour_first`) / 28 (`labour_hours_first`) with fleet attrition — identical to the constant-fleet model, and 29 under the strict no-stripping rule too. It comes during the demand ramp (complete at month 34.7, peak 556 Mt/month of chunks; the chain pool runs out in month 30). The scenario's demand is 4.4x the annual global wood harvest. The drop from 62 / 57 (2026-10-27) is almost entirely the corrected electricity and water demand (x6.8); tool self-consumption costs one month (CPLF). See CHANGELOG 2026-10-29.

`sectors` names must be drawn from `trucks`, `farm_gate`, `electricity`, `water`,
`heat` (heat is the only strip-demand source; all others are ramp-limited chunk
demand). Values are `scenario_id`s from the Scenarios CSV. `simulate()` does not
check the names: any other name (e.g. `transport`) is silently ramped as an
electrical-output sector.
