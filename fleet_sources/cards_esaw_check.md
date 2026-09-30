# Reproducibility check: cards_esaw.md (revision 1, 2026-09-29)

Critic: independent reproduction on 2026-09-29, using only `CARD_STANDARD.md`, `cards_esaw.md`, `cards_esaw_inputs.csv` and the links printed on the cards. Older esaw evidence files were not opened.

What I ran:
- UN Comtrade public preview API for HS 846722, 846591, 820239 and 820220, 2022 and 2023, all reporters plus reporter 97 (the EU). I applied the EU swap myself.
- US Census intltrade API for every HTS10 line cited, 2019-2023, plus the by-country pulls for 8202390070 and 8202200060. The key was held in an environment variable and never written to a file.
- The Eurostat Comext API for CN 84672230 and 84659110, and China's exports under HS 846722 and 846591.
- Downloaded and text-searched the CPSC 2003 hazard screening PDF, 88 FR (1 Nov 2023) and 82 FR (12 May 2017).
- Loaded the Comtrade+, USA Trade Online and Eurostat portal links in a browser.
- Did short web searches for citable spare-blade figures.

Scripts and raw pulls are in this folder: `comtrade.py`, `census.py`, `ct_*.json`, `cen_*.json`, `*.txt`.

## Overall

**Every number on every card reproduced exactly.** That covers all Comtrade Qty and value inputs, the EU-row values, the EU-member deletions (27 rows, leaving 138 / 139 for 846722), all Census HTS10 quantities including the 2019-21 range years, the $2-rule outputs and their sensitivities, the Eurostat quantities, China's exports and every CPSC quote. Every equation and range endpoint also recomputes. One range endpoint is wrong: SHARE_846591's low.

The portal links load, with one exception: USA Trade Online needs its instructions fixed. The substantive problems are in the judgement calls on the two blade-pool cards, not in reproducibility.

## Fixes that apply to every card using USA Trade Online (rule 10)

1. `https://usatrade.census.gov` now redirects to **https://usatradeonline.census.gov** (the new interface). Print the new address.
2. "Build a report" opens on **Exports** by default. The card must say: "Build a report → click the dataset box at the top (Harmonized System / District Level / Exports) → choose **Imports**."
3. The measure names on the Imports dataset are **"Quantity 1 (Gen)"** (correct as printed) and **"Customs Value (Gen) ($US)"**. The cards say "General Customs Value", which does not exist in the new UI; rename it.
4. There is a ready-made **"Customs Unit Value (Gen)"** measure. Use it for the $2 rule (tick Quantity 1 (Gen) + Customs Unit Value (Gen)) rather than asking the reader to divide value by quantity.
5. For the by-country pulls, the Country panel path is "Individual Countries → Select All". In the API version, the "TOTAL FOR ALL COUNTRIES" row has CTY_CODE "-", not a code starting with 0. A script that follows the appendix wording ("not starting with 0") keeps the total row and double-counts. The appendix should say "drop CTY_CODE '-' and codes starting with 0 or containing X".

## Fixes for the Comtrade links (rule 10)

The links pre-set every filter and **auto-run the preview**. There is no need to click Preview: the table appears showing "1 to 25 of 164 Results". The USA row is not on page 1, so use the column filter on Reporter. Summing about 138 rows by hand is not feasible in ten minutes, so B/C effectively require the Download (free login) or the appendix API. Say this plainly on the card instead of "set page size to the maximum". Values checked live on the portal: EU-row Qty 14,215,764 for 846722 in 2022 is visible as printed.

---

## Per-card verdicts

### SHARE_846722: 0.371 (0.366-0.375). **REPRODUCED**

| Year | US Qty | Non-EU Qty | EU row Qty | Share |
|---|---|---|---|---|
| 2022 | 17,989,165.906 | 33,703,778 | 14,215,764 | 0.37540 |
| 2023 | 13,870,431 | 27,876,962 | 10,012,188.145 | 0.36608 |

The mean is 0.371. The EU-swap illustration also checks: member rows $1,381M, EU row $613.5M, world $3,587M falling to $2,819M. The value-basis shares 0.454 / 0.424 check, as do the blank-Qty rows (1 in 2022 at $1.94M; 3 in 2023 at $1.22M). Rules 1-13 are complied with, subject to the Comtrade download note above.

### SHARE_846591: 0.375 (0.35-0.38). **REPRODUCED-WITH-FIXES**

The central value reproduces exactly: 0.37925 / 0.37119, and the value basis 0.384 / 0.373. The blank-Qty rows (65 / 70, $165.2M / $161.8M) check.

- **Fix, range low:** with the blank-Qty rows priced at $235 per unit, the shares are 0.350 (2022) and **0.330 (2023)**. The mean is 0.340, not 0.35. Either state the range low as **0.33-0.34**, or say it is 2022-only.
- Minor: say which year the $235 world mean unit value comes from. It equals the 2022 value divided by Qty.

### IB14_sales: 12.5M (8.7-17.4M). **REPRODUCED-WITH-FIXES** (USA Trade Online instructions only)

- HTS 8467220020 gives 5,379,000 and 3,906,520, and 2019-21 gives 4,787,437 / 6,119,894 / 7,388,119. All reproduced.
- 14.33M and 10.67M give 12.50M.
- Range low: EU CN 84672230 is 3,000,075 / 1,928,951 (Eurostat API). The EU shares are 0.2967 / 0.2642, giving 10.11M and 7.30M, mean 8.71M. Reproduced.
- Range high: 5.516M / 0.371 = 14.87M, plus 2.5M, gives 17.37M. Reproduced.
- China's HS 846722 exports of 47,108,709.69 are reproduced. The LeadLeo PDF loads, and the figures 28,880 and 85% are present on PDF p.24. They appear to be chart text; the prose sentence could not be confirmed verbatim, so call it "chart on p.24" if that is what it is.
- **Rule 4 note:** the range high adds the unsourced-grade (T5, all-power-tool) China term while the low does not. This is allowed (range only), but say so in the Range line.

