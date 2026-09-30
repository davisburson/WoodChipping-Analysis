# Electric woodworking saws and blades: evidence (esaw)

Raw pulls are in `fleet/esaw_src/`: the Comtrade JSON (`c_*.json`, `m_*.json`), the Eurostat JSON (`eu_trade*.json`, `prc*.json`), text extracted from the CPSC PDFs (`snpr2023.txt`, `npr2017.txt`, `cpsc_mkt.txt`, `hs2003.txt`), and `build.py`, which writes the two CSVs.

## Sources that anchor everything (all T1, read in full)
1. **CPSC 2023 Supplemental NPR, table saws (88 FR 74908, 1 Nov 2023).**
   - Table 3 (p.74916) gives US table saws in use from CPSC's Product Population Model: 866.5 (2010), 820.3 (2017) and **1003.9 (2021)**, all in units of 10,000.
   - Sec. 4 "Sales and Numbers in Use" gives shipments of 429k-825k/yr (2002-17) and **746k-995k/yr (2018-20)**. The unit mix is bench 79%, contractor/hybrid 12% and cabinet 9%.
   - Product lives are **10 / 17 / 24 yr** (bench / contractor / cabinet).
   - The 2017 in-use split is bench 5.35M, contractor 1.4M and **cabinet 1.46M (18%)**.
2. **IEc for CPSC (2016), Revised Final Table Saws Market Research Report.** Exhibit 3 gives the PTI shipment series (e.g. 625k in 2014). Exhibits 6-7 show US imports of the table-saw HTS lines at 825,940 units (2014), with more than 90% from China and Taiwan.
3. **CPSC (2003) Hazard Screening Report, Power Tools and Workshop Equipment.** Table 1 (cont., p.10):
   - Portable circular saws: **48% of households, 50M in use, 12 yr useful life**.
   - Bench/table saws: 15 yr.
   - Band saws: 15 yr.
   - Caveat: CPSC calls these in-use estimates "very imprecise" (footnote 5).
4. **UN Comtrade** (public API). Units are reported for HS 846722 and 846591. For HS 8202 the US reports blade *numbers* as altQty, which gives a T1 unit mass per blade.
5. **Eurostat Comext (CN8) and PRODCOM (DS-059358).** These split hand-held saws into circular, chain and other, and stationary saws into band, circular and other. They also give EU production in units.

## IB14: circular saw (current 264.4M; recommended 158M, -40%)
- **(a) Flow x life.**
  - Global flow of hand-held electric saws in 2019 was 43.6M units: China exports 39.34M, EU production 2.45M (PRODCOM), Mexico exports 1.64M and Taiwan 0.14M. In 2022 it was 53.6M.
  - The circular-saw share of HS 8467.22 comes from EU extra-EU imports: 28.1% (2019) and 21.1% (2022). The share falls in 2022 because of a surge in electric chainsaws.
  - That gives 12.3M and 11.3M circular saws per year, a mean of 11.8M/yr. At 12 yr (CPSC) the stock is **141M**.
- **(b) US-scaling.**
  - The US stock is 0.48 x 131.2M households = 63M.
  - The US takes 36.0% of China's HS 846722 exports (14.18M of 39.34M, 2019).
  - 63M / 0.36 = **175M**. Using CPSC's unadjusted 2001 figure of 50M instead gives 139M.
- Both methods have equal standing, so the recommendation is their mean. Both leave out China's own domestic consumption, so the true value may be higher.
- The workbook's implied sales (3150/125 = 25.2M/yr) are about twice what the trade data support.

## IB16: table saw (current 33.0M; recommended 25.5M, -23%)
- **US-scaling:** 10.04M (CPSC 2021) / 0.34 (US share of world HS 846591 imports, 37% in 2019 and 31% in 2022) = **29.5M**.
- **Flow x stock/flow ratio:**
  - Asian HS 846591 exports are 6.8M/yr (China 5.59M plus Taiwan mirror 1.205M).
  - The table-saw share is 0.275: US shipments of 0.87M / US HS 846591 imports of 3.16M.
  - That gives 1.87M/yr. The CPSC stock/flow ratio is 11.5 yr (10.04/0.87), so the stock is **21.5M**.
- The recommendation is the mean.
- **Lifespan:** 12 yr (the sales-weighted CPSC lives give 12.1). PTI argued bench saws last only 7.5 yr.
- **SP1 = 0.18**, the cabinet-saw share of saws in use. It would be 0.35 if contractor saws counted as industrial. CPSC itself says there is "no clear dividing line between consumer and professional saws".

