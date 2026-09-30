# Reproducibility check: cards_chainsaw.md (2026-09-29)

Scope: I used only CARD_STANDARD.md, cards_chainsaw.md, cards_chainsaw_inputs.csv and the links on the cards. I did not open the older evidence or critique files. Everything was re-queried or re-downloaded into `fleet/check/`: Comtrade preview JSON, Comext/PRODCOM JSON, the Census API (key passed only through an environment variable, never written to disk), the CARB SORE2020 techdoc PDF, the CARB SRIA PDF, EPA NR-006A, the Zhiyan page, the FAO, USFS and NIFC PDFs, the Chervon prospectus and the Martin (2022) DOI page. Scripts: `check/ib06.py`, `check/ib09.py`, plus inline checks.

## Summary of verdicts

| Card | Verdict | Main issue |
|---|---|---|
| IB06 | REPRODUCED-WITH-FIXES | China's imports are counted twice (they are in A and also in C); a locator needs fixing |
| IB07 | REPRODUCED | Rest of world could be sourced; the judgement band looks low |
| NEW_pro_share | REPRODUCED-WITH-FIXES | Two sources of unequal standing and year; EPA's figure covers lawn-and-garden saws only |
| IB09 | REPRODUCED-WITH-FIXES | Rounding slip (10.75, not 10.76); state the in-use-vs-in-channel convention |
| IB10 | REPRODUCED | Follows IB06/IB09 fixes |
| IB11+IB12 | REPRODUCED-WITH-FIXES | Census API has 2010-2012 US data (the card says it starts in 2013) |
| IB08 | REPRODUCED (as an assumption) | Breaks rule 4 by design; say so explicitly |
| POOL_chain_production | REPRODUCED-WITH-FIXES | Nearly all of A is Comtrade-estimated weight, not just Switzerland's; the producer rule is fragile |
| POOL_chain_spares | REPRODUCED-WITH-FIXES | Central value contains an assumption (D); range pairing is slightly inconsistent; a quote needs fixing |
| POOL_chain_wear | REPRODUCED (analytical) | Needs a textbook citation; residential bias runs the other way |
| POOL_chain_total | REPRODUCED-WITH-FIXES | Input B (2/12) has no link or locator on the card |

---

## IB06: Petrol chainsaws sold per year = 14.1M

**Standard compliance.** 4 inputs, all with links and locators. There is one cleaning rule, and its effects are shown. The years match, except that C covers 2022 only; the card says so. Cross-checks are kept separate and the weak point is stated. Pass.

**Reproduction.**
- **A:** re-queried both Comtrade preview URLs (161 and 159 records; no EU aggregate reporter 97; no duplicate reporters). With the 27 EU member codes excluded, I get 134 reporters in 2022 and 132 in 2023. Raw sums are 9,071,093 and 8,346,166. **Applying the stated rule gives 7,835,651 and 6,670,238, which matches the card exactly.** The rule changed 60 records in 2022 and 68 in 2023, as the card says. The named largest changes also match: India 2,714,926 -> 176,327; Indonesia 119,058 -> 518,143; Thailand 66,732 -> 429,888; Japan 2023 397,529 -> 196,511.
- **Rule divisor:** China 2023 exports are 10,694,869 units and 62,169,907 kg, which is 5.813 kg/unit. The weight is reported, not estimated. Matches.
- **B and D:** Comext and PRODCOM values all match to the unit: 2,990,453 / 2,510,226; 1,567,918 / 1,025,029; 482,934 / 473,113. The Germany claim also holds: the DE query for flow 2 on CN 84678100 returns an empty `value`.
- **C:** "需求量约为326.4万台" is on the page, and so are 1348.71万 production, 1033.88万 exports and 11.57万 imports.
- **Equation:** 15.175 / 12.996, mean 14.09. Reproduced.

