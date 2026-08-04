# Changelog

Dated log of substantive changes to the model and scripts. `CLAUDE.md` documents
current state; this file documents *why* something changed and what its
numeric impact was.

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
