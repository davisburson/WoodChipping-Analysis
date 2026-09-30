# Changelog

Dated log of substantive changes to the model and scripts. `CLAUDE.md` documents
current state; this file documents *why* something changed and what its
numeric impact was.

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
