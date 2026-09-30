# Chainsaw fleet evidence (IB06–IB12)

Raw pulls are in this directory: `ct_846781_{X,M}_{2019,2021,2022,2023}.json` (Comtrade), `comext_chainsaw*.json` (Eurostat), `nr005d.pdf`, `nr006e.pdf`, `growth2018.pdf` (EPA), `carb_sore2020_techdoc.pdf`, `carb_sore2020_slides.pdf`, `carb_sore_survey_es.pdf` (CARB).

## 1. Annual petrol sales (IB06): 8.1 → 14 M/yr
**Unit trade flows (T1).** UN Comtrade HS 846781 ("chain saws, with self-contained non-electric motor"), qty in units:
- Exports, all reporters: 2019 10.91M; 2021 15.33M; 2022 12.99M; 2023 13.14M. China alone reported 8.79 / 12.54 / 10.35 / 10.69M (~$50–55 FOB per unit).
- **Germany's 846781 exports are missing** from both Comtrade and Eurostat Comext, even though Germany reports imports. This is almost certainly confidentiality suppression (STIHL). So the export totals undercount.
- Imports: world sum 2021 15.20M, 2022 13.63M, 2023 12.08M. This sum double-counts intra-EU re-trade. To avoid that, I replaced the EU members' imports (4.56M, 4.56M, 3.74M) with EU27 extra-EU imports from Comext CN 84678100 (3.72M, 2.99M, 2.51M). The resulting cross-border flow is **14.36M (2021), 12.06M (2022), 10.86M (2023), mean 12.4M**.
- Caveat: India reports 1.6M (2021) to 2.7M (2022) units at only $11–19 per unit, which is implausible for complete saws. They may be kits or mis-declared units. Excluding India, the mean is 10.2M.
- Not in trade: saws consumed in the country that makes them (China, Germany/Austria, Sweden, US, Brazil, Japan).
  - US check: CARB's California gas-chainsaw sales of 201,000 (2018), scaled by population (×8.27), give about 1.66M US sales per year. US imports are 1.17–1.43M (2021–22) and US exports about 0.4M, which implies roughly 0.3–0.5M of domestic production sold in the US. The two approaches are consistent.
  - The other untraded volumes (China, EU, Brazil) are unquantified. I allowed about 1.5–2M in total.
- **Recommendation: 14M/yr (range 11–17M).** This needs no price assumption.

## 2. Annual electric sales (IB07): 9.375 → 8 M/yr (low confidence)
- HS6 846722 covers all electric saws. Only the EU CN8 code 84672210 isolates electric chainsaws.
- EU27 extra-EU imports by year: 2010 1.21M, 2016 1.24M, 2019 1.46M, 2021 2.87M, 2022 3.61M, 2023 3.79M, 2024 4.61M, 2025 5.30M. Unit values are €31–48. Extra-EU exports are 0.25–0.69M.
- Net EU inflow is 3.1M (2023) to 4.7M (2025).
- EU electric/petrol import ratio: 1.2 (2022), 1.5 (2023), about 2 (2024–25).
- US: CARB's California electric sales of 144,000 (2018) × 8.27 give about 1.2M. I assumed this has grown to about 2M.
- Rest of world (UK, Japan, Canada, Australia, China): about 2M. **This is an assumption.**
- Total: about 8M (range 6–10M).

## 3. Stock lifespan (IB09): 8 → 10 yr
- **CARB SORE2020 Technical Documentation (Sept 2020)** is the best source because it gives stock and sales for the same population:
  - Table 7 gives the 2018 California population: gas 1,417,055 + 763,029 preempt = 2,180,084; electric 836,104 + 450,210 = 1,286,314.
  - Table 9 gives 2018 new sales: gas 201,000; electric 144,000 ("approximate estimates").
  - Stock ÷ annual sales = **10.05 yr overall** (gas 10.85, electric 8.93). This is exactly the multiplier the workbook needs.
  - The population is calibrated to 2001, 2012 and 2018 fleet surveys, PLT shipment data and SORE sales reporting (p.16).
- EPA NR-005d (2010), Table 4 gives a chainsaw median life of 4.3 yr (residential; 39.2 full-load hr at 13 hr/yr and LF 0.70) and 0.9 yr (commercial; 303 hr/yr).
  - This is a 50%-scrappage age inherited from 1990s estimates.
  - Applied to US sales, it reproduces NONROAD's low population. I treat it as superseded for this purpose.
