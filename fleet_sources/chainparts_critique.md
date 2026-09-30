# Critique: chainsaw consumable pools (chain, 2-stroke oil, battery packs)

Reviewer: adversarial critic. Files reviewed: `chainparts_evidence.md`, `chainparts_datapoints.csv`, `chainparts_recommendations.csv`, `chainparts_ct_820240_*.json`. Cross-checked against `chainsaw_recommendations.csv`.
New data points are in `chainparts_critic_datapoints.csv`. I did not modify any researcher files. I found and downloaded the Chervon prospectus; it is at `critic/chv_05.pdf` and `critic/chv_05.txt`.

**Verdict: ACCEPT WITH FIXES.**
- **POOL_chain:** accepted, with a small downward adjustment to about 150 M loops/yr.
- **POOL_two_stroke_oil:** the diagnosis is right, but the replacement number needs more work. The motorcycle base is stale, the 11.2% share is unusable, the chainsaw bottom-up has the wrong scope, and outboards are missing.
- **POOL_battery:** needs a scope decision. The researcher's 27 M figure is defensible as an OPE-only lower bound, but under the scope the pool implies (all packs a chainsaw can physically use) the figure is about 5 to 8 times larger.

---

## POOL_chain (researcher: 160 M loops/yr, range 117-205)

**1. [OK] The Comtrade totals reproduce exactly.** Severity: n/a.
I re-summed `chainparts_ct_820240_X_2022/2023.json` (partner World, motCode 0, C00):

| Series | Tonnes | USD M |
|---|---|---|
| World exports 2022 | 37,457 | 820.1 |
| World exports 2023 | 33,711 | 757.9 |
| World imports 2023 | 31,386 | 659.2 |

Producer rows for 2023: CN 11,780 t, CH 11,378 t, US 1,881 t, SE 1,798 t, BR 1,584 t, CA 1,527 t, which sum to 29,948 t. All match the researcher's figures.

**2. [OK] Switzerland is STIHL chain (T3 confirmation).** Severity: n/a.
STIHL states that the Swiss plants make "all of the chains for STIHL chainsaws" (corporate.stihl.com, "50 years of meticulous Swiss craftsmanship"). The Swiss plants also make hedge-trimmer blades, but those classify under 8467.9x, not 8202.40. Wil chain shipped to Waiblingen and fitted to new saws is still counted in CH exports, so OEM chain is captured once, at source. That is correct.

**3. [OK] Hong Kong and China double counting is negligible.** Severity: low.
HK exports of HS 820240 in 2023 are only 108 t (2022: 119 t), against 11,780 t from China. Oregon's Fuzhou output is exported directly from CN and counted once. The researcher correctly excluded HK, BE, DE and SG from the producer sum.

A residual risk remains. US (1,881 t), SE (1,798 t) and CA exports probably contain some re-exports:
- The US imports 4,307 t and Sweden imports 1,455 t.
- Sweden's net exports are only 343 t. Sweden's gross 1,798 t is therefore likely largely Husqvarna distribution rather than Swedish production.

The possible over-count is about 1-2 kt, or 4-8 M loops. It is within the stated range.

**4. [WEAK] Swiss net weights are estimated by Comtrade and internally inconsistent.** Severity: medium.
Both Swiss rows have `isNetWgtEstimated=True`:

| Year | Tonnes | USD M | Implied USD/kg |
|---|---|---|---|
| 2022 | 15,316 | 375.9 | 24.5 |
| 2023 | 11,378 | 355.1 | 31.2 |

That is a 27% jump in unit value in one year for the same product, which is implausible. The weight is modelled by Comtrade, not reported by Switzerland. China's rows are also flagged as estimated. Applying the 2022 unit value to 2023 gives CH ≈ 14.5 kt.

Fix: take Swiss mass from Swiss-Impex (Swiss FOCA, T1; tariff 8202.4000), which reports net mass directly. Until then, carry CH as 11-15 kt. This widens the lower bound to 30-33 kt of producer exports.

