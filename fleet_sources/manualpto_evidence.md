# Axes, hatchets, log splitters, wood chippers: evidence

Domain prefix `manualpto_`. Primary documents downloaded and text-searched are in `fleet/mp/`. These are the EPA NR-006e and NR-005d PDFs, CARB SORE2020 technical documentation, the Malawi IHS3 report, the FAO GFP 2023 report and UN Comtrade JSON pulls.

---

## IB20: Wood chippers (and the 12,060 vs 0.93M inconsistency)

**Machine class matters.** P5 in the Pathways CSV is "Wood Chipper (portable segment)" at 363.5 kg/h. Spinelli-class industrial drum chippers do about 59 t/h. The project file `woodchipper_knife_life_sources.md` §5 already flags this. So populations are reported by class.

**Method 1: direct population (T1). EPA NONROAD2008a, NR-006e (EPA-420-R-10-017, July 2010), Appendix A.**
US *commercial* chippers/stump grinders (SCC 22xx004066):
- 4-stroke gasoline (1998): 3–25 hp is 34 + 1,678 + 6,916 + 13,034 = **21,662**. 25–175 hp is 984 + 4,199 + 39 + 1,005 = **6,227**.
- LPG (1998), 25–175 hp: **6,227**. The per-band values are identical to the gasoline rows, which looks like a copied allocation, so treat with caution.
- Diesel (2000), 16–1,200 hp: **62,532**. The 75–100 hp band alone is 31,166.
- **Total: 96,648. Of these, 74,975 are ≥25 hp.** Stump grinders are included and can't be separated. There are no residential chipper rows.

Scaling to the world: I divided by the US share of world industrial roundwood removals. FAO *Global Forest Products Facts and Figures 2023* (p.2–3) gives 346 of 1,925 million m³ = 0.180. That yields **~0.42M ≥25 hp** and ~0.54M for all commercial chippers. The base year is ~2000 with no growth applied. The scaling assumption (fleet ∝ roundwood harvest) is explicit and arguable: arborist chippers scale more with urban tree care and GDP.

**Method 2: CARB SORE2020 (T1, California survey-calibrated).**
- Table 11 (p.23) gives CA 2018 chippers/stump grinders/shredders (small engines): 10,401 gas + 3,772 electric = **14,172**. OFFROAD2007 had 2,612.
- Table 9 (p.18) gives 2018 new sales: **1,150 gas + 430 electric**. That implies stock/sales ≈ 9 yr.
- Scaled to the US by households (~127.6M / ~13.1M): ~135k. I did not re-open the household counts, so verify them.

**Life (T1, NR-005d).** The NONROAD formula is median life (yr) = life hours at full load / (hours/yr × load factor).
- Diesel 51–175 hp: 4,667 / (465 × 0.43) = **23.3 yr**.
- 4-stroke 16–25 hp: 750 / (488 × 0.78) = **2.0 yr**.
- The workbook's 15 yr falls inside this bracket.

**Trade route:** dead end. CBP rulings put chippers in HTSUS 8436.80.0020 (HS 843680, "other forestry machinery"). That code is too broad for unit counts.

**Recommendation.**
- **12,060 is indefensible.** The US commercial fleet alone was ~97k around 2000.
- Large class: ~0.42M globally. Small class: very roughly 0.3–0.5M (US ≈ 0.16M; the global scaling for small homeowner machines is unsourced).
- Recommend **0.42M** for whichever class the model adopts, then pair it with class-consistent throughput and knife life.
- All classes together come to ~0.8–0.95M. That happens to match the workbook's market-derived 0.93M, which gives weak mutual support.
- **Confidence: low.**

**Knives per chipper (POOL_knives_woodchipper).**
- Spinelli & Magagnotti (2014), as quoted in the project knife-life file: tractor-powered closed drums carry **2** full-length re-usable knives; independent-engine open drums carry **10** short disposable knives.
- Mihelič et al. (2024): **6** knives.
- For portable chippers, 2 is conventional, but I found no T1/T2 source.
- Keep 2.
- **Annual knife production: no data found anywhere.**

---

## IB21: Log / wood splitters