**Fixes.**
1. **Double count (−0.10M).** C is apparent consumption, which includes China's imports: the card's own cross-check computes 13.487 − 10.339 + 0.116. China is also a non-EU Comtrade reporter, so its imports are in A as well: 115,691 in 2022 and 90,854 in 2023. Use either C = production − exports = 3.148M, or drop China (156) from A. Either way the result is 14.09 -> **13.99M**.
2. **Locator for C.** The page has no "油锯产量" heading; that word appears only in the keyword line. The quoted sentence appears in the lead paragraph, and again in section "四、发展现状" in the paragraph beginning "据资料显示，2022年，我国油锯产量约为1348.71万台".
3. **Cleaning-rule text.** In 2023, Bolivia (12,683) is also a record with a quantity but no weight, alongside Australia, Mexico and Ghana.
4. **Script link.** 134 records per year cannot be cleaned by hand in ten minutes. Link or paste the roughly 15-line script next to the rule.

**Judgement calls a reviewer will raise.**
- The 3-10 kg band and the 5.8 kg divisor are robust:
  - A varies by ±0.2M across bands of 2.5-12, 2-15 and 4-8 kg.
  - A divisor of 5.0 or 6.5 kg moves A by ±0.35M in 2022 and ±0.3M in 2023.
  - Suggest one sensitivity line.
- US re-exports of petrol saws (Census Schedule B 8467.81.0000, DF=2) are 43,560 in 2022 and 32,841 in 2023. They are counted at the US and again at the next importer. That is small, but IB07 subtracts re-exports and IB06 does not, which is inconsistent.
- US domestic exports (DF=1) are 401,088 in 2022 and 333,466 in 2023. They are sourced evidence that US production exists, which is useful in the "Not in the number" line. US domestic sales of US-made saws remain unsourced.

## IB07: Electric chainsaws sold per year, EU + US = 6.3M

**Standard compliance.** 5 inputs with links. The years match, and the weak point and cross-checks are present. The low end of the range ("pole saws, unquantified") has no rough size. Rule 4 asks for one; give it.

**Reproduction.** All five series match to the unit:
- Comext flows 1 and 2: 3,605,971 / 3,793,674 imports and 692,131 / 660,503 exports.
- PRODCOM: 563,505 / 588,869.
- Census imports (GEN_QY1_YR): 3,051,515 / 2,989,631.
- Census re-exports (DF=2): 320,080 / 272,217.
- DF=1 domestic exports: 50,837 / 51,409.
- **Equation:** 6.209 / 6.440, mean **6.324M**. Reproduced.
- **Cross-checks:** CARB Table 9 "2018 New Sales" gives Chainsaw 201,000 gas and 144,000 electric; the 2018 US import figure of 2,332,727 matches.

**Judgement: can the rest of the world be sourced within the rules?** Yes, cheaply, as a separate two-input card (for example IB07_ROW) so that IB07 stays at five inputs:
- (i) Comtrade HS 846722 imports by all reporters other than the EU27 and the US: 15.71M units / 62.8 kt (2022) and 14.01M / 51.8 kt (2023).
- (ii) The EU chain share of HS 846722 extra-EU imports (Comext: CN 84672210 over the sum of 84672210, 84672230 and 84672290): 25.3% (2022) and 37.4% (2023) by units, or 27.5% and 37.0% by weight.
- The product is **about 4-5M electric chainsaws a year outside the EU and US**, led by the UK, Canada, Japan, Australia, Brazil, Türkiye and Ukraine. That is above the card's "+1-3M" judgement.
- Caveats: the ROW unit counts would need the same kg/unit rule as IB06, and hubs such as the UAE add some double counting. The UK also publishes CN8-level data (8467221000), which would give a direct figure for the largest ROW market.
- At minimum, raise the high end of the range to about 11M.

## NEW_pro_share = 0.28

**Standard compliance.** 5 inputs with quotes, links and locators. The weak point is stated. However:
- Rule 5: the years differ (1998 vs 2022).
- Rule 7: the two averaged sources are not of equal standing.

**Reproduction.**
- **EPA NR-006A (downloaded):** Table 2 on PDF p.6 reads "Chainsaws 75.00 93.5 / 25.00 6.5". Matches. The table is described as "information derived by California", i.e. both sources come from California.
- **CARB SRIA (downloaded):** all three rows match on the stated pages:
  - Table A-5: "Chainsaws 126,693 5.9 4.9", printed p.13 / PDF p.23.
  - Table A-6: "156,092 3.0 6.0", same page.
  - Table A-8: "2,315,631 41.7 89.1", printed p.14 / PDF p.24.
  - Table A-7 has government 305.
- **Arithmetic:** s = 270,627 / 1,620,640 = 0.1670, p2 = 0.3082, p = 0.279. Reproduced.