**5. [WEAK] The HS 820240 scope inflates mass per loop.** Severity: medium.
Three effects matter here:
- **Guide bars.** Bars on their own classify under 8467.91 ("Of chain saws"), so bars shipped alone are not in the flow. However, CBP ruling HQ H322527 (7 June 2023) classifies bar + chain retail sets under 8202.40.60, because the chain gives the set its essential character (GRI 3(b)). Bars weigh 0.4-0.9 kg each, so some bar mass is in the tonnage.
- **"Parts thereof".** The code also covers loose cutters, tie straps and drive links shipped to assemblers.
- **Harvester chain.** Harvester chain is .404", about 1.6-2.0 mm gauge and about 1 kg per loop. It is in the code, and handheld saws cannot use it post-catastrophe.

The US export figure of 0.506 kg/item is consistent with sets and harvester chain being present (US HTS 8202.40.30 reports in No. and m).

Reels need separate treatment. A 100 ft reel of 3/8" chain is 1,200 in / 0.75 in per drive link ≈ 1,600 drive links, or about 22 loops of 72 DL (about 28 loops of 56 DL). **One loop is roughly 4-5 ft, not 25 ft.** A mass-based conversion handles reels correctly. But the item-based checks (Japan 0.239, HK 0.26-0.27 kg/item) are biased *upward* where a reel counts as one item, and biased the same way by sets.

Two further points pull the average mass per loop in opposite directions:
- About 8 M of the roughly 22 M new saws a year are electric, and these use 3/8" LP / 1/4" chain at about 0.12-0.2 kg.
- Pro and farm chain in the 0.30-0.36 kg range is a large share of *replacement* demand.

Fix: deduct 5-15% of tonnage for harvester chain, bars in sets and loose parts. Keep 0.24-0.25 kg per loop-equivalent for handheld chain. The result is 40 kt × 0.90 / 0.24 ≈ **150 M loops/yr**, with a range of 110-200.

**6. [WEAK] Domestic retention of 5-15 kt is unsourced, and it drives about 25% of the answer.** Severity: medium.
The main unknowns are Oregon Portland's domestic shipments and Chinese domestic chain for Chinese domestic saws. US HTS 8202.40.30/.60 import item counts (USITC DataWeb) would pin down US apparent consumption.

Fix: at minimum, state the retention as an explicit assumption in the paper and give the 120 M lower bound alongside the central value.

**7. [OK] The result is consistent with the chainsaw fleet.** Severity: n/a.
- Fleet (chainsaw researcher): about 190 M installed (140 petrol + 25 battery + 25 corded) and about 22 M sold/yr.
- OEM fitment at 1 loop per new saw is about 22 M, or 14-15% of 150-160 M loops.
- Replacement is about 130 M/yr, or about 0.7 loops per installed saw per year.

A bottom-up check supports this:
- Residential use is 13 h/yr (EPA NR-005d Table 4). At about 40-80 h of life per chain across 5-10 sharpenings, residential saws need about 0.2-0.3 loops/yr. For about 170 M saws that is about 35-50 M.
- Commercial use is 303 h/yr. Martin (2022) found at least 9.7 chains retired per crew per year. About 15-20 M commercial saws would plausibly account for the remaining 80-100 M.

Blount's 23% OEM share of FLAG *value* (FY2014 10-K) is higher than the implied 14% world OEM *unit* share. This is expected, because STIHL and Husqvarna fit their own chain and Oregon over-indexes on OEM supply to third-party brands.

The old value of 512 M would imply about 2.7 replacement loops per installed saw per year, which is not credible for a residential-dominated fleet. **The recommended scale is consistent with the fleet.**

**8. [MISSED-SOURCE] Company volume disclosures (low priority).** Severity: low.
Neither STIHL (Wil) nor Oregon publishes km/yr or links/yr. I checked STIHL's Switzerland and 50-years pages; there are no volume figures, only "about 1,000 employees" and three-shift operation. Blount 10-Ks do not give volumes either.

