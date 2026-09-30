# Final-round critique: esaw_ and manualpto_

**Reviewer:** final adversarial critic, 2026-09-26.
**Inputs reviewed:**
- `esaw_*` and `manualpto_*` recommendations, the Round 2 evidence and round-1 critiques.
- The raw tariff-line JSON in `esaw_src/tl/` (all 121 files re-summed).
- `C:\Users\BursonTimothyD\Desktop\R\Woodchipping\circular_saw_blade_life_sources.md`.

**New pulls** are in `fleet/finalcritic/`:
- `tl_*.json`: US tariff-line imports via Comtrade `previewTariffline` for 8465.96.00.15/.25/.30/.40/.51, 8201.40.30/.60.10/.60.80 and 8465.91.00.64 (2019-23), plus the missing code-years 8467.22.00.20 (2021) and 8465.91.00.47, 8202.* (2023/24).
- `hs6_us_M.json`: US HS6 totals.
- `hts82.txt`: HTS 2022 Chapter 82.

**New data points** are in `final_critic_esaw_manual_datapoints.csv` (16 rows).

## 0. Validity of the tariff-line route [OK]
- Multiple records per partner are distinct entries, not duplicates. The file has no district field, but the sums reconcile.
- Suffix sums match the US HS6 unit totals exactly:
  - 846722 in 2019 and 2022.
  - 8202.20, 8202.31 and 8202.39 in 2022 (altQty).
  - 846596 in 2020-23: 292,355 / 351,674 / 309,285 / 205,870.
  - 820140 in 2020-23: 10.61 / 12.72 / 11.16 / 7.20M.
- 846591 in 2021 reconciles to within 0.3% once .64 is added.
- The 2021 files, which have many repeated rows, therefore do not double count.
- Some 2019 rows report value without quantity: 8201.40.30 has no quantities for 2019 at all, and 8202.20.00.60 in 2019 also has none.
- **Conclusion:** the route is T1 (US Census data redistributed by UN Comtrade) and can be cited as such.

## 1. Arithmetic re-computation and round-1 fixes

