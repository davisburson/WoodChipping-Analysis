# Round 3 critique: chipper power-equivalents (IB20) and chainsaw pro/homeowner mix (IB09, IB10)

**Scope.** This reviews the Round 3 sections of `manualpto_evidence.md` and `chainsaw_evidence.md`, the new rows in the two datapoint CSVs, and the recommendations CSVs.

**Files used:**
- `nr006e.txt`
- `growth2018.pdf` (EPA-420-R-18-010). I extracted the Fig. 4.4 image and read it.
- `chippers_paper.txt`
- `final_critique_chainsaw.md`
- The FAOSTAT Forestry bulk file, `Forestry_E_All_Data_(Normalized).csv`, downloaded to `r3c/`.

New data points are in `round3_critic_chipper_mix_datapoints.csv`.

---

## (a) Chippers: global fleet in equivalent 300 kW units

### Verification of the researcher's inputs

**[OK] NR-006e populations and bin HPavg values reproduce exactly.**
- Appendix A, "Base Year U.S. Population Estimates in Final NONROAD2008a", p.A6–A7:
  - SCC 2265004066: 34 / 1,678 / 6,916 / 13,034 (<25 hp); 984 / 4,199 / 39 (25–100 hp); 1,005 (≥100 hp).
  - Diesel 2270004066: 11 / 178 / 1,891 / 7,053 / 31,166 / 9,868 / 5,958 / 5,053 / 1,144 / 187 / 23.
- I recomputed with ×1.68 for SI and ×1.63 for diesel:
  - B = 36,392 units, 13.2 kW mean
  - C = 83,233 units, 55.0 kW
  - D = 39,617 units, 186.7 kW
  - US equivalent at 300 kW = 41.5k
  - World = **207.3k** (0.98M units)
- All figures match.
- **Caveat:** these are **base-year populations** (gasoline 1998, diesel 2000), not 2020. The researcher did grow them to 2020; the evidence text should say "1998/2000 base".

**[OK] Growth index.**
- EPA-420-R-18-010 Fig. 4.4 is the commercial lawn and garden index, 1998 = 1.0, driven by the count of NAICS 561730 landscaping establishments (Table 3.5).
- The national average reads about 1.68–1.70 at 2020 and about 1.03–1.04 at 2000, so ×1.63 from the 2000 diesel base is right.
- This is read off a chart, so it carries ±0.03.

**[WEAK] LPG rows.**
- The 2267004066 populations are identical to gasoline, bin by bin. The HPmax column is also scrambled in the text extraction ("25 75", "75 3", "100 11").
- Commercial LPG chippers are essentially non-existent in practice, so keeping ×2 is not conservative.
- Dropping the duplicate lowers world equivalents from 207k to **200k (-3.7%)**. Immaterial, but the central case should use ×1.

**[OK] US to world scaling factors.** I checked them against FAOSTAT 2020:
- **GDP:** US $21.1T of world $84.9T gives 0.248, so ×4.0 is correct.
- **Industrial roundwood:** US 368.7M m³ of world 1,983.2M m³ gives 0.186, so ×5.4. The researcher's ×5.5 is fine.
- **[NEW-DATA] Wood chips and particles (FAOSTAT item "Wood chips and particles", Production):**
  - World: 269.6M m³ (2020), 273.2M (2022), 246.1M (2023)
  - US: 44.3M, 52.0M and 33.3M in the same years
  - US share: 16.4% / 19.0% / 13.5%, i.e. **×6.1 / ×5.3 / ×7.4** (mean about ×6.1)
- This is the most on-topic scaling for class D (chip-producing machinery). It supports ×5.5 and suggests it is slightly low. Using ×6.1 for D gives 222k.
- For classes B and C (arborist and tree care), a GDP share at market exchange rates is the right proxy: the equipment is concentrated in high-income countries. PPP GDP would overstate it.
- **Verdict on scaling:** defensible. Replace the "roundwood share" label for class D with the FAOSTAT chip-production share (×6, range 5.3–7.4). Keep ×4 for B and C.

**[WEAK] Residential ×3 and ~95k units.** This is unsourced, but it only adds 1.4k US / 4.3k world equivalents (about 2%), so it doesn't matter.

### The main problem: the SCC is "Chippers/**Grinders**", and the large bins are dominated by grinders and stump grinders