- CARB Table 16 survey median life (gas): residential 5, business 3, vendor 2 yr.
  - The global fleet is more professional than California's, so 10 yr is upper-ish.
  - Sensitivity range: 6–11 yr.

## 4. Installed base (IB10–IB12)
| Method | Petrol | Electric |
|---|---|---|
| A. Global flow × lifespan (14M × 10; 8M × 10) | **140M** | 80M (overstated: sales grew 3–4× since 2019) |
| B. Regional build-up | US ≈ 18.0M (CARB CA 2.18M × 8.27); EU ≈ 30–40M | EU ≈ 20M (Comext cohort 2017–25 net 21.6M × ~0.85 survival + ~2M older); US ≈ 10.6M in 2018 (CA × 8.27), ~13–15M now; RoW ~15M (assumption) → **~50M** |
| C. EPA NONROAD (US only) | 5.90M in 1996 (NR-006e appendix, p.23/28: 5,150,700 + 159,300 + 560,500 + 29,500), ×1.234 US pop growth ≈ 7.3M | not modelled |

- NONROAD is about 2.5× below the CARB-based US figure. NR-006e p.7 says the chainsaw populations come from Phase 1 certification sales × NONROAD scrappage (4.3 yr median life), which explains the gap. I use it as a lower bound.
- Recommended values:
  - **IB10 petrol = 140M** (range 70–190M).
  - **Electric total = 50M** (35–70M).
  - Split with IB08 = 0.5: **IB11 battery 25M, IB12 corded 25M**.

## 5. Battery share (IB08): 0.8 → 0.5 (assumption, flagged)
- I found no T1–T4 source that splits battery from corded, in either sales or stock. CARB does not split electric saws, Comext's CN8 has no split, and the Freedonia press release (Dec 2021) gives no numbers.
- Reasoning for 0.5:
  - Most of the electric stock was bought before 2021, when corded saws dominated.
  - Import unit values of €31–48 are consistent with corded or tool-only battery saws.
- This value must stay labelled as an assumption.

## 6. Revenue/price (IB01, IB02, IB04, IB05)
- The unit-based method makes these unnecessary. If they are kept:
  - World HS 846781 import value was $1.48–1.61B (2021–22, CIF, petrol only).
  - China FOB is about $50–55 per unit, the world average import value about $108, and Swedish (professional) exports about $290.
- A $350 average retail price is high for the unit-weighted global mix. This is why the current revenue ÷ price method undercounts units.

## Not accessed / gaps
- **PRODCOM:** the chainsaw lines are likely confidential, and I could not resolve the codes via the API.
- **Blount 10-Ks (FY2003, FY2007):** read. They give no chainsaw population or saw-sales counts, only chain revenue of $283–382M.
- **Paywalled or login-only:**
  - Freedonia "Global Chainsaws" (403).
  - Arizton (only the 31.85M-units-by-2029 forecast is public).
  - Assembly Magazine STIHL plant article.
- **No company unit volumes in public filings:** STIHL, Husqvarna.
- **China Customs 8-digit data** (it may split electric chainsaws) was not accessible.
- **US Census trade API:** redirected, not accessed.
- **Biggest remaining gaps:**
  - Electric sales outside the EU.
  - The battery/corded split.
  - Untraded domestic petrol consumption in China and the EU.
  - The global professional/residential mix, which drives lifespan.

## Round 2 (after critique: ACCEPT WITH FIXES)
**Supersedes sections 1–5 where they conflict.**

**Fixes accepted from the critic**
- **India's imports:** the reported "units" weigh 0.38–0.69 kg each, so they are parts, not saws.
  - India is replaced by its weight-equivalent, about 0.19M saws per year (netWgt ÷ 5.8 kg).
  - The de-duplicated traded flow falls to **10.35M/yr** (2021–23 mean). A cruder all-reporter weight adjustment gives 12.0M.
- **Untraded domestic demand:**
  - China: 3.1M. Zhiyan/chyxx gives 3.26M for 2022, and its export figure matches Comtrade. One search for a China Forestry Machinery Association or NBS primary figure found only consultancy restatements, so this component **stays T5**.
  - EU-made saws sold in the EU: 0.8M (PRODCOM 28241260 minus extra-EU exports; an upper bound of 1.09M).
  - US domestic: 0.4M.
  - Other: 0.3M.
