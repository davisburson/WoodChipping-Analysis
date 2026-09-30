# Reproducibility check: manual_best_estimates.md (chippers, knives, splitters, axes)

Critic run 2026-09-29 (rule 13). I worked only from `CARD_STANDARD.md`, `manual_best_estimates.md`, `manual_inputs.csv` and the links printed on the cards. Every source was re-opened or re-queried: Census API (CBP, HS10 imports), the Comtrade public API (the same data as the TradeFlow portal links), the FAOSTAT bulk file, and the PDFs (EPA NR-006e, NR-005d, EPA-420-R-18-010, CARB SORE2020, Malawi IHS3, Ethiopia ESS 2015/16, Pequea CX951), plus the Stoner et al. and Bandit web pages. The Spinelli & Magagnotti (2014) DOI goes to a paywalled Elsevier page, so I checked its Tables 1-2 against the full text already saved in the project (`chippers_paper.txt`). The scratch files are in this folder.

## Verdict summary

| Card | Verdict | Main issue |
|---|---|---|
| CHIP_growth | REPRODUCED | none |
| CHIP_share | REPRODUCED | none (context note below) |
| IB20_equiv | REPRODUCED-WITH-FIXES | Two row subtotals in the table are wrong, though the total is right. The capacity cross-check needs a source and better wording. |
| KN_per_chipper | REPRODUCED (challenge on basis) | The per-300-kW basis probably undercounts knives. One cross-check was never verified. |
| KN_spares | REPRODUCED | none |
| KN_supply | REPRODUCED | One cross-check needs a locator. |
| IB21_sales | REPRODUCED-WITH-FIXES | The high end of the range does not apply the EU swap. One export quantity has drifted. |
| LIFE_splitter | REPRODUCED-WITH-FIXES (central challenged) | The inputs are right, but the justification is wrong: CARB's 107,033 is not calibrated to its 2018 survey, and 19.5 yr is an upper bound. |
| IB21 | REPRODUCED | Arithmetic is correct. The result inherits the LIFE_splitter issue. |
| AXE_hh | REPRODUCED | none |
| AXE_split | REPRODUCED (arithmetic); breaks rule 4 by design | The unsourced ratio sets both central values. |
| SP3 | Not reproducible (no source exists); breaks rule 4 by design | It is a labelled assumption. |
| AXE_sales | REPRODUCED | none |

---

## CHIP_growth: REPRODUCED

- **CBP establishment counts (Census API):** 1998 = 65,341; 2000 = 67,053; 2022 = 117,109; 2023 = 117,969. All four match the card.
- **Growth ratios:** 1.7923 / 1.8054 (1998 base) and 1.7465 / 1.7593 (2000 base). Both pairs match.
- **Surrogate quote:** found word for word in EPA-420-R-18-010, sec. 3.
- **Rules:** all 13 met. The 1998 base (petrol and LPG) and 2000 base (diesel) match the base years printed in the NR-006e rows.

## CHIP_share: REPRODUCED

- **FAOSTAT bulk file:** US wood chips 52,000,000 / 33,257,000 m³; world 273,240,086 / 246,100,920 m³; US industrial roundwood 383,960,687 / 325,483,299; world roundwood 2,048,329,346 / 1,916,665,182. All exact.
- **Shares:** 0.1903 / 0.1351, mean 0.163.
- **Context for the weak point (not a fix):** the US series runs 44.2-46.4M m³ in 2017-2021, then 52.0M (2022), 33.3M (2023) and 31.8M (2024). The 2022 value is a spike and 2023 looks like a new, lower level. The 2022-23 window is what rule 5 requires, so this is fine. The weak-point line could mention that 2024 confirms the lower level.

## IB20_equiv: REPRODUCED-WITH-FIXES

**Reproduced:**
- Every HPavg and population value on the card appears as printed in NR-006e Appendix A: SCC 2265004066 (8 bands), 2267004066 (4 bands) and 2270004066 (11 bands). Unit totals 27,889 / 6,227 / 62,532 match.
- Recomputing the equation from the band rows gives 13.334M kW (2022) and 13.432M kW (2023) in the US, and 233.6k and 331.3k 300 kW units for the world. The mean is **282.4k**, and **414.5k** at 204.4 kW. Low 171.8k and high 331.3k also match.
- The diesel ≥300 hp share of kW is 31.37%, so the 0.687 factor is right. The LPG share is 4.04%.