Revenue triangulation (my estimate):
- CH exports at USD 355 M ÷ about USD 7-8 per loop FOB gives 45-50 M STIHL loops.
- CN at USD 135 M ÷ about USD 2.9 per loop gives about 45 M.
- Oregon's FLAG chain revenue of about USD 300-400 M at USD 6-8 per loop gives about 45-60 M, partly overlapping CN (Fuzhou), US, CA and BR exports.

The total is about 130-160 M. This is independent of the kg/loop assumption and supports the recommendation.

**Recommended POOL_chain: 150 M loops/yr** (range 110-200; medium confidence). This changes the researcher's 160 by -6% and the current 512.26 by -71%.

---

## POOL_two_stroke_oil (researcher: 155 M L fungible, or 16 M L chainsaw-only)

**9. [OK] The diagnosis of the current value is correct.** Severity: n/a.
1,080 kt / 0.9175 = 1,177.1 M L exactly. The 1,080 kt is Kline's c.2012 figure for the *whole* two-wheeler lubricant market. It is a scope error and should be retired.

**10. [ERROR] The motorcycle 2T component rests on a stale base and an unusable share.** Severity: high.
- **Stale base.** 1,080 kt is a c.2012 figure. Kline's later figures, reported by Lubes'n'Greases (T4), are 1.4-1.5 Mt in 2017 (LubeReport Asia, 6 July 2018) and "about 2 million to 3 million metric tons" in 2024 (LubeReport Americas, 20 Aug 2025).
- **Unusable share.** The researcher attributed the 11.2% "2T share" to FMI. I opened the FMI page. It says the 2T "segment maintains 11.2% market share" within an *engine-type* segmentation, and gives neither a volume basis nor a year.
- **FMI is internally unreliable.** The same page sizes the market at USD 39.2 bn (2025). Against Lubes'n'Greases' USD 10-15 bn for 2-3 Mt, that is off by 3x. The 11.2% should not be multiplied into a Kline tonnage.

The combination also mixes a c.2012 base with a c.2025 share. Motorcycle 2T in 2012 was plausibly a larger share of that market than 11% (India, Indonesia and Vietnam legacy fleets), while today it is smaller in share but applies to a bigger base.

Fix: bracket motorcycle 2T as 3-10% of 1.45 Mt (2017) = 45-145 kt ≈ **50-165 M L** (at 0.87 kg/L). State it as a range with an explicit share assumption, and do not cite FMI as a source.

**11. [ERROR] The chainsaw bottom-up uses the wrong wood scope and a per-m³ rate that is too low.** Severity: medium.
Three problems:
- **(a) Wrong wood scope.** Applying 0.208 L/m³ to *all* 4 bn m³ of FAO roundwood assumes every cubic metre is chainsaw-cut. In reality:
  - Most Nordic and North American industrial roundwood, and plantation roundwood in Brazil, Chile and New Zealand, is cut by harvesters or feller-bunchers.
  - Much of the roughly 2 bn m³ of woodfuel in Africa and Asia is gathered, or cut with axes and machetes.
  - A defensible chainsaw share is about 30-45%, or about 1.2-1.8 bn m³ (industrial about 40-50%, woodfuel about 20-40%). This is a judgement; no global source was found.
- **(b) Per-m³ rate too low.** 0.208 L/m³ is back-solved from an abstract about felling in high-yield Serbian beech-fir stands. Firewood bucking to short lengths and small-diameter wood consume more fuel per m³, plausibly 0.3-0.6 L/m³.
- **(c) Non-forest use is missing.** FAO does not capture arboriculture, storm clean-up, farm use or residential pruning. A fleet check:
  - US NONROAD residential use (13 h/yr at LF 0.7) and about 0.9 L/h gives about 12 L fuel/yr per saw, or about 0.23 L of 2T oil per saw at 50:1.
  - About 150 M non-commercial saws globally would then use about 35 M L of oil.
  - Part of this is already inside FAO woodfuel.
