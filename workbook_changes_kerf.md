# Workbook additions for the effective-kerf input

What to add to `Chipping_V6R` so the sheet can export `Chipping_V6R - R_Input_Kerf.csv`,
the one input `effective_kerf_model.R` needs. Until that tab exists,
`kerf_input_template.csv` holds the same rows, built by hand from the values below.
IDs continue from the 2026-10-29 copy, where the last Sources ID is S70 and the last
Parameters ID is P41. Quotes and links are those on `effective_kerf_cards.md`
(checked 2026-11-02).

## 1. Sources (new rows S71-S78)

The Sources columns are: ID, Parameter, Value used, Sheet and cell, Class, Citation,
URL or DOI, Status, Impact, Action required, Date accessed, Notes. For every row:
Status Sourced, Date accessed 2026-11-02, and Sheet and cell = Productivity W (the
rows in section 3). Notes holds the exact quote.

| ID | Parameter | Value used | Class | Citation | URL | Impact | Notes (quote as printed) |
|---|---|---|---|---|---|---|---|
| S71 | Chainsaw kerf, narrowest; narrow band kerf ceiling | 5 mm; 2 mm | Manufacturer (vendor article) | Wood-Mizer Europe, *Chainsaw Mill vs. Band Sawmill? A Comprehensive Comparison…*, learning centre | https://woodmizer.eu/learning-center/chainsaw-mill-vs.-band-sawmill-a-comprehensive-comparison-to-guide-your-choice | High (sets the minimum) | "minimum of 5 mm kerf thickness"; "The kerf of a narrow band blade is no more than 2 mm." |
| S72 | Chainsaw kerf, freehand ripping | 9 mm | Grey literature | Mendes, A. and Pasiecznik, N. (2015). *From cutting to order to cutting for value. A handbook for chainsaw millers*. Tropenbos International / Forestry Training Centre, Guyana. ISBN 978-90-5113-126-0 | https://www.tropenbos.org/app/data/uploads/sites/2/Handbook-Guyana-2015-17june2015-web-1.pdf | High (sets the maximum) | p. 6: "despite the 9 mm kerf from freehand ripping being three times that of the 3 mm kerf for bandsaws"; p. 44: "the kerf is typically 3/8 inch (9 mm)" |
| S73 | Bandsaw kerf, 3/4 in blade | 0.049 in | Manufacturer spec (retailer listing) | Timber Wolf 93-1/2 x 3/4 x .025 x 3 TPI Thin Positive Claw, Woodcraft | https://www.woodcraft.com/products/timber-wolf-bandsaw-blade-93-1-2-x-3-4-x-3-tpi-thin-positive-claw | High (55% of the minimum) | "Blade Thickness: 0.025" thin-kerf"; "Kerf: .049"" |
| S74 | Bandsaw kerf, 1/4 in blade | 0.042 in | Manufacturer spec (retailer listing) | Timber Wolf 105 x 1/4 x 4 TPI Positive Claw, Woodcraft | https://www.woodcraft.com/products/timber-wolf-bandsaw-blade-105-x-1-4-x-4-tpi-positive-claw | Low | "Kerf: .042"" |
| S75 | Tablesaw kerf, full-kerf blade | 0.126 in (10-12 in); 0.157 in (14-16 in) | Manufacturer spec (dealer table) | Freud Combination Blades, Series LU84M/LU84R, Edge of Arlington Saw & Tool | https://www.eoasaw.com/product-category/saw-blades/freud-freud-industrial-diablo-tools-saw-blades/freud-tools-general-purpose-combination-saw-blades/freud-combination-blades-series-lu84m-lu84r/ | High (the maximum) | LU84R011 (10 in): Kerf ".126 in"; LU84R014/016 (14-16 in): ".157 in" |
| S76 | Miter/table blade kerf, 10 in | 0.098 in | Manufacturer spec (retailer listing) | Diablo D1060X 10 in x 60T Fine Finish, Toolnut | https://www.toolnut.com/products/diablo-d1060x-10-in-x-60-teeth-fine-finish-saw-blade-for-wood | Low | "0.098 inch kerf" |
| S77 | Circular saw blade kerf, 7-1/4 in | 0.059 in | Manufacturer spec (retailer listing) | Diablo D0724A 7-1/4 in x 24T Framing, Star Building Materials | https://www.starbuildingwinnipeg.ca/shop/7238/diablo-7-14x24t-framing-construction-saw-blade/ | Low | "Kerf .059"" |
| S78 | Standard firewood round length | 16 in | Extension | Stelzer, H. (2017). *Preparing Wood for Your Wood Stove*. MU Extension G5451, University of Missouri | https://extension.missouri.edu/g5451 | Low (range only) | Under "Logs or cutting stock": "16 inches, plus or minus 2 inches, is a popular length that will fit most stoves." |

The existing S25 (Kminiak et al. 2015, saw blade sharp life) is a cross-check for S75:
its 250 mm blade has a 3.2 mm kerf. It needs no change.

## 2. Parameters (new rows P42-P43)

| ID | Parameter | Value | Unit | Type | Source ID | Note |
|---|---|---|---|---|---|---|
| P42 | Chunk edge length | 5 | cm | INPUT | (method) | Gasifier chunk geometry, the 25 cm² faces of the sawdust formula |
| P43 | Standard firewood round length | 16 | in | INPUT | S78 | Range only. The model's own round length is derived in R: c x ringing / discing kg/hr = 30 cm |