### IB14: 150M (105-208M). **REPRODUCED**

The CPSC 2003 PDF p.10 row "Portable circular 832" reads 48% / 50 / 12. The "very imprecise" wording is on PDF p.14. I confirmed the Methodology section (pp.15-17) never explains product life. 12.50 × 12 = 150.0 and the range arithmetic checks. The cross-check of 4.64M × 12 = 55.7M also checks.

### IB15: 47.5M (40-61M). **REPRODUCED-WITH-FIXES** (USA Trade Online instructions only)

- 1,783,097 / 1,194,964 and 2019-21 (1,822,182 / 2,147,756 / 2,557,415) are reproduced.
- 4.70M and 3.22M give 3.96M, × 12 = 47.5M.
- Low 39.6M and high 60.8M check.
- China's 846591 exports of 5,477,391 are reproduced; 0.54M/yr and +6.5M check.
- Rule 5 note: the high uses the mean share 0.375 while the central uses per-year shares. This is harmless but should be stated.

### IB16: 26.8M (20-34M). **REPRODUCED**

- 88 FR PDF p.8 (printed 74916), Table 3, row 2021 reads "1003.9", and 10.039 / 0.3752 = 26.76M.
- Footnote 21 on printed p.74926 cites 8465910036 **and 8465910078**, as the card says.
- The cross-check imports of 538,434 / 330,105 are reproduced.
- Suggestion: add 8465910078 ("Sawing machines, woodworking, NESOI": 515,802 / 286,140) to the cross-check line. .36 + .78 = 1.05M in 2022 brackets CPSC's 746-995k shipments, which is a better check than .36 alone.

### SP1: 0.18 (0.18-0.35). **REPRODUCED-WITH-FIXES**

- The quote is verbatim on printed p.74926 (PDF p.18), and 1.46 / 8.21 = 0.178.
- The 2017 NPR quotes are verbatim on PDF p.48.
- **Fix:** the same figures reappear on printed p.74937 (PDF p.29) with *different* rounded percentages ("65.25 / 17.1 / 17.65 percent"). Add a note that p.74926 is the one quoted, so a reader who finds p.29 first isn't confused.
- The 2017 quote continues "...they are available for sale to consumers, and many serious consumer woodworkers and hobbyists also use these saws". Quote that half too, since it is the reason the high end is only a bound.

### IB17: 4.7M (3.9-8.3M). **REPRODUCED-WITH-FIXES** (USA Trade Online instructions only)

- All six HTS quantities check, as do 138,851 / 97,385, 0.366M / 0.262M, and 4.71M.
- The low 3.94M checks.
- High: the EU shares are 0.3255 / 0.2648, giving 0.677M / 0.432M, mean 0.555M, and 8.32M. Reproduced.
- CPSC p.10 "Band saws 842 ... 15" is confirmed.
- Simplification: A3 (used or rebuilt) is by the card's own account a double count. Rule 11 prefers raw totals only "when the difference is small", and it is 7-11%. Dropping A3 is the simpler and more defensible choice (4.2M), and it leaves one fewer input.

### SP2: 0.09 (0.04-0.15). **REPRODUCED**

f = 0.0423 / 0.0371 gives 0.0397, and the in-use share is 0.0902. The unit values $189 and $3,339 check.

The range high of 0.15 is labelled judgement ("the current 0.14"). That is acceptable under rule 4, but "allowing for domestic industrial production" has no size. Give a rough size, or drop the high to the sourced figure.

### POOL_blade_circ: 33.4M (25-71M). **REPRODUCED-WITH-FIXES**

**Numbers:**
- Raw 21,404,429 / 17,831,038 reproduced.
- After the $2 rule: 10,293,897 / 8,162,254 reproduced. The dropped countries are Canada (7,082,016 at $0.84; 7,831,669 at $0.65), Luxembourg, Switzerland and India, exactly as printed.
- $1.50 gives 10.34M in 2022, about the same. $3.00 drops Sweden 2023 (497,415 at $2.93), giving -1.9M for 2023. Both reproduced.
- B and C reproduced to the dollar: shares 0.2878 / 0.2634, world 35.77M / 30.98M, mean 33.4M.
- The fleet split, the range low of 24.9M and the high of 71.0M all reproduced.

**Fixes:**
1. **Missing denominator sensitivity (material).** The US share of HS 820239 by net weight is 0.143 (2022) and 0.115 (2023), against 0.288 / 0.263 by value. Almost all reporters give Qty in kg. The US buys dear blades, and diamond blades (.10) are 56% of US 820239 value. A weight-share denominator gives a world figure of about **71.5M**, 2.1× the central. Add it as a cross-check line, or make it the range high: it happens to equal the raw-A high. State in the Weak point that the value share mixes diamond and construction blades with wood blades.
2. **"Not in the number" has no rough sizes** for Chinese, EU and US domestic blades or for metal-cutting and panel carbide blades inside .70. Rule 4 requires a rough size, even if it is only "unknown, plausibly ±50%".
3. The split (D) is an unsourced assumption that sets the three per-tool numbers the model uses. See judgement (b) below.

### POOL_blade_band: 18.5M (11-114M). **REPRODUCED-WITH-FIXES** (central fragile; see (a))

**Numbers:**
- Raw 22,751,498 / 23,577,041 and after-rule 5,344,816 / 2,274,490 reproduced.
- Dropped: Mexico, Brazil and India/Singapore, with 77% / 90% removed, as printed.
- B and C reproduced exactly: shares 0.2094 / 0.1992, world 25.5M / 11.4M, mean 18.5M. The high of 113.5M reproduced.
- The US Comtrade Alternate Quantity of 27,389,444 matches "27.4M imported".

