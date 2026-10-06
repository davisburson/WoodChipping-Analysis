# Workbook changes for fleet attrition (Chipping_V6R)

The R model's fleet-attrition engine (`simulate(attrition = TRUE)`, CHANGELOG
2026-10-06) needs a few extra exported values. Nothing existing changes: the
additions are new columns to the right of `R_Input_Tools`, new rows under
`R_Input_Global_Parameters`, two new input rows on `Lifetimes` and two
Changelog rows.

Until these are made in the sheet, the repo's `Chipping_V6R - R_Input_*.csv`
files already contain them. They were generated from the workbook's own values
by [tools/build_v6r_csvs.py](tools/build_v6r_csvs.py), which computes the new
columns from exactly the cells the formulas below point at:

    python tools/build_v6r_csvs.py "path/to/Chipping_V6R.xlsx"

Once the sheet is updated, re-downloading the four `R_Input_*` tabs as CSV
(File > Download > CSV, one tab at a time) should reproduce them, and the
script is no longer needed.

Tip for the downloads: CSV downloads carry *displayed* values, so give the
`R_Input_*` tabs a plain number format with enough digits. A cell showing
`1.37E+10` exports as 13,700,000,000, and the precision is lost (the V6 Tools
CSV has exactly this problem in `total_component_hours`). `load_data()` copes
with thousands separators, but not with rounding.

## 1. `R_Input_Tools`: four new columns J:M

Rows 2–28 map one-to-one to `SpareParts` Section B rows 37–63, as columns A–I
already do. Enter the row-2 formulas, then fill down to row 28.

| Column | Header (row 1) | Row-2 formula | What it is |
|---|---|---|---|
| J | `units_per_tool` | `=SpareParts!E37` | Parts fitted per tool (2 knives per chipper, 2.5 battery packs owned per battery saw, otherwise 1) |
| K | `spare_units` | `=INDEX(SpareParts!$A$15:$S$32,MATCH($F2,SpareParts!$A$15:$A$32,0),5)+INDEX(SpareParts!$A$15:$S$32,MATCH($F2,SpareParts!$A$15:$A$32,0),8)+INDEX(SpareParts!$A$15:$S$32,MATCH($F2,SpareParts!$A$15:$A$32,0),12)` | Supply-chain stock + fleet spares + owner spares (SpareParts E + H + L): everything not fitted to a tool |
| L | `non_binding` | `=INDEX(SpareParts!$A$15:$S$32,MATCH($F2,SpareParts!$A$15:$A$32,0),17)` | SpareParts col Q (1 = never limits anything, e.g. handles) |
| M | `wear_applies` | `=INDEX(SpareParts!$A$15:$S$32,MATCH($F2,SpareParts!$A$15:$A$32,0),18)` | SpareParts col R (0 = consumable with nothing fitted, e.g. two-stroke oil) |

`load_data()` checks for every component that
`spare_units + installed_base_med x units_per_tool x P29 x wear_applies`
reproduces `total_stock_units`, which is the SpareParts rule
N = E + H + L + F x P29 x R.

## 2. `Lifetimes`: two new input rows (placeholders, need sources)

Rows 37–39 are empty today. Copy the formatting of row 21 to row 37 and of
rows 28–29 to rows 38–39.

| Row | A | B | C | D (value) | F (unit) | G | H (basis) | J (class) | K (status) |
|---|---|---|---|---|---|---|---|---|---|
| 37 | `Battery operation` (section header) | | | | | | | | |
| 38 | `L37` | Battery pack, charge time | Battery chainsaw | `1` | hr/charge | INPUT | Time to recharge one pack on the charger supplied with the saw. Placeholder pending a source. Sets battery chainsaw duty in the R fleet-attrition model. | Internal assumption | NEEDS SOURCE |
| 39 | `L38` | Chargers per battery chainsaw | Battery chainsaw | `1` | chargers/tool | INPUT | Chargers available per battery chainsaw. With L37 it caps how many pack-hours the fleet can recharge per month. | Internal assumption | NEEDS SOURCE |

How these two values are used: battery saws can run a share of the time equal to
`min(1, packs x r / ((r + c) x saws), chargers x r / c)`, where `r` is the
runtime per charge (L31, 14 min) and `c` is the charge time (L37). With the
placeholders, the charger is the binding term: `0.233 / 1 = 23%`. In the
reference run, battery saws peak at 17% of that reduced capacity, so the
limit does not bind yet. It would under higher demand or fewer packs, so a
sourced charge time and charger count matter.

## 3. `R_Input_Global_Parameters`: four new rows 18–21

Copy row 17's formatting.

| Row | param (A) | value (B) | units (C) |
|---|---|---|---|
| 18 | `wear_state_installed` | `=Parameters!$C$57` | fraction |
| 19 | `battery_runtime_hr` | `=Lifetimes!$D$29` | hr/charge |
| 20 | `battery_charge_hr` | `=Lifetimes!$D$38` | hr/charge |
| 21 | `battery_chargers_per_tool` | `=Lifetimes!$D$39` | chargers/tool |