**Fixes:**
1. **Row subtotals are wrong; the total is right.** The table prints petrol Σ = 821,152 hp and LPG Σ = 387,534 hp. Computed from the printed bands they are **796,260** (petrol) and **412,427** (LPG). The sum, 1,208,686, is unchanged, so the result is not affected. Correct the two cells.
2. **Capacity cross-check:**
   - The "2.5 m³ loose per m³ solid" figure is unsourced. Add a source, or say plainly that it is illustrative.
   - The text says the machines work "at the paper's 500-2,500 h/yr", but the calculation actually uses mean annual output (62,570 m³ loose per machine-year; I recomputed this from Table 2). Table 2 gives *total usage* of 515-2,580 h and *chip hours* of 374-1,947 h. Reword to "at the reference machines' mean annual output (62,570 m³ loose)".
   - Recomputed: 259.67M m³ × 2.5 / 62,570 = 10.4k machines, and 282k / 10.4k ≈ 27×. The card says "about 25×"; that is fine as a round figure.
3. **Paywall (rule 10):** Spinelli & Magagnotti (2014) is paywalled, so a reader cannot check D or the Table 2 cross-checks from the link alone. Add an open copy (the authors' accepted manuscript, if one exists), or note "paywalled; table rows quoted in full on the card".

**Judgement call (b):**
- **Moving the grinder deduction out of the central follows rule 4.** The central is EPA's printed SCC as-is. The unsourced −30 to −50% deduction appears only in "Not in the number". The low end of the range removes only the ≥300 hp diesel bands, which is a data-defined cut (×0.687), and it also swaps the scaling to roundwood. Both changes are stated.
- **World scaling and growth are applied correctly.** Each year's grown US kW is divided by that same year's US share, and the two years are then averaged. Petrol and LPG use the 1998-base factor and diesel the 2000-base factor.
- **Conceptual caveat worth one line under the weak point:** most FAO chips are made at sawmills and pulp mills, which are stationary and outside NONROAD. So the US share of chip *production* is not necessarily the US share of *mobile chipper* capacity. The capacity cross-check (stock ≈ 27× the machines needed) already hints at this.

## KN_per_chipper: REPRODUCED (challenge on basis)

**Reproduced:**
- Table 1 prints "Power kW 335 335 335 330 280 185", "Knives n° 10 10 10 2 2 2" and "Disposable / Re-usable". (10×3 + 2×3) / 6 = 6.
- Pequea specifications: (2), (4) and (2) knives for CX350 / CX550 / CX951. Verified.

**Is the 6 sourced?** Yes, as arithmetic on a printed table. But it is effectively two designs: units 1-3 are the same make and model, and units 4-6 are the same make. So "6" is the midpoint of 10 and 2, and it lands there only because the paper sampled three of each. The paper itself says the knife type is "not inherent" to the machine type.

**Challenge (the number is probably low):**
- Knives are counted per *machine*, but the card applies them per *300 kW-equivalent unit*.
- Most chippers are small. The US base-year fleet is about 97k engines and 43% of them are ≤100 hp diesel. Small machines carry 2-4 knives (the Pequea rows).
- In 300 kW units, a 45 kW two-knife machine is only 0.15 unit, which works out to about 13 knives per equivalent unit.
- A machine-count estimate is:
  - US engines grown to 2022-23: 34,116 × 1.799 + 62,532 × 1.753 ≈ 171k.
  - Divided by the US chip share: 0.90M (2022) and 1.27M (2023), mean about 1.08M machines.
  - At 2-4 knives each, that is about **2.2-4.3M knives in use**, compared with the card's 0.28M × 6 = **1.7M**.
- **Recommendation:** either compute knives in use as *machine count × knives per machine* (the Pequea 2-4 range plus Table 1 for large machines), or add a "Not in the number" line saying the per-equivalent basis understates knives on small machines by roughly 1.3-2.5×. This is the user's decision; the card as written is internally consistent.

**Other:**
- The Mihelič et al. (2024) cross-check is marked "not re-read this session". The MDPI page blocked the scripted fetch, so I could not check it either. Verify it or drop it (rule 13).

## KN_spares: REPRODUCED

- **Bandit:** the parts page contains, word for word, "At least one set of spare knives are recommended to be on hand to avoid downtime for knife sharpening."
- **Pequea:** "Maintenance & Service: Knives" contains "It is good to keep an extra set of knives on hand to use while the other set is being sharpened."
- **Knife changes:** Table 2 gives 97 / 80 / – / 143 / 265 / 52, so the 52-265 range is right.
- **Rule 12:** met. The card is labelled "owned, not mounted" and says the source is advice, not a measured holding.

**Judgement call (c):** the 1 spare set rests on manufacturer advice from two makers, as stated. The range high of 2 sets is a reading of Bandit's "at least one", not a data point, and that is acceptable.

## KN_supply: REPRODUCED

- **HTS 8208.20.00.60** "KNVS A CTNG BLDS FOR WOODCHIPPERS OV 15.2CM L": 1,643,942 (2022) and 1,501,318 (2023) knives (unit NO). Exact.
- **US value, HS 820820 (Comtrade):** $67,213,987 and $63,496,612. Exact.
- **World value after the EU swap:** 220,789,522 + 34,185,454.651 and 199,984,598 + 31,893,557.825, with 131 non-EU rows in each year. Exact.
- **Result:** shares 0.2636 / 0.2738; world 6.236M / 5.483M; mean **5.859M**.
- **Portal note:** Comtrade codes Italy as **380**, not the ISO 381. A reader applying the EU swap by code could miss Italy (I did at first, which made every non-EU sum too high by $1.7-8.5M). The card lists members by name, which is safe. Consider adding "Italy (380)".

**Fix (minor):**
- The cross-check's "18 edge lives" comes from the Spinelli cost table row "Sharpenings n° 17.0" (17 sharpenings + 1 new edge), which the card does not locate. Add that locator.
- The arithmetic checks: 143/18 × 2 = 15.9, 265/18 × 2 = 29.4, 52/18 × 2 = 5.8.

## IB21_sales: REPRODUCED-WITH-FIXES

**Reproduced:**
- **HTS 8465.96.00.15** log splitters: 239,813 / 180,763. The five 8465.96 lines sum to 312,779 / 207,646. All exact.
- **Comtrade HS 846596 imports:** US $192,251,444 / $110,503,313; non-EU sums 392,265,283 (124 rows) and 278,789,424 (125 rows); EU (97) 106,833,596.863 / 115,276,273.987. Exact.
- **Result:** shares 0.3852 / 0.2804; world 622.6k / 644.6k; mean **633.6k**.
- **Unit-share cross-check:** 791,038 reproduces as the EU-swapped item total for 2023 (348,572 non-EU + 442,466 EU). 180,763 / 0.2603 = 0.695M.
- **UK 2022 row:** 4,033,023 items at 1,499,777 kg, as the card says.
- **China exports:** 955,850 (2022) and 1,047,484 (2023) items. These match the card's rounded 0.96M / 1.05M.

**Fixes:**
1. **The range high breaks the card's own EU swap rule.** It sums gross exports over all reporters, which counts intra-EU exports. With the swap applied (drop the 27 members, add reporter 97 flow X: 33,870 / 21,317), world exports are 1,021,135 (2022) and 1,087,086 (2023). The high then becomes 0.783M / 0.946M, **mean 0.86M, not 0.98M**. IB21's high moves from 19.1M to 16.9M. Apply the swap, or add one line explaining why exports are exempt.
2. **2023 gross exports now come back as 1,262,677 items, not 1,269,329.** The card's 2022 figure (1,114,090) matches. This is probably a data revision; re-read it and add a query date.
3. **Rule 10:** the "Range high" lookup should say to download and sum the Qty column, since about 72-80 reporter rows need summing.

## LIFE_splitter: REPRODUCED-WITH-FIXES (central challenged)

**Reproduced:**
- SORE2020 Table 7 (printed p.16): "Wood Splitters 107,033 0 107,033".
- Table 9 (printed p.21): "Wood Splitter 5,480 2,000", with "* These are approximate estimates". pdftotext scrambles this table; pypdf reads the row cleanly.
- NR-005d Table 1: 4-stroke gasoline, HP 2 = 400 h. Appendix A (PDF p.25): 2265004060 0.69 76. pdftotext also misaligns this table by one row; pypdf confirms the card.
- 107,033 / 5,480 = 19.53 yr; 400 / (76 × 0.69) = 7.63 yr; 107,033 / 7,480 = 14.3 yr.

**Judgement call (a): no CARB survival curve exists for log splitters.**
- Appendix C has only C1-C8: lawn mower, chainsaw, trimmer, leaf blower, generator, pressure washer, pumps and air compressor. So the chainsaw method (YOY survival → cumulative → Σ/peak) cannot be applied to splitters from CARB.
- To see what the method gives for similar equipment, I ran it on each available table, using the post-recession residential and commercial columns over ages 0-40:

| CARB table | Residential Σcum/peak (yr) | Commercial (yr) | Table 7 gas stock ÷ Table 9 gas sales (yr) |
|---|---|---|---|
| C1 Lawn mower | 12.45 | 8.61 | 10.07 |
| C2 Chainsaw | 12.71 (matches the IB09 card) | 6.31 | 7.05 |
| C3 Trimmer | 7.91 | 4.60 | 6.37 |
| C4 Leaf blower | 7.26 | 5.32 | 5.81 |
| C5 Generator | 9.70 | 8.33 | 7.32 |
| C6 Pressure washer | 9.32 | 6.49 | 7.02 |
| C7 Pumps | 8.57 | 13.75 | 8.12 |
| C8 Air compressor | 10.10 | 6.20 | 7.16 |
| *Wood splitter* | *no table* | *no table* | ***19.53*** |

**Findings:**
1. **For all eight products that have a curve, CARB's own stock ÷ sales ratio falls between 5.8 and 10.1 yr.** That is 0.6-0.95× the residential survival-curve value. The splitter's 19.5 yr is double every other product's ratio.
2. **The card's justification is wrong.** It says CARB "calibrates its stock to its 2018 owner survey". But for wood splitters, CARB's 2018 CSUF survey (Table A5, printed p.64) weights to only **11,025** gas splitters, based on one gas respondent in Table A2. CARB's earlier surveys counted **132,337** (2001, Table A3) and **129,093** (2012, Table A4). The 107,033 is a model carry-forward from those earlier surveys, not a 2018 calibration. Delete or correct that sentence.
3. **19.5 yr is an upper bound, not a central.** The stock is falling (about 132k in 2001, 107k in 2018) while sales are flat at 0% CAGR, so the fleet is not in steady state. In that situation stock ÷ current sales is larger than the true stock per unit sold.

**Recommendation:**
- Of the two sourced values on the card, **EPA's 7.6 yr is better founded as a central.** It is a documented national life on the same formula NONROAD uses, and it sits inside the 7.3-12.7 yr span of CARB's residential survival curves. Keep 19.5 yr as the range high.
- A CARB-consistent alternative is a single analogue curve. C1 lawn mower residential gives **12.45 yr**; lawn mowers are the closest in engine class (CARB Table 14: splitter G4 4.08 / 7.31 hp; mower 3.84 / 5.42 hp). Show it as a one-line cross-check; rule 7 forbids averaging it in.
- **Effect on IB21:** 0.634 × 7.63 = **4.8M** (range up to 12.4M at 19.5 yr, or about 16.9M with the EU-swapped sales high). Alternatively 0.634 × 12.45 = 7.9M. This is the user's decision, but the card should stop presenting 19.5 as the better-founded value.

## IB21: REPRODUCED

- 0.6336 × 19.53 = 12.37M; 0.6336 × 7.63 = 4.83M; 0.980 × 19.53 = 19.1M. All correct.
- US cross-check: mean US imports of 0.210M × 19.5 = 4.1M. Correct.
- The central moves if LIFE_splitter changes, and the high moves if IB21_sales changes (see both cards).

## AXE_hh: REPRODUCED

- **Stoner et al. (2021):** "to 2.1 billion [1.8–2.4] in 2020", verified in the article HTML.
- **Malawi IHS3:** Table 7.7, row Rural, column Axe = 53.2 (Malawi 49.3, Urban 27.9, which is consistent). Table 2.2 rural household size = 4.6.
- **Ethiopia ESS:** Table 3.4 (PDF p.38) "Axe (Gejera) 33.5 40.7 30.0 9.2". Rural household size 5.2.
  - **Warning:** pdftotext shifts this table by one row and puts 38.7 / 47.8 on the Axe line. Those are "Pick axe (Geso)". pypdf confirms the card. The card's row name is exact, so no fix is needed, but a reader copying from a text extract could be misled.
- **Equation:** 0.532 / 4.6 = 0.1157; 0.407 / 5.2 = 0.0783; mean 0.0970 × 2.1bn = **203.6M**. Low 141M and high 278M check.

**Judgement call (d):**
- Sourced and in the central: the rural polluting-fuel population and the two survey ownership rates and household sizes.
- Kept out of the central: axes per household beyond the first (+102M at 1.5 per household), urban users, and transfer to Asia. All are in "Not in the number" or the weak point. Rule 4 is met.
- Rule 7: two surveys of equal standing, averaged. That is allowed.

## AXE_split: REPRODUCED (arithmetic); breaks rule 4 by design

- 203.6 × 1142/1770 = 131.4M and 203.6 × 628/1770 = 72.2M. Correct.
- The 1,142 : 628 ratio is unsourced and sets both central values. The card says so openly, but under rule 4 an unsourced split should not produce central values.
- **Recommendation:** the model already pools the `handle` component across all four axe/hatchet tool_ids. So carry a single sourced figure, **203.6M axes-or-hatchets**, and assign the split only as an explicit user-decision parameter (for example, a default of all-axes or 50:50) outside the sourced card.
- Axe life is not used anywhere (AXE_sales says no life is published). Good.

## SP3: NOT REPRODUCIBLE (no source); labelled assumption

The card is honest about it and the model is insensitive to it (manual tools, 9,999 h handles). Under rule 4, move 0.75 to a "user assumption" register rather than presenting it as a best estimate.

## AXE_sales: REPRODUCED

- **HTS lines (Census API):** 8201.40.60.10 = 5,144,398 / 2,964,747; 8201.40.30 = 2,325,303 / 2,158,687; 8201.40.60.80 = 3,516,011 / 2,078,217. Exact.
- **Comtrade HS 820140:** US $68,436,957 / $43,541,584; non-EU 177,854,431 / 140,577,535; EU 37,091,602.449 / 28,963,385.697. Exact.
- **Result:** shares 0.3184 / 0.2568; world 16.16M / 11.54M; mean **13.85M**.

---

## Recommended simplifications

1. **LIFE_splitter:** make EPA's 7.6 yr the central and 19.5 yr the high. Correct the "calibrated to 2018 survey" sentence. Add one cross-check line: "CARB C1 lawn-mower residential survival curve (closest analogue) = 12.45 yr; CARB has no splitter curve." This keeps the chainsaw-consistent method visible without mixing proxies.
2. **IB21_sales range high:** apply the EU swap to exports (0.86M), so one rule governs every world total on the page.
3. **AXE_split and SP3:** take them off the "best estimates" table and put them on an explicit assumptions line. Carry one sourced combined figure (203.6M).
4. **KN_per_chipper:** decide whether knife pools follow *machines* or *300 kW-equivalents*. If machines, the equation is fleet machines (US engines grown and scaled, about 1.08M) × knives per machine. That is one extra input with the same sources.
5. **IB20_equiv:** correct the two subtotals, cite or drop the 2.5 loose:solid factor, and reword the "500-2,500 h/yr" phrase.
6. **General (rule 10):** for Comtrade EU-swap steps, add "Italy = reporter code 380". For the paywalled Spinelli paper, point to an open copy if one exists.

## Values not re-verifiable here

- **Mihelič et al. (2024)**, KN_per_chipper cross-check: the MDPI fetch was blocked, and the card already says it was not re-read.
- **Line text on hts.usitc.gov:** the site is JavaScript-only. The Census HS10 short descriptions confirmed the same line texts.

---

# Re-check 2 (revision 2 of manual_best_estimates.md, 2026-09-29)

This is a focused re-check of the rev-2 changes. The data are the same as in the first pass: Census and Comtrade re-queried, CARB Appendix C parsed, and the FAO/ITTO/UNECE (2020) PDF opened.

## Did the earlier fixes land?

| Earlier fix | Landed? | Check |
|---|---|---|
| IB20 petrol / LPG subtotals | Yes | 796,260 and 412,427 hp; the total 1,208,686 is unchanged. |
| IB20 capacity cross-check | Yes, with one wording slip (fixed) | See "Changed cards" below. |
| IB20 paywall note | Yes | The Table 2 rows are now quoted in full on the card. |
| IB21_sales range high uses the EU swap | Yes | Non-EU export Qty 987,265 (55 rows) / 1,065,769 (48 rows), plus EU 97 at 33,870 / 21,317, gives 1,021,135 / 1,087,086. × 0.767 / 0.871 = 0.783M / 0.946M, **mean 0.865M**. The 1,262,677 gross figure and the query date are both noted. |
| KN_supply Table 5 locator | Yes | "Table 5 – Estimating knife management cost", "Sharpenings n° 17.0" is in the paper's full text. |
| Italy = 380 note | Yes | Added to the EU swap paragraph. |
| LIFE_splitter survey-calibration claim | Yes | Removed. The 2001 / 2012 / 2018 survey counts (132,337 / 129,093 / 11,025) are quoted with their table locators. |
| Mihelič cross-check | Yes | Dropped. |
| AXE split and SP3 out of the sourced central | Yes | The combined 204M is the central, with an ASSUMPTION allocation line. |

## Changed cards

### LIFE_splitter: REPRODUCED

- 400 / (76 × 0.69) = **7.63 yr**. The inputs were re-read in NR-005d (pypdf confirms Appendix A row 2265004060 = 0.69 / 76).
- **Range high 12.45:**
  - My parse of CARB Table C1 (post-recession Residential) gives Σ cum(0..40) = 17.949 and peak = 1.442 (1.400 × 1.030) → **12.447**.
  - The rates in manual_inputs.csv row 52 start 1.400, 1.030, … and are consistent with this.
  - The printed pages C1 = pp.70-71 (PDF 73-74) are correct.
- **Range low 5.81:** leaf blower, 1,446,774 / 249,000 = 5.810. Lawn mower: 3,665,918 / 364,000 = 10.07.
- **Note (not a fix):** 5.81 is the low end of the stock ÷ sales cross-check span for other products. It is not a splitter value. The card says so; it is acceptable as a range end.
- **Rule 4:** met. The 19.5 yr figure is only in "Not in the number" (upper bound).
- **Slip fixed:** the formula quote was ambiguous ("/ Activity × Load Factor"). It is now bracketed as the printed fraction.
  - `manual_inputs.csv` row 51 carries the same ambiguous text. I did not edit the CSV; please bracket it.

### IB21: REPRODUCED

- 0.6336 × 7.63 = **4.83M**.
- Low 0.6226 × 5.81 = **3.62M**. High 0.8646 × 12.45 = **10.76M**.
- US cross-check: 0.210 × 7.63 = 1.60M.
- 0.17M × 7.6 = 1.3M. Correct.

### IB21_sales: REPRODUCED

- Central 0.634M is unchanged. High 0.86M (see the table above).
- "27% below" checks: 1 − 0.6336 / 0.8646 = 26.7%.

### IB20_equiv capacity cross-check: REPRODUCED-WITH-FIX (fixed)

- **Quote verified:** FAO/ITTO/UN (2020), ch.3, printed p.17 (PDF p.29), reads "median volume of wood particles per cubic metre of solid wood is 2.80 m3 for chips". The quote and locator are exact.
- **Arithmetic:** 259.67M × 2.80 / 62,570 = **11.62k** machines; 282.4k / 11.62k = **24.3×**. Correct.
- **Slip fixed:** the card said the by-country table on printed p.19 (PDF p.31) "gives the same value as the European median (2.80)". It does not.
  - That table's WOOD CHIPS "m3 loose to solid m3" row belongs to the Africa / Asia / Latin America / North America / Oceania block and runs 2.33-3.76.
  - The European block on the same page prints no chip value in that row.
  - The sentence now says this. The central quote on p.17 is enough on its own.

### KN_per_chipper: REPRODUCED (one open item)

- **By-machine cross-check:**
  - Grown engines: 34,116 × 1.7923 + 62,532 × 1.7465 = 170.4k; 34,116 × 1.8054 + 62,532 × 1.7593 = 171.6k.
  - Divided by the chip share: 0.895M and 1.270M, mean 1.083M.
  - × 2-4 knives = **2.17-4.33M mounted**, against 1.7M on the equivalent-unit basis. Correct.
- **OPEN (not trivial, not fixed):** "Why count per equivalent unit" says the model uses a knife life of **100.6 h** "derived from the same paper's machines".
  - The model input `Chipping V6 - R_Input_Tools.csv` row woodchipper / knives_woodchipper has `component_life_hrs` = **117.19**. This card's rev 1 also said 117.19.
  - Nothing in the fleet_sources cards sources 100.6 h.
  - Either cite where 100.6 comes from (for example, a pending revision in `woodchipper_knife_life_sources.md`) or restore 117.19.

### AXE_total: REPRODUCED (one open item)

- 0.532 / 4.6 = 0.1157; 0.407 / 5.2 = 0.0783; mean 0.0970 × 2.1bn = **203.6M**. Range 141-278M. Correct.
- Axes 131.4M, hatchets 72.2M. Correct.
- The Ethiopia text-extraction warning was added. Good.
- **Rule 4:** met. The central is the combined sourced figure, and the split is on an ASSUMPTION line.
- **OPEN (allocation total, not fixed):** the allocation puts 49.3M on each of axe_splitting, axe_felling and axe_and_hatchet, plus 72.2M hatchets. That adds up to **220.1M, 8% more than the sourced 203.6M**.
  - The cause is that the workbook pattern gives three rows of 1,142 × 0.75 / 2. So 1.125 × axes are allocated, and the axe_and_hatchet row double-counts.
  - This matches today's model CSV (428.29M × 3 + 628.2M), so it is inherited.
  - If the allocation is meant to conserve the sourced total, choose a split that sums to 203.6M. For example, the axe_and_hatchet row could draw from the axe and hatchet rows instead of adding to them. Alternatively, state that the model rows overlap.
  - The model is insensitive here (shared handle pool, 9,999 h), so this is presentation only, but the card should not present a total above the sourced central without saying so.

## Trivial slips fixed directly in manual_best_estimates.md

1. **IB20_equiv, FAO lookup:** the "European median (2.80)" sentence was replaced with the correct description of the p.19 table (range 2.33-3.76; no European chip value).
2. **LIFE_splitter input C:** the formula is now written as Median Life ÷ [Activity × Load Factor], "printed as a fraction".
3. **Status table:**
   - CHIP_growth and CHIP_share: "Sourced" → "Checked".
   - LIFE_splitter: → "Checked (re-check 2; central is a PM decision)".
   - IB21: → "Checked (re-check 2)".
   - KN_per_chipper: → "Checked (re-check 2); knife-life figure open".
   - The axe allocation row is marked "allocation total open".
4. **Header paragraph:** now says the rev-2 parts were re-checked, and names the two open items.

## Status

All cards are checked. Two items are open for the PM: the KN_per_chipper knife life (100.6 vs 117.19 h), and the axe allocation summing to 220M instead of 204M.
