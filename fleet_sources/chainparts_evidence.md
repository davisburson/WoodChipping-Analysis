# Chainsaw consumable pools: evidence

Raw Comtrade JSON: `chainparts_ct_820240_{X,M}_{2019,2022,2023}.json` (M_2022 hit the rate limit and is empty). Summariser: `chainparts_ct.py`. Filters: partner = World, motCode 0, customsCode C00, partner2 0.

## POOL_chain: saw chain production (current 512.26 M loops/yr → recommended 160 M, medium confidence)

**Company filings (T3).** I read Blount's 10-Ks for FY2003, FY2012 and FY2014 (read_primary). None of them gives a volume, a market size or a market-share percentage. They only say "We believe we are the world's largest producer of cutting chain for chain saws" and give the OEM share of segment sales (24% in 2003, 23% in 2014). The 2003 annual-meeting presentation (EX-99.1) has no volume figures either. The FY2014 10-K (Item 2) names the chain plants: Portland, Curitiba, Guelph and Fuzhou. I searched STIHL's Wil/Bronschhofen pages. They give no km or links per year, only "more than 70 saw chain types, exported to 160 countries". Company filings therefore cannot set this value.

**UN Comtrade HS 820240 (T1, read_primary).**
- World exports: 37,457 t (USD 820.1 M) in 2022 and 33,711 t (USD 757.9 M) in 2023.
- World imports: 32,352 t (USD 622.4 M) in 2019 and 31,386 t (USD 659.2 M) in 2023.
- 2023 exports from producer countries: CH 11,378 t (STIHL), CN 11,780 t, SE 1,798 t, US 1,881 t, CA 1,527 t, BR 1,584 t. Total **29,948 t**.
- Belgium, Germany and Singapore are mainly re-export hubs, so I excluded them.
- Switzerland is missing from the 2019 export data, so I used 2022/23 for production.
- Caveats: most weights are flagged `isNetWgtEstimated`. The HS code also covers "parts thereof" and harvester chain.

**Mass per loop.** Several reporters give item counts alongside kg:
- Japan imports 2023: 386,164 kg / 1,613,491 items = **0.239 kg**.
- Hong Kong: imports 0.261 kg, exports 0.271 kg.
- US exports: 0.506 kg per item. This probably includes reels or harvester chain, so I did not use it.

Oregon product pages (T3) agree: 91PX056G (16in, 56DL) weighs 0.46 lb packaged = 0.21 kg; 20LPX078G weighs 0.69 lb net = 0.31 kg; 72LPX072G weighs 0.8 lb packaged = 0.36 kg. I used **0.25 kg/loop**.

**Arithmetic.** Producer exports alone give 29.9 kt / 0.25 = **120 M loops**, a lower bound. Adding an assumed 5–15 kt of chain that is made and used in the same country (US from Oregon Portland, China, Brazil; this is not sourced) gives about 40 kt/yr, which is **≈160 M loops**. The range is 117–205 M.

**Check.** USD 758 M / ~120 M traded loops ≈ USD 6.3/loop FOB, a reasonable wholesale price. The current 512 M would need ~128 kt/yr (3.5× all world trade) or ~USD 1.5/loop. The source of 512.26 is unknown, and it looks like a market-report revenue ÷ price artefact.

**Remaining gaps.**
- Untraded domestic consumption in the US and China.
- US HTS 8202.40.30/.60 item counts (USITC DataWeb, or the Census API with a key). I could not access these; they would give US loops directly.
- EU PRODCOM for saw chain: not checked.

## POOL_chain_spares (no change; low confidence)
I found no survey of spare chains held per owner. Martin (2022, *Arboric. Urban For.* 48(4):233; abstract only) reports 640 chains retired by 132 arborist crews over 6 months. That is at least 9.7 chains per crew per year, and 77% of the retired chains could still be sharpened (mean 4.54 more sharpenings). This makes 2 spares per commercial owner plausible, but it is not a direct source. The 0.1 residential figure is unsourced.