| Item | Check | Result |
|---|---|---|
| IB14 183M | (a) 50.5 and 63.1 × 0.27 = 13.6 / 17.0, mean 15.3; ×12×0.95 = 174. (b) mean(58.5, 63.0) = 60.75 / 0.316 = 192. Mean 183 | [OK] arithmetic. [WEAK] (b) divides by a share whose denominator is the (a) flow (4.8/15.3), so (b) = 15.3 × 60.75/4.8. That is the same global flow times an implied 12.7-yr US stock/flow ratio. It repeats the round-1 F4 error (one method with two factors), not a triangulation. [NEW-DATA] 2021 circular = 7.40M (missing in R2). The 2019-24 mean is 5.51M, the US flow stock is 62.8M, (b) is 199M and the mean is 187M (+2%). No change needed. |
| NEW_sales_circ 15.3 | as above | [OK] |
| IB15 60M | (1.837+2.149+2.556+1.784)/4 = 2.08; ×12×0.95 = 23.7; /0.465 = 51.0, /0.34 = 69.8 | [OK] arithmetic. [WEAK] It uses only the 2019-22 DIY-boom peak: 2023 = 1.195M [NEW-DATA] and 2024 = 1.300M. The 2019-24 mean of 1.80M gives 20.5M US and 44-60M global. The miter/table cross-check (1.80/0.87 × 25.5) also gives 52M. **Correct to 52M.** |
| IB16 25.5M | 10.04/0.465 = 21.6; 10.04/0.34 = 29.5; midpoint 25.6 | [OK]. Round-1 F4 was applied (one method, range). Current value corrected to 30.78. |
| SP1 0.18 | 1.46 / (5.35+1.40+1.46) = 0.178 | [OK] |
| IB17 8M | 6.8 × 0.075 × 15 = 7.65 | [OK] arithmetic. **[ERROR] in the supporting claim:** R2 says ".64 + .68 total only about 4-10k/yr" and that hobby bandsaws enter under .78. But **.64 was never pulled** (no `s_8465910064_*` file; `build_r2.py` prints an empty series). [NEW-DATA]: .64 "band saws < $1,000" = 129.7k / 172.9k / 163.4k / 123.2k / 82.8k (2019-23) at $108-146 (China) and $464-543 (Taiwan). The US route gives 0.151M/yr × 15 × 0.95 = 2.15M US, which divided by 0.34-0.465 is 4.6-6.3M global. The mean with 7.7 is 6.6M. **Correct to 7M (range 5-10M).** Drop the "16-22M if all .78 were bandsaws" upper bound, because .78 is not bandsaws. |
| SP2 0.4 | | [NEW-DATA] Band saws ≥ $1000 (.68, 2-6k) plus used band saws (.12, 5.5-9.8k) are about 7% of US band-saw import units. Allowing about 2× longer industrial life gives a stock share of about 0.1-0.15. 0.4 has no support. **FLAG; suggest 0.12 (0.05-0.4).** |
| Circular blade pools 47/16/7 | 23.13/0.33 = 70.1; 183/268.5 × 70 = 47.7, 60/268.5 × 70 = 15.6, 25.5/268.5 × 70 = 6.6 | [OK] arithmetic (47.7 would round to 48). **[ERROR] in population:** see §3. |
| Bandsaw blade pool 63M | (16.13+23.09+23.03)/3 = 20.75; /0.33 = 62.9 | [OK] arithmetic. **[ERROR] in population:** see §3. |
| IB18/IB19 290/160 | 2.1e9/4.7 × 0.4647 = 205.6M; + 31.1 urban + ~45 high-income = 282M households; ×1.5 = 0.42B. Trade: f = (1.07−0.705)/(1.07−0.51) = 0.652; China 49.6 × 0.35 = 17.4M plus the rest 9.7-17 gives 31-33M/yr; ×14 = 0.43-0.46B. 0.45 × 1142/1770 = 290; × 628/1770 = 160 | [OK]. Round-1 fixes applied: Stoner et al. replaces SOFO; there is now a two-method bracket; machete years fixed. |
| IB21 11M | Survivors reproduced: 7.52-7.96M (L = 7.6), 9.99-10.06M (12), 10.86-11.02M (14.3). 10.0 × 1.2 × 0.9 = 10.8 | [OK] arithmetic. **[ERROR, material] [NEW-DATA]:** HS 846596 is not just log splitters. See §2. |
| IB20 small 0.3M / large 0.5M | Large: 12,454 × 1.68 + 62,521 × 1.63 = 20.9k + 101.9k = 122.8k; /0.25 = 0.49M. Small: 0.13/0.25 = 0.52, shaded to 0.3 | [OK] arithmetic for large. Small is contradicted by new T1 data (§2). |

### US-to-global scaling factors
Every one of these is either derived from T1 data or unsourced; none is independently sourced.

- **0.316 (circular):** US apparent consumption ÷ global flow, where the global flow includes the LeadLeo T5 China-domestic uplift.
- **0.34 / 0.465 (846591):** Comtrade T1, computed. Applying the all-sawing-machine share to table and mitre saws is an assumption.
- **0.33 (blades):** borrowed from the saw-fleet shares, so it is an **unsourced step**. It assumes blades per saw are the same in the US as elsewhere and ignores US blade production and exports.
- **0.25 (chippers):** US GDP share. World Bank was not re-opened, and GDP is a weak proxy for high-income consumer garden equipment.

Any value relying on these can grade no better than B.

## 2. New data: splitters, axes, chippers [NEW-DATA]

**Log splitters.**
- HTS 8465.96.00.15: 166k / 215k / 226k / 237k / 181k units (2019-23), mean **0.205M/yr** at $400-603.
- 99% come from China.
- The same heading carries **.25 "Chippers"** (29-70k/yr) and .40 "Other woodworking" (8-56k/yr). Log splitters are therefore only **0.758** of US HS 846596 units (annual range 0.64-0.88).
- The round-1 critic's claim, from unit mass, that contamination is small is refuted for chippers: both are 90-100 kg class machines.
- Applying 0.758 to China-dominated world exports:
  - **IB21 = 10.0 × 0.758 × 1.2 × 0.9 = 8.2M (range ~5-12M).**
  - **IB21 annual flow = 1.15 × 0.758 = 0.87M/yr.**
