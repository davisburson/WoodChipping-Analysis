# Critique: chainsaw fleet research (IB06–IB12)

**Reviewer's approach**
- I recomputed every Comtrade and Comext total from the researcher's own JSON pulls (`ct_846781_*.json`, `comext_chainsaw_ts.json`).
- I re-read CARB SORE2020 (`mp/sore2020.txt`, from the same PDF) and EPA NR-005d / NR-006e.
- I queried Eurostat PRODCOM (DS-059358) directly.
- I pulled the CARB 2021 SORE SRIA.
- New data points are in `chainsaw_critic_datapoints.csv`. Local copies are in `critic/`.

## Findings

**1. [OK] Transcriptions and arithmetic check out.**
- Comtrade HS 846781 exports: 10.91 / 15.33 / 12.99 / 13.14M. Imports: 15.20 / 13.63 / 12.08M.
- EU-member imports: 4.56 / 4.56 / 3.74M. The non-EU plus extra-EU totals of 14.36 / 12.06 / 10.86M are exact.
- Comext CN 84672210 and CN 84678100 series match to the unit.
- CARB Table 7 figures (1,417,055; 763,029; 836,104; 450,210) and Table 9 figures (201,000 / 144,000) match (PDF p.19, p.24). Row order in the scrambled Table 9 layout is consistent.
- The 10.05 / 10.85 / 8.93 ratios, the ×8.27 population scaling, and the NONROAD rows (5,150,700 + 159,300 + 560,500 + 29,500 = 5.90M; NR-006e appendix) are correct.
- NR-005d: 39.2 hr ÷ (13 hr/yr × 0.70) = 4.3 yr, as stated.

**2. [ERROR, med] India is kept in the central petrol-sales figure.**
- Comtrade net weights show India's "units" weigh 0.69 kg (2021), 0.38 kg (2022) and 0.44 kg (2023). A complete saw is about 5.8 kg (China's export mean).
- India's 1.6–2.7M "units" are therefore parts. On a weight basis India imported about 0.19M saws per year (netWgt 1,104 / 1,023 / 1,081 t ÷ 5.8 kg).
- **Fix:** replace India's units with 0.19M. The de-duplicated traded flow becomes 12.95 / 9.52 / 8.57M, **mean 10.35M** (not 12.4M).
- A cruder weight-adjusted variant, which also replaces the implausible kg/unit rows for Nigeria, Thailand, Indonesia and Mexico, gives a mean of 12.0M. The traded flow is about 10–12M.
- Also note that 0.65–1.25M of non-EU import quantity each year is UN-estimated (`isQtyEstimated`).
- US 2023 imports of 0.589M at 8.6 kg/unit look under-reported (about 0.87M on a weight basis). Don't use 2023 for the US cross-check.

**3. [ERROR, med] The allowance for untraded domestic consumption is far too small.**
- The researcher allowed 1.5–2M for **all** untraded consumption (China, EU, US, Brazil, Japan).
- China alone had about 3.26M domestic apparent consumption in 2022. The source (chyxx.com, T5) gives production 13.49M − exports 10.34M + imports 0.12M. Its export figure matches Comtrade (10.351M), so the series looks customs-anchored.
- PRODCOM 28241260 (T1) gives EU petrol-saw sold production of 2.10M (2021), 1.57M (2022) and 1.03M (2023). Less extra-EU exports, EU-made saws consumed in the EU were ≤1.6 / 1.1 / 0.55M.
- **Revised IB06:**

  | Component | M/yr |
  |---|---|
  | Traded (India-corrected) | 10.35 |
  | China domestic | 3.1 |
  | EU domestic | 0.8 |
  | US domestic | 0.4 |
  | Brazil, Japan and other | 0.3 |
  | **Total** | **~15** |

  Range 12–18M. The researcher's 14M is close, but only because errors 2 and 3 roughly cancel. The derivation must be rewritten.

**4. [MISSED-SOURCE, med] PRODCOM is accessible. The researcher said it was not.**
- Dataset: `DS-059358` (Eurostat Comext API).
  - 28241260 = non-electric chainsaws.
  - 28241123 = electromechanical chainsaws.