## 4. `Changelog`: two new rows (33–34)

| ID | Area | Issue found | Change made | Effect on results | Status |
|---|---|---|---|---|---|
| E1 | Fleet attrition export | The R model held every tool fleet constant: parts were pooled into global hour totals and installed_base_med only capped monthly hours. It could not represent tools leaving the fleet, salvage of parts from dead tools, or battery charging limits. | R_Input_Tools gains units_per_tool, spare_units, non_binding and wear_applies, all linked to SpareParts. R_Input_Global_Parameters gains wear_state_installed, battery_runtime_hr, battery_charge_hr and battery_chargers_per_tool. Lifetimes gains L37 (charge time) and L38 (chargers per saw), both placeholders. | No existing value changes. With the placeholders, battery chainsaws can run about 23% of the time in the R model. | OPEN - sources needed for L37, L38 |
| E2 | Chipper knives | Each chipper carries 2 knives (SpareParts E61), but the R model drew 1 knife-hour per chipper-hour, doubling knife life. | Fixed in R: knives are consumed as sets of units_per_tool. | Wood chipper (P5) knife hours halve. | Fixed (R side) |

## Not needed in the workbook

- **The strips pathway.** V6R merged P1a/P1b into one P1 that ends in chunks.
  The R model rebuilds the strips-only route as P1's first two steps
  (`STRIP_PATHWAYS` in `wood_gasification_model_0721.R`), so no P1b rows are
  needed in `R_Input_Pathways`.
- **`total_stock_units` / `total_component_hours`.** These stay as they are.
  The old constant-fleet engine still uses them, and the new columns are
  cross-checked against them.

## Noticed while doing this (not changed)

None of these stop the inputs loading. They are inconsistencies between the
workbook's values and its own documentation, plus two weak spots in the
wood-splitter inputs, which drive the manual-labour results.

**Model-relevant**
- **Net vs gross tonnes.** `R_Input_Pathways` `labour_hours_per_tonne` is per
  *net* tonne: `1000 / (gross_kg_hr x (1 - 1/eroi))`, i.e. after the tool's own
  fuel use. The R model counts output and labour in *gross* kg and never
  deducts self-consumption. The gap is 0.1% for chainsaw ringing, 3–8% for
  most saws, and 32% for the industrial tablesaw.
- **Wood splitter rate (Productivity PR29, G33 = 608.1689938 kg/hr).**
  - It rests on one forum thread (S55, "Consumer web / Needs upgrade"), and no
    cell shows how the 10-digit figure was derived. The 11.5 kW rating, the
    1.0 capacity factor and the MET of 3.8 have no source at all.
  - V6 used 6,107 kg/hr, 10.04x the current value, and the change is not in
    the Changelog.
  - The row's "DIRECT" basis skips the green-to-dry factor (0.515) that the
    axe rows get. If the forum figure is green wood, the dry rate would be
    about 313 kg/hr.
  - Round-4 fleet decision D3 applies here too: the 6.2M-unit fleet is mostly
    small electric splitters, not this 11.5 kW petrol machine.
- **Wood splitter life (Lifetimes L35 = 400 h).**
  - The value is EPA NONROAD's median life for 6–16 hp engines (S35), but the
    L35 notes and Changelog C3 still describe the forum figures (450 / 1,575 h,
    "mean 1,012 h as central").
  - EPA's 400 h is *hours at full load*. At a splitter's load factor of about
    0.45 that is roughly 900 operating hours (see `woodsplitter_life_sources.md`),
    while the model counts operating hours.
- **Two cold gas efficiencies.** P18, "Cold gas efficiency used for tool
  self-consumption", is still 0.50, while P21 and the demand side use 0.68 for
  the same gasification step. This affects EROI and the net-tonne figures, not
  the simulation's demand.

**Documentation only**
- **Changelog A9** (cold gas efficiency) is still "OPEN - team decision", and
  README decision #3 still lists it, but P21/P24 now resolve it at 68%. The
  P24 note still says "19.2% against the 50% at P21", and Sources S12 still
  says "Sourced, not implemented".
- **Sources register.**
  - The "Splitter chemical to mechanical efficiency" row (0.179, EPA NR-010f)
    has no ID and says "Sourced, not implemented", though Productivity PR29
    uses it.
  - Parameters C61–C63 (operator mass, kcal, MET factor) cite S16, which is
    the "Supply-chain stock" entry. Those parameters are also marked "Unused",
    but Productivity column R uses them.
- **SpareParts Section C** (tool summary, rows 68–82) takes `MIN()` over the
  empty column K, so every "effective life" reads 0. Nothing uses it.