## POOL_two_stroke_oil (current 1,177.1 M L → ~155 M L if the pool is all fungible 2T oil, or ~16 M L if it is chainsaw-only; low confidence)
**Key finding: the current value is a scope error.** 1,080 kt ÷ 0.9175 kg/L = **1,177.1 M L** exactly. The 1,080 kt is Kline's (2013 press release) figure for the *whole two-wheeler lubricants market* ("near 1,080 kilotonnes"; "Engine oils account for over 95% of the total MCO market"). Most of that is 4-stroke oil, and it leaves out 2T oil for small engines and outboards.

- **Motorcycle 2T:** FMI (T5, search snippet only, not_accessed) puts the 2T share at 11.2%. 1,080 × 0.112 / 0.87 gives ≈139 M L. The inputs come from different years (c.2012 base, c.2024 share).
- **Chainsaw bottom-up:**
  - Antonić et al. 2023 (*Sustainability* 15:2795; abstract only, the MDPI page returned 403): savings of 54,000 L fuel per ~1 M m³ at 26% imply a baseline of ≈0.208 L fuel/m³.
  - FAO: about 4 bn m³ roundwood per year (2022).
  - 4e9 × 0.208 / 51 (50:1 mix) = **16 M L** of 2T oil per year if all roundwood were chainsaw-cut. Plausible range 8–50 M L.
- **Recommendation:** the stock of 2T oil in the supply chain is physically usable by any chainsaw. If the model treats the pool as that stock, use about 155 M L (139 + 16). This is a lower bound because outboard and other OPE 2T oil is not included; I found no source for it. If the pool is meant to be only the chainsaw share, use about 16 M L. **The modeller needs to choose between these two scopes.** Kline's two-stroke oil data behind its paywall was not accessed.

## POOL_battery (current 38.82 M packs → ~27 M, low confidence)
- I found no primary count of OPE battery packs.
- **OPEI data (T4, via a Caitong Securities 2024 broker report, read_secondary, p.16):**
  - 2022 North American OPE shipments: 32.52 M. Of these, 26.18 M were handheld, and 13.21 M handheld units were lithium (50.5%).
  - Walk-behind rotary mowers: 4.39 M, of which 39.9% were lithium.
  - Lithium OPE total for North America: about 14.96 M units.
- **Frost & Sullivan** (via the Greenworks prospectus as summarised by Caitong): North America was 55% of global OPE value in 2020.
- **Estimate:** 14.96 / 0.55 ≈ 27 M lithium OPE units globally. At about 1 pack per unit, that is about 27 M packs/yr. Both the 1-pack-per-unit assumption and applying a value share to unit counts are unsourced.
- **Scope issue:** power-tool platform packs (18V/20V/40V) also run battery chainsaws. If those count, the pool is several times larger. I could not locate the Chervon HKEX prospectus Industry Overview section, where Frost & Sullivan unit data would be.
- The current 38.82 is the same order of magnitude but cannot be traced to a source.


## Round 2 (after critic review: ACCEPT WITH FIXES)

### POOL_chain: final 150 M loops/yr (range 110-200, medium confidence)
I adopted the critic's fixes:
- **Switzerland.** Comtrade's weights for Switzerland are imputed, so I checked them against mirror imports (HS 820240, partner = CH, all reporters). Importers recorded **15,354 t (2022)** and **11,577 t (2023)**. The subset of importers that reported actual rather than estimated weights shows the same unit-value rise (USD 20.7 to 26.7/kg). The 2023 drop is therefore real (plausibly OPE destocking plus price increases), not a Comtrade artefact. I use the 2022-23 mean of 13.35 kt.
- **Sweden.** I count Sweden's net exports only (0.34 kt).
- **Deduction for other items.** I deduct 10% (range 5-15%) for harvester chain, bar-and-chain sets (CBP HQ H322527) and loose parts.
- **Reels.** Reels are handled by mass (about 22 loops per 100 ft reel).

**Untraded chain made and used domestically:**
- **US.** The Census International Trade API refused every no-key request from this environment (302 to missing_key; X-DataWebAPI-KeyError). USITC DataWeb needs a login. Neither was accessed, and I found no Oregon statement of Milwaukie output. The only scale indicator is ">1,000 manufacturing and administrative employees" (City of Milwaukie profile, T6), about the same headcount as STIHL Wil.
- **China, new sourced floor.** China exported **10,694,869 petrol chainsaws** in 2023 (Comtrade HS 846781). Their OEM chain leaves under 8467.81, not 8202.40, so about **2.35 kt** of Chinese chain is invisible in the 8202.40 data.
- **Retention estimate used:** China 3-6 kt, US 2-5 kt, Brazil 0.5-2 kt, other 0-1 kt, giving about 10 kt (range 6-14).