The script derives the round length from the ringing and discing rates that
R_Input_Pathways already exports, so it needs no parameter. In workbook (4), each
saw's ringing rate (Productivity G6:G8) is exactly 6.000 x its discing rate
(G9:G11). Add a round-length parameter only to override that; R reads it from the
`value` cell of the round_length row.

## 3. Productivity: six new columns, W-AB

One kerf per (tool, process) row, next to the measurement it belongs with:

- W "Kerf": as printed
- X "Kerf unit": mm or in
- Y "Kerf source ID"
- Z "Kerf low"
- AA "Kerf high"
- AB "Kerf range source ID"

Low and high are optional alternatives for the range, in the row's unit. Riving and
chopping tools take 0 mm with no source.

| Row | ID | tool_id | Process | W Kerf | X Unit | Y Source | Z Low | AA High | AB Range source |
|---|---|---|---|---|---|---|---|---|---|
| 6 | PR02 | chainsaw_petrol | ringing | 9 | mm | S72 | 5 | | S71 |
| 7 | PR03 | chainsaw_battery | ringing | 5 | mm | S71 | | | |
| 8 | PR04 | chainsaw_corded | ringing | 5 | mm | S71 | | | |
| 9 | PR05 | chainsaw_petrol | discing | 9 | mm | S72 | 5 | | S71 |
| 10 | PR06 | chainsaw_battery | discing | 5 | mm | S71 | | | |
| 11 | PR07 | chainsaw_corded | discing | 5 | mm | S71 | | | |
| 12 | PR08 | chainsaw_petrol | slabbing | 9 | mm | S72 | 5 | | S71 |
| 13 | PR09 | chainsaw_battery | slabbing | 5 | mm | S71 | | | |
| 14 | PR10 | chainsaw_corded | slabbing | 5 | mm | S71 | | | |
| 16 | PR12 | hatchet | chopping | 0 | mm | | | | |
| 17 | PR13 | axe_splitting | splitting | 0 | mm | | | | |
| 18 | PR14 | axe_felling | splitting | 0 | mm | | | | |
| 19 | PR15 | axe_and_hatchet | splitting | 0 | mm | | | | |
| 20 | PR16 | axe_and_hatchet | ripping | 0 | mm | | | | |
| 22 | PR18 | bandsaw_industrial | crosscutting | 0.049 | in | S73 | | =2/25.4 | S71 |
| 23 | PR19 | dropsaw | crosscutting | 0.098 | in | S76 | | | |
| 24 | PR20 | tablesaw_industrial | crosscutting | 0.126 | in | S75 | | 0.157 | S75 |
| 26 | PR22 | skillsaw | finishing | 0.059 | in | S77 | | | |
| 27 | PR23 | tablesaw_residential | finishing | 0.098 | in | S76 | | | |
| 28 | PR24 | tablesaw_industrial | finishing | 0.126 | in | S75 | | 0.157 | S75 |
| 29 | PR25 | dropsaw | finishing | 0.098 | in | S76 | | | |
| 30 | PR26 | bandsaw_residential | finishing | 0.042 | in | S74 | | | |
| 31 | PR27 | bandsaw_industrial | finishing | 0.049 | in | S73 | | =2/25.4 | S71 |
| 33 | PR29 | woodsplitter | splitting | 0 | mm | | | | |
| 34 | PR30 | woodchipper | chipping | | | | | | |

The petrol chainsaw takes the freehand-ripping kerf for its ringing and discing
crosscuts too. If you find a crosscut figure for its chain, put it in rows 6 and 9;
the script reads each row separately.

## 4. New tab R_Input_Kerf

Export it as `Chipping_V6R - R_Input_Kerf.csv` (Google Sheets names per-tab CSVs this
way) into the repo. Row 1 holds these 14 headers, in this order:

`record, name, pathway_id, step, process, tool_id, gross_kg_hr, value, low, high, unit, source_id, range_source_id, note`

**Rows 2-3: parameters.** P42 and P43 stand for those parameters' rows in Parameters.

| | A record | B name | H value | J high | K unit | L source_id | M range_source_id |
|---|---|---|---|---|---|---|---|
| 2 | param | chunk_size | =Parameters!C(P42) | | =Parameters!D(P42) | P42 | |
| 3 | param | round_length | (blank: derive) | =Parameters!C(P43) | =Parameters!D(P43) | | =Parameters!F(P43) |

**Rows 4-34: one step row per R_Input_Pathways row 2-32.** Shown for row 4; fill down.

| Column | Formula (row 4) |
|---|---|
| A record | `step` |
| C pathway_id | `=R_Input_Pathways!A2` |
| D step | `=R_Input_Pathways!C2` |
| E process | `=R_Input_Pathways!F2` |
| F tool_id | `=R_Input_Pathways!D2` |
| G gross_kg_hr | `=R_Input_Pathways!G2` |
| H value | `=IFERROR(FILTER(Productivity!$W$6:$W$34, Productivity!$B$6:$B$34=$F4, Productivity!$D$6:$D$34=$E4), "")` |
| I low | same, with column Z |
| J high | same, with column AA |
| K unit | same, with column X |
| L source_id | same, with column Y |
| M range_source_id | same, with column AB |

Leave B and N blank on step rows. The chipper row (P5) exports a blank kerf; the
script skips P5, since chipping makes no sawn faces.

**Check after export:** this should reproduce the cards. Smallest 0.623 mm (P1),
largest 5.134 mm (P3), 3.74% and 30.80% sawdust.

    Rscript effective_kerf_model.R
