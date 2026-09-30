# Final-round critique: chainsaw fleet (IB06–IB12) and chainsaw consumable pools

**Reviewed**
- `chainsaw_*` and `chainparts_*`: the recommendations files, the evidence files (Round 2 sections), the round-1 critiques and the datapoints files.
- CARB SORE2020 Table C2 (`mp/sore2020.txt`).

**New data**
- US 10-digit HTS imports for 2015–2024, taken from UN Comtrade's public `previewTariffline` endpoint (US-reported national lines, summed over partners).
- Raw pulls are in `fc_tl/t_<code>_M_<year>.json`, with a summary in `fc_tl/us_tl_summary.json`.
- New data points are in `final_critic_chainsaw_datapoints.csv`.
- I did not modify any researcher file.

**Checks on the new pulls**
- The tariff-line value sums reproduce the Comtrade HS6 US import values exactly: HS 820240 was $85.8M in 2019 and $110.9M in 2023.
- The 8467.81 quantities match HS6 exactly: 1.169M in 2022 and 0.589M in 2023.
- The US export side (Schedule B) returns empty from this endpoint.
- The HTS 2022 schedules confirm the line structure:
  - **Chapter 84:** 8467.22.00.40 "Chain" (No.) has **no battery/corded sub-split**, and 8467.81.00.00 has no split.
  - **Chapter 82:** 8202.40.30 is alloy-tipped chain (No.). 8202.40.60.30 is chain "in continuous lengths" (m). 8202.40.60.60 is "Other" (No.).

## Findings

**F1 [OK] The round-1 fixes were applied, and the arithmetic reproduces.**
- **IB06:** the India weight-equivalent gives traded flows of 12.95 / 9.52 / 8.57, a mean of 10.35. Adding China 3.1, the EU 0.8, the US 0.4 and other 0.3 gives 14.95 ≈ 15.
- **IB09:** 0.5 × 12.7 + 0.5 × 5.7 = 9.2.
- **IB10:** 15 × 9 = 135, with a range of 12 × 6 = 72 to 18 × 11 = 198.
- **IB08:** a 77% value share at a 2.75× price ratio gives a 55% unit share.
- **POOL_chain:** producer exports are 13.35 + 11.57 + 2.20 + 1.93 + 1.79 + 0.34 = 31.2 kt. Then (31.2 + 10) × 0.9 / 0.245 = 151. The low end is (29.9 + 6) × 0.85 / 0.28 = 109 and the high end is (33 + 14) × 0.95 / 0.22 = 203.
- **POOL_two_stroke_oil:** 100 + 45 + 131 + 20 = 296. The range is 145–535.
- **All change percentages** check out.

**F2 [ERROR, low impact] The CARB Table C2 residential ratio should be 11.9, not 12.7.**
- The critic's stated convention is (stock per unit) ÷ (peak cohort). I applied it the same way that reproduces its own commercial 6.3 and vendor 5.1: (1 + Σ cumulative survival over ages 1–40) ÷ peak.
- Residential is then (1 + 17.27) / 1.533 = **11.9**, and electric is 8.5.
- Petrol at 50% residential = 0.5 × 11.9 + 0.5 × 5.7 = **8.8**, which still rounds to 9 years. IB09 and IB10 therefore stand.
- Corrected sensitivity for petrol:

  | Residential share | Petrol lifespan (yr) |
  |---|---|
  | 30% | 7.6 |
  | 70% | 10.0 |
  | California mix (89%) | 11.2 |

  The California-mix result sits close to the observed 10.85, which supports the peak-cohort normalisation.
- Fix the 12.7 in the text, the data points and the sensitivity table.

**F3 [NEW-DATA] US electric chainsaw imports (HTS 8467.22.00.40, units, T1).**

| Year | Imports (M units) |
|---|---|
| 2015 | 1.62 |
| 2016 | 1.99 |
| 2017 | 2.08 |
| 2018 | 2.33 |
| 2019 | 2.80 |
| 2020 | 4.08 |
| 2021 | 5.47 |
| 2022 | 3.05 |
| 2023 | 2.99 |
| 2024 | 4.09 |