**Dead end: EPA NONROAD has no wood splitter population.** SCCs 22xx004060/61 are defined (p.B2), but a full-text search of NR-006e Appendix A finds no population rows.

**Method 1: unit flow (T1). UN Comtrade HS 846596, "splitting, slicing or paring machines for working wood".** World exports in units (unit code 5 = items):

| Year | World exports (units) | of which China |
|---|---|---|
| 2019 | 840,015 | 719,363 |
| 2021 | 1,198,416 | 1,064,074 (96,416 t, ~91 kg/unit) |
| 2022 | 1,114,090 | 955,850 (qty flagged estimated) |
| 2023 | 1,269,329 | 1,047,484 |

- In 2022 Austria and Taiwan reported weight only (3,422 t and 682 t).
- A unit mass of ~91 kg is small electric/hydraulic log splitters. The HS code also covers veneer slicers, but those are few units.
- Import side: US 309,285 units/yr (116 kg each), Germany 135,236, Canada 72,882.
- EU PRODCOM 28491275: the Eurostat API returned an empty set (probably confidential). **Not accessed.**

**Life (T1).**
- NONROAD 4-stroke 6–16 hp: 400 / (76 × 0.69) = **7.6 yr** median.
- CARB CA gas splitters: stock/sales = 107,033 / 5,480 = **19.5 yr** (SORE2020 Tables 11 and 9).
- I took **12 yr** as the middle.

**Stock.** Flows averaged ~1.0M/yr over the relevant period (they were rising), so 1.0M × 12 yr ≈ **12M**. The plausible range is 8–25M.

- Exports miss domestic sales in producing countries, which biases the estimate low.
- Cross-check: US imports × 12 yr ≈ 3.7M US splitters. That is ~⅓ of the 11.1M US wood-using households (EIA RECS 2020, Table CE7.2), which is plausible.
- The CA-by-households scaling gives only ~1.0M for the US. California's wood use is below average and its electric-splitter population is reported as 0 even though CARB lists 2,000 electric sales/yr, so this figure is likely low.

**Recommendation:** **12M (+27%)**, annual units 1.1M/yr, life 12 yr. **Confidence: low-medium.** This replaces the $1,760M / $2,800 price-based figure with T1 unit counts.

---

## IB18 / IB19 / SP3: Axes and hatchets

**Method 1: trade flow × life (T1 flow, unsourced life). HS 820140, "axes, bill hooks and similar hewing tools".**
- World exports by mass: 54,842 t (2019), 67,572 t (2021), 63,452 t (2022), 62,723 t (2023). The mean is 62,147 t. China exported 35,006 t in 2022.
- Machetes are in this code. The Colombia and El Salvador exports (9,226 t in 2022) are clearly machetes: Colombia shipped 14.1M units at 0.51 kg each. Removing them leaves ≈52.9 kt.
- Converting mass to units: US 2022 imports were 11,155,817 units and 11.89 kt, i.e. **1.07 kg/unit** at $6.1 each. Canada's were 1.89 kg/unit.
- 52.9 kt / 1.07 kg ≈ **49.5M units/yr** × 18 yr ≈ **0.89B axes + hatchets**.
- Bias runs both ways:
  - Low: axes made and sold within China, India and by local smiths are never traded.
  - High: some machetes remain in China's exports.

**Method 2: household ownership (T1 × T2).**
- Malawi IHS3 2010/11 (NSO 2012, Table 7.7, p.110): **49.3%** of households own an axe. The earlier Welfare Monitoring Surveys, quoted by FAO/SACAU (2012), put it at 63% of people.
- Lowder et al. (2021, *World Development* 142:105455) count **608M farms** worldwide.
- 608M × 0.493 ≈ **300M axe-owning households**. This is a floor: it counts one axe per owner, ignores non-farm, urban and high-income households, and extrapolates one country's rate to the world.
- FAO SOFO 2022 says ~2.6 billion people rely on traditional cooking fuels, i.e. ~580M households, which is a consistent magnitude. I only saw that figure in a search snippet because the page returned 403.

