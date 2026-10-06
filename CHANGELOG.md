# Changelog

Dated log of substantive changes to the model and scripts. `CLAUDE.md` documents
current state; this file documents *why* something changed and what its
numeric impact was.

Reference run below = 5-sector scenario (`food_transport`, `farm_gate`,
`electricity_5`, `water`, `heat`); "CPLF" = `chain_preserving_labour_first`,
"LHF" = `labour_hours_first`.

## 2026-10-06

### Added
- **Fleet attrition** (`wood_gasification_model_0721.R`, new section 4b; `simulate(attrition = TRUE)` is now the default). Until now every tool fleet stayed at `installed_base_med` for the whole run: each component was one global pool of hours, and fleet size only entered as the monthly cap `300 h x installed_base`. The new engine (`make_fleet_engine()`) works as follows:
  - **Health cells.** Fitted parts are tracked per (tool, component) in `N_BINS` = 50 health cells. Day-0 parts are spread evenly, so average health is exactly 0.5 = workbook P29, and day-0 hours equal the workbook's "installed x wear state".
  - **Even wear.** Hours are spread evenly over a type's active units, so a type's parts wear in lockstep. Ageing is an exact cohort shift, run event by event up to each part failure.
  - **When a part fails:** fit a spare (salvaged part-worn ones first); else, with `cannibalize = TRUE` (`CANNIBALIZE`), strip the part off a tool of another type sharing the pool, least-used type first, and that donor leaves the fleet; else the unit itself leaves the fleet.
  - **Salvage.** A unit that leaves returns its other fitted parts to the spare pools with their remaining life intact.
  - **Batteries.** Packs are shared among the battery saws and wear one pack-hour per saw-hour. Charging caps the share of time a saw can run: `duty = min(1, packs x r / ((r + c) x saws), chargers_per_tool x r / c)`.
  - **Consumables.** Two-stroke oil running out stops every petrol saw.
  - **Asserts, every month:** hours are conserved (fitted + spare + worn away = day 0) and fitted-part counts match fleet counts.

  The old model stays available as `make_pooled_engine()` (`attrition = FALSE`); both run through the identical production loop via one engine interface. New audit columns: `n_active_`, `capacity_hrs_`, `duty_`, `spare_units_`, `stranded_hrs_`.

  **Impact** (V6R inputs, knife fix applied):
  - **Stripping idle tools allowed (the default):** first shortfall is unchanged at month 61 (CPLF) and 55 (LHF). Cumulative labour is unchanged (14.24 / 13.13 hr/t chunks), and so is every pathway's last viable month. The two engines' monthly kg differ in 2 months only, by at most 2% of one combo's output. The reason: salvage plus stripping keep component-hours as fungible as the pooled model. A fleet only shrinks once its spares and the donor tools sharing them are used up, which is when the pooled model retires it anyway, and no tool runs into its shrinking capacity. Peak capacity use rises for the dropsaw (16% to 34%) and woodsplitter (15% to 25%), but nothing new reaches 100%.
  - **Strict rule** (`cannibalize = FALSE`; parts move only when their own tool leaves): first shortfall comes at month 58 (CPLF) and 53 (LHF). P1/P4 crosscutting dies at month 13 instead of 29, because industrial bandsaws and tablesaws can no longer reach the motors and blades fitted to residential ones.
  - **10% electricity demand:** month 47 / 43 under both engines.
  - **Bin count:** 25 / 50 / 100 bins all give month 61.
  - **Fleet trajectories (CPLF):**
    - Chipper, splitter, dropsaw and tablesaws are gone by months 7–19.
    - Industrial and residential bandsaws are gone by month 31. Residential bandsaws are stripped to keep industrial ones running.
    - Skillsaws shrink steadily from month 14 and are gone by month 42.
    - Petrol saws go by month 57, corded by 58 and battery by 62.