- The mean for 2019–24 is **3.75M/yr**, at $55–97 per unit CIF.
- US production of electric chainsaws is negligible.
- This is **above** the Round-2 US assumption of 2.5–3M/yr. The 2018 imports of 2.33M are about twice the CARB California figure scaled by population (1.19M).
- Scaling California by population evidently understates US chainsaw ownership. This is plausible: California is less rural and less wooded per capita than the US average. Electric chain pole saws inside the HTS line could also contribute.
- **US electric stock (cohort model):** imports × CARB electric survival, plus pre-2015 cohorts, gives 27–28M. After a 15% haircut for pole saws and re-exports, that is **~23M (range 20–28)**, against the 15M assumed.
- **(a) Is ~15M US electric stock right?** It is too low.
  - Global electric stock becomes 25 (EU) + 23 (US) + 15 (rest of world) ≈ **63M**, near the top of the critic's 40–75 range.
  - **IB07** becomes EU ~4.1 + US 3.75 + rest of world 2 ≈ **10M/yr**.
- **Battery split:** no official split exists at 10 digits. IB08 remains a pure assumption.

**F4 [NEW-DATA] US petrol chainsaw imports (HTS 8467.81.00.00).**

| Year | Imports (M units) |
|---|---|
| 2015 | 0.69 |
| 2016 | 0.70 |
| 2017 | 0.73 |
| 2018 | 0.88 |
| 2019 | 0.95 |
| 2020 | 1.36 |
| 2021 | 1.43 |
| 2022 | 1.17 |
| 2023 | 0.59 |
| 2024 | 0.69 |

- **(b) Is US petrol ~1.7M/yr right?** Broadly yes.
  - The 2019–22 mean is 1.23M. Adding ~0.4M of US-made saws sold domestically (STIHL Virginia Beach) gives **~1.6M**, consistent with CARB-scaled 1.66M.
  - The 0.4M domestic term is still unsourced.
- **The 2023–24 dip is in the US-reported national data**, not a Comtrade aggregation artefact. The 2023 unit value of $272 against $150–171 before suggests partial quantity under-reporting or post-COVID destocking.
- The traded-flow base of IB06 (mean 2021–23) includes the 2021 COVID peak. This is acceptable within the 12–18 range, but should be stated.

**F5 [NEW-DATA] US saw-chain imports (HS 8202.40, 10-digit).**
- Means for 2019–24:
  - .30.00: 2.21M items.
  - .60.60: 7.10M items (2020–24), at ~$5 each.
  - .60.30 reels: 7.58M m. At 1.25 m per loop (56–72 drive links × 0.75 in), that is ≈ 6.1M loop-equivalents.
  - **Total ≈ 15.4M loop-equivalents per year** (17.0M in 2020–22).
