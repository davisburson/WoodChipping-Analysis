# Effective kerf width: smallest and largest across the chunk pathways

Two calculation cards (format: `fleet_sources/CARD_STANDARD.md`) for the effective
kerf in the paper's sawdust formula, plus the per-pathway ranges behind them.
Inputs read at source on 2026-11-02. A separate critic reproduced every quote and
number from the links; its corrections are applied here. `effective_kerf_model.R`
reproduces every number from `kerf_input_template.csv` (later the workbook's
R_Input_Kerf export; see `workbook_changes_kerf.md`).

## The formula and the rule used on both cards

A chunk is a 5 cm cube (six 25 cm² faces). Every saw cut removes a slot of wood
`w_kerf` wide and leaves a face on each of the two pieces either side of it, so
each sawn face carries half the cut's volume:

    V_dust = 6 x 25 cm² x w_eff / 2,   w_eff = Σ (w_kerf,tool x n_faces,tool) / 6

**Rule:** count the faces of an interior chunk of a large log by the tool that made
them. A sawn face carries that saw's kerf. A face that is split, riven or chopped
along the grain carries 0: it is pulled apart, not cut. Then

    sawdust volume / chunk volume = (6 x 25 x w_eff / 2) / 125 = 0.6 x w_eff[cm] = 6% per mm of w_eff

**Tool kerfs:** one common blade or chain of the type each tool runs, from a published
specification. The tablesaw blade is the 10 in size because that matches the 250 mm
blade in the project's tablesaw blade-life source (`circular_saw_blade_life_sources.md`).

**Faces per chunk**, from each pathway's steps (Pathways CSV):

| Pathway | Steps | Chainsaw faces | Zero-kerf faces | Second-saw faces |
|---|---|---|---|---|
| P1 | ring into rounds of length L, split, crosscut | 2 x 5/L (round ends) | 4 (split) | 2 - 10/L (crosscuts) |
| P2 | disc 5 cm thick, chop | 2 (disc faces) | 4 (chopped) | 0 |
| P3 | slab 5 cm thick, finish | 2 (slab faces) | 0 | 4 (rips + crosscuts) |
| P4 | slab 5 cm thick, rip with axe and hatchet, crosscut | 2 (slab faces) | 2 (riven) | 2 (crosscuts) |

P4's "ripping" step uses an axe and hatchet, so it leaves no kerf. The widest case is
P3, where the finishing saw makes the rip faces as well as the crosscuts. P5 (chipper)
and P1b (strips) don't make 5 cm cubes and are outside the formula.

**Corner terms.** The formula is first-order. Where saw cuts run in two or three
directions (P3, P4), the slots also cross at the chunk's edges and corners, which the
face count misses. The exact loss for a cell is (5 + w_x)(5 + w_y)(5 + w_z) / 125 - 1,
with w the kerf of the cuts across each axis. In P1 and P2 all sawn faces are parallel,
so the formula is exact there.

---

**KERF_MIN: smallest effective kerf = 0.62 mm (range 0.57-0.83 mm); sawdust = 3.7% of chunk volume**

*Method:* P1 with a narrow-kerf chainsaw (battery or corded) ringing the model's 30 cm
rounds, any splitter, and the industrial bandsaw crosscutting; faces counted by the rule above.

| # | Input | Value as printed | Year | Source and locator |
|---|---|---|---|---|
| A | Chainsaw kerf, narrowest | "minimum of 5 mm kerf thickness" (of the chainsaw) | accessed 2026-11-02 | Wood-Mizer Europe, *Chainsaw Mill vs. Band Sawmill? A Comprehensive Comparison…*, learning centre article (vendor) |
| B | Bandsaw kerf, 3/4 in blade | "Blade Thickness: 0.025" thin-kerf" ... "Kerf: .049"" | accessed 2026-11-02 | Timber Wolf 93-1/2 x 3/4 x .025 x 3 TPI Thin Positive Claw, Woodcraft product listing, specification list |
| C | Round length | Ringing m³/s = 6.000 x discing m³/s, for all three chainsaws | workbook (4), 2026-10-29 | Chipping_V6R, Productivity G6:G8 (ringing) over G9:G11 (discing). Equal cut area per second, so 5 cm discs imply 30 cm rounds |