**[ERROR, material] The large-class machines are not all chippers.**
- NR-006e Appendix B maps SCC 22xx004065/66 to PSR code **26 "Chippers/ Grinders"** (text line ~3598).
- The diesel bins at ≥300 hp (HPavg 434, 703, 948 and 1,095 hp) hold 6,407 base units, or about 10.4k in 2020. They supply **30% of all US equivalent capacity** (13.0k of 41.5k).
- Few arborist or whole-tree *chippers* exceed 400 hp. This power range is where **horizontal and tub grinders** sit (Vermeer HG/TG, Morbark tub grinders, Peterson). These are hammermills: they make hog fuel or mulch, not gasifier-grade chunks.
- In the 25–100 hp class, *stump grinders* are common: a tree-care crew typically runs one stump grinder alongside each chipper. A stump grinder cannot process logs at all.
- The researcher's low case removes only 30% of units, and the central case removes nothing. No source splits this SCC, so the fraction is a judgement either way, but a 0% central case is not defensible.

### Capacity-based cross-check (new, as requested)

**Per-unit output of the reference machines.**
- Spinelli & Magagnotti 2014, Table 2: annual output of 107,381 / 121,460 / 28,249 / 43,173 / 56,815 / 18,345 m³ loose.
- The mean is **62.6k m³ loose per 300 kW unit per year**, over about 1,200 chipping hours.
- Converting at 0.37 m³ solid per m³ loose (conventional 2.5–2.8 loose:solid; this is an assumption, not verified this session) gives **≈23k m³ solid per equivalent unit per year**.

**[NEW-DATA] World chip volumes.**
- FAOSTAT world "wood chips and particles" is 270M m³ solid (2020).
- "Wood residues" add 236M m³, but they are mill residues and are not chipped by mobile machines.
- Most FAO chips are mill chips from **stationary** pulp-mill and sawmill chippers.

**What the check shows.**
- Suppose the whole 270M m³ were made by mobile 300 kW-equivalent units at the paper's utilisation. That needs only **~11.6k equivalent units**. Adding 100–200M m³ of unrecorded forest and arborist energy chips raises it to about 16–20k.
- Run the other way, the population-based 207k equivalents at the paper's utilisation would chip about 4.8bn m³ solid a year. That is 2.4× the world's entire industrial roundwood harvest.
- Even at NONROAD's own activity (465 h/yr × LF 0.43, about 200 full-load h/yr, one sixth of the paper's figure), class D alone (136k equivalents) would make about 520M m³. That equals all FAO chips plus all residues, most of which do not come from mobile machines.

**Interpretation.**
- The two methods measure different things. Population measures stock, including idle and low-use machines, which is what the model wants. Capacity measures utilised output.
- Arborist brush chips (mulch) are not in FAOSTAT, so the check is not a hard bound for classes B and C.
- For class D, though, the gap is too large to be explained by idle capacity alone. It corroborates the grinder/stump-grinder contamination above, and the population-based number should be treated as an **upper bound**.
- The capacity method gives a **floor of about 12–20k equivalent units** actually needed for today's observed chip output.

### Excluded machine types

**[OK / WEAK] PTO tractor chippers.**
- They are material in the Alps, Italy and Central Europe; two of the paper's six units are PTO.
- No census exists. As an order of magnitude, 20–50k European PTO chippers averaging about 100 kW would add about 7–17k equivalents, or **+3–8%**.
- They also need a tractor, which draws on the same post-catastrophe fuel.
- Excluding them is acceptable if the paper states it as an understatement of a few percent.

**[OK] Stationary mill chippers.**
- These machines make most of the world's 270M m³ of chips, but they are few, run at 4–6k h/yr, and are huge (1–2 MW).
- At 50–100k m³ solid per machine per year, roughly 2–5k machines would give about 2–13k equivalents, **under 7%** in kW terms.
- They are fixed at mills and mostly electric-driven, so exclusion is correct for a portable-tool model. Say so explicitly.

### Recomputed equivalent units at 300 kW

| Case | World equivalents at 300 kW |
|---|---|
| Researcher central (LPG ×2, D ×5.5, no grinder removal) | 207k |
| LPG ×1, D ×6.1 (FAO chip share) | 214k |
| **LPG ×1, D ×6.1, remove 40% of C and D as stump/horizontal/tub grinders (judgement; range 20–60%)** | **≈ 0.13M** (range 0.08–0.19M) |
| Floor: FAO chips ÷ paper per-unit output | 0.012–0.02M (utilised, not stock) |