- Switzerland is the main reel supplier (STIHL Wil → Virginia Beach).
- **(c) Chain count vs US saws.**
  - US fleet ≈ 18M petrol + 23M electric = 41M saws, so imports alone give **0.38 loops per saw-year**.
  - The global model gives 150M / 198M = 0.76 loops per saw-year in total, or about 0.63 excluding original-equipment fitment.
  - Closing the US gap needs about 10M domestically produced loops (~2.5 kt, from Oregon's Portland plant), which is inside the researcher's 2–5 kt US retention.
  - This supports POOL_chain, but it does not pin down the retention term, because Oregon's US output is still unobserved.
- **Mass check:** the Comtrade-*estimated* US tonnage (4.31 kt in 2023) ÷ 13.2M loop-equivalents = 0.33 kg per loop-equivalent. This is above 0.245 kg, consistent with bar-and-chain sets and parts in .60.60. It hints that 0.245 kg may be slightly high for pure loops, which would mean *more* loops. The weights are estimated, so I made no change.

**F6 [WEAK] The professional mix is internally inconsistent across domains.**
- IB09 assumes 50% of *sales* are professional (the commercial/vendor life of 5.7 yr).
- The 2T-oil handheld bottom-up assumes only **15%** of chainsaw sales are commercial.
- The chain and 2T-oil cross-checks both imply a low-use fleet:
  - 33M L of oil at 50:1 = 1.65 bn L of fuel = ~12 L per saw-year, or roughly 12–20 h/yr.
  - The critic's roundwood cap (~1.5 bn m³ chainsaw-cut) leaves only a few hours per year per "professional" saw.
- A 50%-professional sales share with professional hours would imply 3× the oil and more chain than estimated.
- **Fix:** state one mix. If it is residential-leaning, IB09 rises to ~10 yr and IB10 to ~150M. The current 135M is inside either range, so no change is forced, but the paper must not use 50% in one place and 15% in another without saying why. One reconciling view: developing-country farm saws are low-hour, like residential use, even if they are not "residential".

**F7 [ERROR, low] POOL_battery method text does not match its arithmetic.**
- The text cites EVTank's **2.63 bn cells (2024)**, but the 150–230M-pack range was derived from **2.10 bn cells (2023)**: 210–300 packs × 0.7–0.8.
- With 2024 cells the range becomes 184–300M, with a central ~235M; × 0.3–0.5 that is ~70–150M, with a central ~95M.
- **Fix:** either state the 2023 basis (which gives 70M) or use ~95M.
- The 0.3–0.5 "brand-match" factor is unsourced and conceptually overlaps the 0.7–0.8 "chainsaw-capable platform" filter. Any pack of a platform that has a saw can run that platform's installed saws.
- Cross-check against the saws: IB11 (revised) 31.5M × 2.5 packs per saw ≈ 79M packs attached. Supply-chain stock is 2/12 × 70 ≈ 12M.
- **The pool is dominated by the 2.5 packs-per-saw term (unsourced), not by annual production.** The paper should say so.

**F8 [OK/WEAK] POOL_two_stroke_oil.**
- The arithmetic is correct. The chainsaw subtotal of 33M L reproduces: 15M × (0.85 × 0.78 + 0.15 × 10 L) = 32.5.
- It is consistent with the critic's roundwood-based 30M L.
- The motorcycle 2T share (3–10%) and the outboard term are assumptions.
- It is correctly framed as a soft constraint with 4-stroke substitution.

**F9 [OK] POOL_chain** agrees with the fleet (F5), with China retention, and with the revenue triangulation (130–160M).
- China check: 3.1M domestic saws plus replacement for a ~18–20M fleet at 0.63 loops/yr ≈ 3–4 kt, which is inside the 3–6 kt assumed.
- A larger electric stock (63M, using lighter chain at ~0.15 kg) nudges the loop count *up*. It stays within range.

## Final values, grades and verdicts

Grades: **A** = T1/T2-anchored and triangulated; **B** = T1-anchored, but a single method or an unsourced scaling step; **C** = dominated by assumptions.

| ID | Final (Round 2) | Grade | Corrected | Verdict |
|---|---|---|---|---|
| IB06 petrol sales | 15 M/yr | B | — (note the 2021 peak year; the US check is now T1) | ACCEPT |
| IB07 electric sales | 9 M/yr | B | **10 M/yr** (range 8–12; US now T1 at 3.75M) | ACCEPT-WITH-CORRECTION |
| IB08 battery share | 0.5 | C | — (no split exists in any T1 source, now confirmed for US HTS too) | FLAG-FOR-USER |
| IB09 stock life | 9 yr (petrol), 8 (electric) | B | 9 kept (8.8). Fix residential 12.7 → 11.9; electric 8.5 → 8 is OK | ACCEPT-WITH-CORRECTION (text only) |
| IB10 petrol stock | 135 M | B | — (135; ~150 if the mix is residential-leaning, F6) | ACCEPT |
| IB11 battery stock | 27.5 M | C | **31.5 M** (63M electric × 0.5) | ACCEPT-WITH-CORRECTION + FLAG (split) |
| IB12 corded stock | 27.5 M | C | **31.5 M** | ACCEPT-WITH-CORRECTION + FLAG (split) |
| POOL_chain | 150 M loops/yr | B | — (US T1 counts consistent) | ACCEPT |
| POOL_two_stroke_oil | 300 M L/yr | C | — | FLAG-FOR-USER (scope and soft-constraint modelling decision) |
| POOL_battery | 70 M packs/yr | C | 70 on a 2023-cell basis (~95 on 2024 cells); fix the text | FLAG-FOR-USER (brand-match factor and the 2.5 packs/saw term are both unsourced) |

No value reaches grade A. The closest are POOL_chain and IB06: T1 tonnage and units, triangulated by revenue and US counts. Each still carries an unsourced conversion or retention step.

## Journal-defensibility notes
- Cite the US 10-digit data as "US Census Bureau imports by HTS statistical line, via UN Comtrade tariff-line database". Keep the raw JSON for reproducibility.
- The weakest links, in order:
  1. IB08 battery split.
  2. The 2.5 packs-per-saw assumption.
  3. The global professional/residential mix (IB09 and the 2T oil figure).
  4. The rest-of-world electric stock (15M, assumption).
  5. China's domestic petrol demand (T5).