**Fixes:**
1. **Say what the "3 of 29" countries are per year.** Four names are listed (Mexico, Brazil, India, Singapore) but only 3 are dropped each year. In the API output the "total" row itself sits at $1.999 (2022) and $1.49 (2023), which shows the threshold cuts through the middle of the distribution, not a clean gap.
2. **Sweden decides half of 2022.** Sweden's 2,803,360 blades at $2.12 are 52% of the 2022 after-rule count, and they survive the rule by 12 cents. Show this in the Cleaning-rule effects (rule 3, "largest effects").
3. **Rule 11 conflict: Brazil is a known producer.** Starrett's Itu, Brazil plant is a large bandsaw-blade maker (it has made all Starrett saws since 2020) and makes wood-cutting blades (the Woodpecker line) as well as meat blades (search result: starrett.com product pages and Starrett 10-K). Dropping Brazil's 5.3-6.3M blades a year removes a known producer of the product being counted. The card's "price class of meat/food band blades" is an unsourced assertion. Either source it, or state that the rule drops a known wood-blade producer.
4. The weight-share denominator gives about 23M, not far from the central. Add it as a cross-check.

### SPARES_blade: ASSUMPTION. **REPRODUCED** (as an assumption card; compliant with the rule 4 exception and rule 12)

- The DeWalt DWE575SB "Includes" list was confirmed live: "(1) Carbide Tipped 7-1/4 in Circular Saw Blade, ...".
- The Fine Woodworking #252 (Roland Johnson, Jan/Feb 2016) sentence was confirmed verbatim.
- The arithmetic checks: 0.575, 0.435, 0.425, 0.363.
- The Summary table rounds 0.575 to "0.58" and 0.435 to "0.44". Show three decimals, or say it is rounded.
- 'In use' (mounted blade) and 'owned' (spares) are kept distinct, and the card says which one it counts.

**Search for missed citable sources (item d).** I searched for a survey, census or manufacturer figure on spare blades owned per saw and found nothing citable, which confirms the card:
- The CPSC 2016 *Revised Final Table Saws Market Research Report* (Industrial Economics) has no blade-ownership or blade-replacement figure.
- A CPSC/EurekaFacts table-saw survey exists but concerns blade guards.
- Forum threads are not citable.

One T4 source of the same standing as the bandsaw one was missed and should go in the Range line:
- **Fine Woodworking, "The 3 Table Saw Blades You Need", Mike Farrington, 23 Nov 2020**: https://www.finewoodworking.com/project-guides/shop-machines/the-3-tablesaw-blades-you-need . It recommends a core set of three blades (80T plywood, 24T rip, 40T general), i.e. 1 mounted + 2 spares for an engaged woodworker. This is an "owned" figure, advice rather than a measurement, so it goes in the range only.

### SPARES_motor: 0.05 ASSUMPTION (0-0.10). **REPRODUCED** (as an assumption)

The card is compliant. It has no "How to look up" list; add the Fix.com link it mentions, or delete the mention.

---

## Judgement calls

### (a) The $2-per-item rule

- **Is it uniform?** Yes, one threshold on both cards, applied to every country record, with its effects shown. That complies with rule 3.
- **Is it justified?** The justification is the cheapest mainstream supplier (China, $5.25-5.81 for circular blades, $3.47-3.50 for bandsaw blades) plus the fact that both HTS10 descriptions explicitly include "**and parts**". That second point is the strongest textual justification and should be stated.
  - For circular blades the rule is **robust**: $1.50-$3.00 moves the mean by ≤ 3%. The dropped records are plausibly parts or tips, e.g. Luxembourg at $0.27-0.33 (a carbide-producing country) and Canada at $0.65-0.84.
  - For bandsaw blades it is **not robust**. The threshold sits at the aggregate unit value, one survivor (Sweden) is half the 2022 result, $3 cuts 2022 by 75%, and it drops a known producer (Brazil).
- **Conflict with rule 11?**
  - Circular: rule 11 permits a filter when the difference is large (here 2×) and justified, and no major wood-blade producer is dropped, so there is no conflict.
  - Bandsaw: there **is a conflict**, because of Brazil (Starrett).
- **Simpler alternative via HTS10 lines?** There is none. I listed every HTS10 under the relevant headings (Census API, 2022):
  - 8202.20.00.30 is metal-cutting and 8202.20.00.60 is "other"; there is no wood-specific line.
  - 8202.31.00.00 (steel working part, 39.4M items at $5.75) covers steel-edged blades, not carbide.
  - 8202.39.00.10 / .40 are diamond, and .70 is "other".

  The cards already use the narrowest lines available. The rule stays the only item-count filter, and the card should say "no finer HTS line exists" in one line.
- **Recommendation:**
  - **POOL_blade_circ:** keep the rule. Add the "and parts" justification and the weight-share cross-check.
  - **POOL_blade_band:** there is no simpler sourced alternative. Keep the rule as the central value only if the card states the Brazil conflict and the Sweden dependence. Widen the range low to the $3 result (about 5M/yr, with 2022 at 1.36M) or drop the "11M" low, and move "fragile" into the headline. An acceptable simpler presentation: use the 2023 value (11.4M) as a single-year central, with the 2022 figure as a range point. Rule 7 bars averaging proxies, so do not replace the rule with a blend.

### (b) Fleet-proportional blade split

It is an unsourced assumption, labelled as one. But it sets the three per-tool numbers that enter the model, which is in tension with rule 4 ("nothing unsourced enters the central value"). Simplest fix: publish only the **total pool (33.4M) as the sourced central**, and move the split into a "Model allocation (assumption)" line.