- Recommended **IB20_equiv300 = 0.13M** (range 0.06–0.22M).
- At the 204.4 kW basis: ×1.468, giving **0.19M** (0.09–0.32M).
- The kW-weighted life of 25 yr (IB20_equiv_life) and the ~8k/yr replacement estimate also shift. Removing grinders cuts some of the longest-lived large diesels, so a life of about 20–25 yr gives ~5–6k equivalents per year. Grade C.

---

## (b) Chainsaw professional/homeowner mix: IB09 and IB10

**[ERROR, carried over] The residential ratio is 11.9, not 12.7.**
- The final critic established residential = (1 + 17.27) / 1.533 = **11.9** (`final_critique_chainsaw.md` F2), and electric = **8.5**.
- Round 3 still uses 12.7 everywhere: the formula, the sensitivity table, and the stock-to-sales conversions. It also uses electric 8.3.

**The seven data points, re-converted with 11.9:**

1. **[OK]** NR-006A Table 2: 25% of sales, 6.5% of population. This reached the researcher only through a summarising fetch (`read_secondary`). It is a US figure from 1998 and CARB-derived, so it is not fully independent of point 2. **0.25.**
2. **[OK, corrected]** CARB SRIA, 10.9% professional share of stock:
   - (0.109/5.7) / (0.109/5.7 + 0.891/11.9) = **0.20** (was 0.21).
3. **[WEAK] Chain-demand constraint.**
   - The stock-share arithmetic is right: f = 31/290 = 0.107 at EPA hours of 13/303.
   - Converted to a sales share with 11.9, that gives **0.20 to 0.50**.
   - Circularity: it divides by a 198M stock that itself depends on p, and it rests on an unverified loop count and chain life.
   - It carries a single weight at most, and its midpoint should not drive the result.
4. **[WEAK] Forestry workforce (Lippe et al. 2021).**
   - The 8.05M forestry-and-logging figure was only `abstract_only`, and I could not open the paper either (403).
   - The search snippet says "at least two-thirds" of forestry-and-logging employment is informal. The researcher should confirm whether 8.05M includes those informal workers.
   - "1 saw per worker" is generous: planting, nursery and mechanised-harvesting staff don't run saws.
   - A stock share of 10–15% converts to **0.19–0.27** with 11.9 (was 0.20–0.28).
5. **[OK]** Export unit values, ≥0.15 as a floor. The caveat that price grade does not equal use is correctly stated.
6. **[ERROR, minor] Husqvarna dealer channel.**
   - Unit share = (0.4/r) / (0.4/r + 0.6):
     - at a price ratio r of 3, 0.18
     - at r = 4, 0.14
     - at r = 5, 0.12
   - The reported **0.18 is the top of the researcher's own range, not the centre**. The central value is about 0.14.
   - It is also a ceiling for pros, because it includes prosumers.
   - Bigger objection: STIHL, the largest chainsaw brand, sells **only through dealers** in most markets. For chainsaws specifically, "dealer channel" mixes brand with user type. It is a weak proxy. **About 0.14, upper bound.**
7. **[OK]** US HS10 imports: correctly not used.

**Freedonia** is T5 with no numbers, so it is not evidence of magnitude.

**Is p = 0.30 justified?**
- The re-converted central points are 0.25, 0.20, about 0.35 (midpoint of 0.20–0.50), 0.23, ≥0.15 and ≤0.14. Their equal-weight mean is **≈0.22**.
- The upward shift to 0.30 is a judgement for a world with more forestry. The final critic pointed out a counter-argument: developing-country farm saws are low-hour, like residential use.
- p = 0.30 is inside the range but above the evidence cluster.
- I recommend **p = 0.25**, which equals the only T1 sales-share figure and sits near the upper edge of the cluster, with a range of 0.15–0.50.

**IB09 and IB10 recomputed with 11.9 (IB06 = 15M):**

| p | IB09 = (1−p)·11.9 + p·5.7 (yr) | IB10 (M) |
|---|---|---|
| 0.10 | 11.28 | 169 |
| 0.15 | 10.97 | 165 |
| 0.20 | 10.66 | 160 |
| **0.25** | **10.35** | **155** |
| 0.30 | 10.04 | 151 |
| 0.40 | 9.42 | 141 |
| 0.50 | 8.80 | 132 |

- Jointly with IB06 = 12–18M and p = 0.15–0.50, the range is **106–197M**.
- Electric IB09 = **8.5** (not 8.3). It is residential-dominated and doesn't depend on p.

**[OK, with caveat] Does CARB's 201k gasoline chainsaw sales figure include "preempt" saws?**