- **IB06 = 10.35 + 3.1 + 0.8 + 0.4 + 0.3 ≈ 15M/yr** (range 12–18).
- **EU electric production:** PRODCOM 28241123 shows 0.36–0.65M/yr. It is now added to the EU electric cohort, which gives an EU electric stock of about **25M** (was 20M).
- **Lifespan by segment:** steady-state stock per unit shipped, from CARB Table C2 survival curves:

  | Segment | Years |
  |---|---|
  | Residential | 12.7 |
  | Commercial | 6.3 |
  | Vendor | 5.1 |
  | Electric | 8.3 |

  - No source gives the global residential/professional mix for chainsaws. The nearest context:
    - Freedonia (Dec 2021, T5) says forestry is the largest segment.
    - Frost & Sullivan (in the Chervon prospectus) gives North America OPE 61.5% residential and APAC OPE 74.7% professional, by value, all OPE.
    - California is 89% residential (CARB SRIA Tables A-5 to A-8).
  - **I assume 50% residential.** Petrol = 0.5 × 12.7 + 0.5 × 5.7 = **9.2 → 9 yr**; electric **8 yr**.
  - Sensitivity:

    | Residential share | Petrol lifespan (yr) |
    |---|---|
    | 30% | 7.8 |
    | 50% | 9.2 |
    | 70% | 10.6 |
    | California mix | 10.8 |

- **Uncertainty on the US cross-check:** CARB Table 12 survey bounds are −26% / +38%. That puts the US petrol stock at about 13–25M (18M central).
- **IB10 = 15M × 9 yr = 135M** (range 72–198M).
- **Electric:**
  - IB07 = **9M/yr** (range 7–12M). EU apparent consumption is 3.7–4.5M; US 2.5–3M assumes it tracked EU growth; the rest of the world is about 2M (assumption).
  - Electric stock is **about 55M**: EU 25M, US 15M, rest of world 15M (assumption).

**Battery vs corded split (IB08)**
- **Chervon HKEX prospectus (17 Dec 2021).** The Frost & Sullivan report is part `2021121700029_c.pdf`. It gives:
  - Global OPE revenue in 2020: cordless US$3.6bn and corded US$1.1bn (2016: 2.6 and 0.9); gas-driven US$16.6bn (PDF p.24).
  - Europe 2020: cordless US$1.7bn, which it calls "nearly quintupling" corded (PDF p.33).
  - No unit counts, and nothing chainsaw-specific.
- **What this implies:**
  - Cordless is about 77% of electric OPE value.
  - At a cordless:corded unit price ratio of 2.5–3×, that is about 55% of 2020 unit sales. The ratio is my estimate: Greenworks battery chainsaws sell at RMB 636–764 ex-factory, against EU electric-chainsaw import values of €31–48.
  - The installed stock lags sales, so **0.5 is kept** (range 0.3–0.8). It is still low confidence and must be stated as an assumption.
- **Greenworks ChiNext IPO prospectus (draft, Oct 2021, T3),** PDF p.200/202. Battery chainsaw sales were:

  | Year | Units |
  |---|---|
  | 2018 | 353k |
  | 2019 | 351k |
  | 2020 | 515k |
  | H1 2021 | 350k |

  - This gives one firm's floor. The prospectus has no market split.
- **CARB:** the 2018 CSUF survey questionnaire did ask corded vs cordless (residential Q9/Q17). The full SSRC report (May 2019) with those tables is **not online**: only the abstract and executive summary are posted, and guessed file paths returned 404. SORE2020 reports electric as one category.
- **EU CN8:** 84672210 "Chainsaws … self-contained electric motor" has no battery/mains subdivision.

**US electric chainsaw imports**
- The USITC HTS schedule confirms the statistical line **8467.22.00.40 "Chain"** (unit: No.).
- The Census International Trade API now returns "Missing Key" for keyless requests, over both https and http. Getting a key means registering with an email, which I cannot do.
- If the user obtains a free key, this query gives US electric chainsaw imports in units (T1):
  `api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,GEN_QY1_YR,GEN_VAL_YR&time=2024-12&COMM_LVL=HS10&I_COMMODITY=8467220040&key=…`

**Other**
- The worldmetrics (T6) row stays in the datapoints file for provenance only. **Do not cite it.**

## Round 3 — pro/homeowner mix
**Supersedes Round 2 on IB07, IB09, IB10, IB11 and IB12.**

**Why the mix matters.** CARB Table C2 gives how many saws stay in the fleet per saw sold: about 12.7 for residential saws and about 5.7 for professional ones (commercial 6.3, vendor 5.1). So IB09 = (1 − p) × 12.7 + p × 5.7, where **p is the professional share of sales**, not of the stock. Round 2 used 0.5 without evidence.