- **Mix ratio.** Developing-country users often mix at 1:25-1:40 rather than 1:50, which raises oil per litre of fuel by 25-100%.

My revised chainsaw 2T estimate is 1.5 bn m³ × 0.3-0.6 L/m³ / 45 (a 40:1 to 50:1 blend) ≈ 10-20 M L, plus about 10-30 M L of non-FAO residential and arborist use. **That gives about 30 M L/yr, with a range of 15-60.**

A sanity check shows why a fleet-hours method cannot be used alone. 10% of 140 M saws × 303 h/yr commercial is about 4.2 bn saw-hours. At about 5 m³/h that is about 21 bn m³, five times all global roundwood. The NONROAD commercial hours must not be applied globally.

**12. [MISSED-SOURCE] Outboard and other small-engine 2T oil is missing, and it is probably as large as the motorcycle component.** Severity: medium.
- FAO SOFIA 2024 ("Fishing fleet") counts 3.3 M motorised fishing vessels (2022), 80% in Asia. A large share of small ones are powered by 2-stroke outboards.
- At about 1,000-2,000 L of fuel per boat per year and 1:50-1:100 (TC-W3), each outboard uses about 10-40 L of oil per year. For 1-2 M 2-stroke outboards that is **about 20-80 M L/yr**. This is my own derivation and the outboard share is not sourced.
- Other handheld OPE (trimmers, brushcutters, blowers, hedge-trimmers, backpack sprayers) typically outnumber chainsaws 2-3:1 in the US CARB/NONROAD populations, although at lower hours. They plausibly add about 30-60 M L.

TC-W3 is formulated for water-cooled engines and runs somewhat hotter in air-cooled use, but it is workable at the richer end of the mix range.

**13. [MISSED] Scope recommendation, and a conceptual point the paper should make.** Severity: high (a modelling decision).

On scope: the pool should represent **all 2T oil in supply chains**. After the catastrophe, any 2T oil (motorcycle JASO FB/FC/FD, OPE, marine) will be diverted to chainsaws before it is used for leisure or transport. Using the chainsaw share only (about 30 M L) would understate availability by about 5-10x.

My recommended central value is:

| Component | M L/yr |
|---|---|
| Motorcycle 2T | 100 (50-165) |
| Outboard | 40 (20-80) |
| Chainsaw | 30 (15-60) |
| Other OPE | 40 (30-60) |
| **Total** | **≈ 210 (range 115-365)** |

This has low confidence. It is -82% versus the current 1,177.1 and +35% versus the researcher's 155.

On the conceptual point: 2T oil is **not a hard constraint**. Petrol chainsaws run, with more wear and carbon build-up, on 4-stroke motor oil at about 1:25-1:32. Pre-1980s practice was SAE 30 at 1:16-1:20, and castor and vegetable oils were used historically. Global finished lubricant demand is about 37-40 Mt/yr; Kline says 2-wheeler lubricant is "little under 3%", which implies about 36 Mt. Any 2T oil pool is therefore a quality or wear constraint, not a volume one.

The paper should either (a) treat 2T oil as non-binding, or (b) model substitution with a wear penalty. It should not present the 2T pool as a hard limit.

---

## POOL_battery (researcher: 27.2 M packs/yr)

**14. [OK/WEAK] The Frost & Sullivan share is verified, but it is a value share of all OPE.** Severity: low.
I located the Chervon HKEX prospectus (17 Dec 2021, `hkexnews.hk/listedco/listconews/sehk/2021/1217/2021121700005.pdf`, Industry Overview pp.102-117). It confirms:
- North America is "US$13.8 billion ... 55.2%" of the global OPE market in 2020 (printed p.107).
- Global cordless OPE was **US$3.6 bn in 2020** and US$5.6 bn in 2025E (printed p.106 chart).
- Global cordless electric power tools were **US$10.3 bn in 2020** (printed p.104 chart).