The PM asked this because the answer moves the California stock/sales ratio:
- If it covers both groups: 2,180,084 / 201,000 = 10.85 yr.
- If it covers non-preempt only: 1,417,055 / 201,000 = **7.05 yr**.

What I checked in `chainparts_sore_techdoc.txt` (the text of `carb_sore2020_techdoc.pdf`):
- **Table 9 (p.21).** It has one row, "Chainsaw 201,000 / 144,000 (gas / electric)", footnoted "approximate estimates". There is no separate preempt row.
- **Table 7 (p.16).** Chainsaws (N) 1,417,055 gas / 836,104 electric; Chainsaws Preempt 763,029 / 450,210.
- **Table 26 note (p.~53).** It says "Preempt refers to 49 states".
- **Where sales came from.** Sales were built from PLT (California-certified engine families) plus 2018 evaporative PVR data (§3–4). That supports the concern: 49-state saws would not appear in CA-certification data.

The evidence against the 7.05 reading:
1. **The preempt split is a fixed use allocation, not a separately sourced population.** Preempt is 35.0% of gas stock (763,029 / 2,180,084) and exactly 35.0% of *electric* stock (450,210 / 1,286,314). Electric saws have no engine to certify, so the split is not a certification boundary.
2. **The electric figures only work if sales cover preempt saws too.**
   - Electric total stock / 144k = **8.93**, close to the Table C2 electric integral of 8.5.
   - Non-preempt only would give 836,104 / 144,000 = 5.8. That is below the electric residential curve, which is impossible for a residential-dominated fleet.
   - The gas split mirrors the electric split, so the same must hold for gas.
3. **Gas matches the survival curves only on the total.**
   - Gas total gives 10.85. The Table C2 curves weighted at California's mix (p ≈ 0.20) give 0.8 × 11.9 + 0.2 × 5.7 = 10.66, a 2% difference.
   - 7.05 would need a professional share of sales of p = 0.78. That contradicts the SRIA's 89% resident-owned stock.
4. **Round 3's IB09 doesn't depend on Table 9 at all.**
   - IB09 is built from the Table C2 *survival-curve integrals* (11.9 / 6.3 / 5.1), not from stock ÷ Table 9 sales.
   - The 201k figure only affects the old direct-ratio data point (row 10, 10.05 / 10.85), which is now a consistency check.

**Verdict.**
- Reading 201k as covering preempt and non-preempt saws is the only one consistent with CARB's own survival curves and electric figures, so IB09 = 10.35 and IB10 = 155M stand.
- The Table 9 wording is ambiguous, so the paper should cite Table C2 as the basis for IB09. It should state that 201k is treated as all saws, and why.
- If a reviewer insists on the 7.05 reading, it only matters as a lower bound: IB10 ≈ 15 × 7.05 = 106M, which equals the bottom of the joint range already given.

**Census electric imports.** These were not re-queried; the arithmetic is consistent with the listed series. The pole-saw caveat is noted correctly.

---

## Final table

| ID | Researcher | Critic value | Grade | Verdict |
|---|---|---|---|---|
| IB20_equiv300 | 0.21M (0.10–0.30) | **0.13M** (0.06–0.22); floor 0.012–0.02M utilised | C | ACCEPT-WITH-CORRECTION (0.13M): remove grinder/stump-grinder share, LPG ×1, class D ×6.1 FAO chip share |
| IB20_equiv204 | 0.30M | **0.19M** (0.09–0.32) | C | ACCEPT-WITH-CORRECTION (0.19M) |
| IB20_equiv_life | 25 yr | 20–25 yr | C | FLAG: activity basis (465 h/yr) vs the paper's 1,200 h |
| Scaling factors | ×4 / ×5.5 / ×3 | ×4 / ×6.1 (FAO chips) / ×3 | B (GDP, FAO) / C (residential) | ACCEPT (relabel class D basis) |
| PTO / stationary exclusion | excluded | +3–8% / under 7% | C | ACCEPT with a stated bias |
| IB09 petrol | 10.6 yr | **10.35 yr** (p 0.25; 10.0 at p 0.30) | B− | ACCEPT-WITH-CORRECTION (10.4) |
| IB09 electric | 8.3 | **8.5** | B | ACCEPT-WITH-CORRECTION (8.5) |
| IB10 | 159M | **155M** (106–197M; 151M if p stays 0.30) | B− | ACCEPT-WITH-CORRECTION (155M) |
| NEW_pro_share | 0.30 | **0.25** (0.15–0.50) | C | ACCEPT-WITH-CORRECTION (0.25) |