**Fixes and judgement.**
1. **EPA scope.** EPA's 25% covers only lawn-and-garden chainsaws (SCC 22xx004020/21). Logging "Chain Saws > 6 HP" (SCC 22xx007005) is a separate category that EPA treats as 100% commercial ("For applications not shown in Table 2, 100% commercial use was assumed"). The 0.25 is therefore a lower bound for all chainsaws, and the card should say so.
2. **Simpler and more compliant.** Use source 2 alone (0.31, 2022, the same window as the other cards) as the central value, and keep EPA's 0.25 as the low end and a cross-check.
   - The effect is small: IB09 goes to 10.54 yr and IB10 to about 148.5M (instead of 151.5M).
   - It removes the averaging, and it makes the IB09 cross-check (which already uses 0.31) consistent.
3. **Card cross-reference.** IB09 uses p, and this card uses IB09's segment ratios. There is no numerical circularity, because the segment ratios do not depend on p, but add "(segment ratios only; independent of p)" to input E.

## IB09: stock per unit sold = 10.8 yr

**Standard compliance.** 3 inputs, the full table is on the card, and the locators are correct. Pass.

**Reproduction.**
- I downloaded the techdoc from the card's link. Table C2 is on printed pp.71-72 (PDF pp.74-75), and the Appendix C intro with the rule of use is on printed p.70 (PDF p.73). Every value in the card's table matches the PDF, including the single pre/post difference (Commercial age 1: 2.741 vs 3.045).
- The sec. 4.1.2 quote ("some may be in various stages of distribution for a few years") is on printed p.17. Matches.
- **My cumulative sums (ages 0-40):**

| Segment | Σ cum | Peak (age) | Σ / peak |
|---|---|---|---|
| Residential | 19.475 | 1.533 (4) | 12.707 |
| Commercial | 27.476 | 4.355 (3) | 6.308 |
| Vendor | 17.959 | 3.500 (1) | 5.131 |
| Electric | 23.198 | 2.782 (2) | 8.339 |

All match the card. Commercial with the pre-recession rates would be 6.334.
- **Blend:** professional = 5.7198. Petrol at p = 0.28 is **10.751**. At p = 0.25 it is 10.960, and at 0.40 it is 9.912. Matches.
- **Cross-checks:** CARB Table 7 gives 1,417,055 + 763,029 gas; Table 9 gives 201,000. 2,180,084 / 201,000 = 10.85. Matches.

**Fixes.**
1. **Rounding slip.** 9.15 + 1.60 = 10.75, not 10.76. Use 10.75 and carry it to IB10: 14.09 × 10.75 = 151.5M, so the result is unchanged.
2. **State the stock convention.** Dividing Σ cum by the peak counts saws *in use*. Units still in the distribution channel are left out. For residential saws the not-yet-sold share is 1 − cum/peak: 0.35 at age 0, 0.12 at age 1 and 0.03 at age 2, i.e. about half a year of sales.
   - For a post-catastrophe tool stock, channel inventory exists physically. Add a "Not in the number" line of about +0.5 yr × sales: roughly +7M petrol saws in IB10 and roughly +4M electric saws in IB11 (mostly the 2023 cohort).
3. **Professional ratio weighting.** The professional ratio averages Commercial and Vendor 50/50, and that weight is unsourced. The effect is small: Commercial alone gives a petrol ratio of 10.92, and Vendor alone gives 10.59. Add one line.

## IB10: installed petrol saws = 152M

**Reproduction.**
- Central: 14.09 × 10.76 = 151.6. With the corrected 10.75 it is 151.5.
- Low: 12.4 × 9.91 = 122.9. High: 17.2 × 10.96 = 188.5.
- Cross-check: 22.57M professional saws = 14.9% of the stock.
- Reproduced.

**Fixes.**
- None of its own. Inherit IB06 fix 1, which gives 13.99 × 10.75 = **150.4M**.
- Consider putting the channel inventory (IB09 fix 2) in "Not in the number".

## IB11+IB12: installed electric saws, EU + US = 38.4M

**Reproduction.**
- I rebuilt all 21 EU years from the live Comext and PRODCOM queries and all US years from the Census API; every table cell matches.
- Weights w(a) match to three decimals.
- Cohort sum: EU 16.699M + US 21.665M = **38.364M**. Reproduced.