**Arithmetic:**
- Producer exports: CH 13.35 + CN 11.57 + US 2.20 + CA 1.93 + BR 1.79 + SE (net) 0.34 = **31.2 kt**.
- (31.2 + 10) × 0.90 / 0.245 kg = **151 M, reported as 150 M**.
- Low: (29.9 + 6) × 0.85 / 0.28 = 109. High: (33 + 14) × 0.95 / 0.22 = 203.

This matches the critic's revenue triangulation (130-160 M) and fleet check.

### POOL_two_stroke_oil: scope = all 2T oil; ~300 M L/yr (range 145-535, low confidence)
**Direct figures.** No accessible source gives global 2T oil volume.
- Kline (via Lubes'n'Greases) gives only total motorcycle oil: 1.4-1.5 Mt in 2017 (LubeReport Asia, 6 Jul 2018) and 2-3 Mt in 2024 (LubeReport Americas, 20 Aug 2025). I checked both articles; neither gives a 2T split.
- India: 200-250 kt of two-wheeler lubricant in 2015, again with no 2T split.
- The Kline 2T report and PPAC data were not accessible. I found nothing usable for Indonesia or Vietnam 2T fleets, or for TC-W3 volumes.

**Bottom-up by segment:**

| Segment | Central (M L/yr) | Range | Basis |
|---|---|---|---|
| Motorcycles/scooters/3-wheelers (incl. CNG 2-stroke autos) | 100 | 50-165 | Kline 1.45 Mt (2017) × 3-10% 2T share (assumed) / 0.87 kg/L |
| Outboard / marine | 45 | 20-100 | See outboard note below |
| Handheld petrol OPE incl. chainsaws | 131 (chainsaws 33) | 65-230 | See handheld note below |
| Other recreational (snowmobiles, off-road motorcycles, PWCs, mopeds) | 20 | 10-40 | Judgement; unsourced |
| **Total** | **~300** | **145-535** | |

**Outboard / marine basis:**
- FAO SOFIA 2024: 3.3 M motorised fishing vessels (critic row).
- US pleasure craft burned 1,632 M gal of gasoline in 2006 (ORNL/TM-2009/222 Table 3.18, NONROAD2005). If 15-25% of that is 2-stroke fuel mixed at 50:1-100:1, the US alone uses 9-31 M L of oil.
- NONROAD: 2-stroke outboards run 34.8 h/yr at a load factor of 0.21.

**Handheld OPE basis.**
1. **Sales, about 42 M units/yr:**
   - Comtrade 2023: China exported 10.7 M petrol chainsaws and 13.7 M other non-electric handheld tools (HS 846789).
   - DE/SE/US/JP/IT/AT exported another 3.9 M units of HS 846789.
   - Domestic markets are added on top.
2. **Lifetime oil per unit:** EPA NR-005d Table 4 median life (full-load hours) × assumed rated kW × 0.65 kg/kWh / 0.74 kg/L / 50:
   - residential units: 0.56-1.0 L
   - commercial trimmer: 6 L; commercial chainsaw: 10 L; commercial blower: 27 L
3. **Commercial share (assumed):** 15% of chainsaws, 25% of trimmers, 30% of blowers.
4. **Annual oil** = annual sales × lifetime oil per unit, which gives 131 M L.

The chainsaw subtotal (33 M L) independently corroborates the critic's 30 M L.

**Why this differs from the critic's 210:** my handheld-OPE estimate is higher, driven by commercial blowers and brushcutters. I did not recount the critic's "other OPE 40".

**Implications:**
- Supply-chain stock at 2/12 of annual production is about **50 M L** of 2T oil.
- Per 1,000 petrol chainsaws running 300 h/yr at ~1.5 L/h at 50:1, oil demand is about 9,000 L/yr. The pool would support about 5-6 M such saws for a year, before substitution. So it could bind at scale.
- It is a **soft** constraint. 4T motor oil (most of the ~38 Mt/yr of global lubricants; LnG/Kline) runs in 2-stroke saws at ~1:25 with extra wear and carbon build-up. Recommendation: model 2T oil as a pool with a fallback to 4T oil at a wear penalty, not as a hard stop.