- The current 9.43M lies within the range.
- US check: the US takes about 25% of world log-splitter trade (0.205 / (1.067 × 0.758)).

**Chippers (IB20).**
- HTS 8465.96.00.25: mean **38.9k/yr** US imports. 91-97% are Chinese at $285-476 each, which is the portable/small class matching P5's 363.5 kg/h.
- US stock is 38.9k × 5-9 yr × 0.95 = 0.18-0.33M, before any US domestic small-chipper output. That is **1.4-2.5× manualpto's whole US small-class estimate** of 0.13M, which rested on a 2-household CARB split.
- Global: 0.46-1.3M, central **0.8M**. manualpto's 0.3M (−68%) is not supported; the current 0.93M is inside the range.
- The class decision stays with the user. The IB20 life should then be about 9 yr (small), not the unchanged 15.

**Axes and machetes (HS 820140 split).**
- US imports 2020-23: machetes (.30) 2.2-3.3M; axes and adzes (.60.10) 3.0-6.4M, mean 4.71M (2019-23); other hewing tools and parts (.60.80) 1.5-3.5M.
- In the US mix, machetes are 21-30% and axes 41-51%.
- The US is not a machete market, so this does not measure China's export mix directly. Unit values do bound it:
  - US-bound Chinese axes cost $5-6, and machetes $3.5-4.
  - China's world average is $2.14.
  - So axes are at most about 39% of China's export units. This **supports** manualpto's f ≈ 0.65 (35% axes) as roughly central to upper.
- A side result: US axe stock ≈ 4.71 × 14 × 0.95 ≈ 63M. That alone exceeds half of the household route's allowance for all high-income households (45-90M), so the high-income term is low. Correcting it raises the combined central by only about 5% (to about 0.47B). No change is recommended for a non-binding item.

## 3. Blade pools

**Circular blades: [ERROR, material] the .70 line contains non-blade "parts" units.**
- The line choice itself is right. Carbide-tipped circular blades classify under 8202.39.00.70, and the model's 180/240 h life (Kminiak et al. 2015, carbide-tipped, including resharpening) refers to that population.
- But 8202.39 reads "Other, **including parts**". Partner unit values show:
  - **Canada:** 7.1-9.2M units/yr at $0.60-0.85.
  - **Luxembourg:** 2.2-3.6M at $0.27-0.33. Luxembourg is the home of a carbide-tip maker, so these are almost certainly carbide tips or parts, not blades.
- A carbide-tipped saw blade does not import at $0.30-0.85. Dropping partners below $2/unit leaves 12.65 / 11.56 / 13.67 / 10.34M (2019-22), mean **12.06M**. The main remaining suppliers are China at $4.9-5.8, Vietnam and Thailand at about $7, and Korea and Japan at $13-50.
- Global: 12.06 / 0.33 = **36.5M/yr (30-40M)**. Split by fleet:
  - Skillsaw **25M**
  - Dropsaw **8M**
  - Tablesaw **3.5M**
- If the IB15 correction (52M) is used, the split is 26 / 7.4 / 3.6M, which is immaterial.
- Sanity check: 36.5M × about 200 h / 260M saws ≈ 28 h of cutting per saw per year. That is plausible for mostly-consumer use.
- The fleet-proportional split and the 0.33 share remain assumptions (grade C).

**Bandsaw blades: [ERROR, material] a wood share is needed, and unit values give one.**
- There is no sourced wood/food split of 8202.20.00.60.
- But **Mexico and Brazil are 76-90% of units, at $0.67-1.62 per blade**. No woodworking band blade imports at about $1; this is the price class of food and meat blades.
- The remaining partners (Sweden $2.2-3.9, the UK $3-6, Germany $10-17, China $3.4-3.9) supply 3.93 / 3.91 / 5.38 / 2.29 / 4.64M (2020-24), mean **4.03M**. Divided by 0.33, that is **12.2M/yr**.
- This almost exactly recovers the current 13.38M.
- A bottom-up check agrees: US hobby bandsaw stock of about 2.2M (from the .64 data) at 1-2 blades/yr is 2-4M/yr.
- **Correct 63M to about 13M, and keep the current 13.38M** with this derivation. The 63M becomes an upper bound. Grade C: the unit-value exclusion is an inference, not a published split.