Better still, let the model allocate blades from one shared circular-blade pool. It already pools shared components (`build_component_pools()`), and blade consumption follows hours × wear rather than fleet counts. One real caveat: 7-1/4" skillsaw blades and 10-12" table/mitre blades are not interchangeable, so a single pool overstates substitutability. If the split is kept, say so.

### (c) China's domestic market excluded from every central value

This is consistent, and it is stated on every relevant card with a rough size:
- circular saws: +2.5M/yr (+20%)
- mitre saws: +6.5M stock (+14%)
- table saws: +2M (+7%)

It complies with rule 4, because the only source is T5 (LeadLeo), covers all power tools, and is a 2020 export ratio. Both blade cards lack a size for China's domestic blades (fix above). The bias is one-directional (every central is low), so add one summary line: "all centrals exclude China's home market; +7-20% where sized".

### (d) Owner-spare-blade assumptions

Confirmed: nothing citable was missed beyond the Fine Woodworking table-saw article (T4, range only). Both FW sources measure recommended **owned** sets, not in-use blades. The card keeps mounted (in use) and spare (owned) blades distinct, as rule 12 requires.

---

## Recommended simplifications

1. Update the USA Trade Online instructions once, in the header: new URL, switch to Imports, the measure names, and Customs Unit Value (Gen) for the $2 rule. The per-card text can then just say "standard settings + code".
2. IB17: drop A3 (used/rebuilt), which is a known double count, leaving 4 inputs.
3. POOL_blade_circ: make the pool total the only central and move the split to a model-allocation line. Add the weight-share cross-check.
4. POOL_blade_band: move "fragile" into the headline, disclose the Brazil producer drop and the Sweden dependence, and add the "no finer HTS line exists" sentence.
5. SHARE_846591: correct the range low to 0.33-0.34.
6. Comtrade B/C inputs: say plainly that summing needs Download (free login) or the appendix API.

---

# Re-check of revision 2 (2026-09-29)

Scope: the fixes from the first check, the changed cards (IB17, SP2, the IB16 cross-check, POOL_blade_band) and Variant B.

Method:
- Recomputed from the raw pulls saved in the first check (Comtrade and Census by-country JSON).
- Ran fresh Census API calls for vessel/air shipping weight (key held in an environment variable only).
- Checked Comtrade's estimated-weight flags and China's HS 820220 exports.
- Opened the Starrett FY2022 10-K and the retail blade masses via search snippets.

Script: `check_esaw/recheck.py`.

## 1. Were the first-check fixes applied correctly?

| Fix | Status |
|---|---|
| USA Trade Online: new URL, switch Exports→Imports, measure names, Customs Unit Value (Gen), Individual Countries → Select All | Applied correctly (header steps 1-6) |
| Comtrade: auto-run preview, Reporter column filter, download/API needed for sums | Applied |
| API appendix: drop CTY_CODE "-" | Applied |
| SHARE_846591 range low 0.34 (0.350 / 0.330) | Applied; arithmetic checks |
| IB14_sales: LeadLeo cited as a chart on p.24; range high flagged as the only end carrying the China term | Applied |
| IB15: high uses one mean share, stated | Applied |
| IB16: .78 line added to the cross-check | Applied. .36 + .78 = 1,054,236 (2022) and 616,245 (2023), which reproduces 1.05M / 0.62M. One nit: "brackets" CPSC's 746-995k compares 2022-23 imports with 2018-20 shipments, which is fine as a cross-check. |
| SP1: p.74937 rounding note; full 2017 quote | Applied, verbatim |
| IB17: drop used/rebuilt | Applied |
| SP2: range high no longer an unsized judgement | Applied (high = central) |
| POOL_blade_circ: pool total as the only central; split moved to a model-allocation line; weight-share range high; "and parts" justification; "no finer HTS line" | Applied. The high of 71.8 / 71.1 gives 71.5M, which reproduces. |
| Blade cards: rough China sizes | Applied. China's 820239 exports are $857.3M, × 15/85 = $151M, = 16% of world import value. China's 820220 exports are $85.1M, giving $15M, = 3%. Both reproduce. |
| POOL_blade_band: Brazil conflict, Sweden dependence | Applied (moved into the "Choice" line) |
| SPARES_blade: FW table-saw item, 3-decimal summary | Applied |
| SPARES_motor: link | Applied, with a candid "not verified" note |

## 2. Changed cards

**IB17: 4.3M (3.5-8.3M). REPRODUCED.**
- New imports are 129,062 / 86,427, giving 0.3403M / 0.2328M, mean 0.2866M, × 15 = 4.30M.
- The low of 0.2328 × 15 = 3.49M checks, and the EU-side high of 8.32M is unchanged. The ratio of 1.94× checks.

**SP2: 0.10 (0.044-0.10). REPRODUCED.**
- f = mean(0.04547, 0.04177) = 0.04362, giving an in-use share of 0.1047 / 1.0611 = 0.0987.
- SPARES_blade bandsaw: 0.099 × 1.5 + 0.901 × 0.25 = 0.374 (the card shows 0.373: rounding, fine).

**IB16 cross-check with .78. REPRODUCED** (see the table above).

**POOL_blade_band: 113.5M (11-144M). REPRODUCED-WITH-FIXES** (the trivial ones below are already applied).
- Raw figures: 22,751,498 / 0.2094 = 108.65M and 23,577,041 / 0.1992 = 118.36M, mean **113.5M**. The card said 113.4M, an arithmetic slip that I fixed.
- Threshold table:
  - $1.00: 16,474,923 / 7,586,482 gives 58.4M. Reproduced.
  - $1.50: 5,363,569 / 2,274,490 gives 18.5M. Reproduced, but **Singapore 2023 ($1.03) is also dropped at $1.50**, not only at $2. Fixed in the card.
  - $2.00: gives 18.47M, so **18.5M**, not 18.4M. Fixed in both places.