**Recommendation.**
- Combined axes + hatchets ≈ **0.9B**, versus 1.77B in the workbook.
- Keeping the workbook's axe:hatchet ratio (1142:628) gives **IB18 ≈ 580M** and **IB19 ≈ 320M** (both −49%).
- **SP3 (0.75): no data exists.** Keep it and flag it.
- **Life of 18 yr: unsourced.** The only related figure is the Fiskars AR2024 25-year warranty on Norden axes, which is indicative only.
- Fiskars reports no unit sales.
- **Confidence: low.**

---

## Biggest remaining gaps

1. Lifespan and scrappage of hand axes: no source at all.
2. Axe vs hatchet split and SP3: no statistical basis.
3. Global scaling for chippers, especially the small class. The US base is also ~25 years old.
4. Domestic, non-traded production of splitters and axes. EU PRODCOM was not retrievable; China's domestic output is unknown.
5. Annual chipper knife production: nothing found.
6. The household counts used for CA→US scaling, and the rural axe-ownership value in Malawi Table 7.7 (garbled text extraction), should be read off the PDFs before citing.

---

# Round 2 (response to critique)

This round supersedes the Round 1 recommendations above. The new data points are appended to `manualpto_datapoints.csv`, and the recommendations CSV has been overwritten.

**Access failures:**
- The US Census international-trade API is no longer keyless: every call redirects to a "Missing Key" page.
- USITC DataWeb needs a login.

So neither of the 10-digit series (8465.96.0015 log splitters; 8201.40.30 machetes vs 8201.40.60 axes) could be retrieved. No account was created. Both appear in the datapoints file as `not_accessed`.

## IB21 log splitters: cumulative-flow model

**Data.** World exports under HS 846596, in thousand units:

| 2008 | 2010 | 2011 | 2012 | 2013 | 2014 | 2015–17 | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 319 | 475 | 512 | 464 | 425 | 630 | ~670/yr* | 857 | 840 | 914 | 1,198 | 1,114 | 1,269 | 1,082 |

\* China units imputed at 0.57M/yr, following the critic.

- 2009 is interpolated (0.397M) because the API hit its rate limit.
- Pre-2008 flows are assumed at 0.3M/yr. This is unsourced; halving it lowers the result by ~0.6M.
- Cumulative exports 2008–2024 before scrappage: 12.5M.

**Survivors at end-2024.** Each year's flow is multiplied by a survival curve S(age), either exponential or Weibull(k = 2), with median life L:

| Median life L | Surviving traded stock |
|---|---|
| 7.6 yr (NONROAD) | 7.5–8.0M |
| 12 yr | 10.0M |
| 14.3 yr (CARB, gas + electric sales) | 10.9–11.0M |

**Adjustments to the 10.0M central:**
- ×1.2 for untraded domestic sales (range 1.0–1.4, unsourced). This covers US, EU and Chinese makers selling in their home markets.
- ×0.9 for re-exports and reporting gaps. 2022 world imports excluding the UK's anomalous 4.03M units at 0.37 kg were 0.90M, against 1.11M exports.

**Result: central ≈ 11M, range 7–16M.** The current 9.43M lies within the range.

Caveat: Chinese units shipped before 2018 averaged 14–32 kg, so they are small machines. The stock of hydraulic splitters that matches the model's throughput is therefore somewhat lower than the headline.

Annual flow is 1.15M/yr (mean 2021–24). This is a flow figure only and must not be multiplied by life to get the stock.

## IB20 chippers: by size class

**Bringing the US base forward to 2020.** EPA-420-R-18-010, Fig. 4.4 (p.10) shows the national-average commercial lawn-and-garden growth index at about 1.68 in 2020 (1998 = 1; about 1.03 in 2000). I read this off the graph to ±0.05. The MOVES default database table itself was not accessed.

**Large class (≥25 hp arborist/commercial):**
- US 2020: 12,454 SI units (gasoline + LPG, 1998 base) × 1.68 plus 62,521 diesel units (2000 base) × 1.63 ≈ **123k**.
- Global: ÷ US GDP share of ~0.25 ≈ **0.50M**. The GDP share comes from World Bank data I did not re-open this session.
- Range **0.35–0.7M**. Roundwood scaling gives 0.68M. Removing the possible LPG duplicate lowers it by 8%. Stump grinders are included.

