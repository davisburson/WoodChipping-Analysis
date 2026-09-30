# Round 3 critique: 2T oil (annual + owner-held stock) and POOL_chain

Scope: the Round 3 section of `chainparts_evidence.md`, the Round 3 rows in `chainparts_datapoints.csv`, and `chainparts_recommendations.csv`. I re-read the local primary files (EPA NR-006e, CARB SORE2020 tech doc, ICCT 2011, the Comtrade JSON) and re-queried the US Census International Trade API. The key was held in a shell variable only and appears in no file. New datapoints are in `round3_critic_oil_chain_datapoints.csv`.

---

## A. Owner-held 2T oil stock (researcher: 115 M L one-time, range 50-270)

### A1. The handheld/lawn fleet of 410 M: the chainsaw part is consistent, the "other" part is too high [ERROR, moderate]
- **Chainsaw part (159 M).** Taken from chainsaw team IB10. Out of scope here, but see the caveat in A1d.
- **Other 2-stroke lawn/garden (~250 M = ~28 M/yr sales × ~9 yr).** The sales basis checks out. Comtrade CN HS 846789 exports for 2023 are **13,671,742 units** (USD 664 M, 91.6 kt, about 6.7 kg/unit), per `chainparts_ct_846789_X_2023_sel.json`. The **9-year stock/sales ratio is not supported** by the T1 source the researcher cites.
  - CARB SORE2020 Table 7 (2018 gasoline population) and Table 9 (2018 new gasoline sales) give:
    - trimmers/edgers/brushcutters: 2,751,448 / 432,000 = **6.4 yr**
    - leaf blowers/vacuums: 1,446,774 / 249,000 = **5.8 yr**
  - The "residential 12.7 / professional 5.7" figures quoted in the notes could not be found in the tech doc.
  - Using ~6.1-7 yr: 28 M/yr × 6.1-7 yr ≈ **170-195 M**, not 250 M.
- **Ratio cross-checks (T1).**
  - California 2018: gasoline trimmers + blowers per gasoline chainsaw = (2.75 + 1.45) / 2.18 = **1.9**.
  - US NONROAD 1996 base year (NR-006e): 2-stroke trimmers 15.40 M + blowers 7.60 M against 2-stroke chainsaws 5.90 M gives **3.9**.
  - The researcher's world ratio of 250/159 = 1.6 is already lower than either US figure. That is defensible, because the world market is more chainsaw-heavy (for China's exports the sales ratio is 13.7/10.7 = 1.3). But it gives no support for pushing the "other" stock *up* with a 9-yr life.
- **A1d. Caveat on 10.6 yr for chainsaws (chainsaw-team scope, not re-graded here).** CARB Table 9 has a single chainsaw sales line of 201,000.
  - Dividing the L&G population only (1,417,055) by that gives 7.1 yr.
  - Dividing L&G + "Preempt" (2,180,084) gives 10.8 yr.
  - 10.6 yr is correct only if the 201k sales figure covers preempt (farm/construction) saws as well. The chainsaw critic should confirm this.
- **Corrected fleet:** 159 + ~180 = **~340 M (285-420)**.

### A2. Premix in tanks and jerry cans (explicit user request) [OK, with caveat]
Both are counted inside the 0.18 L/unit figure:
- a 5 L can at 50:1 holds 0.1 L of oil;
- a tool tank holds about 0.01 L.

Two caveats:
- In much of Asia, Africa and Latin America, brushcutters and chainsaws run at 25:1 or richer. That doubles the oil held in cans there.
- Most owners store tools with the tank empty or near-empty.

The two effects roughly offset each other, so no change. The researcher should state the premix contribution explicitly (about 0.03-0.05 L of the 0.18) so the user can see it was included.

### A3. 0.18 L per unit [WEAK but reasonable; keep]
- **Bottom-up for a US/EU household:** a part-used bottle (typical 0.2-0.5 L, from 2.6 oz/77 mL single-mix packs up to 1 L), plus a 1-5 L premix can (0.02-0.1 L), shared across ~2 units. That gives ~0.12-0.3 L/unit.
- **Developing-world smallholders:** they often buy 40-100 mL sachets or pre-mixed fuel, so ~0.05-0.1 L/unit.
- **Commercial crews:** 1-5 L/unit.
- **Weighted:** 0.18 (0.1-0.35) sits well inside this envelope.
- **Internal check:** handheld owner stock (~60-74 M L) against handheld consumption (131 M L/yr) is ~5-7 months of use. That is plausible because a residential chainsaw burns only ~1 L of oil over its whole NONROAD life (NR-005d).
- It remains T6 judgement: no survey exists. Grade C.