**The prospectus contains no unit or battery-pack counts**, so the researcher's hope for unit data there is not met. The 55.2% is a *value* share of *all* OPE, which is mostly gas. Applying it to lithium *unit* counts assumes that North America's cordless unit share equals its all-OPE value share. Europe is relatively more cordless (robot mowers, battery handhelds), so the global multiplier is probably larger than 1/0.55.

A cross-check using my own assumed average cordless-OPE price of about USD 150-200 per unit: USD 3.6 bn gives 18-24 M units in 2020. With about 9% annual growth to 2022-23 that becomes about 22-30 M. This is consistent with 27 M. **As an OPE-only figure, 27 M is fine (range 22-40 M).**

**15. [ERROR, scope] Power-tool platform packs are excluded, although almost every 18 V platform sells a chainsaw.** Severity: high.
EVTank (T4 industry analyst, via Sohu repost of the EVTank 2025 power-tool white paper) reports global power-tool lithium cell shipments of **2.63 bn cells in 2024, up 25.4%**, which implies about 2.10 bn in 2023. Lithium tools are 93.4% of cordless tool shipments.

Converting cells to packs:
- Average pack sizes are 5 cells (18 V 2 Ah), 10 cells (18 V 4-5 Ah), 10-20 cells (36-56 V OPE) and 3 cells (12 V).
- Some cells go into tools with integrated batteries.
- An average of about 7-10 cells per pack gives about **210-300 M packs/yr**.
- Excluding 12 V and integrated packs (about 20-30%) leaves about **150-230 M packs/yr** that could power *some* battery chainsaw. DeWalt 20V, Milwaukee M18, Makita LXT, Bosch 18V, Ryobi ONE+, Einhell PXC, Worx, Greenworks, EGO, STIHL AK/AP and Husqvarna 36 V all have chainsaws.

The pack-count conversion is my derivation. EVTank's cell counts are not a primary source, and the definition of "power tools" may include garden tools.

Platform lock-in is a real caveat: a pack only fits its own brand's saws. The effective pool is therefore somewhere between the OPE-only and all-platform figures.

Fix: carry two cases.
- **(i) OPE-dedicated packs: 27 M** (the current recommendation).
- **(ii) All chainsaw-compatible platform packs: about 180 M/yr** (range 120-250).

Use (ii), multiplied by a platform-match factor of about 0.3-0.5, as the central value, for about **70 M packs/yr** (low confidence). Under any scope that includes power-tool packs, the current 38.82 is an underestimate.

Also note that lithium packs lose about 2-4% of capacity per year on the shelf and are not "fresh" stock. This is a secondary modelling effect.

**16. [MISSED-SOURCE] Greenworks and TTI.**
- The Greenworks (301260.SZ) prospectus was only read through the Caitong summary. The original Shenzhen prospectus (cninfo) should contain Greenworks' own battery-pack production and sales volumes (Chinese A-share prospectuses disclose 产销量 by product). This was not accessed and is worth one follow-up.
- TTI annual reports give no pack units (not re-checked in detail).

---

## Follow-up tasks
1. Pull Swiss-Impex (tariff 8202.4000, 2019-2024) for reported net mass and value. This replaces the Comtrade-estimated Swiss weights.
2. Pull USITC DataWeb HTS 8202.40.30/.60 imports and exports with first-unit quantities (No.) to get US loop counts and US apparent consumption. Separately flag reels (the "m" unit).
3. Check EU PRODCOM 25731060 (chain saw chain / blades), which may give EU production in kg or units, including Husqvarna in Sweden.
4. For 2T oil, obtain the Kline "Lubricants for Motorcycles, Scooters and Mopeds" 2T split (paywalled; the Lubes'n'Greases articles may quote it), and India PPAC or Indonesian 2T data. Decide the fungible scope, and add the substitution paragraph (finding 13).
5. For batteries, get the Greenworks cninfo prospectus 产销量 table and the EVTank white paper's cells-per-pack or pack-shipment figure. Decide the platform scope (finding 15).