- **Battery charging inputs**: `battery_runtime_hr` (Lifetimes L31), `battery_charge_hr` and `battery_chargers_per_tool` (new placeholders: 1 h, 1 charger). With the placeholders, battery saws can run 23% of the time (charger-limited). That is not binding in the reference run: battery saws peak at 17% of the reduced capacity.
- `wear_sensitivity_model.R`:
  - `plot_fleet_attrition()` (`fleet_attrition.png`, one panel per tool);
  - `compare_runs()` (one-row-per-run summary: first shortfall, last viable month per pathway, hr/t and peak FTE);
  - `scale_spares()`;
  - `run_life_sensitivity_sweep()` gains `scale_fn` and passes extra arguments through to `simulate()`.
- `gasification_master.R` Part 3b: the fleet-attrition chart, plus `run_comparison.csv` comparing attrition, constant fleet and no stripping.
- `tests/test_fleet_engine.R`: 11 hand-checkable cases covering the fleet engine:
  - exact hours with and without spares;
  - gradual shrinking;
  - the monthly cap;
  - salvage;
  - stripping;
  - knife sets;
  - battery duty and pack exhaustion;
  - oil stock-out;
  - bin-count invariance.

### Changed
- **Inputs are now the V6R exports** (`Chipping_V6R - R_Input_*.csv`, set by `INPUT_FILE_PREFIX`; `load_data(prefix = "Chipping V6 - ")` still reads the old files).
  - V6R merged P1a/P1b into one P1 that ends in chunks, which left no pathway producing strips: heat demand would have failed from month 1. `load_data()` therefore rebuilds **P1b as P1's first two steps** (`STRIP_PATHWAYS`). That keeps 79 combos.
  - The V6R Tools CSV gains four columns: `units_per_tool`, `spare_units`, `non_binding`, `wear_applies`. `load_data()` cross-checks them against `total_stock_units`.
  - The Global Parameters CSV gains four rows: `wear_state_installed` plus the three battery inputs.
  - `load_data()` also now strips thousands separators from any numeric column, stops on non-numeric Tools values such as `#REF!`, and patches P4/P5 step numbers only where they are blank.
  - Impact, old engine: V6 to V6R moves first shortfall from 26 to 62 (CPLF) and from 24 to 56 (LHF). Almost all of this is **demand**: V6R chunk demand is 25–32% of V6's in every scenario, while strips (heat) are unchanged. The cause is the workbook's cold gas efficiency moving from an implied 19.2% to 68% (V6R Parameters P21/P24), partly offset by wood LHV falling from 16 to 14.45 MJ/kg.
  - Swapping one V6R input file at a time into the V6 set (old engine, CPLF / LHF):

    | Swapped in | CPLF | LHF |
    |---|---|---|
    | Scenarios only | 51 | 45 |
    | Tools (stock, lives) only | 29 | 27 |
    | Pathways or global parameters only | 26 | 24 (unchanged) |
    | Everything except scenarios | 30 | 28 |

  - Cold gas efficiency is still listed as "decision owed by the team" #3 in the V6R README and as OPEN in Changelog A9, so the headline rests mainly on that open decision.
- **`rank_combos()` vectorised** (`build_combo_matrices()`, `dead_combos()`). The new signature takes per-tool vectors (hours left, monthly hours left, units in service) from the engine. Results are byte-identical to the previous code on V6 inputs (all four strategies, `identical()`), and runs drop from about 9 s to 2.5 s.
- The production loop's kg formula is simplified to `target / max(1, max_ratio)`. It is algebraically identical, and no longer divides by fleet size, which would give NaN for an empty fleet. On V6 inputs, results match the old ones to 1e-8.
- `summarise_tool_hours_monthly()` reads the cap from `capacity_hrs_` (start-of-month units x duty x hours).
- `compute_component_wear_over_time()` measures remaining fraction against each pool's day-0 hours.
- **Chart x-axes.** The component-wear, combo-survival and effective-labour-hours charts now run to first shortfall + 5 months (`analysis_end_month()`, never earlier than ramp completion), the rule the production chart already used. Previously they stopped at ramp completion + 10, about month 25. With V6R the stock lasts about 5 years, so the old cut-off hid almost all of the wear. The demand-ramp chart is unchanged.