- EU electric-chainsaw production is 0.36–0.65M/yr (2016–2024), at €190/unit in 2023 against import unit values of €31–48. The researcher's EU electric cohort ignored it.
- EU apparent electric consumption, 2017–2025:
  - 1.53, 1.68, 1.63, 1.68, 2.89, 3.48, 3.72, 4.49, ~5.1M.
  - Total **26.2M** (the researcher had 21.6M).
- EU electric stock is about 26.2 × 0.85 + ~3M pre-2017 ≈ **25M** (not 20M).

**5. [WEAK, med] IB09: 10 yr is right for California but too high for the global mix. The CARB survival curves quantify the gap.**
- CARB Table C2 (PDF p.74) gives steady-state stock per unit shipped (peak cohort) as follows. Each segment's cohort peaks some years after sale because age-1 survival is 1.35 / 3.05 / 3.5 / 2.6, reflecting the "first year sales" lag.
  - **Residential 12.7 yr**, peak at age 4.
  - **Commercial 6.3 yr**.
  - **Vendor 5.1 yr**.
  - **Electric 8.3 yr**.
- The CA gas ratio of 10.85 lies between these, which fits CA's residential dominance. SRIA Tables A-5 to A-8 show 89.1% of CA non-preempt chainsaws are resident-owned (2,315,631 of 2,598,721 in 2022).
- Globally, forestry is the largest segment. Freedonia's press release (T5) says forestry saws need replacement every 6 months to 2 years. China's and developing-country demand is largely farm and forestry use.
- **Fix:** weight the segment values.
  - About 50% professional gives **9 yr for petrol** (0.5 × 12.7 + 0.5 × ~5.7).
  - Use **8 yr for electric**.
  - Keep the 6–11 range.
- Also caveat that Table 9 sales are "approximate estimates". If they are first-model-year sales rather than full annual shipments, the true CA ratio would be even lower. The fit with the survival curves suggests they are shipments, but CARB does not say so explicitly.

**6. [WEAK, low] CARB's own survey uncertainty is not propagated.**
- Table 12 (PDF p.27): model 3,518,982, CSUF survey bounds 2,618,442–4,872,593 (−26% / +38%).
- That figure also differs from the Table 7 sum (3,466,398) by 52,584 without explanation.
- CARB electric populations are real survey counts (cord and battery combined, p.15 step 1), modelled forward. They are not synthetic.
- "Chainsaws Preempt" (farm/construction, federally preempted) is correctly included.
- CARB's "chainsaw" definition (a rotating toothed chain) would include pole saws with chains. This is minor.

**7. [WEAK, med] IB07 electric sales cut to 8M is not supported. Revise to about 9M (range 7–12M).**
- The EU alone had apparent consumption of 3.7M (2023) to 4.5M (2024), including production.
- EU per-capita electric sales in 2018 (1.68M ÷ 447M = 3.8 per 1,000) matched the CA-scaled US figure (1.19M ÷ 327M = 3.6 per 1,000). If the US tracked EU growth (×2.7 from 2018 to 2024), US sales are about 2.5–3M, not "~2M". The researcher's growth to 2M is unsourced.
- The rest of the world stays an assumption (~2M).
- The workbook's 9.375 is within range, so keep it or use 9.

**8. [OK, low] Re-export double counting is small.**
- Hong Kong imports 7–14k/yr, Singapore 50–124k, UAE <10k.
- Using EU extra-EU imports instead of member imports correctly removes intra-EU re-trade.
- The remaining double count is EU extra-EU re-exports of Chinese saws to non-EU importers such as Ukraine: ≤0.48M/yr. That is within the noise.
- Exports-side cross-check: non-EU exporters 11.9M plus EU extra-EU 0.47M plus confidential German exports ≈ 13M (2023). This is consistent with the imports side.

**9. [OK/WEAK, low] The stock = sales × ratio method with growing electric sales.**
- The researcher correctly rejected steady-state 8M × 10 for electric and used a cohort sum. This is fine.
- The 0.85 average survival fits the CARB electric curve for a 0–8-year cohort weighted toward recent years.
- **Revised electric stock:**

  | Region | Electric stock (M) |
  |---|---|
  | EU | ~25 |
  | US (10.6M in 2018, grown) | ~15 |
  | Rest of world (assumption) | ~15 |
  | **Total** | **~55M** (range 40–75M) |

