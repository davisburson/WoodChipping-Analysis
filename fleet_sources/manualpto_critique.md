# Critique of manualpto_* (axes, hatchets, log splitters, wood chippers)

Reviewer: adversarial critic. Primary documents I opened are saved in `fleet/mpcritic/`: the Malawi IHPS 2016 report, the Ethiopia ESS 2015/16 report, Stoner et al. 2021, and Comtrade HS 846596 pulls for 2012–2018 and 2020. I re-read the researcher's own pulls in `fleet/mp/` and the PDFs in `fleet/`, and recomputed every derivation. New data points are in `manualpto_critic_datapoints.csv`.

Tags used below:
- **[ERROR]**: a number or derivation is wrong, or the method gives a materially different answer.
- **[WEAK]**: defensible but under-argued.
- **[MISSED-SOURCE]**: a source that should have been used.
- **[OK]**: verified.

---

## A. Spot checks of the highest-impact numbers

### 1. [OK] EPA NONROAD chipper populations 96,648 and 74,975
Source: NR-006e Appendix A, pp.A7–A8 and the diesel section, SCCs 2265/2267/2270004066.
- Every band value matches: gasoline <25 hp = 21,662; gasoline ≥25 hp = 6,227; LPG = 6,227; diesel = 62,532.
- ≥25 hp total = 6,227 + 6,227 + 62,521 = **74,975**. Arithmetic correct.
- The LPG rows really are identical to the gasoline ≥25 hp rows (984 / 4,199 / 39 / 1,005). The researcher flagged this. If it is a duplication, the ≥25 hp figure drops by 8% to 68,748. Minor.
- Life calculations also verified in the NR-005d raw extraction:
  - Chippers (comm., 4-stroke): LF 0.78, 488 h/yr.
  - Diesel chippers: LF 0.43, 465 h/yr.
  - Splitters (4-stroke): LF 0.69, 76 h/yr.
  - Table 1: 4-stroke HP2 = 400 h, HP3 = 750 h; diesel HP4/5 = 4,667 h.
  - Resulting lives: **7.6 yr, 2.0 yr and 23.3 yr are correct.**

### 2. [OK] FAO US share of industrial roundwood = 0.18
FAO GFP 2023 p.2–3 gives global removals of 1,925 Mm³ (2023) and US 346 Mm³. Verified in `mp/gfp2023.txt`.

However, see finding 9: the share is from 2023 while the fleet base is 1998/2000.

### 3. [OK] CARB SORE2020 wood splitters: 107,033 stock, 5,480 gas sales, 19.5 yr
Verified in Table 11 (p.23) and Table 9 (p.18), raw extraction:
- Wood Splitter: 5,480 gas + 2,000 electric sales.
- Chipper: 1,150 + 430 sales.
- Chipper population: 10,401 + 3,772 = 14,172.

The derivation is weak for the reasons in finding 12.

### 4. [OK] Malawi IHS3 axe ownership = 49.3%, read from the PDF
Source: IHS3 Household Socio-economic Characteristics Report, Table 7.7, printed p.110 (PDF p.127), `pdftotext -raw`.
- The national row reads: Hoe 86.3, Slash 14.2, **Axe 49.3**, Panga 51.9.
- This resolves the researcher's open item: **Rural 53.2%, Urban 27.9%**, Rural North 82.4%, Rural South 46.2%, lowest quintile 45.2%.
- IHS3 is the right survey: it is the 2010/11 LSMS-ISA round.

### 5. [OK] Lowder et al. 2021: "more than 608 million farms"
Confirmed via the RePEc/ScienceDirect abstract, not the full text.

Caveat: roughly 35% of those farms are in China and 24% in India (Lowder et al. 2016). There, a Malawi axe-ownership rate has no empirical support. See finding 7.