## 4. Grades and verdicts

Grades: A = T1/T2 anchored and triangulated; B = T1 anchored but a single method or an unsourced scaling step; C = dominated by assumptions.

| ID | R2 final value | Grade | Verdict | Corrected value / note |
|---|---|---|---|---|
| IB14 circular saw | 183M | B | ACCEPT | 187M with 2021 filled (+2%, not worth changing). Describe it as one global flow × two stock/flow factors, not two methods. |
| NEW_sales_circ | 15.3M/yr | B | ACCEPT | Depends on T5 China-domestic uplift. |
| NEW_life_circ | 12 yr | C | ACCEPT | CPSC assertion, no method. |
| IB15 mitre saw | 60M | B | ACCEPT-WITH-CORRECTION | **52M** (44-70M). Use the 2019-24 mean of 1.80M/yr, not the 2019-22 peak. |
| IB16 table saw | 25.5M | B | ACCEPT | 21.6-29.5M range. |
| NEW_life_tablesaw | 12 yr | B | ACCEPT | |
| SP1 | 0.18 | B | ACCEPT | |
| IB17 bandsaw | 8M | B | ACCEPT-WITH-CORRECTION | **7M** (5-10M). Add the .64 series and delete the ".78 = bandsaws" claim. |
| NEW_life_band | 15 yr | C | ACCEPT | |
| SP2 | 0.4 | C | FLAG-FOR-USER | Data suggest **0.12** (0.05-0.4). |
| IB13 | deprecate | n/a | ACCEPT | |
| POOL_blade_skillsaw | 47M/yr | C | ACCEPT-WITH-CORRECTION | **25M/yr** |
| POOL_blade_dropsaw | 16M/yr | C | ACCEPT-WITH-CORRECTION | **8M/yr** |
| POOL_blade_tablesaw | 7M/yr | C | ACCEPT-WITH-CORRECTION | **3.5M/yr**. Global carbide flow 36.5M (30-40M). |
| POOL_blade_bandsaw | 63M/yr | C | ACCEPT-WITH-CORRECTION | **13M/yr** (keep the current 13.38M; range 12-63M). Flag the unit-value inference. |
| IB18 axes | 290M | C | ACCEPT | Non-binding. The range of 160-550M stands. The US 8201.40.60.10 data support the machete correction. |
| IB19 hatchets | 160M | C | ACCEPT | Non-binding. |
| SP3 | 0.75 | C | FLAG-FOR-USER | No data. |
| Axe life | 14 yr | C | ACCEPT | Unsourced. Affects only the trade cross-check. |
| IB21 splitters | 11M | B | ACCEPT-WITH-CORRECTION | **8.2M** (5-12M), applying the T1 log-splitter share of 0.758 of HS 846596. The current 9.43M is also defensible inside this range. |
| IB21 annual | 1.15M/yr | B | ACCEPT-WITH-CORRECTION | **0.87M/yr** |
| IB21 life | 12 yr | B | ACCEPT | T1 bracket 7.6-14.3 yr. |
| IB20 small chippers (P5 class) | 0.3M | C | FLAG-FOR-USER | New T1 US import data give **0.8M** (0.46-1.3M). Keep the current 0.93M or use 0.8M; not 0.3M. |
| IB20_large | 0.5M | C | ACCEPT (as the alternative only) | Graph-read growth index and GDP scaling. Never pair it with 363.5 kg/h. |
| IB20 life | 15 yr | C | ACCEPT-WITH-CORRECTION | **~9 yr** if P5 stays small-class (manualpto's own note). |
| POOL_knives_woodchipper | 2 | C | ACCEPT | |

No value reaches grade A. Nothing has two genuinely independent T1 routes without an unsourced scaling step.

## 5. Residual items for the paper
- Cite the tariff-line data as "US Census Bureau import statistics (HTS 10-digit), retrieved via UN Comtrade tariff-line API". Put the suffix-to-HS6 reconciliation in the supplementary material.
- State these as assumptions:
  - The 0.33 US share applied to blades.
  - The GDP share for chippers.
  - The unit-value exclusion used for both blade pools.
- The CPSC 2003 12/15-yr lives have no published method (round-1 F2 still stands).