**Fixes.**
1. **The Census API does return 2010-2012 data** for HTS 8467220040, contrary to the card's "Census API starts 2013":

| Year | Imports | Re-exports |
|---|---|---|
| 2010 | 857,550 | 6,471 |
| 2011 | 795,292 | 12,232 |
| 2012 | 1,161,317 | 11,101 |

   Adding them (weights 0.109, 0.155, 0.207) gives US 22.118M and a total of **38.8M (+0.45M)**. That also replaces the "+0.8M" guess. Queries for 2009 and earlier return nothing.
2. **Rest of world.** If an IB07_ROW card is added (see IB07), the "10-20M" judgement looks low. At IB07_ROW's 4-5M/yr, scaling by this card's own stock-to-sales relation suggests more like 20-30M. It stays outside the central value either way, but the range high of 58M should rise to about 70M.

## IB08: battery share = 0.5 (assumption)

**Reproduction.**
- The Chervon prospectus chart "Global OPE Market Breakdown by Energy Source" gives 2020: cordless 3.6, corded 1.1, gas-driven 16.6 (US$bn). Matches. It is on printed p.106, which is PDF p.114; add the PDF page.
- 3.6 / 4.7 = 77%. Matches.

**Standard.** The central value is unsourced by construction, which conflicts with rule 4. The card is honest about it, but it should state explicitly: "Exception to rule 4: no sourced central value exists; this card carries a labelled assumption."

## POOL_chain_production: 124M loops per year

**Reproduction.**
- I re-queried all four Comtrade URLs and applied the rule "keep a reporter if exported weight > imported weight".
  - 2022: 7 kept, 31,049 t (CH 15,316, CN 11,351, CA 2,327, BR 2,005, AE 36, RW 11, KZ 3). Dropped 6,406 t.
  - 2023: 8 kept, 28,138 t (plus New Zealand at 0 t, which the card omits, harmlessly). Dropped 5,574 t.
- The largest drops match the card: USA 2,515 / 1,881 t, Sweden 1,630 t, Belgium 1,743 t, Singapore and Germany.
- Japan 2023: netWgt 386,164 kg, altQty 1,613,491 (unit 5 = items), weight not estimated, **0.23933 kg per loop**.
- **Equation:** 29,594 t / 0.2393 kg = 123.7M. Range endpoints 88.8M and 174.7M. Reproduced.
- **Swiss mirror:** 15,354 / 11,577 t from 95 and 92 records. Matches.
- **US Census counts:** 1,866,577 / 1,948,501; 8,210,190 / 4,895,022; 8,264,280 / 7,952,562 m. Match.

**Fixes.**
1. **Estimated weights.** The card says only Switzerland's weights are estimates. In fact Canada, Sweden and Brazil are also flagged `isNetWgtEstimated` with no reported weight. China is flagged too, but it reports an alternative quantity in kg (11,350,532 kg) that equals its netWgt, so China's figure is effectively reported. State that about 60% of A is Comtrade-estimated weight.
2. **Mirror check strength.** The Swiss mirror check is stronger than the card says: 64-66% of the mirror weight is *reported*, not estimated. Say so, because it is what makes the check independent.
3. **Brazil 2022.** Brazil's altQty (8,733,672 "kg") disagrees with its netWgt (2,005,469). Note this, or cross-check Brazil against its mirror flows.

**Judgement calls.**
- **The US exclusion is the obvious attack.** Census separates domestic from foreign exports: US *domestic* exports (DF=1) of Schedule B 8202.40.0000 are 4,526,147 items (2022) and 3,148,701 (2023), 79-84% of total US exports. That is direct evidence of US production (Oregon, Portland).
  - Adding the US by name would be a hand-fix under rule 3, so keep it out of the central value.
  - But replace the "~2.2 kt (+9M)" guess with this sourced figure: about 3.8M domestic-export items/yr, or about +2.0 kt, roughly +8M loops, +7%.
  - Alternatively, a uniform rule that is still simple: "count gross exports of every reporter whose exports exceed half its imports". That would bring in the US (2,515 vs 4,757) and Sweden, but also Belgium, so check the effect before switching.