### 6. [OK, with caveats] HS 846596 = "Splitting, slicing or paring machines" (heading 8465)
Heading 8465 covers machine-tools for working wood, cork, bone, hard rubber, hard plastics and similar hard materials.
- Log splitters are classified here. US HTS carries a **dedicated statistical suffix 8465.96.0015 "Log splitters"**, and CBP rulings place firewood splitters from China and wood splitter/choppers from Finland there.
- Also in 846596: veneer slicers and parers, and splitting machines for cork, bone or hard plastic. Mean unit masses (91–240 kg) rule out many industrial veneer slicers (tonnes each), so the contamination is small, as the researcher said.
- **Missed refinement:** the US 10-digit series 8465.96.0015 isolates log splitters. USITC DataWeb gives units, but needs a free login; the Census API needs a key. Either would give a clean check of US imports.

Evidence: https://rulings.cbp.gov/search?term=8465.96.0015 and https://www.datamyne.com/hts/84/8465960015 (T6, used only for the code description).

### 7. [ERROR] HS 846596 flow × 12 yr overstates the stock; the +27% change is not supported
The researcher multiplied the *recent* flow (~1.0–1.1M/yr) by 12 yr. The stock is really the sum of surviving past flows, and flows were much lower before 2019. I pulled the full world-export series from Comtrade (`mpcritic/ct846596_X_*.json`):

| Year | World units | of which China | China kg/unit |
|---|---|---|---|
| 2012 | 464k | 356k | n/a (no weight) |
| 2013 | 425k | 356k | 19 |
| 2014 | 630k | 492k | 32 |
| 2015 | 98k non-CN | CN units not reported (16.6 kt) | ~ |
| 2016 | 97k non-CN | CN units not reported (15.0 kt) | ~ |
| 2017 | 100k non-CN | CN units not reported (15.5 kt) | ~ |
| 2018 | 857k | 763k | 28 |
| 2019 | 840k | 719k | 105 |
| 2020 | 914k | 810k | 94 |
| 2021 | 1,198k | 1,064k | 91 |
| 2022 | 1,114k | 956k (estimated by Comtrade) | 101 |
| 2023 | 1,269k | 1,047k | 91 |

- For 2015–17 I imputed China at ~0.57M/yr (≈16 kt ÷ 28 kg). On that basis, cumulative exports 2012–2023 ≈ **9.7M units**. That is before any scrappage.
- With the researcher's own 7.6-yr NONROAD median, a large part of the 2012–2016 units is already gone.
- Units shipped before 2019 were much lighter (19–32 kg vs ~91–105 kg), so they are small/manual/kindling-type machines, not the 5–7 t hydraulic splitters the P1a/P1b throughput assumes.

**Revised:**
- Survival-weighted traded stock ≈ **7–9M**.
- Adding un-traded domestic production (US/EU makers such as MTD, Champion, Swisher and Posch sell domestically, and China sells domestically) plausibly brings it back to about **9–10M**.
- That is essentially the current workbook value of 9.43M. **Keep 9.43M, now justified by T1 unit flows, rather than raising it to 12M.**
- The annual-units recommendation (1.1M/yr) is fine as a 2021–23 figure, but it should not be multiplied by the life to get the stock.

### 8. [WEAK] HS 846596 import side not reconciled; one reporter anomaly unmentioned
- 2022 world *imports* are 4.93M units, versus 1.11M exports.
- **4.03M of the imports are the United Kingdom's**, at 0.37 kg and $3.2 per unit. That is clearly not log splitters: it is a misclassification or unit error.
- Excluding the UK, imports ≈ 0.90M, which is consistent with exports.
- The researcher's figures are unaffected, but the evidence file should state this so a reviewer does not find it first.

---

## B. Method critique

### 9. [ERROR] Chippers: the recommended 0.42M is the wrong size class for P5
- The researcher correctly notes that P5 is "Wood Chipper (portable segment)" at 363.5 kg/h. That is a small <25 hp machine (homeowner or small-contractor class).
- But the recommendation is **0.42M, derived only from the ≥25 hp commercial/arborist class** (dominated by 75–100 hp diesel drum/disc brush chippers doing several t/h), and says to use it "for whichever class the model adopts".
- The two classes differ by an order of magnitude in throughput. Pairing a large-class fleet count with small-class throughput is a units error in the model.