### Fixed
- **Chipper knife life was doubled.** Each chipper runs 2 knives (SpareParts E61), but the pool lost 1 knife-hour per chipper-hour. Wear parts are now consumed in sets of `units_per_tool`, in both engines; batteries are exempt, since their `units_per_tool` is packs owned. Impact on V6R: first shortfall moves from 62 to 61 (CPLF) and 56 to 55 (LHF), and P5 is dead by month 5 instead of 7.

### Data issues noted, not fixed
- **Labour is per gross tonne in R but per net tonne in the workbook.** The V6R `labour_hours_per_tonne` equals `1000 / (gross_kg_hr x (1 - 1/eroi))` exactly, i.e. it deducts the tool's own fuel use. The R model counts output and labour in gross kg, and never deducts self-consumption from production. The gap is 0.1% for chainsaw bucking, 3–8% for most saws, and 32% for the industrial tablesaw (EROI 4.1). `load_data()` confirms the export matches the net formula; the model does not use the column.
- **SpareParts Section C** (tool summary) computes `MIN()` over an empty column K, so every effective life reads 0. Nothing downstream uses it.

## 2026-08-18

### Added
- **`eroi_model.R`** (new companion script): pathway-level EROI analysis, the energy-side counterpart to `labour_hours_model.R`. `compute_combo_eroi()` gives per-combo EROI (`combo_eroi.csv`); `summarise_pathway_eroi()` gives the best/worst/mean range per pathway with each extreme tied to one named combo (`pathway_eroi.csv`). Wired into `gasification_master.R` as Part 2b. Until now the `eroi` column in the Pathways CSV was loaded and then never read by anything — grep found zero references in any `.R` file.
  - **Aggregation.** Per-step EROIs compose as `1 / sum(1 / eroi_step)`, not as a mean or a minimum: energy *inputs* add across steps while the wood energy out is fixed, so the ratios combine like parallel resistors. Equivalently in mass terms — to deliver 1000 kg, a step at EROI 40 burns 25 kg, one at EROI 5 burns 200 kg and one at EROI 2 burns 500 kg, so 725 kg go in and the chain returns 1000/725 = 1.38. A combo is therefore always worse than its worst single step (asserted across all 79 combos). The `wood_mj_per_kg` basis cancels out, so no global parameter enters the calculation.
  - **Manual steps are skipped**, per an explicit decision: the four `MANUAL_TOOL_IDS` have blank `eroi` and contribute 0 to the reciprocal sum, so `combo_eroi` measures fuel and electricity only and excludes human metabolic energy. This has a visible consequence in the results — manual steps being free by construction, `P1a_csp_axs_bwi` (axe) scores 44.22 against `P1a_csp_wsp_bwi` (woodsplitter) at 40.45, even though the woodsplitter is ~39x faster. `n_manual_steps` is reported alongside every EROI figure so the table can't be read as a free lunch, and the function warns if a non-manual tool is ever missing an `eroi`.
  - **Results.** Best/worst by pathway: P2 213.54/141.21 (n=3), P3 64.40/4.28 (n=18), P1a 44.22/4.51 (n=36), P4 39.32/4.28 (n=9), P5 28.24 (n=1), and P1b 926.71/302.27 (n=12, strips). P1b's outlier range is a direct consequence of it being the only pathway that stops after bucking, with no low-EROI sawing step to drag it down.
  - **Tie-breaking.** Combos differing only in axe/hatchet variant are exactly equal on EROI, so ties resolve to the highest `bottleneck_kg_hr` and `n_tied_best`/`n_tied_worst` disclose the count. P1a's best remains one of 3 equals — its bottleneck is the downstream bandsaw regardless of axe choice, so no tie-break can separate them, and the honest answer is to say so rather than invent a criterion.
- **`PATHWAY_LABELS`** (`wood_gasification_model_0721.R`, config): prose pathway descriptions ("Bucking, Splitting, then Cross-Cutting", etc.) for table and chart labelling. The Pathways CSV's `pathway_name` column holds only internal names (`one_a`, `two`, ...) and is read by nothing.