**Small class (<25 hp):**
- US: about 36k commercial (NONROAD × 1.68) plus about 95k residential chippers. The residential figure is CARB's shredder-dominated category scaled by 2 chipper vs 44 shredder survey households, which is extremely thin.
- Global ≈ 0.13M ÷ 0.25 ≈ 0.5M, which I shaded down to **0.3M**. Range **0.1–0.6M**, very low confidence.

**Which class matches P5:** P5's 363.5 kg/h is the small/portable class. Large brush chippers do several t/h. So if P5 is unchanged, IB20 = 0.3M. **This class decision is flagged for the user.** The alternative is to re-specify P5 with arborist-class throughput and knife life, and use 0.5M. The large-class count must not be paired with 363.5 kg/h.

**HS 843680** (China 2022: 2.99M units at 17.5 kg) is unusable for chippers because it mixes all "other" agricultural and forestry machinery.

## IB18/IB19 axes (non-binding in the model; no microdata work done)

**Other published reports.** No axe tabulation was found in published reports for Tanzania, Uganda, Nigeria or the EHCVM countries (Niger, Burkina Faso, Mali); only microdata catalogues exist. Axe ownership therefore rests on three reports: Malawi IHS3, Malawi IHPS and Ethiopia ESS.

**Household route (central):**
- Rural: 2.1bn rural polluting-fuel users (Stoner et al. 2021) ÷ 4.7 persons per household = 447M households × 46% = 206M. The 46% is the mean rural rate across Malawi IHS3 (53.2%), Malawi IHPS 2016 (45.5%) and Ethiopia ESS (40.7%).
- Urban: 0.7bn ÷ 4.5 = 156M households × ~20% = 31M.
- High-income wood users: 30–60M households (US 11.1M from RECS is sourced; the rest is not).
- Total ≈ **0.28B households** owning at least one axe or hatchet. At 1.5 per household (unsourced, range 1–2) that is ≈ **0.42B units** (range 0.25–0.6B).

**Trade cross-check, corrected for machetes by unit-mass balance:**
- China's 2021 exports average 0.705 kg per unit. Treating that as a mix of machetes (0.51 kg) and axes/hatchets (1.07 kg): 0.705 = 0.51f + 1.07(1 − f), which gives f ≈ 0.65 machetes (range 0.4–0.8).
- China's axe/hatchet exports are therefore 10–30M/yr, central 17M.
- The rest of the world, excluding Colombia and El Salvador, adds 9.7–17M/yr.
- Total 31–33M/yr × 14 yr ≈ **0.46B** (range 0.2–0.85B).

**Combined.** Central ≈ **0.45B axes + hatchets**, range 0.25–0.85B. Split by the workbook ratio, **IB18 ≈ 290M and IB19 ≈ 160M**. SP3 is unchanged (no data). Life is set to 14 yr, unsourced.

## Remaining gaps

1. US HTS 10-digit import series (needs a Census API key or a DataWeb login; the user could obtain one).
2. MOVES 2020 default population table.
3. Small-chipper ownership outside the US.
4. Axes per household.
5. Axe life.
6. Untraded domestic splitter sales.

---

# Round 3 — power-equivalent chippers

**User direction.** The model's single chipper type is the large Spinelli & Magagnotti (2014) machine. Table 1 of that paper lists 335, 335, 335, 330, 280 and 185 kW (units 5–6 are tractor-PTO-driven); the mean is **300 kW**. The global fleet is therefore expressed as equivalent units:

**Σ(population × mean kW) / reference kW**, assuming output scales linearly with power.

## Population by power class

US 2020 populations use the EPA NR-006e Appendix A bins, whose per-bin HPavg values give the mean power. SI bins are grown ×1.68 and diesel bins ×1.63 (EPA-420-R-18-010, Fig. 4.4). Global factors are explicit assumptions.