Further problems with this estimate:
- **Scaling proxy.** EPA's own growth surrogate for commercial lawn and garden equipment, which includes SCC 2265/2270004066 chippers, is the number of **landscaping establishments (NAICS 561730)**, not timber harvest (EPA-420-R-18-010, Table 3.5 and p.7). US chippers are overwhelmingly tree-care and utility-line-clearance machines. Roundwood share has no stated basis. GDP (US ≈ 25% of world at market exchange rates) or high-income urban tree-care activity is at least as defensible and gives a similar 0.3–0.4M. The value is not wrong in magnitude, but the justification needs to change.
- **Year mismatch.** The fleet is for 1998/2000; the roundwood share is for 2023. The US share of world industrial roundwood was higher around 2000, because US removals have fallen since the late 1990s. I did not re-open FAOSTAT for 2000, so treat this as unverified. A 2000-consistent share would *lower* the global figure. Growth of the US fleet since 1998 (EPA grows it by landscaping establishments) would *raise* it. The two partly cancel; state both.
- **Small class.** The small-class estimate (US ≈ 0.16M = 21.7k NONROAD commercial + 135k CARB-scaled) is mostly **shredders**, not wood chippers. CARB SORE merges "Chippers/Stump Grinders/Shredders".
  - In the 2001 CARB residential survey raw counts (SORE2020 Table A1, p.60), there were **2 gas chipper/stump-grinder households versus 44 gas shredder households** out of ~2,165.
  - CARB's own residential survey populations for the same merged category swing from 180k (2001) to 228k (2012) to 22k (2018, electric only) (Tables A3–A5, pp.62–63). The modelled 14,172 is a sales-reconciled figure, not a count.

**Fix:**
1. Decide the class first. If P5 stays at 363.5 kg/h (small class), IB20 needs a small-class fleet, which currently has no defensible T1 basis. The honest statement is "order 0.1–0.6M, very low confidence".
2. Alternatively, and my preference, re-specify P5 as the ≥25 hp arborist brush-chipper class with a throughput from Spinelli-type studies (several t/h) and keep **0.42M (range 0.3–0.55M)**, re-justified by landscaping/tree-care or GDP scaling.
3. Do not report 0.42M against 363.5 kg/h.