**Independent data points (all as a professional share of sales, after conversion):**

| # | Source | Tier | Professional share of sales |
|---|---|---|---|
| 1 | US EPA NR-006A (1998) Table 2: commercial chainsaws = **25% of sales**, 6.5% of population | T1, US | 0.25 |
| 2 | CARB SRIA: CA stock 89.1% resident-owned → 10.9% of stock professional | T1, CA (urban; a floor) | 0.21 |
| 3 | PM chain-demand constraint: ~150M loops × 58.16 h ≈ 8.7bn saw-hours ÷ ~198M saws = 44 h/saw/yr. At EPA hours (13 vs 303) f = 10.7% of stock; at CARB survey hours (18 vs ~100) f = 32% | T4-derived; very sensitive to chain life and loop count | 0.21–0.51 |
| 4 | FAO/ILO (Lippe et al. 2021, *Forests* 12:1219): 8.05M forestry & logging workers (76% in Asia/Africa). At ~1 saw per worker that is ~5% of stock; with arborists, landscapers and farm-commercial users ~10–15% of stock | T2 + assumption | 0.20–0.28 |
| 5 | Export unit values (Comtrade 2023): China 10.7M units at $50; pro-grade makers (Sweden $293, Brazil $273, Japan $164, US $130, EU production 1.03M) ≈ 2–2.5M of ~15M units. Price grade is not use: cheap saws do heavy commercial work in developing countries | T1 proxy; a floor | ≥0.15 |
| 6 | Husqvarna AR 2024 p.9: dealers ≈ 40% of OPE market **value**, "to professional users and pro-grade experts". Converted to units at a 3–5× price ratio | T3 + my conversion | ~0.18 (includes prosumers) |
| 7 | US Census HS10 8467810000, petrol import units with unit value >$200: 55% (2023), 42% (2024), 15% (2025). Volatile; excludes STIHL US domestic output | T1; weak | not used |
| 8 | Freedonia (Dec 2021): "forestry – the largest market for chainsaws"; forestry saws replaced every 0.5–2 yr. No numbers, probably by value | T5 | upward pressure |

**Recommendation: p = 0.30** (range 0.15–0.50).
- The US-anchored points cluster at 0.21–0.25. I shifted upward because the rest of the world has more forestry and farm use (points 3, 4 and 8).
- p = 0.30 means about 16% of the installed stock is professional.
- **IB09 = 0.7 × 12.7 + 0.3 × 5.7 = 10.6 yr** (electric 8.3).
- **IB10 = 15M × 10.6 = 159M (~160M).**

Sensitivity (IB06 = 15M):

| p | IB09 (yr) | IB10 (M) |
|---|---|---|
| 0.10 | 12.0 | 180 |
| 0.15 | 11.65 | 175 |
| 0.21 | 11.2 | 168 |
| 0.30 | 10.6 | 159 |
| 0.40 | 9.9 | 148 |
| 0.50 | 9.2 | 138 |

- Jointly with the IB06 range of 12–18M: about 110–216M.

**Census API results.** The user's key was used through an environment variable only and is not written to any file.
- US electric chain-saw imports (HTS 8467.22.00.40, units):

  | Year | Units (M) |
  |---|---|
  | 2017 | 2.08 |
  | 2018 | 2.33 |
  | 2019 | 2.79 |
  | 2020 | 4.07 |
  | 2021 | 5.47 |
  | 2022 | 3.05 |
  | 2023 | 2.99 |
  | 2024 | 4.06 |
  | 2025 | 3.11 |

  - About 90% come from China, at $59–89 per unit.
  - This is about **2× the CARB California-scaled estimate**.
  - The US electric stock is ≈ 29.95M cumulative (2017–25) × 0.85 ≈ **25M**.
  - **IB07 → 10M/yr** (range 8–12M). **Electric stock → ~65M** (EU 25 + US 25 + rest of world 15, assumption). **IB11 = IB12 = 32.5M** at IB08 = 0.5.
- US petrol chain-saw imports (HTS 8467.81.00.00) were 0.73–1.43M/yr over 2017–2025. They confirm Comtrade, including the low 2023 figure.
- US electric imports are now 2.5–5× petrol imports by units.

**Caveat.** 8467.22.00.40 may include electric pole saws with chains. That would slightly overstate electric chainsaws, but pole saws also consume chain.