**Equation:** L = 6 x 5 cm = 30 cm; B = 0.049 in = 1.245 mm.
- Chainsaw faces = 2 x 5 / 30 = 0.333; bandsaw faces = 2 - 0.333 = 1.667; split faces = 4.
- w_eff = (0.333 x 5.0 + 1.667 x 1.245 + 4 x 0) / 6 = (1.667 + 2.074) / 6 = **0.62 mm**.
- Sawdust = 6 x 0.623 = **3.7%** of chunk volume (37 kg per tonne of chunks at equal density). All sawn faces are parallel, so this is exact.

**Range:**
- **Low, 0.57 mm:** standard 16 in firewood rounds. Stelzer, H. (2017), *Preparing Wood for Your Wood Stove*, MU Extension G5451, under "Logs or cutting stock": "16 inches, plus or minus 2 inches, is a popular length that will fit most stoves."
- **High, 0.83 mm:** a 2 mm band. Same page as A: "The kerf of a narrow band blade is no more than 2 mm."
- Each extra 1 mm of chainsaw kerf adds 0.056 mm.

**Not in the number:**
- Chunks at the log surface carry bark faces with no kerf. Small logs have more of them, so their w_eff is lower (to 0 for a log only one chunk across).
- Very long rounds tend to the bandsaw alone, 2 x 1.245 / 6 = 0.41 mm.
- The felling and bucking cuts at each log end: one cut per log, negligible against hundreds of chunks.

**Cross-checks:** The Tropenbos handbook (KERF_MAX, input D) puts bandsaw-mill kerf at
3 mm. That's a sawmill band, wider than a workshop blade; at 3 mm, w_eff = 1.11 mm.

**Weak point:** B is 55% of w_eff. It is one brand's thin-kerf 3/4 in workshop blade
(a 93-1/2 in band, 14 in wheel class), assigned to the model's "industrial" bandsaw,
which draws 1.5 kW (Productivity PR18). A wider 2 mm band gives 0.83 mm.

---

**KERF_MAX: largest effective kerf = 5.13 mm (range 3.80-5.66 mm); sawdust = 30.8% of chunk volume (33.6% with corner terms)**

*Method:* P3 with a petrol chainsaw slabbing freehand and the industrial tablesaw (10 in
blade, see "Tool kerfs") making both the rip and the crosscut faces; faces counted by the rule above.

| # | Input | Value as printed | Year | Source and locator |
|---|---|---|---|---|
| D | Chainsaw kerf, freehand ripping | "despite the 9 mm kerf from freehand ripping being three times that of the 3 mm kerf for bandsaws" | 2015 | Mendes, A. and Pasiecznik, N. (2015). *From cutting to order to cutting for value. A handbook for chainsaw millers*. Tropenbos International / Forestry Training Centre, Guyana. ISBN 978-90-5113-126-0. Printed p. 6 (PDF p. 14), last paragraph of "Improving efficiency and safety" |
| E | Tablesaw kerf | LU84R011, 10 in, 50 COMB: Kerf ".126 in"; LU84R014/016, 14-16 in: ".157 in" | accessed 2026-11-02 | Freud Combination Blades, Series LU84M/LU84R, product table, Edge of Arlington Saw & Tool (Freud dealer) |

**Equation:** E = 0.126 in = 3.20 mm.
- w_eff = (2 x 9.0 + 4 x 3.20) / 6 = (18.0 + 12.8) / 6 = **5.13 mm**.
- Sawdust = 6 x 5.13 = **30.8%** of chunk volume by the paper's formula (308 kg per tonne of chunks).
- With corner terms: 5.9 x 5.32 x 5.32 / 125 - 1 = **33.6%**.

**Range:**
- **Low, 3.80 mm:** a narrow 5 mm chain on the petrol saw (KERF_MIN, input A): (2 x 5.0 + 4 x 3.20) / 6. Sawdust 22.8%, or 24.5% with corner terms.
- **High, 5.66 mm:** a 14-16 in blade (E, .157 in = 3.99 mm): (18.0 + 4 x 3.99) / 6. Sawdust 34.0%, or 37.6% with corner terms. Whether the model's industrial tablesaw runs blades this size is not sourced. It is rated 7.35 kW (Productivity PR20/PR24), above a typical 10 in saw.

**Not in the number:**
- Chain condition: D is a working figure for ripping chains in use. A worn chain cuts wider; each 1 mm of chainsaw kerf moves w_eff by 0.33 mm.
- Off-cuts: slab edges with bark (wane) and short ends are waste, but not sawdust.

