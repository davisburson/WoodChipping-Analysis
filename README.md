# Wood processing for gasification after a global catastrophe: model and data

Code, inputs and results for the paper *Scalable Wood Processing Methods for
Gasification During Global Catastrophic Infrastructure Loss*.

The model estimates how long the world's existing wood-processing tools could
supply wood chunks for gasifiers and strips for heating, if no replacement
parts were made. It runs month by month, choosing tool combinations to meet
demand while tracking wear on every component and the tools that drop out of
use.

## Contents

| Folder or file | What it holds |
|---|---|
| `Chipping_V6R - R_Input_*.csv` | The four model inputs: global parameters, processing pathways, demand scenarios and tool stocks |
| `kerf_input_template.csv` | Kerf widths for the sawdust estimate |
| `workbook/Chipping_V6R.xlsx` | The workbook the inputs are exported from, with every source (tab *Sources*) and derivation |
| `gasification_master.R` | Runs the reference scenario (S04) from start to finish |
| `wood_gasification_model_0721.R` | The model: loads inputs, builds the 79 tool combinations, runs the simulation |
| `labour_hours_model.R`, `eroi_model.R`, `wear_sensitivity_model.R` | Labour, energy return, and component wear and fleet attrition |
| `input_sensitivity_model.R` | The sensitivity analysis (Section 3.7) |
| `effective_kerf_model.R`, `sawdust_geometry_figure.R` | Sawdust estimate (Section 2.3, Appendix D) and Figure 8 |
| `paper_figures.R` | Draws Figures 8 to 12 |
| `component_lives/` | Scripts behind two component lives in Table 3: chainsaw mechanicals and power tool mechanicals |
| `outputs/` | Results as reported in the paper |
| `tests/` | Hand-checkable tests of the wear engine and the sawdust formula |

## Running it

R 4.4 or later with `tidyverse` and `ggrepel` (tested with R 4.4.2, tidyverse
2.0.0, ggplot2 4.0.3 and ggrepel 0.9.6). Run everything from this folder:

    Rscript tests/test_fleet_engine.R
    Rscript tests/test_effective_kerf.R
    Rscript gasification_master.R
    Rscript input_sensitivity_model.R
    Rscript paper_figures.R

Each takes a few minutes at most. Results are written to this folder, and the
figures to `figures/`. The results have no random element, so they should match
`outputs/`.

`component_lives/power_tools_mechanical_life.R` downloads the Open Repair
Alliance dataset (CC BY-SA 4.0) when first run. That dataset is not included
here.

## Where the paper's numbers come from

| In the paper | File in `outputs/` |
|---|---|
| Table 6, EROI range of each pathway | `pathway_eroi.csv` |
| Table 8, labour range of each pathway | `pathway_hours.csv` |
| Table 9, sawdust | `sawdust_summary.csv` |
| Table 10, sensitivity analysis | `input_sensitivity.csv` |
| Labour and EROI of all 79 combinations | `combo_hours.csv`, `combo_eroi.csv` |
| Chunks used to power the tools (Section 3.3) | `tool_fuel_monthly.csv` |
| Monthly hours worked by each tool | `tool_hours_monthly.csv` |

Scenarios S01 to S05 are defined in Table 7 of the paper. In the code, each is
a set of demand sectors (see `gasification_master.R`, Part 1b). Pathway codes:

| Code | Process |
|---|---|
| P1 | Bucking into logs, splitting, cross-cutting (chunks) |
| P1b | Bucking into logs, splitting (strips for heating) |
| P2 | Bucking into discs, chopping (chunks) |
| P3 | Slabbing, ripping and cross-cutting (chunks) |
| P4 | Slabbing, splitting, cross-cutting (chunks) |
| P5 | Chipping (chunks) |

All wood masses are at 20% moisture content (518 kg/m³, 14.448 MJ/kg).

## How to cite

Please cite the paper named above, and this package as
https://doi.org/10.5281/zenodo.25544267. `CITATION.cff` has the details.

## Licence

The R scripts are under the MIT License (`LICENSE`). The workbook, input files,
results and this README are under Creative Commons Attribution 4.0 International
(`LICENSE-DATA`).