### A4. 2-stroke motorcycle/scooter/3-wheeler fleet of ~20 M [WEAK — circular; no better count found]
The fleet is derived as 100 M L/yr ÷ 5 L/bike-yr, and the 100 M L itself is Kline total motorcycle oil × an *assumed* 3-10% 2T share. The stock term is therefore just about 20% of an assumed flow.

I searched for SIAM/AISI/ICCT fleet splits and found no direct global count, but the evidence found is consistent with a residual fleet in the low tens of millions:
- **ICCT (2011) p.6** (local `chainparts_icct_2011.txt`): 2T "phased out of motorcycles in several countries (e.g. India, Japan, China), but are still offered in mopeds, small scooters, some motorcycles and three-wheelers" [OK, read_primary].
- **Hanoi 2008 fleet survey:** 99% four-stroke (Oanh et al. 2012, *Atmos. Environ.*; abstract via search).
- **Bangkok 2000:** ~80% of the 0.8 M in-use fleet was 2T, but 70% of new sales were already 4T (World Bank/ESMAP Report 275/03; search summary). Twenty-five years of turnover leaves little of that fleet.
- **Europe:** ACEM reports >39 M motorcycles and scooters in circulation (2024). 50 cc 2T mopeds were the largest legacy pocket until Euro 4/5, but no 2T split was found.
- **US off-road motorcycles:** 0.80 M 2T in 1998 (NR-006e).

**Verdict:** keep 20 (6-50), grade C. State plainly that the fleet is not counted, and cite ICCT 2011 and Oanh 2012 as evidence that it is residual.

### A5. Outboards (~5.5 M 2T units, 11 M L) — too low [ERROR, small; NEW-DATA]
- **NONROAD NR-006e (T1):** the 1998 US 2-stroke outboard population, summed across all 11 HP bins, is **8.92 M**. There were also **1.21 M** 2T personal watercraft.
- **US today.** The researcher's figure is 2.0-2.6 M. Allowing for the post-2006 4T transition but ~20-yr engine lives and DFI 2Ts (E-TEC, Optimax) still sold, **3-4.5 M** is more defensible.
- **Rest of world.** 2T outboards still dominate artisanal fisheries (Yamaha Enduro-type engines; FAO 3.3 M motorised fishing vessels). Add Europe, Australia and Japan recreational boats, and the non-US fleet is at least as large as the US one.
- **Corrected:** ~9 M units (6-14) × 2 L = **~18 M L (8-40)**.

### A6. Snowmobiles / other recreational / small omissions [OK]
- NR-006e gives 1.57 M 2T snowmobiles in the US in 1999, consistent with ISMA's current 1.3 M US registrations. **6 M L: OK.**
- Other recreational at 4 M L: OK.
- **Omitted:** 2T snowblowers (NR-006e US 1998: 2.72 M), small pumps and generator sets (0.46 M), and Asian knapsack sprayers/mist-blowers. Together these add perhaps **~1-2 M L**.

### A7. Recompute [ACCEPT-WITH-CORRECTION]

| Holder | Researcher (M L) | Critic (M L) | Basis |
|---|---|---|---|
| Handheld / lawn | 74 | **61** (30-140) | 340 M × 0.18 L |
| Motorcycles / scooters / 3-wheelers | 20 | 20 (6-50) | unchanged; circular |
| Outboards | 11 | **18** (8-40) | ~9 M 2T units × 2 L (NONROAD anchor) |
| Snowmobiles | 6 | 6 (3-11) | unchanged |
| Other recreational | 4 | 4 (2-10) | unchanged |
| Snowblowers / pumps / sprayers | 0 | **1** (0.5-3) | NR-006e populations |
| **Total** | **115** | **110 (50-255)** | |

- The headline is essentially unchanged (−4%): the handheld cut is offset by the outboard increase. The component figures should still be corrected so each rests on its T1 anchor.
- Per installed petrol chainsaw: 110 / 159 = **0.69 L**.
- Total accessible 2T oil at T0: 110 + 50 (supply chain) ≈ **160 M L**.
- **Workbook placement.** Agree with the researcher: make it a new one-time "owner-held stock" input, not spares-per-chainsaw.