### 10. [ERROR / WEAK] Axes: the trade-based 0.89B is neither a floor nor clearly central. The unit conversion is the weakest link.
Recomputing from `mp/ct_820140_*.json`:
- **China itself reported units in 2021: 49,638,499 items for 34,990 t, i.e. 0.705 kg and $2.14 per unit.** China is the dominant exporter, so China's own unit mass should replace the US import mix (1.07 kg) for China's share.
- Alternative (a): China mean 2019–23 of 34,973 t ÷ 0.705 = **49.6M/yr** from China alone. The rest ex-machetes is ≈ 53.4 − 35.0 = 18.4 kt; at 1.07–1.89 kg that is 9.7–17.2M. Total **59–67M units/yr**, × 18 yr = **1.06–1.2B**.
- Alternative (b): the $2.14, 0.7 kg Chinese unit is typical of machetes, bill hooks and light hatchets, not felling or splitting axes (US exports average 3.1 kg; Canada's imports 1.9 kg). HS 820140 includes machetes: **US HTSUS separates 8201.40.30 "machetes" from 8201.40.60 "axes and adzes"**. So an unknown and probably large share of China's flow is machetes, which the researcher removed only for Colombia and El Salvador.

The machete-exclusion arithmetic mixes years: it subtracts 2022 COL+SLV from a 2019–23 mean. The 2019–23 COL+SLV mean is 8,755 t, which gives 53.4 kt. Immaterial, but fix it.

Direction of biases, net:
- Pushing the count **up**: the unmeasured domestic and informal production (Indian/African smiths, China domestic).
- Pushing it **down**: machete and bill-hook contamination, re-exports (NLD and others; 2022 world imports are 51.3 kt vs 63.5 kt exports), and an unsourced 18-yr life. A $2 axe head of low-grade steel is unlikely to have an 18-yr median life.

So the trade figure is **not a floor**. It is an unanchored central estimate with roughly ±2× uncertainty.

### 11. [WEAK → MISSED-SOURCE] The household method is more defensible as the central estimate and can be made much stronger
The researcher's household floor (608M farms × Malawi 49.3%) is a poor construction:
- Most of those 608M farms are Chinese and Indian.
- Farm is not the right denominator; the relevant population is households that use firewood.

A better denominator is **Stoner et al. 2021 (Nat. Commun. 12:5793), p.3: 2.1 billion [1.8–2.4] rural people mainly using polluting cooking fuels in 2020**, plus 0.7 billion [0.5–1.1] urban (mostly charcoal, which needs no axe). This is T2, peer-reviewed, WHO-data based, and I verified it in the PDF.

Ownership rates now available from three T1 LSMS-ISA survey reports (all verified):

| Survey | National | Rural | Urban | Locator |
|---|---|---|---|---|
| Malawi IHS3 2010/11 | 49.3% | 53.2% | 27.9% | Table 7.7 p.110 |
| Malawi IHPS 2010 / 2013 / 2016 | 50.3 / 50.3 / 42.4% | 51.5 / 50.7 / 45.5% | 42.4 / 48.1 / 28.7% | Table 7.2a p.64 (shows a declining trend) |
| Ethiopia ESS 2015/16 | 33.5% | 40.7% | 30.0% small towns, 9.2% large towns | Table 3.4 p.25 |

Household arithmetic:
- 2.1 bn rural ÷ ~4.7 persons per household ≈ 450M households, × 40–53% ≈ **180–240M** axe-owning rural households.
- Urban solid-fuel users: 0.7 bn ÷ 4.5 × ~10–28% ≈ 15–45M.
- High-income wood-using households: US 11.1M (RECS 2020 CE7.2), plus EU, Russia, Canada, Japan, etc.; order 30–60M. Not sourced here.
- Total: **≈ 0.23–0.35B households owning ≥1 axe.** The LSMS "axe" item includes hatchets, since there is no separate item in either questionnaire.

The number of axes per owning household is unknown (≥1). A value of 1.5–2 is plausible but unsourced.

**Reconciliation.** The trade route (0.9–1.2B) and the household route (0.25–0.35B households; ~0.4–0.6B axes at 1.5–2 per household) differ by about 2×. The gap is most plausibly explained by machete contamination and an 18-yr life that is too long.

**Recommendation:**
- Central for **IB18+IB19 combined ≈ 0.6B** (the workbook convention of averaging equal-standing points: (0.3 + 0.9)/2 = 0.6B).
- Range **0.25–1.2B**, carried as an explicit sensitivity.
- Split by the existing ratio: **IB18 ≈ 390M, IB19 ≈ 215M** (−66% vs the workbook), instead of 580/320M.
- The handle pool (shared across all four axe/hatchet tool_ids) should be run at both ends of the range.

Two further points:
- The researcher's 300M should be relabelled **"households owning ≥1 axe, a lower bound on units only within its denominator"**. It is not a global floor, because the Malawi rate is applied to Chinese and Indian farms.
- The SOFO 2022 "2.6 billion" figure (abstract_only, HTTP 403) should be replaced by Stoner et al. 2021, which I verified.

### 12. [WEAK] Splitter life: 12 yr is acceptable, but the 19.5-yr CARB bound is inflated
- SORE "2018 new sales" are flagged "*approximate estimates*" (Table 9 footnote).
- SORE's survival curves exceed 1.0 in the first years (p.17), because first-year sales under-count units entering the fleet. That means stock ÷ first-year sales **overstates** mean life.
- Including the 2,000/yr electric sales against the same stock gives 107,033 / 7,480 = **14.3 yr**.
- CARB's own residential survey counts of gas splitters swing from 132,337 (2001) to 129,093 (2012) to 11,025 (2018) (Tables A3–A5). The 2001 figure rests on ~36 respondent households (Table A1). So the CA stock itself is uncertain by more than 2×.

The bracket should be **7.6–14.3 yr**. The 12-yr choice survives, and the 15 → 12 change is fine.

### 13. [OK] CA→US household scaling (127.6M / 13.1M)
The order of magnitude is consistent with SORE Fig. 5 (CA ≈ 13.0–13.1M households in 2018). Fine as used, and flagged low.

### 14. [WEAK] Splitters: the US cross-check (3.7M ≈ ⅓ of wood-using households) is circular
It uses the same flow × 12 as the estimate. With a cumulative-flow method (finding 7), US imports should also be summed over years. It remains a plausibility check only.

---

## C. Missed sources and follow-ups

15. **[MISSED-SOURCE] More LSMS-ISA countries.** The Tanzania NPS, Uganda UNPS and Nigeria GHS published reports I checked (Uganda UNHS 2016/17, Uganda AAS 2019, Tanzania EPAR/NPS 2008/09 Section F) contain **no axe tabulation**. Axe ownership is only available by computing it from microdata asset modules. For example, the Malawi IHS4 household questionnaire item 603 "AXE" is in `mpcritic/ihs4_47112.txt`. Computing weighted ownership from IHS4/IHS5 (Malawi), ESS 2018/19 (Ethiopia) and the Tanzania/Uganda agricultural asset modules is roughly a half-day of Stata/R work, and would give a multi-country, T1 axe-ownership rate. Highest-value follow-up.
16. **[MISSED-SOURCE] US HTS 10-digit splits.** 8201.40.3000 (machetes) vs 8201.40.6000 (axes) and 8465.96.0015 (log splitters), via USITC DataWeb (free login) or the Census API (free key). These directly quantify the machete share in the US import mix and give clean US log-splitter unit imports.
17. **[MISSED-SOURCE] India/China domestic axe production.** A search turned up nothing usable. Chinese B2B listings are T6 and have no aggregates. India ASI product-level output (ASICC codes) may list axes; not checked. Low expected yield; state this as a limitation rather than chase it.
18. **[MISSED-SOURCE] EPA MOVES nonroad default populations for 2020** for SCC 2270004066 and 2265004066 (grown from base year by landscaping establishments). These would remove the 1998/2000 base-year problem. The MOVES default database is public (nr_base_pop / growth tables).
19. **Not found (confirmed dead ends):**
    - Chipper unit sales from Vermeer, Bandit or Morbark (private companies, no unit disclosures; search found only T6 market-share claims).
    - Chipper knife production.
    - Fiskars unit sales. Fiskars AR2024 contains none.

---

## Verdict: **ACCEPT WITH FIXES** (chippers: NEEDS MORE WORK on class definition)

Required fixes:
1. **IB21:** keep **9.43M** (supported by the cumulative 2012–23 T1 export flow of ~9.7M before scrappage plus domestic sales), not 12M. Report the export time series. Life 12 yr, bracket 7.6–14.3 yr.
2. **IB20:** resolve the class mismatch with P5 before adopting any number. For the ≥25 hp class, use 0.42M (0.3–0.55M), re-justified by EPA's landscaping surrogate or GDP rather than roundwood, and noting the year mismatch. For the small class, state "no T1 basis, 0.1–0.6M" and note that the CARB category is shredder-dominated.
3. **IB18/IB19:** replace "0.89B central, 300M floor" with a two-method bracket. Household method: Stoner 2.1bn rural × LSMS-ISA 40–53% (Malawi ×2 surveys, Ethiopia). Trade method: with China's own 0.705 kg/unit and an explicit machete caveat. Central **~0.6B combined (IB18 ≈ 390M, IB19 ≈ 215M)**, sensitivity 0.25–1.2B, flagged very low confidence. Replace the SOFO citation with Stoner et al. 2021.
4. Add the Malawi rural/urban values and the IHPS trend to the datapoints CSV. Fix the machete-year mixing. Note the UK HS 846596 import anomaly and the LPG duplicate in NONROAD.

Follow-up tasks, in priority order:
- (a) Compute axe ownership from LSMS-ISA microdata for 4–6 countries.
- (b) Pull USITC DataWeb 8201.40.30/.60 and 8465.96.0015 units, 2015–2024.
- (c) Pull MOVES default 2020 chipper populations.
- (d) Retry EU PRODCOM 28491275 through the Eurostat bulk download (not the API).