### POOL_battery: two scope variants
- **(a) OPE-dedicated packs: 27 M/yr** (range 22-40). Basis: OPEI North American lithium OPE units (via Caitong) divided by the 55.2% North American value share. The critic verified that share directly in the Chervon prospectus (p.107). The Chervon prospectus contains no pack or unit counts.
- **(b) All chainsaw-compatible platform packs: ~180 M/yr before brand matching** (150-230). Basis: EVTank, 2.63 bn power-tool Li-ion cells in 2024 (read by the critic via a Sohu repost), / 7-10 cells per pack × 0.7-0.8 chainsaw-capable platforms. After a 0.3-0.5 brand-match factor this is **~70 M/yr** (45-115).

**Which fits the model.** The model's pool = supply-chain stock (annual production × 2/12) + owner spares + installed saws × 2.5 packs. Packs attached to installed saws enter through the installed-units term, so the annual-production term only sizes the warehouse and retail stock. Stocked 18/20/36/40 V platform packs (DeWalt, Milwaukee, Makita, Bosch, Ryobi, EGO, STIHL, Husqvarna, Greenworks, etc.) fit the installed chainsaws of the same brand. The pool as defined therefore corresponds to **(b) with the brand-match factor: recommend 70 M** (supply-chain stock about 12 M packs). Use (a) only as a conservative floor.

The EVTank cells-per-pack conversion and the match factor are unsourced assumptions.


## Round 3 (user direction: 2T oil owner-held stock; tighten chain)

### POOL_chain: 145 M loops/yr (range 110-200, medium confidence)
**Data.** I pulled US Census International Trade API data at HS10, 2019 to Jan-Aug 2025. The key was held in an environment variable only and is redacted from every saved URL.

US imports:

| Year | .6030 reels (M m) | .6060 loops/parts (M items) | .3000 alloy-steel (M items) |
|---|---|---|---|
| 2019 | 7.68 | qty not reported | 2.29 |
| 2020 | 8.00 | 7.61 | 2.34 |
| 2021 | 7.72 | 9.37 | 2.83 |
| 2022 | 8.26 | 8.21 | 1.87 |
| 2023 | 7.95 | 4.90 | 1.95 |
| 2024 | 5.96 | 5.76 | 1.95 |
| Jan-Aug 2025 | 3.56 | 3.99 | 1.70 |

- In 2023, 7.08 M m of the reel imports came from Switzerland (USD 67.7 M; vessel weight 1.81 M kg). **STIHL ships reel chain to the US for loop assembly.**
- Canada, i.e. Oregon's Guelph plant, supplies 1.80 M items under .3000 and 1.12 M under .6060.
- China supplies 2.90 M items under .6060.
- Total 2023 US imports ≈ 13.4 M loop-equivalents, assuming about 1.2 m of chain per loop.

**US exports** (HS10 8202.40.0000, domestic merchandise only, DF=1):
- 4.53 M items (2022), 3.15 M (2023), 3.14 M (2024); USD 38-52 M.
- Vessel and air weight of all exports in 2023 was 1.90 M kg, about 0.55 kg per item, so exports include reels and harvester chain. This matches Comtrade's 1,881 t.
- This is a **sourced floor on US (Oregon Milwaukie) production: about 1.9 kt/yr exported.** The US production sold at home is still not in any official series.

**New mass check.** Swiss reel chain weighs **0.255 kg/m**. At 1.0-1.2 m per loop that is 0.26-0.31 kg per loop. This is pro-weighted chain; lighter Chinese homeowner chain (USD 11.5/kg) pulls the world mean down. I moved the central mass per loop from 0.245 to 0.255 kg.

**Result.** (31.2 + 10) × 0.90 / 0.255 = **145 M** (range 109-203).

**Consistency check.** US imports (13.4 M loop-equivalents) + US output kept at home (2-5 kt ≈ 8-20 M loops) − re-exports (0.6 M) ≈ 21-33 M loops of US apparent consumption. That is 14-23% of the world total, which is plausible given the US share of the chainsaw fleet.