| Class | US 2020 | Mean kW (source) | Global factor (range) | Global units | Equiv. @300 kW |
|---|---|---|---|---|---|
| A. Residential petrol chippers, shredders excluded | ~95k (CARB-derived, very weak) | ~4.5 (NONROAD 3–11 hp bins) | ×3 (2–4), unsourced | ~285k | ~4k |
| B. Small commercial <25 hp | 36.4k | 13.2 (NONROAD HPavg) | ×4 (2.9–5), GDP share | ~146k | ~6k |
| C. Mid arborist 25–100 hp | 83.2k | 55.0 (NONROAD HPavg) | ×4 (2.9–5), GDP share | ~333k | ~61k |
| D. Large ≥100 hp whole-tree/biomass | 39.6k | 186.7 (NONROAD HPavg) | ×5.5 (4–8), roundwood share | ~218k | ~136k |
| E. PTO tractor chippers | not in NONROAD | 185–280 (paper) | none found | ? | excluded |
| F. Stationary pulp/sawmill chippers | none found | — | — | ? | excluded |
| **Total** | | | | ~0.98M units | **~207k** |

**Notes on the classes:**
- Electric homeowner shredders are excluded. SORE lumps them with chippers; in CARB's 2001 raw survey counts they outnumbered chippers 44:2.
- The class D mean from NONROAD (187 kW) is below the Nordic industrial machines studied by Skogforsk (Arbetsrapport 1217-2024, Table 1: drum 345–404 kW, disc 642 kW). It is consistent with the paper's tractor units. So the class D equivalents may be conservative.
- The NONROAD SCC includes stump grinders.
- The LPG rows look duplicated but were kept (×2); they add under 10% to classes C and D.

## Results

- **Equivalent units at 300 kW:** central **0.21M**, range **0.10–0.30M**. The low end also removes 30% for stump grinders.
- **Equivalent units at 204.4 kW (PR30 basis):** central **0.30M**, range **0.15–0.45M**.
- Class D supplies about 65% of equivalent capacity and class C about 29%. Small and residential machines together contribute about 5%, so classifying consumer chippers doesn't matter.
- US alone: about 41.5k equivalent units at 300 kW.

## Life and sales

- **Life.** NONROAD median life weighted by kW is **~25 yr**. Large diesel machines run 23–37 yr at 465 h/yr × LF 0.43; small SI machines 1–2 yr.
  - Caveat: the paper's contractors ran 500–2,500 h/yr, far above NONROAD's 465 h/yr. At the paper's usage, calendar life would be 2–4× shorter.
- **Annual sales.** Replacement is roughly 0.21M / 25 ≈ **8k equivalent-300 units/yr**. This is derived, not observed.

## Trade data (Census API; key used via an environment variable and not stored)

- **HTS 8465.96.0025 "Chippers"**, US imports 2024: 42,091 units at $412 each. China supplied 41,094 at $227 (consumer machines), Canada 816 at $7.3k, Germany 33 at $55.6k.
  - This confirms that the US's large chippers are domestically built (Vermeer, Bandit, Morbark). Imports are mostly consumer class.
  - US exports under this code were only 349 units ($18k each). Large US-built machines are probably exported under 8436.80.0020 (forestry machinery), which is mixed and unusable.
- **HTS 8465.96.0015 log splitters**, US imports 2014–2024: 105k–240k/yr, 1.91M in total, at $300–530 per unit. This is a clean US series for IB21. It is lower than the 2022 Comtrade HS 846596 US import figure (309k), which also includes chippers and other machines.
- **HTS 8201.40.xx axes vs machetes**, 2024: axes/adzes 3.12M units ($9.79 each), machetes 2.55M units ($3.91), bill hooks 0.43M. Machetes are 42% of US import units.
  - That is lower than the 65% machete share inferred for China's exports in Round 2. Round 2 therefore probably under-counts traded axes somewhat; the IB18 range already covers this.

## Gaps

- No census exists for PTO tractor chippers (large in Italy and Central Europe), stationary mill chippers, or EU/Nordic mobile chipper fleets.
- Manufacturer unit sales are not disclosed; Bandit, Vermeer and Morbark are private.
- The global factors for each class are assumptions.