**Cross-checks:**
- The handbook's p. 44 (PDF p. 52) gives the same figure for guided milling: "With the chainsaw and board mill combination, the kerf is typically 3/8 inch (9 mm)".
- E's 10 in figure equals the blade in Kminiak, Gašparík and Kvietková (2015), *BioResources* 10(4): 7123-7135 (250 mm, 3.2 mm kerf), the project's tablesaw blade-life source. Not re-read this session: the journal site failed TLS for both fetchers.
- P4 with the same tools gives (2 x 9.0 + 2 x 3.20) / 6 = 4.07 mm (24.4%, or 25.6% with corner terms), since its rip faces are riven.

**Weak point:** D comes from Guyanese freehand milling with ripping chain. Our petrol saws
slab with whatever chain they carry, which may cut narrower; the low end of the range covers that.

---

## Per-pathway ranges (context, not card values)

Same rule and inputs A-E, with L = 30 cm. Three more kerfs cover the tools that are
neither smallest nor largest:

- Diablo D1060X 10 in miter/table blade, "0.098 inch kerf": dropsaw and residential tablesaw.
- Diablo D0724A 7-1/4 in framing blade, "Kerf .059"": skillsaw.
- Timber Wolf 105 x 1/4 x 4 TPI blade, "Kerf: .042"": residential bandsaw.

All three are retailer listings. The petrol chainsaw takes D for every cut, and the battery and corded saws take A.

| Pathway | Combos | Smallest w_eff | Tools | Largest w_eff | Tools |
|---|---|---|---|---|---|
| P1 | 36 | 0.62 mm (3.7%) | battery or corded saw, any splitter, industrial bandsaw | 1.39 mm (8.3%) | petrol saw, any splitter, industrial tablesaw |
| P2 | 3 | 1.67 mm (10.0%) | battery or corded saw, hatchet | 3.00 mm (18.0%) | petrol saw, hatchet |
| P3 | 18 | 2.38 mm (14.3%; 14.7% exact) | battery or corded saw, residential bandsaw | 5.13 mm (30.8%; 33.6% exact) | petrol saw, industrial tablesaw |
| P4 | 9 | 2.08 mm (12.5%; 12.7% exact) | battery or corded saw, axe and hatchet, industrial bandsaw | 4.07 mm (24.4%; 25.6% exact) | petrol saw, axe and hatchet, industrial tablesaw |

Percentages are sawdust as a share of chunk volume: 6% per mm by the paper's formula,
and "exact" includes corner terms. D is a freehand ripping kerf. Applied to the petrol
saw's crosscuts (P1 ringing, P2 discing), it probably runs high, so the P1 and P2
maxima lean high.

## How to look up each input

- **A** https://woodmizer.eu/learning-center/chainsaw-mill-vs.-band-sawmill-a-comprehensive-comparison-to-guide-your-choice
  Find "kerf". Two sentences: the band blade's "no more than 2 mm" and the chainsaw's "minimum of 5 mm".
- **B** https://www.woodcraft.com/products/timber-wolf-bandsaw-blade-93-1-2-x-3-4-x-3-tpi-thin-positive-claw
  Specifications list: "Kerf: .049"". The site rate-limits automated requests; a browser works.
- **C** Workbook `Chipping_V6R (4).xlsx`, sheet Productivity, column G ("Raw measurement", m³/s).
  Rows 6-8 (ringing) and 9-11 (discing). Each ratio is 6.000 (petrol 0.0010985 / 0.00018308).
- **C, range** https://extension.missouri.edu/g5451
  Heading "Logs or cutting stock".
- **D** https://www.tropenbos.org/app/data/uploads/sites/2/Handbook-Guyana-2015-17june2015-web-1.pdf
  Printed p. 6 (PDF p. 14), last paragraph before the heading "The potential of chainsaw milling". Printed p. 44 (PDF p. 52), "Marking up".
- **E** https://www.eoasaw.com/product-category/saw-blades/freud-freud-industrial-diablo-tools-saw-blades/freud-tools-general-purpose-combination-saw-blades/freud-combination-blades-series-lu84m-lu84r/
  Product table, column "Kerf": row LU84R011 for 10 in, rows LU84R014 and LU84R016 for 14-16 in.
- **Context kerfs**
  - Diablo D1060X: https://www.toolnut.com/products/diablo-d1060x-10-in-x-60-teeth-fine-finish-saw-blade-for-wood
  - Diablo D0724A: https://www.starbuildingwinnipeg.ca/shop/7238/diablo-7-14x24t-framing-construction-saw-blade/
  - Timber Wolf 1/4 in: https://www.woodcraft.com/products/timber-wolf-bandsaw-blade-105-x-1-4-x-4-tpi-positive-claw