The binding-constraint implication is unchanged: world chain supply is about 145 M loops/yr, not 512.

### POOL_two_stroke_oil: annual production restated with lawn and garden equipment explicit (300 M L/yr, range 145-535)

| Segment | M L/yr | Range |
|---|---|---|
| Motorcycles / scooters / 3-wheelers | 100 | 50-165 |
| Outboards / marine | 45 | 20-100 |
| Chainsaws | 33 | |
| Trimmers / brushcutters / edgers | 35 | |
| Blowers / vacuums | 51 | |
| Other lawn and garden: hedge trimmers, 2-stroke mowers, augers, tillers, sprayers, cut-off saws | 12 | |
| *Subtotal lawn/garden + handheld* | *131* | *65-230* |
| Other recreational: snowmobiles, dirt bikes, PWC, mopeds | 20 | 10-40 |
| **Total** | **300** | **145-535** |

The lawn/garden rows were already inside the Round 2 "handheld OPE" segment; they are now shown separately.

**Supply-chain term** = 300 × 2/12 = **50 M L**.

### NEW POOL_two_stroke_oil_ownerstock: about 115 M L one-time (range 50-270, low confidence)
This is oil already outside the supply chain: bottles in homes, garages, farms and workshops; premix in cans; fuel in tanks; and oil in injection reservoirs.

| Holder | Fleet | L held per unit | M L (range) |
|---|---|---|---|
| Petrol handheld / lawn equipment | 410 M: 159 M petrol chainsaws (chainsaw team IB10, from CARB SORE stock/sales) + ~250 M other 2-stroke lawn/garden units (~28 M/yr sales from Comtrade HS 846789 exports × ~9 yr) | 0.18 (0.1-0.35) | 74 (36-161) |
| 2-stroke motorcycles / scooters / 3-wheelers | ~20 M (10-35), **derived** from 100 M L/yr of oil ÷ ~5 L/bike-yr; no sourced fleet | 1.0 (0.6-1.5) | 20 (6-50) |
| 2-stroke outboards | ~5.5 M (3.5-9): US 11.6 M registered boats (NMMA 2023) × ~55% outboard × 30-40% 2-stroke (assumed), + FAO fishing fleet + other recreational | 2 (1-4) | 11 (3.5-36) |
| 2-stroke snowmobiles | ~1.7 M: 1.86 M registered in US + Canada (ISMA) + Europe/Russia 0.3-0.8 M, × ~70% 2-stroke (assumed) | 3.5 (2-6) | 6 (3-11) |
| Other recreational | | | 4 (2-10) |
| **Total** | | | **115 (50-270)** |

Notes on the litres-held figures:
- **Handheld:** one retail bottle is shared across a household's tools (retail sizes: 77 mL, 378 mL, 1 L, 1 gal). A 5 L premix can at 50:1 holds 0.1 L of oil. Commercial crews hold 1-5 L per unit. These are T6 judgements.
- **Motorcycles:** tank capacity is 1.0-1.1 L (Yamaha RX-King 135, Slider), assumed about half full, plus a home bottle.
- **Outboards:** premix in 12-25 L portable tanks is 0.25-0.5 L of oil, plus injection tanks and spare bottles.
- **Snowmobiles:** the Ski-Doo 850 E-TEC oil tank is 3.4 L (BRP spec, via search summary). Assumed about half full plus a garage jug.

**Which workbook term.**
- Recommended: a **new 'owner-held stock' input (one-time litres at T0)**. Most of this oil sits with owners of machines other than chainsaws, so it is not naturally an 'owner spares per installed chainsaw' quantity.
- If the existing term must be used: **0.72 L per installed petrol chainsaw** (115 / 159 M), entered as spares-per-owner.
- Owner-held stock is about 2.3× the supply-chain term, so the total accessible 2T oil at T0 is about 165 M L (range ~75-360), before any 4T substitution.
- Reservoir oil and premix must be drained or decanted. Premixed fuel at ~50:1 can go straight into chainsaws.
- The largest uncertainties are the per-unit holdings for handheld equipment (no survey found) and the 2-stroke motorcycle fleet (derived, not counted).
