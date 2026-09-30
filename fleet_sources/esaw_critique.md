# Critique: electric woodworking saws and blades (esaw)

**Reviewer:** adversarial critic, 2026-09-26.
**Inputs reviewed:** `esaw_evidence.md`, `esaw_datapoints.csv`, `esaw_recommendations.csv`, `esaw_src/` (CPSC texts and Comtrade/Eurostat JSON, recomputed).
**New data points:** `esaw_critic_datapoints.csv`.
**New raw pulls:** `esaw_critic_src/`, which holds the METI 2020 yearbook, Census HH-1, and the LeadLeo 2021 PDF with extracted text.

## Verdict: ACCEPT WITH FIXES

The anchors are real and the researcher quoted them correctly. I checked every CPSC figure against the text, and all the arithmetic reproduces. The fleet numbers (IB14 to IB17) are defensible at the stated confidence once three problems are reframed:
- The table-saw triangulation is not independent.
- China's domestic market is omitted, and US-scaling uses the wrong share.
- The CPSC 2003 life figures are undocumented.

The circular-blade pool is the weakest item. It measures the wrong population: steel-edged blades, while the model's blade life is for carbide-tipped blades. Its 173M/yr should be kept only as an order-of-magnitude placeholder with a stated range.

---

## Findings

**F1 [OK]: the CPSC 2023 SNPR figures are correct.**
- Table 3 gives 1003.9 / 820.3 / 866.5 (in 10,000s) for 2021 / 2017 / 2010.
- Sec. 4 gives shipments of 429k-825k (2002-17) and 746k-995k (2018-20), a unit mix of 79/12/9%, lives of 10/17/24 yr, and 2017 in-use of 5.35M / 1.4M / 1.46M (18% cabinet).
- Evidence: `esaw_src/snpr2023.txt` lines 459-483 and 1232-1278; 88 FR 74908.
- The IEc (2016) figures are also correct: 625,000 in 2014 (Exhibit 3) and 825,940 imported units in 2014 (`cpsc_mkt.txt` l.677, 722).
- The PTI claim of a 7.5-yr bench-saw life is confirmed (SNPR l.1712).

**F2 [OK, minor WEAK]: the CPSC 2003 figures are correct, but the life and in-use estimates are undocumented.**
- Table 1 (cont.), p.10, row 832 reads: 48% of households, 50M in use, 12 yr. Rows 841 (bench/table) and 842 (band) show N/A for households and in-use, and 15 yr for life.
- Footnote 5 (Table 3, p.14) calls the in-use estimates "very imprecise".
- Weakness: the Table 1 note says derivations are in the Methodology Section, but that section (pp.15-16) covers only NEISS and the Injury Cost Model. Nothing there explains how the lives or in-use counts were derived.
- The 12- and 15-yr lives are therefore CPSC assertions without a method. Say so in the paper.
- The 12 yr is best described as "estimated useful product life", which is CPSC's expected-life concept, not a stock/sales ratio.
- Evidence: `esaw_src/hs2003.txt` l.320-345, 574, 627-726.

**F3 [OK]: the US household counts are verified.**
- HH-1 gives 2001 = 108,209k and 2022 = 131,202k households. The researcher's recalled 108.2M and 131.2M are exact.
- Change `NEW_hh_us` to verified = read_primary.
- Internal consistency is good: 50M / (0.48 × 108.2M) = 0.96 saws per owning household, so treating ownership × households as a unit count is sound.
- Evidence: www2.census.gov/.../hh1.xls, rows "2022" and "2001c".

**F4 [ERROR, medium]: the IB16 "two methods" are one method with two denominators.**
- Method (b) is 6.8 × (0.87/3.162) × (10.04/0.87). The 0.87 cancels, leaving 10.04 / (3.162/6.8) = 10.04 / 0.465 = 21.6M.
- Both (a) and (b) are therefore US stock ÷ US share. They differ only in the share:
  - (a) uses US share of world imports, 0.34. This is deflated by intra-EU re-export double counting, which inflates the global figure.
  - (b) uses US imports ÷ CN+TW exports, 0.465. This ignores EU and Japanese domestic production and China's domestic market, which deflates the global figure.