- High: 22.75 / 0.1686 = 135M and 23.58 / 0.1540 = 153M, mean 144M. Reproduced.
- China at +3% reproduces.
- The Starrett 10-K FY2022 link opens and states that the Scotland and Mt. Airy saw operations were consolidated into Brazil in FY2021. I did not see the "hacksaw and band saw blades" sentence in the excerpt I read. It should be in Item 1 or Item 2, but the CSV quote should be checked by the author.

### Is a central value that is effectively a ceiling (26 blades per bandsaw per year) acceptable?

**No, not as the model's central value.**
- **Rule 4** is met: the raw total is sourced.
- **Rule 11** does not support it. Rule 11 prefers raw totals only "when the difference is small", and here the difference is 6×.
- **The card contradicts itself.** Its own cross-check calls the result "implausible for woodworking bandsaws alone". A central that the card's cross-check refutes is not a best estimate; it is an upper bound.
- **It matters for the model.** `blade_bandsaw` has a 75-h life. If distribution stock is sized as ~2 months of flow, which is my understanding of the spare-parts convention, 113M/yr puts ~19M blades in the chain against ~3M at 18.5M/yr. That multiplies the blade hours available to P1a/P3/P4 bandsaw steps by roughly 2.5-3×.

**A better-founded central that drops no producer exists: re-price the cheap records instead of deleting them.**
- One uniform rule: records at or above $2.00 per item are counted as reported. Records below $2.00 have their **value** kept but are converted to items at the **cheapest mainstream wood-blade supplier's unit value** (China, from the same Census table: $3.50 in 2022, $3.47 in 2023). That is the most blades their dollars could possibly buy at wood-blade prices.
- No country or dollar is dropped (rule 11 is satisfied), and the rule is uniform (rule 3).
- Result for bandsaw blades:
  - 2022: 5,344,816 kept + $19.62M / 3.50 = 5.60M, total 10.95M, / 0.2094 = 52.3M.
  - 2023: 2,274,490 + $19.62M / 3.47 = 5.65M, total 7.93M, / 0.1992 = 39.8M.
  - **Mean 46M/yr**, about 10.7 blades per saw per year.
- The two years agree far better (52 / 40) than under the $2 rule (25 / 11) or raw (109 / 118 with no information content).
- It is still an upper-leaning figure, because it assumes every dollar of the cheap records is wood blades. It is a defensible central with range 18.5M (the $2 drop) to 144M (raw, weight share).
- Applied to circular blades the same rule gives 37.6M (40.1 / 35.1), +13% on the 33.4M central, so it can be used on both cards for consistency. I recommend it for both.

## 3. Variant B: two blade pools. REPRODUCED

- SMALL = 33.4 × 0.669 = 22.3M; LARGE = 33.4 × 0.331 = 11.0M. Reproduced.
- Shipping weight: my Census pull for 8202390070 over the $2-rule countries, scaled by (vessel+air value) / Customs Value (Gen), gives **0.562 kg/item (2022)** and **0.471 (2023)**. Reproduced; unscaled it is 0.558 / 0.466.
- Retail masses: D0724X 0.49 lb = 0.222 kg, and D1060X 1.8 lb = 0.82 kg (search snippets; T6, as the card says).
- Small share = (0.86 − 0.516) / (0.86 − 0.22) = **0.54** gross. With 15% packaging, w = 0.439, giving **0.66**. Reproduced.

**Assessment of the weight check:**
- "Consistent with 0.669" is generous. The gross estimate is 0.54 and only the packaging-adjusted one reaches 0.66.
- The check ignores 12" blades (≈1.3-1.5 kg), which would push the small share *up*, and non-wood .70 blades, direction unknown.
- Honest reading: the check supports "small blades are roughly 0.55-0.67 of units". Put that on the card as the **range of the split** (SMALL 18-22M, LARGE 11-15M). At present Variant B has no range, only an assumption.