## B. Annual 2T oil production (300 M L/yr) [OK as restatement]
- Segment arithmetic checks: 100 + 45 + 33 + 35 + 51 + 12 + 20 = 296 → 300.
- The lawn/garden split is a presentational change, not a new estimate.
- Blowers (51) exceeding chainsaws (33) comes from the 30% commercial share × 26.8 L lifetime oil per commercial blower (NR-005d 609.7 h). That is sensitive to the assumed commercial share, but the direction is plausible (US landscaping).
- No change. Grade C (driven by the assumed motorcycle 2T share).

## C. POOL_chain (145 M loops/yr)

### C1. Census API sample verification [OK]
Re-queried on 2026-09-26. Every value matched the researcher's rows exactly:
- **8202.40.6030 imports, 2023:** USD 72,054,505; 7,952,562 m; vessel 2,132,499 kg; air 2,924 kg.
- **Switzerland, 2023:** 7,083,329 m; USD 67,657,657; vessel 1,807,942 kg → 0.255 kg/m.
- **8202.40.6060, 2023:** 4,895,022 items; USD 25,435,068.
- **8202.40.3000, 2023:** 1,948,501 items; USD 11,746,394.
- **2024 reel total:** 5,962,077 m.
- **8202.40.0000 exports:**
  - DF=1: 3,148,701 items (2023) and 4,526,147 items (2022).
  - DF=2: 580,653 items (2023).
  - All exports 2023: 3,729,354 items; vessel + air weight 1.903 M kg.

### C2. Export-mass floor understated [WEAK, minor]
Land exports carry no vessel or air weight: Canada 448,777 items and Mexico 48,512 items (2023). The weighed items are therefore ~3.23 M at ~0.59 kg each, and total export mass is **~2.2 kt**, not 1.9 kt. The "matches Comtrade 1,881 t" point confirms only that Comtrade reuses the same vessel + air weights. The floor on US production is marginally higher; the world total is unaffected (US retention was entered separately as 2-5 kt).

### C3. 0.255 kg/m is gross shipping weight [WEAK — the conclusion survives]
Census defines shipping weight as "gross weight... including... wrappings, crates, boxes" (census.gov/foreign-trade/reference/definitions). The Swiss 0.255 kg/m therefore includes reel spools and cartons.
- **Net chain:** ~0.22-0.24 kg/m.
- **Loop length:** 2 × DL × pitch, i.e. 50 DL 3/8LP ≈ 0.95 m, 56 DL 3/8 ≈ 1.07 m, 72 DL 3/8 ≈ 1.37 m, giving a world mean of ~1.05-1.15 m.
- **Net per loop:** ~0.23-0.28 kg, so the 0.255 kg/loop central value is still inside the evidence.

The move from 0.245 to 0.255 is a −4% change (about −6 M loops) and is not strictly compelled by a gross-weight datum. Either value is acceptable. Note the gross/net issue in the evidence.

### C4. Arithmetic and consistency [OK]
- (31.2 + 10) × 0.90 / 0.255 = 145.4 ✓.
- US apparent consumption: 21-33 M loops = 14.5-22.8% of world ✓. That fits the US share of the world saw fleet (18 M petrol + ~25 M electric out of ~224 M ≈ 19%).
- Implied world rate: ~0.65 loops per installed saw per year, a plausible residential/pro blend.
- Note that US reel imports fell 25% in 2024 (5.96 M m) and further in Jan-Aug 2025. This looks like a US-specific trade/tariff effect, not a world production signal, but it deserves a one-line note.

---

## Final table

| Item | Researcher | Grade | Verdict |
|---|---|---|---|
| POOL_chain annual production | 145 M loops/yr (110-200) | **B** | **ACCEPT.** Census values verified exactly. Note that 0.255 kg/m is gross shipping weight and that the US export floor is ~2.2 kt. |
| POOL_two_stroke_oil annual production | 300 M L/yr (145-535) | **C** | **ACCEPT.** Segment restatement is arithmetically correct. |
| Petrol handheld/lawn 2T fleet (input to owner stock) | 410 M | **C** | **ACCEPT-WITH-CORRECTION: ~340 M (285-420).** CARB SORE2020 stock/sales for trimmers and blowers is ~6 yr, not 9. |
| POOL_two_stroke_oil_ownerstock | 115 M L (50-270) | **C** | **ACCEPT-WITH-CORRECTION: 110 M L (50-255)**, i.e. 0.69 L per installed petrol chainsaw. Components: handheld 61, outboard 18 (NONROAD 8.92 M US 2T outboards in 1998), misc +1. Flag that the motorcycle fleet is circular/uncounted and that per-unit holdings are T6. |