### Fixed
- **`eroi` was parsed as character, not numeric** (`load_data()`). One cell in the Pathways CSV is written with a thousands separator (`"1,281.24"`), which made `read_csv()` type-guess the whole column as character — any arithmetic on it would have silently produced `NA`. `load_data()` now strips the comma and coerces to numeric; blanks become `NA_real_`.

### Changed
- **`build_combos()` now carries `step_erois`** alongside the existing `step_tputs`, as a pipe-joined per-step string. Unlike `step_tputs` it is deliberately not rounded, and a manual step's missing value renders as the literal `"NA"`. Purely additive — `combo_hours.csv` and `pathway_hours.csv` regenerate byte-identical, confirmed.

### Data issues noted, not fixed
- **P1a and P1b disagree on identical chainsaw rows.** Both buck with the same tool at the same throughput, but `chainsaw_petrol` at 1898.16 kg/hr carries eroi 1281.24 in P1a vs 832.97 in P1b, and `chainsaw_battery` at 2001.70 kg/hr carries 847.28 vs 889.64. `chainsaw_corded` agrees (926.71 in both). This makes the two pathways' bucking EROI non-comparable and moves both pathways' reported figures. `eroi` is therefore keyed on (pathway, step, tool), not on the tool alone.
- **`tablesaw_industrial` throughput differs by pathway** — 51.52 kg/hr in P1a/P4 vs 51.48 in P3, at the same eroi 4.58. Cosmetic, same class of inconsistency.

## 2026-08-04 (2)

### Fixed
- **Uncapped monthly overrun of a single combo** (`wood_gasification_model_0721.R`, `rank_combos()`/`simulate()`). A combo's rank score (`chain_kg_per_hr`, `total_hr_per_tonne`, etc.) never changed between iterations of a month's production `while` loop, and the loop had no memory of hours a tool had already run *this month* — only lifetime pool depletion. So a combo that couldn't singlehandedly cover a month's target in one pass could remain top-ranked and get reselected again and again, each pass granting its fleet another full `hours_per_month` block on top of what it already ran that month: effectively running several months' worth of hours through one tool inside a single calendar month. Added a `tool_hours_used` tally (per tool_id, resets to 0 every month) that `rank_combos()` now checks alongside pool life — a tool that's exhausted its `hours_per_month * installed_base` budget makes any depending combo ineligible for the rest of that month, forcing the loop to blend in the next-ranked combo instead.
- **Floating-point false failures in `production_sufficient`** (`wood_gasification_model_0721.R`, `simulate()`). The chained multiply/divide/subtract arithmetic needed to blend multiple combo selections in a month left `produced_chunks`/`produced_strips` a few ULPs below an exact target on some months, and the bare `>=` check flagged those as shortfalls even though production had, for all practical purposes, met demand (confirmed case: target 340,357,715,453.5624, produced 340,357,715,453.5624 minus ~6e-5 — a relative error of ~1.8e-16, i.e. 1 ULP). Combined with the monthly-overrun bug above, this produced a spurious early "failure" blip that made `wear_sensitivity_model.R`'s `run_life_sensitivity_sweep()` (which reports `first_fail_month = min(fail_months)`) look like higher `component_life_hrs` multipliers *reduced* tool-stock longevity under `chain_preserving_first` — e.g. reporting `first_fail_month` = 18 at a 2.5x multiplier and 19 at 3x, versus 41 at 2x. Added `FLOAT_TOL = 1e-9` relative tolerance to both chunks/strips checks. With both fixes, the reference sweep (5-sector run, `chain_preserving_first`) is now monotonic across multipliers as expected: 0.5x→18, 1x→26, 1.5x→34, 2x→41, 2.5x→49, 3x→56. `labour_hours_first` and `throughput_first` results are unchanged by this fix (they weren't hitting the bug).

## 2026-08-04