**Side-by-side, Variant A vs B.** The comparison table is fair and complete. B is better on each count:
1. It needs **one** unsourced split instead of two, and the dropsaw/tablesaw split in A is purely artificial (both take 10" blades, and nothing sources 0.212 / 0.119).
2. It matches the physical unit of shared stock, blade diameter. That is exactly the principle `build_component_pools()` already applies to `chain` and to `blade_tablesaw` (shared by the residential and industrial tablesaw).
3. It gains an independent, if weak, cross-check (weight), which A cannot have.

B's cost, overstating 12"-to-10" substitutability, is real but one-directional and bounded: at most the 12" mitre share of LARGE, unsourced, and the card sizes it at ≤ 32%.

**Recommendation: adopt Variant B.** Add the 0.55-0.67 split range, and note in "Not in the number" that LARGE availability is overstated by the 12" share.

## Trivial fixes made directly in `cards_esaw.md`
1. POOL_blade_band equation: "Mean = 113.4M/yr" → **113.5M/yr**.
2. Threshold table:
   - raw row 113.4M → **113.5M**
   - $2.00 row 18.4M → **18.5M**
   - $1.50 row now lists **Singapore 2023 ($1.03)**
   - $2.00 row now reads "as $1.50, + India 2022 ($1.55)"
   - column renamed "Producers dropped" → **"Countries dropped"** (Singapore and India are not established producers)
3. POOL_blade_band "Not in the number": "$2-rule figure (18.4M)" → **18.5M**.
4. POOL_blade_circ weak point: "60% of world weight is Comtrade-estimated" → **about 73% of world HS 820239 net weight (including the US row) is flagged as estimated**. The 57-61% figure belongs to HS 820220.

Not changed (substantive; the author's call): the POOL_blade_band central (re-pricing recommendation above), the Variant B split range, and the Starrett quote wording.

---

# Re-check 3: esaw_best_estimates.md revision 3 (2026-09-29)

Scope: the five new cards (steel count, wood share, life ratio, carbide-equivalent total, bandsaw value conversion), a primary-source search for the steel-to-carbide life ratio, the 13 rules and the status table, and the user's bandsaw decision.

Method:
- Fresh Census API pulls for HTS 8202310000 by country, 2022-23 (key in an environment variable only).
- Comtrade HS 820231 for all reporters, the EU row and China's exports.
- Recomputation from the earlier 8202200060 pulls.

Scripts: `check_esaw/recheck3.py`, `recheck.py`. Backups of revision 3 before my edits: `check_esaw/esaw_best_estimates_rev3_backup.md` and `cards_esaw_inputs_rev3_backup.csv`.

## 1. New cards reproduced

**POOL_blade_steel_count: 72.1M (72-116M). REPRODUCED.**
- HTS 8202310000: 39,412,011 (36 countries) / 18,879,280 (33).
- Comtrade US value 233,917,407 / 163,261,446. Non-EU 476,499,125 / 389,177,319, EU row 79,975,451.5 / 47,312,563.8.
- Shares 0.4204 / 0.3740, world 93.76M / 50.48M, mean 72.1M.
- Weight shares 0.2676 / 0.2241 reproduce, giving the high of 115.8M. The estimated-weight fraction is 57.7% / 55.9%, matching "about 57%".
- China's 820231 exports of $166.4M reproduce.
- **Not verified:** the EU PRODCOM 25732030 units (10.5M / 8.0M) and values, which sit in "Not in the number" and cross-checks only.
- Note for rule 5: the two years differ 1.9×, driven by China (22.15M → 7.43M items). The mean is correct per the standard, but the swing belongs in the weak point.

**STEEL_wood_share: 0.555 (0.36-0.70). REPRODUCED.** Every record, unit value and sensitivity row checks exactly:
- $2: 0.653 / 0.064, mean 0.36.
- $3 = $5: 0.653 / 0.457, mean 0.555.
- $8: 0.658 / 0.514, mean 0.586.
- $10: 0.702 / 0.514, mean 0.608.

Test of the "$5 = wood blade" rule:
- **Uniform?** Yes. It is one threshold on every country record (rule 3), with effects listed.
- **What it drops:** nothing. It classifies records rather than deleting them, so rule 11's "must not drop known producers" is not engaged. In effect it says: China, Vietnam, Poland (2022) and Hong Kong = wood; everyone else (Italy 9.2M / 7.7M items at $11-12, Thailand, Canada, Japan, Germany) = not wood.
- **Defensible?** Mostly, for one reason the card should state: **there is an empty price gap in both years.** No country record lies between $2.41 and $5.17 (2023) or between $1.88 and $5.59 (2022). Any threshold from $2.50 to $5.00 therefore gives the identical 0.555, so $5 is not a knife-edge choice.
- **Weaknesses:**
  1. Italy is the largest "non-wood" record (9.2M items). Italian steel blades at $11-12 could be HSS woodworking blades rather than metal-cutting ones. No source settles this, and it is the single biggest lever: moving Italy to wood gives about 0.85 in 2022.
  2. Poland 2022 (2.81M at $0.69) is probably parts, since Poland 2023 is 43,841 at $5.17. Excluding it gives (25.75 − 2.81) / (39.41 − 2.81) = 0.627 for 2022, a mean of 0.54. The card already sizes this.
- **Sourced alternative:** none found. I re-checked the HTS: the only line is 8202.31.00.00. The card's check of nine national tariff schedules and PRODCOM 25732030 (a single line) is consistent with this.
- **Recommendation:** keep the rule. Add one line: "any threshold between $2.50 and $5.00 gives the same share (empty price gap)". Add Italy's classification to the weak point.

**POOL_blade_circ_total: REPRODUCED at the revision-3 inputs.** 41.90 / 33.29 gives 37.6M; the allocation is 25.2 / 8.0 / 4.5; the range is 25.5 / 99.0M. **Now recomputed with the new life ratio** (section 2): 36.6M.

**POOL_blade_band (value conversion): 46.0M. REPRODUCED.**
- Kept items 5,344,816 / 2,274,490.
- Value of records below $2: 19,617,555 (Mexico, Brazil, India) / 19,621,569 (Mexico, Brazil, Singapore).
- China's unit value: 2,066,313 / 590,304 = 3.500; 927,415 / 267,283 = 3.470.
- Result: 52.29M / 39.80M, mean 46.0M.
- The comparison table's raw (113.4) and $2 (18.4) figures were stale; they are corrected to 113.5 / 18.5 (re-check 2 values).

## 2. PRIORITY: primary source for the steel-to-carbide life ratio

**Found and adopted, as a better source than the consumer web (though still not peer-reviewed):**

Lehmann, B. (1999), "Saw Tooth Design and Tipping Materials", Thin Kerf Technologies Inc., British Columbia. The author is P.Eng, Ph.D., Sr. Engineer. http://www.thinkerf.com/Downloads/SawTooth.PDF , Table I "Relative Properties of Tipping Materials", column "Wear Resistance":

| Material | Wear resistance as printed |
|---|---|
| Saw Steel | "1" |
| Plasma or Induction Hardening | "2 - 3.5" |
| Stellite | "5 - 12" |
| Carbide | "6 - 20" |
| Diamond | "> 1000" |

- Text above the table: "The wear factors are relative to swaged saw steel."
- Footnote 1: "Based on data collected by Dr. Eberhart Kirbach." Kirbach is the Forintek Canada researcher whose saw-tooth dulling studies appeared in *Forest Products Journal*.
- The ratio is 1/20-1/6 = **0.05-0.17**. At the midpoint, 1/13 = **0.077**. The geometric mean, 1/√120, is 0.091.
- The revision-3 value of 0.1 falls inside this range. The central moves slightly down.

**Standing:** T3/T4 engineering paper. It is a primary-data attribution (Kirbach's measurements), but not itself peer-reviewed, and the underlying data are not reproduced in it. It concerns sawmill saw teeth (swaged saw steel) rather than consumer circular blades. It is stated on the card as a material factor.

**Searched, no usable ratio:**

| Source | Result |
|---|---|
| Koch (1964) *Wood Machining Processes* | Not online; no snippet found |
| Bayoumi, Bailey & Stewart (1985) *Wear* 105:133 | Paywalled |
| Kirbach & Bonac (1982) FPJ | Stellite vs carbide only; not accessed |
| Naylor & Hackney (2013) *BioResources* 8(2) review | Read; qualitative only |
| Torkghashghaei et al. (2023) *BioResources* 18(1) | Carbide saws only |
| Szwajka & Trzepieciński (2016) | Different wear criteria |
| Leitz Lexicon Ed. 7, ch.11 Cutting materials (PDF pp.16-20) | Read; qualitative only ("Considerably longer tool life compared to HL steel", coated HS "five fold" vs uncoated). No HS:HW factor |
| US 5925197 (hard alloys for wood tools) | Carbide grades vs each other only |
| FPL "Circular sawmills and their efficient operation" | The URL now redirects away; not retrieved |
| The ScienceAlert (J. Applied Sci. 2010) carbide wear review | 403 |
| Wood Handbook FPL-GTR-190 | Has no machining chapter giving tool-life factors |

**A lead for the author:** Kirbach & Bonac (1982) or Kirbach's Forintek reports may contain the steel baseline behind Lehmann's table. Obtaining one via interlibrary loan would lift the source to peer-reviewed.

## 3. Rules and status table

- Rules 1-3 and 5-13 are met on the new cards, with these notes:
  - Rule 5: the steel year swing (above).
  - Rule 9: the weak points are accurate after my edits.
  - Rule 10: every new lookup names the portal and settings; the thinkerf URL is plain http.
  - Rule 12: not applicable.
- Rule 4: STEEL_life_ratio no longer rests on T6. The central is now a technical-paper figure with sourced range ends.
- Status table: it previously said "New, not yet checked" for four rows and "Not settled" for bandsaw blades. Both are updated (below).

## Edits made directly (listed)

**`esaw_best_estimates.md`:**
1. **STEEL_life_ratio card rewritten.** Central 0.1 → **0.077** (1/13, Lehmann 1999 Table I); range 0.02-0.33 → **0.05-0.17**. Family Handyman, Carbide Processors and Wood-Mizer are demoted to cross-check lines. The literature-searched list and locator are updated.
2. **POOL_blade_circ_total recomputed:**
   - input D 0.1 → 0.077
   - 2022 41.90 → **40.48M**; 2023 33.29 → **32.75M**; mean 37.6 → **36.6M**
   - steel adds 4.2M (13%) → 3.2M (9%)
   - allocation 25.2 / 8.0 / 4.5 → **24.5 / 7.8 / 4.4M**
   - range 25.5-99M → **26-86M** (low 25 + 72.1 × 0.36 × 0.05; high 72 + 115.8 × 0.70 / 6)
   - heading, cross-check and weak point updated
3. **Status table:**
   - steel count, wood share, life ratio and carbide-equivalent total → "Checked (re-check 3)", with the new life-ratio and total values and ranges
   - the bandsaw row → **46.0M, 18.5-113.5M, "Checked; adopted by user"**
   - "Not settled" wording removed
4. **Header:** "five new cards are awaiting that check" replaced; title notes re-check 3. The user-decisions list gains item 3 (bandsaw = value conversion). The "Open item" line is removed.
5. **Bandsaw restructure (user decision):**
   - the value-conversion card is now **POOL_blade_band** (adopted; 46.0M; range low 18.5M $2 rule, high 113.5M raw ceiling; year values 39.8 / 52.3)
   - the former raw card is renamed **POOL_blade_band_raw** (comparison card, not adopted; supplies US share inputs B-C and the raw/$2 lines), with its "Choice" line marked superseded
   - the comparison table is retitled "value conversion adopted"
   - stale 113.4 / 18.4 → 113.5 / 18.5
   - cross-references updated

**`cards_esaw_inputs.csv`** (now 94 rows):
- card IDs renamed POOL_blade_band → POOL_blade_band_raw, and POOL_blade_band_valueconv → POOL_blade_band
- a Lehmann (1999) row added as the STEEL_life_ratio central
- the Family Handyman, Wood-Mizer and Carbide Processors rows relabelled as cross-checks
- the POOL_blade_circ_total equation row updated to 0.077 / 36.6M / 24.5-7.8-4.4M

**Not changed** (the author's call):
- the wood-share "empty price gap" sentence and the Italy weak point
- the steel-count year-swing weak point
- verification of the PRODCOM steel figures

---

# Re-check 4: esaw_best_estimates.md revision 4 (2026-09-29)

Scope: CIRC_wood_share (Economic Census wood share, replacing the $5 rule) and the rebuilt POOL_blade_circ_total; the data.census.gov instructions; the 0.96 high end; rule and status consistency.

Method:
- Census API, 2022 and 2017 `ecnnapcsind` (key in an environment variable only).
- The data.census.gov table, opened in a browser.
- The earlier HTS 8202310000 by-country pulls.

Pre-edit backups: `check_esaw/esaw_best_estimates_rev4_pre_recheck4.md` and `cards_esaw_inputs_rev4_pre_recheck4.csv`.

## Reproduced

**CIRC_wood_share = 0.764. REPRODUCED.**
- The API (2022, NAICS 332216) gives:
  - NAPCS 2050300003: 267,632 (CV 1.9)
  - NAPCS 2050300006: 61,218 (CV 7.2)
  - NAPCS 2050325003: 101,489 (CV 21.1)
- 328,850 / 430,339 = 0.7642.
- The 2017 cross-check reproduces: 96,679 (RSE 12.3) + 13,316 (22.1) against 160,617 (36.0) gives 0.406.
- The labels match the card.
- The table has quantity columns (NAPCSQPRD / NAPCSQSHP), but they are empty for these lines, so a count-based share is not available.
- The web table's "imputed percentage" column appeared to read "80% to less than 90%" for 2050300003, but my scrape of that column was ambiguous and the API field returned code 0. Worth a look by the author, since heavy imputation would belong in the weak point.

**POOL_blade_circ_total = 80.6M. REPRODUCED.**
- (35.77 + 93.76) × 0.764 = 98.96M; (30.98 + 50.48) × 0.764 = 62.24M; mean 80.60M.
- Allocation 53.91 / 17.07 / 9.61, giving 53.9 / 17.1 / 9.6M.
- Low: (25 + 72.1) × 0.764 = 74.2M.
- The high was 179.8M at 0.96; it is **176.8M** at the corrected 0.944 (below).

## (1) data.census.gov instructions

**The written instructions did not work as stated, and I replaced them.**
- The search link `table?q=EC2200NAPCSINDPRD&n=332216` now jumps straight to the table rather than a result list. The table shows only the United States / 332216 total row, confirming the writer's observation.
- **Working method, tested:** add a NAPCS product filter to the link, `codeset=naics~332216,napcs~<code>`, for example https://data.census.gov/table/ECNNAPCSIND2022.EC2200NAPCSINDPRD?codeset=naics~332216,napcs~2050300003 .
  - The row appears on screen.
  - Scrolling right shows "Sales, value of shipments, or revenue of NAPCS collection code ($1,000)" = 267,632 and CV = 1.9.
- **Only one `napcs~` code per link works;** with several, the site keeps only the last.
- The manual route also works: Filters → "Search for a filter" → type the product name → tick the code under Codes → NAPCS Collection.
- I did not test the CSV download (it is a file download); the API query in the appendix is the scripted alternative, and it works.
- The card, the portal table and the CSV now give three one-code links.

## (2) The 0.96 high end

- The arithmetic reproduces: 1 − 1,456,948 / 39,412,011 = 0.963 and 1 − 805,714 / 18,879,280 = 0.957.
- **But the four-country list (Japan, Germany, Taiwan, Netherlands) was hand-picked,** which rule 3 does not allow. It also leaves out Canada 2023: 530,909 blades at $22.87, the largest high-price record that year.
- **Fix applied:** one uniform rule, "records at ≥ $18.00 per item = metal-cutting". The card's own stated price class is $18-89.
  - 2022: 23 countries, 1,527,079 units, giving 0.961.
  - 2023: 24 countries, 1,392,990 units, giving 0.926.
  - Mean **0.944**. A $15 threshold gives the same result.
- The range high therefore moves 0.96 → **0.944**, and the POOL_blade_circ_total high moves 179.8 → **176.8M** (187.3 × 0.944).
- **Remaining caveats:** the proxy is a unit share of steel imports only, and it assumes that everything under $18 is for wood. Italy's 9.2M blades at $12 dominate that assumption. The proxy is also applied to carbide blades as part of an envelope. All of this is correctly stated as range-only.

## (3) Rules and consistency

| Rule | Status |
|---|---|
| Rule 1 | ≤ 5 inputs |
| Rule 3 | Fixed above |
| Rule 4 | The central is sourced |
| Rule 5 | The five-yearly census is stated |
| Rule 6 | The 2017 figure is a cross-check only |
| Rule 7 | One source |
| Rule 9 | The weak point is accurate |
| Rule 10 | Now working links; API in the appendix |
| Rule 11 | Classifies, drops nothing |

Status table and decisions list:
- Decisions 1-5 agree with the table: STEEL_life_ratio is "kept on file, not applied"; the $5 rule is replaced; three pools; bandsaw value conversion.
- The CIRC_wood_share and POOL_blade_circ_total rows now read "Checked (re-check 4)".

## Edits made directly

**`esaw_best_estimates.md`:**
1. CIRC_wood_share:
   - high 0.96 → **0.944** (uniform ≥ $18 rule; the replaced four-country version is noted)
   - input D redefined (1,527,079 / 1,392,990)
   - heading range updated
   - the D/E lookup text rewritten
2. CIRC_wood_share lookup A-C rewritten with three tested one-code links, the scroll/collapse note, the manual filter route and the one-code limit. The 2017 note says its link form was not tested.
3. The portal table row for data.census.gov now gives the working link form.
4. POOL_blade_circ_total: heading range 74-180M → **74-177M**; high 179.8M → **176.8M**; the revision-3 cross-check is reworded ("75.5M" is revision 3's method in raw-count terms, not what revision 3 reported, which was 36.6M carbide-equivalent).
5. Status table: CIRC_wood_share → "Checked (re-check 4)", range 0.764-0.94; POOL_blade_circ_total → "Checked (re-check 4)", range 74-177M. The header says re-checks 1-4.

**`cards_esaw_inputs.csv`:**
- The CIRC_wood_share A-C links and settings now use the tested one-code links.
- D rows are redefined under the ≥ $18 rule; the E/result rows read 0.944; the POOL_blade_circ_total range reads 74.2-176.8M.
- 103 rows, unchanged in number.