- **The rule is knife-edge in places.** Belgium 2023 is dropped by 9 t (1,743 exported vs 1,752 imported), and Sweden flips between years. Put a sensitivity line on the card: including every flipping case moves A by about +2-3 kt.
- **B is one importer in one year** (already the stated weak point). Fine.

## POOL_chain_spares: 39M

**Reproduction.**
- A = 14.09 × 0.28 × 5.72 = 22.57M. C = 151.5 − 22.5 + 38.4 = 167.4M. 22.5 + 16.7 = 39.2M. Reproduced.
- **Sources (all links resolve, locators correct):**
  - FAO p.6 / PDF p.14, sec. 3.1: "a spare chain (7)". The printed text reads "A chainsaw tool kit", not "A chain saw tool kit".
  - FAO sec. 12.8 item 2, p.82 / PDF p.90: "Wear out two or three chains on the same sprocket".
  - USFS PDF p.16: "Extra chain" under "Recommended extra equipment".
  - NIFC pp.203-204: neither NFES 000340 nor 000342 lists a chain.

**Fixes.**
1. **Quote exactly.** Use "A chainsaw tool kit ...".
2. **Rule 4.** D (0.1, an assumption) enters the central value, and at 16.7M it is 43% of the result. Under the standard, the central should be the sourced professional term only (22.5M), with residential spares moved into the range or into "Not in the number: +2-50M". Alternatively, flag it as an explicit rule-4 exception, as IB08 does.
3. **Range endpoints use inconsistent pairings.**
   - The high end pairs p = 0.40 (A = 39.4M) with IB10's high of 189M, but IB10's high was computed at p = 0.25. At p = 0.40, IB10's high is 17.2 × 9.91 = 170.5, so other saws = 189M and the high end is about 136M, not 141M.
   - The low end uses 159M "other saws" without subtracting professional saws; with A_low ≈ 17.7M it is about 7M, not 8M.
   - Both are small, but they are visible to anyone recomputing.

**Judgement: 1 spare per professional saw.**
- FAO's rotation advice ("two or three chains ... by regularly changing") implies an owner holds 2-3 chains at once, i.e. **1-2 spares**.
- So 1 is the low end of FAO. Only the NIFC kit supports 0, and NIFC relies on its fire cache.
- A reviewer could argue for a central value of 1.5. Keep 1 if the goal is to be conservative, but say it is conservative.

## POOL_chain_wear: 0.5 (analytical)

**Reproduction.** The derivation is standard renewal theory (the inspection paradox / age of a renewal process). The Martin (2022) abstract figures match: 77% (n = 493) and a mean of 4.54 more sharpenings.

**Fixes and judgement.**
1. **Cite a textbook** for the renewal result, e.g. Ross, *Introduction to Probability Models*, the chapter on renewal theory, limiting distribution of age. Then rule 2 is satisfied without an empirical source.
2. **The weak point cuts the other way.** Residential saws retire with a lightly used original chain, so the residential fraction remaining is *above* 0.5. Since residential saws are about 85% of the saws, 0.5 is conservative-low. State the direction of the bias.

## POOL_chain_total: 155M

**Reproduction.**
- 123.7 × 2/12 = 20.6; + 39.2; + 189.9 × 0.5 = 95.0; total **154.8M**.
- Low: 14.8 + 8 + 63.6 = 86.4M. High: 29.2 + 141 + 148.2 = 318.4M.
- Reproduced.

**Fixes.**
1. **Input B.** B (2/12) has no link or locator on the card, and the card says it was "not re-verified". This breaks rule 2. Its value is 20.6M, 13% of the total. Give B its own card with the Census inventory-to-sales series link and locator, or cite that card by ID.
2. **Inherited changes.** Carry the upstream fixes through. IB06 -0.1M and IB11 +0.45M change the total by less than 1%, but the IB07_ROW scaling would add +10-15M to the "Not in the number" line (rest-of-world electric saws × 0.5 chain) instead of +5-10M.

---

## Recommended changes (keeping cards simple)