- **Fix:** present 21.6-29.5M as a bounded range from a single US-scaling method. The central 25.5M can stand, but drop the word "triangulation".
- Also, `current_value` 33.0 does not match `Chipping V6 - R_Input_Tools.csv`, where tablesaw_residential + tablesaw_industrial = 21.55 + 9.23 = 30.78M. The change vs the model input is -17%, not -23%.

**F5 [WEAK, medium]: IB14 omits China's domestic market and the non-Chinese producers, and US-scaling uses the wrong share.**
- China's domestic market:
  - LeadLeo (2021, T5), p.24: 2020 power-tool exports were 288.8M units, **85% of production**.
  - The CEEIA Electric Tool Branch (via trade press, snippet only) puts domestic sales at 10-15%.
  - Applied to hand-held saws, that adds about 6.9M/yr (2019) and 8.3M/yr (2022) to the flow.
- Vietnam's exports of 1.19M (2022) are also omitted.
- Japan's own production is immaterial: METI 2020 electric saws production was 255,386 units (yearbook PDF p.30).
- Stock/flow: 2019-22 was a DIY-boom peak, and sales were growing. In that case stock < flow × mean life. CPSC's own table-saw ratio is 11.5 / 12.1 = 0.95.
- Revised (a): (flow incl. China domestic) 13.7M/yr × 12 × 0.95 = **157M**.
- Revised (b): US-scaling should divide by US share of *global consumption*, not of China's exports.
  - US apparent consumption is 15.77 − 0.88 = 14.89M.
  - Global consumption is 43.57 + 6.9 = 50.5M, so the US share is 0.295.
  - 63.0M / 0.295 = **214M**.
  - The researcher's 175M, using 0.36, is the low end of (b).
- **Revised IB14: ≈175M, range 140-215M** (mean of 157 and the (b) midpoint of about 194). The researcher's 158M is inside this range but at the low side.
- Confidence stays medium-low.
- (a) and (b) are only partly independent: both rest on CPSC 2003 and on China's 846722 exports.

**F6 [WEAK, medium]: the circular share of HS 846722 comes from EU import mix and is applied worldwide.**
- The EU "other saws" line (84672290: jig, sabre and reciprocating saws) is 58% of EU imports. The US, with timber-frame construction, probably has a higher circular share.
- US HTS does split this line: 8467.22.00.20 Circular / .40 Chain / .70 Recip & jig / .90 Other, all in No. (USITC HTS REST, confirmed).
- **Fix:** get US units by suffix (DataWeb). The US is about 30% of world demand, so a US-specific share would materially firm up (a).
- Cordless saws are correctly inside 846722 (8467.2 covers self-contained electric motors, battery included).
- Electric chainsaws are also inside 846722. The researcher correctly removed them via CN 84672210.

**F7 [WEAK, low]: the IB15 mitre derivation mixes markets.**
- The EU stationary-circular share (0.713, CN 84659120) has the US table-saw share (0.275) subtracted from it.
- A plausibility check against the US import mix (3.16M = table 0.87 + mitre + band + scroll + radial) is consistent with a mitre share of about 0.4-0.45, so 36M is not implausible.
- The 12-yr life is borrowed from the portable circular saw.
- **Fix:** HTS 8465.91.00.47 "Miter saws" (No.) exists (confirmed). It is the single highest-value missing number for IB15. Keep 36M at low confidence.

**F8 [OK/WEAK]: IB17 bandsaw 8M is reasonable, but the upper range of 15M is not supported.**
- The researcher's upside risk is "industrial bandsaws built and used domestically". That risk is small in *unit* terms:
  - Eurostat counts about 393,000 enterprises in all EU wood-based industries in 2020, including paper and printing.
  - Even 1-2 bandsaws each is under 1M units.
- **Fix:** give the range as 6-10M.
- The 15-yr life is from CPSC 2003, so it is undocumented (see F2).
- HTS 8465.91.00.12 "Band saws" (No.) exists, and 8465.91.00.27 "Sawmill machines" would capture band sawmills separately.
- SP2 = 0.4 remains an unsourced assumption.