**10. [WEAK, low] IB08 battery share of 0.5 is still unsourced. Acceptable if flagged.**
- No T1–T4 source splits battery from corded:
  - CARB and the SRIA do not split them.
  - CN8 has no split.
  - Freedonia's Dec 2021 release is qualitative only ("producers are expected to phase out" corded).
- The EU unit-value split can be used as supporting evidence: imports at €31/unit (2025) point to corded or bare-tool saws; EU production at €190/unit points to pro battery saws.
- Keep 0.5 (range 0.3–0.8).

**11. [MISSED-SOURCE, low] Company filings: nothing that gives chainsaw units, as the researcher found.**
- STIHL FY2017 press release: ">10 million engine units" across **all** products (T3). This is only an upper bound. STIHL's Qingdao output is already inside China's exports.
- Blount FY2005 10-K: 27% of chain sales to OEMs, 73% replacement. This belongs in the chain pool, not the fleet.
- Husqvarna publishes no unit figures.
- Chervon HKEX prospectus: the downloaded parts (`chainparts_chervon_2x.pdf`) are Appendices I–II only. The "Industry Overview" (Frost & Sullivan) section, which may give OPE units by power type, has **not** been checked. This is the best remaining hope for a battery/corded split.

**12. [MISSED-SOURCE, low] National customs data at 8–10 digits.**
- The US Census API returns `missing_key`. A free API key would unlock HTS 8467.22.00xx (electric chainsaw, US unit imports) and fill the US electric gap with T1 data.
- China's customs 8-digit code for electric chainsaws was not reachable.
- The METI yearbook link returned a non-PDF.

**13. [OK] IB10 petrol installed base.**
- With revised IB06 = 15M and IB09 = 9 yr: **135M** (range 72–198M). This is essentially the researcher's 140M.
- Per-capita sanity check:
  - US ≈ 18M (55 per 1,000) and EU ≈ 35M together leave about 80M for the other 6.9bn people (≈12 per 1,000).
  - China at ~3M/yr × ~6 yr ≈ 18–20M.
  - This is plausible.

## Revised recommendations

| ID | Researcher | Critic | Range |
|---|---|---|---|
| IB06 petrol sales | 14 M/yr | **15 M/yr** (new derivation) | 12–18 |
| IB07 electric sales | 8 | **9** | 7–12 |
| IB09 ratio | 10 | **9 petrol / 8 electric** (or 9 single) | 6–11 |
| IB10 petrol stock | 140 M | **135 M** | 72–198 |
| Electric stock | 50 M | **55 M** | 40–75 |
| IB08 battery share | 0.5 | 0.5 (flagged assumption) | 0.3–0.8 |
| IB11 battery stock | 25 | **27.5** | — |
| IB12 corded stock | 25 | **27.5** | — |

## Verdict: **ACCEPT WITH FIXES**

The headline numbers survive; the derivations do not. Follow-up tasks:
1. Rewrite the IB06 derivation. Use India's weight-equivalent (0.19M, not 1.6–2.7M). Add China domestic consumption (3.1M, T5, flagged) and EU domestic from PRODCOM 28241260. Cite PRODCOM as T1.
2. Add EU PRODCOM 28241123 production to the EU electric cohort (EU stock ~25M).
3. Replace the single 10-yr IB09 with CARB-survival-curve segment ratios (12.7 residential / 6.3 commercial / 5.1 vendor / 8.3 electric) and a stated global professional share. Cite SRIA Tables A-5 to A-8 for CA's 89% residential mix.
4. Report the CARB survey bounds (Table 12) as the uncertainty on the US cross-check.
5. Get a free US Census API key and pull HTS 8467.22 10-digit electric-chainsaw imports in units.
6. Fetch the "Industry Overview" chapter of the Chervon HKEX prospectus (Dec 2021) for Frost & Sullivan OPE unit figures and a battery/corded split.
7. Drop the worldmetrics (T6) row from any citation list.