1. **IB06:** subtract China's imports (use C = production − exports = 3.148M), giving 13.99M. Fix the Zhiyan locator to section 四. Link the cleaning script.
2. **IB11+IB12:** extend the US series to 2010 (the Census API has it), giving 38.8M. Delete "starts 2013" and the +0.8M guess.
3. **IB09:** fix 10.76 -> 10.75. Add one "Not in the number" line for channel inventory (about 0.5 yr of sales).
4. **NEW_pro_share:** use the CARB-derived 0.31 alone as the central value, with EPA's 0.25 as the low end and a cross-check. Note that EPA's figure excludes >6 hp logging saws.
5. **IB07:** add a two-input IB07_ROW card (Comtrade HS 846722 non-EU/US imports × EU CN8 chain share), about 4-5M/yr, or at least raise the high end of the range.
6. **POOL_chain_production:**
   - State that most of A is Comtrade-estimated weight, and that the Swiss mirror is two-thirds reported.
   - Replace the US "~2.2 kt" guess with Census DF=1 domestic exports (about 3.8M items/yr).
   - Add one sensitivity line for the knife-edge Belgium and Sweden cases.
7. **POOL_chain_spares:** quote FAO exactly; resolve the rule-4 conflict for D (move it to the range, or label it an exception); fix the range pairings.
8. **POOL_chain_total:** give the 2/12 supply-chain parameter a card or a link and locator.
9. **Minor:**
   - IB08: add PDF p.114.
   - IB06: add Bolivia 2023 to the qty-no-weight list.
   - IB07: put a rough size on the low end of the range.

---

# Re-check of revision 2 (2026-09-29)

I recomputed every revised or new card from freshly re-queried data in `check/`: Comtrade, Comext, Census (key via environment variable only), the Blount 10-K and Census MWTS.

## My earlier fixes: were they applied?

| Earlier fix | Applied? |
|---|---|
| IB06: China's imports counted twice | Yes. A now excludes reporter 156. I get 7,719,960 / 6,579,384 over 133 / 131 reporters, 60 / 68 changed. Totals 15.059 / 12.906, mean 13.98M, range 12.35-17.06M. Divisor sensitivity +0.35 / −0.24 (2022) and +0.34 / −0.23 (2023). All match. |
| IB06: Zhiyan locator; Bolivia; script | Yes |
| IB06: US petrol-saw exports (my own figures, not re-queried by the writer) | Re-queried now: DF=1 401,088 / 333,466; DF=2 43,560 / 32,841. Confirmed. |
| IB09: 10.75 rounding and the in-use convention | Yes. Superseded by p = 0.308. |
| IB11+IB12: US 2010-2012 | Yes. 38.8M (my figure is 38.816M). |
| NEW_pro_share: CARB-only central; EPA scope note | Yes. 0.308. |
| IB08: rule-4 exception and PDF p.114 | Yes |
| POOL_chain_production: estimated-weight share, mirror, Brazil, knife-edge sensitivity | Yes. 63% / 58% estimated: correct. Knife-edge cases +1.69 kt/yr = +7.0M: correct. |
| POOL_chain_spares: rule 4, FAO quote, range pairing | Yes. The quote now elides the "chainsaw" word. |
| POOL_chain_wear: textbook citation, direction of bias | Yes |
| POOL_chain_total: B source | Partly. Replaced the locator with Parameters!C57 as instructed (see trivial fixes below). |

## New and revised cards

**IB07_ROW (new): REPRODUCED.**
- A: 62,841 t (137 reporters) and 51,802 t (138 reporters).
- B: 3,605,971 / 54,494.7 t = 66.2 per t, and 3,793,674 / 35,742.5 t = 106.1 per t. I re-queried the card's Comext link and it returns both products and both indicators.
- Result: 4.158M and 5.498M, mean **4.83M**.
- The lists of reporters with no weight, the estimated-weight share (60% / 46%), the hub tonnages and Australia's 5,560 t all match.
- The high end is actually 5.50 + 0.59 = 6.09, so I corrected it to 6.1 (see trivial fixes).
- **Judgement:** the year-specific EU ratio (66 vs 106 per t) is doing a lot of work. A reviewer may prefer the pooled 2022-23 ratio: 7.40M units / 90.2 kt = 82.0 per t, which gives 4.70M. That is within 3%, so no change is needed; it is worth a cross-check line.

**IB07_EUUS: REPRODUCED-WITH-FIXES (applied).**
- Central 6.32M. Matches.
- The low end was stated as 5.7, but 6.324 − 0.2 × 2.724 = 5.78. Corrected to 5.8.