**F9 [ERROR, high]: the circular-blade pools use the wrong product population.**
- **The model's blade life is for carbide.** In `circular_saw_blade_life_sources.md`, the model's `blade_tablesaw`/`blade_skillsaw` lives (180/240 h) come from Kminiak et al. (2015), which studied **carbide-tipped** blades.
- **Carbide blades are excluded from the pool.** Carbide-tipped blades fall in HS 8202.39 (US 8202.39.00.70 "Other", after .10 diamond and .40 diamond cores), and the pool is built only on HS 8202.31 (steel working part). That line includes HSS and metal-slitting blades: Germany exports 6.08M kg at about $28/kg.
- The pool and its life parameter therefore describe different blades. The researcher flagged the exclusion but treated it as "roughly offsetting". There is no basis for that.
- **The "upper bound" is inflated.** It uses world *exports* of 820239 (133.1M kg). World *imports* are only 71.4M kg, and China alone reports 103.2M kg of exports, mostly diamond masonry blades. The imports-consistent all-other figure is 37.01M / (9.11/71.4) = **290M/yr**, not 541M.
- **Fix:**
  - (i) State the pool as a range for wood-relevant circular blades, about **85-460M/yr**. The low end is half the steel line (metal-cutting removed) with no carbide added. The high end is all steel plus all non-steel (170M + 290M).
  - (ii) Keep 173M only as a flagged placeholder. The order of magnitude, 10^8/yr versus the current 10.5M, is robust.
  - (iii) Obtain US 8202.39.00.70 and 8202.31 units, and rebuild the pool as steel(wood share) + .70.
- The fleet-proportional split (125/28/20) is an assumption and should be labelled as one.

**F10 [WEAK, medium]: POOL_blade_bandsaw (13.38M) is still unsourced, and its check is circular.**
- "8M × 1.5 blades/yr" relies on an assumed 1.5.
- US HTS 8202.20.00.60 "Other" (non-metal-cutting) is reported in No. **Fix:** get it from DataWeb.
- PRODCOM 25732020 (26.9M kg) is dominated by bimetal metal-cutting blades and should not be converted with the US mixed unit mass.

**F11 [OK]: several of the researcher's claims about sources hold.**
- MA333D is Construction Machinery (census.gov 2009 MA333D table), and the CIR program has been terminated. No CIR power-tool unit series is reachable online.
- The Census trade API does now require a key: tested, it returned "Missing Key".
- Economic Census 333991 product lines give values, not units, and US production is small anyway.

**F12 [MISSED-SOURCE]: sources not used by the researcher.**
- **METI Current Production Statistics** (machinery yearbook, table 28) has an "Electric saws" row in units: production 255k and sales 749k in 2020. It is useful for Japan but does not split circular from other saws.
- **LeadLeo 2021 / CEEIA:** China's export share of production, and China at about 68% of global power-tool output (p.19). This is the first sourced handle on the omitted Chinese domestic market.
- **Eurostat SBS** enterprise counts, used as a bound on industrial bandsaws.
- **Not found:** HIRI tool-ownership data (not publicly reachable), and a PRODCOM unit series for EU stationary saws (28491233/35/37 are suppressed; confirmed in `prc2.json`).

---

## Revised recommendations

| ID | Researcher | Critic | Note |
|---|---|---|---|
| IB14 | 158M | **175M** (140-215) | Adds China's domestic market; US share of consumption; stock/flow 0.95 |
| IB15 | 36M | 36M, low | Pending HTS .47 |
| IB16 | 25.5M | 25.5M (21.6-29.5), one method | Current value is 30.78M in the Tools CSV, so the change is -17% |
| SP1 | 0.18 | 0.18 | OK |
| IB17 | 8M | 8M (6-10) | Upper range cut |
| POOL circular (sum) | 173M/yr | 173M placeholder, range 85-460 | Wrong material class; rebuild on 8202.39.00.70 |
| POOL bandsaw | 13.38M/yr | 13.38M, unsourced | Rebuild on 8202.20.00.60 |

## Follow-up tasks
1. Pull USITC DataWeb (free login) for 2019-2023 US imports, in units, of:
   - 8467.22.00.20 / .70 / .90
   - 8465.91.00.12 / .36 / .47 / .49
   - 8202.31.00.00 and 8202.39.00.70
   - 8202.20.00.30 / .60

   This one pull fixes F6, F7, F9 and F10.
2. Replace the T5 LeadLeo figure with the CEEIA Electric Tool Branch annual statistics (T4) for China's export and domestic split.
3. Re-label the triangulation for IB16, and update `current_value` to 30.78M.
4. In the paper, state that the CPSC 2003 lives and in-use counts have no published method.