## IB15: mitre saw (current 60.9M; recommended 36M, -41%, low confidence)
- No direct count of mitre saws in use or sold was accessible.
- **Derivation:**
  - HS 846591 flow is 6.8M/yr.
  - Stationary circular saws (CN 84659120: table plus mitre) are 71.3% of EU extra-EU HS 846591 imports.
  - Subtracting the table share (0.275) leaves 0.438, or 2.98M/yr.
  - At 12 yr (borrowed from CPSC's portable circular saw life) the stock is 35.7M.
- US HTS 8465.91.00.47 "Miter saws" is reported in number. Its import data sit behind USITC DataWeb or the Census API, both of which need a login or key, so they were **not accessed**. This is the single best next step for this quantity.

## IB17 / SP2: bandsaw (current 30.7M; recommended 8M, -74%, low confidence)
- **Derivation:**
  - Bandsaws are 6.9-8.1% of EU extra-EU HS 846591 imports (146k units in 2019, 220k in 2022).
  - Applied to the 6.8M/yr flow, that gives 0.51M/yr.
  - At 15 yr (CPSC 2003) the stock is 7.7M.
- **What the flow misses:** industrial bandsaws built and used domestically (the EU, Japan, and China's furniture industry). PRODCOM production of 28491233 is suppressed for EU27. A plausible range is 6-15M.
- The current figure ($1.5B / $1000 = 1.5M/yr) is about three times the traded volume.
- **SP2:** no source found. Mean unit mass of EU imports is 45-148 kg, a hobby/industrial mix that cannot be split. The 0.4 is kept as a flagged assumption.

## Blade pools
- **Circular blades.** The current pools total 10.5M/yr, which is implausible: **US imports alone** in 2022 were 40.07M steel circular blades (HS 820231) plus 37.01M "other" (HS 820239, which includes carbide, diamond and parts).
  - US unit mass is 0.219 kg per blade (820231).
  - World HS 820231 exports of 38.43M kg (2022) / 0.219 = **175.5M blades/yr**.
  - US-scaling gives 40.07M / 0.236 (US share of world 820231 import mass) = **170M**.
  - The mean, about 173M/yr, is split in proportion to the recommended fleets: skillsaw 125M, dropsaw 28M, tablesaw 20M.
- **What that 173M does and does not cover:**
  - It *excludes* carbide-tipped wood blades, which fall under HS 820239 (world exports 133M kg, about 541M units, including diamond masonry blades).
  - It *includes* metal-cutting steel blades.
  - The two effects offset only roughly, and the fleet-proportional split is an assumption. Confidence is low, but the order of magnitude (10^8/yr, not 10^7) is robust.
- **Bandsaw blades.**
  - US imports were 27.39M units (0.201 kg each) and US exports 31.7M. World exports were 46.1M kg (about 229M units), and EU production was 26.9M kg (PRODCOM 25732020).
  - All of these are dominated by metal-cutting blades, and the wood/metal split (US suffixes .30 and .60) was not accessible.
  - A consumption check (about 8M bandsaws x about 1.5 blades/yr, roughly 12M) does not contradict the current 13.38M. **It is retained, but its source is still unrecorded.**

## IB13
Recommend deprecating it. The unsourced figure of 231.9M households owning 10+ power tools is no longer needed. The one sourced ownership rate found is CPSC's US figure of 48% for circular saws, and it is used inside the IB14 US-scaling method.

## Not accessed / gaps
- USITC DataWeb and the Census trade API (HS10: circular saws 8467.22.00.20, miter saws 8465.91.00.47, band saws 8465.91.00.12, blade suffixes). Both need a login or key.
- Census CIR MA333D covers construction machinery, not power tools. No CIR power-tool unit series was found online.
- There are no PRODCOM units for EU stationary saws (suppressed).
- China's domestic power-tool consumption was not found.
- No peer-reviewed or survey source was found on global household ownership.
- The US household counts (Census HH-1) were recalled from memory, not re-read, and should be verified.

---

# Round 2 (after critic review, verdict ACCEPT WITH FIXES)

## Getting US 10-digit data
- **Census API, keyless:** does not work. Every request, including an ACS one, returns 302 to `missing_key.html` with the header `X-DataWebAPI-KeyError: 1`.
- **Workaround:** UN Comtrade's public **tariff-line** endpoint (`previewTariffline`) serves the US-reported 10-digit HTS statistical lines, in units, by partner. I summed them over partners.
  - It returns at most 500 records per call, so I queried one code at a time.
  - Coverage is 2019-2024. A few code-years (e.g. circular saws .20 in 2021, most lines in 2023) came back empty.
  - Raw files: `esaw_src/tl/`; summary: `esaw_src/tl/us_hs10_summary.json`.
  - The 8465.91 suffix meanings come from the 2022 HTS Chapter 84 PDF (`esaw_src/ch84_2022HTSABasic.txt`).
- **Verified:** US imports of 846722 in 2019 by suffix (.20 + .40 + .70 + .90 = 15.77M) exactly match the HS6 Comtrade total.

## IB14 circular saw: recommend 183M (range 140-215; current 264.37M, -31%)
- US circular saw imports (8467.22.00.20) are 4.80 / 6.12 / 5.37 / 3.91 / 5.45M units in 2019 / 20 / 22 / 23 / 24. The mean is **5.13M/yr**.
- The circular share of US 8467.22 imports is 0.304 / 0.315 / 0.299 / 0.282 / 0.277, a mean of **0.295**. This is somewhat above the EU's 0.246, as the critic expected.
- **The US stock now has an independent cross-check:** 5.13M × 12 yr × 0.95 = 58.5M from trade flows, against 63.0M from CPSC ownership (48%) × Census HH-1 households. They agree within 7%.
- **(a) Flow × life.** I took the critic's global 8467.22 consumption including China's domestic market (50.5M in 2019, 63.1M in 2022) and used a world circular share of 0.27, the mean of the US and EU shares. That gives 15.3M/yr, and 15.3 × 12 × 0.95 = **174M**.
- **(b) US-scaling.** US stock 60.7M / US share of global circular consumption (about 4.8 / 15.3 = 0.316) = **192M**.
- The recommendation is the mean, 183M. It sits in the critic's range of 140-215M (the critic's central was ≈175M).

## IB15 mitre saw: recommend 60M (range 51-70; current 60.9M, -1.5%)
- This now rests on a direct unit count. US imports of 8465.91.00.47 "Miter saws" were 1.84 / 2.15 / 2.56 / 1.78M (2019-22), a mean of 2.08M/yr, at about $145-175 per unit. The 2024 figure is 1.30M.
- US stock: 2.08 × 12 yr × 0.95 = 23.7M.
- Global stock: 23.7M / US share (0.34 to 0.465) = 51-70M.
- Cross-check: the ratio of mitre imports to CPSC table-saw shipments (2.08 / 0.87 = 2.4) × 25.5M table saws gives 61M.
- Round 1's 36M, built on an EU share subtraction, is superseded.
- The 12-yr life is still borrowed from the circular saw.

## IB16 table saw: 25.5M, one method, range 21.6-29.5M (current corrected to 30.78M from the Tools CSV; -17%)
- This is US stock (CPSC PPM, 10.04M) / US share of HS 846591 demand, with the two share bases as the range ends (critic F4). It is not a triangulation.
- US imports of 8465.91.00.36 (tilting-arbor table saws) are 0.48 / 0.56 / 0.97 / 0.54M in 2019-22, below CPSC's 0.75-1.0M shipments. This is consistent with IEc (2016): some table saws are entered as "Other".
- **SP1 = 0.18**, unchanged.

## IB17 bandsaw: 8M, range 6-10M (current 30.73M)
- The US tariff lines do not isolate hobby bandsaws.
  - New "Band saws" .64 (<$1000) plus .68 total only about 4-10k units/yr.
  - Their implied unit values ($3-6k) contradict the "<$1000" label, so benchtop and floor bandsaws must be entering under .78 "Other" (0.47-0.58M/yr at about $170 each).
- Treating all of .78 as bandsaws would give 16-22M globally. That is an extreme upper bound and is not used.
- **SP2:** the 0.4 is retained but flagged. The US new-import mix points to an industrial *unit* share of well under 0.1. That does not account for longer industrial service lives or domestic production, so I have not changed it without a stock-based source.

## Blade pools, re-based on carbide-tipped blades (critic F9)
- **US circular-blade imports by suffix, mean of 2019-22:**
  - .70 "Other" (non-diamond; the carbide-tipped wood blades the 180/240 h life refers to): **23.1M** at $4-5 each.
  - .10 diamond: 14.5M.
  - .40 diamond cores: 0.2M.
  - 8202.31 steel: 36.0M.
- **Global carbide flow:** 23.1M / US share of the circular-type saw fleet 0.33 (range 0.30-0.40) = **70M/yr (58-77M)**.
  - Adding every steel blade would raise this to about 180M. That is an upper bound, since the steel line mixes wood and metal blades.
  - .70 also contains parts and some carbide metal-cutting blades.
- **Split by fleet** (183 : 60 : 25.5): skillsaw **47M**, dropsaw **16M**, tablesaw **7M**.
- **Sanity check:** 70M blades × about 200 h = 14 bn blade-hours per year over roughly 270M saws, or about 52 h of cutting per saw per year. That is plausible for mostly consumer use.
- **Bandsaw blades:** US imports of 8202.20.00.60 (non-metal-cutting) are 16.1 / 23.1 / 23.0M (2020-22), a mean of 20.75M at about $2 each. Metal-cutting .30 is 2-4M.
  - Global: 20.75 / 0.33 = **63M/yr (52-69M)**.
  - Upward bias: the line includes meat and food blades.
  - Downward bias: the US is a net exporter of bandsaw blades (HS6, 2022: exports 31.7M units vs imports 27.4M), so US consumption exceeds imports.
  - **The current 13.38M remains unsourced.** It would equal this estimate only if about one fifth of non-metal blades were for wood.

## Remaining gaps
- There is no wood/food split of non-metal bandsaw blades.
- There is no wood/metal split of steel circular blades.
- China's domestic share rests on a T5 source (LeadLeo, via the critic).
- The saw lifespans (12/15 yr) are CPSC assertions with no published method.
- The fleet-proportional split of blade pools is an assumption.
- Tariff-line data were missing for some code-years (2021 circular saws; most 2023 lines).