**IB07: REPRODUCED-WITH-FIXES (applied).**
- 6.32 + 4.83 = 11.15M. Matches.
- The range becomes 9.8-12.5M after the two range corrections above.

**IB09 (p = 0.308): REPRODUCED.**
- (1 − 0.308) × 12.707 + 0.308 × 5.720 = 10.557. Matches.
- Commercial alone gives 10.74 and Vendor alone 10.37 (the card says 10.38; rounding only).

**IB10: REPRODUCED.**
- 13.98 × 10.56 = 147.6M. Range 122.4-187.0M.
- Professional saws 24.6M, 16.7% of stock.

**IB11+IB12: REPRODUCED-WITH-FIXES (applied).** The low end was stated as ~35M, but 38.8 − 0.2 × 22.12 = 34.4M. Corrected to ~34M.

**POOL_chain_production: REPRODUCED.**
- C re-queried: 4,526,147 / 3,148,701 items (DF=1), mean 3.84M.
- 29,594 t / 0.2393 kg = 123.67M; plus 3.84M = **127.5M**. Range 92.6-176.4M. Matches.
- **Judgement:** C mixes a count into a weight-based total. The Schedule B line is "chain saw blades *and parts*", and a reel counts as one item, so C is not strictly a count of loops. The card labels C a floor, which is fair.
- A reviewer may also note possible overlap: Canada is kept in A as a producer, and some of its exports may be US-made chain. That overlap is unquantified.

**POOL_chain_spares (professional only): REPRODUCED.**
- 13.98 × 0.308 × 5.72 = 24.6M.
- Low 12.35 × 0.25 × 5.72 = 17.7M. High 39.0 × 2 + 0.3 × (169.1 − 39.0 + 70) = 78.1 + 60.0 = 138M.
- Not in the number: 161.8M saws × 0.05-0.3 = 8-49M.
- All match, and the range now uses one consistent pairing.

**POOL_chain_total: REPRODUCED-WITH-FIXES (applied).**
- 127.5 × 2/12 + 24.6 + 186.4 × 0.5 = 21.25 + 24.6 + 93.2 = **139.1M**. High 364.2M. Matches.
- Blount FY2015 10-K re-read: "Finished goods 128,266" (Note 5, just before Note 6) and "Cost of goods sold 603,137". 128,266 / 603,137 × 12 = 2.55 months. Matches.
- MWTS inventories/sales ratio, seasonally adjusted, 2022-23 mean: 4237 = 2.337 and 4238 = 2.546. Matches.
- Fixes applied:
  - **The MWTS link was broken**: the API returns "missing required variable/predicate: time_slot_id".
  - The B locator changed to Parameters!C57.
  - The low end now uses 34.4M.

## Trivial fixes I made directly in cards_chainsaw.md

1. **POOL_chain_total B:** the locator now reads "Chipping V6 workbook, sheet Parameters, cell C57 (value 2 months), referenced by ToolCapacity!D7 (`=Parameters!$C$57`)". This replaces the "unconfirmed" text.
2. **POOL_chain_total B:** added `time_slot_id` to the MWTS link's `get=` list. Without it the link returns an error.
3. **POOL_chain_total low end:** changed (122.4 + 35) × 0.4 = 63.0 to (122.4 + 34.4) × 0.4 = 62.7, and 15.4 to 15.5. The low end is still 96M.
4. **IB07_EUUS low end:** 5.7 -> 5.8, in the title, the range line and the summary table.
5. **IB07_ROW high end:** 6.0 -> 6.1 (5.50 + 0.59), in the title, the range line, the summary table and the IB07 input row.
6. **IB07:** the range changes from 9.7-12.4 to 9.8-12.5, in the title, the equation and the summary table.
7. **IB11+IB12 low end:** ~35M -> ~34M, with the arithmetic shown, in the title, the range line and the summary table.

## Not done: for the writer

- **cards_chainsaw_inputs.csv** still carries the old values:
  - IB07 row A: "5.7-6.44".
  - POOL_chain_total B: the "cell L5 / unconfirmed" locator.
  - The MWTS link without `time_slot_id`.
  - IB07_ROW's 6.0 high end.
  - Mirror these edits there.
- **Optional:** add the pooled-ratio cross-check line to IB07_ROW (4.70M).