### Fixed
- **Shared component pooling** (`wood_gasification_model_0721.R`). `build_tool_capacity()` gave every tool_id an independent copy of any component it shares with other tool_ids — e.g. "chain" fits chainsaw_petrol/battery/corded alike, but the model tracked three separate 13.7B-hour pools instead of one shared 13.7B-hour pool, and never charged petrol's own chain wear against it at all (chain was never petrol's *own* binding component, so its usage went untracked). Added `build_component_pools()` so `simulate()` now pools these correctly (`chain`, `mechanicals_electric_chainsaw`, `blade_bandsaw`, `blade_tablesaw`, `handle`). `first_fail_month` for the reference scenario (`labour_hours_first`, full sector set) dropped from month 43 to month 25 — the model had been overestimating tool-stock longevity for every chain-dependent pathway.

### Added
- **`wear_sensitivity_model.R`** (new companion script): visualizes per-component wear over time (`component_wear.png`), surviving combos per pathway over time (`combo_survival.png`), and a sensitivity sweep of `first_fail_month` across a range of `component_life_hrs` multipliers (`life_sensitivity_sweep.png` / `.csv`).
- **`chain_preserving_first` strategy** (`rank_combos()`): ranks combos by kg produced per hour of the shared `chain` pool consumed. Prioritizes P5 (no chainsaw, zero chain-hours) while its fleet is alive, then P1a/P1b (plain bucking — 5-13x more chain-efficient than the alternatives per the Pathways CSV throughput figures), falling back to P3/P4 (slabbing) and P2 (disc-bucking) only once faster options can't cover ramping demand. Extends `first_fail_month` from 25 to 27 in the reference scenario; trade-off is faster wear on downstream tool components (tablesaw/dropsaw/skillsaw blades) that `labour_hours_first` barely touches.
- **`chain_preserving_labour_first` strategy** (`rank_combos()`): `chain_kg_per_hr` only depends on the chainsaw step, so every combo in a pathway sharing a chainsaw type ties on it under `chain_preserving_first` — that strategy broke ties by arbitrary combo order, which meant the cheaper woodsplitter never got picked over the axe/hatchet variants even though it's available at identical chain cost. This strategy uses the same chain-efficiency ranking but breaks ties by lowest `total_hr_per_tonne` instead. Same `first_fail_month` (27, unchanged — chain efficiency alone still determines when things die) but strictly cheaper labour throughout: peak realised chunks labour drops from ~23.5 to ~19.5 hr/tonne, and strips production becomes fully powered (woodsplitter instead of axe splitting), cutting its FTE demand from ~1.6M to ~250K.
- **`CLAUDE.md`**: file map and per-script section guide for the whole project.
- **This changelog.**

### Changed
- **Project-wide chart style overhaul.** Every chart (`plot_results()`, `plot_hours_over_time()`, and the three `wear_sensitivity_model.R` charts) now shares one convention, defined once in `wood_gasification_model_0721.R`'s "SHARED PLOTTING HELPERS" section (`OKABE_ITO`, `theme_chart()`, `scenario_subtitle()`, `ramp_complete_month()`) and reused rather than redefined per script:
  - No chart titles; subtitles are subtle grey text naming only the sectors + strategy shown.
  - No legends — lines/points/bars are labelled directly (`ggrepel`), with leader lines appearing only when a label would otherwise collide with something.
  - Colourblind-safe Okabe-Ito palette; Title Case axis labels with units.
  - No vertical gridlines (tick marks instead), except on log-scaled axes where gridlines aid reading the spacing.
  - Month-axis charts truncated a few months past peak demand instead of running the full 120-month horizon.
- Swapped Okabe-Ito's pale yellow (`#F0E442`) for a darker goldenrod (`#B8860B`) in the shared palette — the original was hard to read for small text/thin lines on a white background.
- `SECTOR_META`'s hardcoded sector colours now draw from `OKABE_ITO` instead of a separate ad hoc set.
- `component_wear.png` labels anchor at each line's own last plotted value (right-aligned), instead of an earlier "elbow" point; labels landing close together within a facet are deterministically staggered to a minimum gap rather than left entirely to `ggrepel`.

### Removed
- Superseded duplicate script files (`wood_gasification_model.R`, `wood_gasification_model (2).R` through `(8).R`) — the current primary model lives in `wood_gasification_model_0721.R`.
