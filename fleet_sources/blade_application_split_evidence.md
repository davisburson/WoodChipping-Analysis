# Circular saw blades: wood vs metal vs other, and steel vs carbide vs diamond

Question: what share of circular saw blades is for cutting wood, metal, or other materials? Where possible, the split is also given by blade material. The aim is to apply these shares to world trade counts for HS 8202.31 (working part of steel, ~72M/yr) and HS 8202.39 (other, ~33M/yr).
Collected 2026-09-29. Tiers follow BRIEF.md (T1 official statistics, T3 company filings, T4 association/trade press, T5 market report). Datapoint IDs D1-D25 refer to blade_application_split_datapoints.csv.

## Summary of what exists

* **No official source splits steel circular blades (HS 8202.31) by application.**
  - EU PRODCOM and the EU Combined Nomenclature split only by the material of the working part, and PRODCOM reports in kg.
  - Japan METI reports のこ刃 as one aggregate.
  - The US HTS 8202.31.00.00 has no statistical suffixes.
* **The only official application split is the US Economic Census product lines (NAICS 332216).** It is by value, covers US production only, and pools all blade materials (steel, carbide and other).
* **HS 8202.39 can be split by material from official data.** The US HTS10 statistical suffixes separate diamond blades from "other" blades, which are mostly carbide-tipped. China's national 8-digit line does the same.
* **No company filing found gives a wood/metal split.**
  - Tenryu Saw only names its lines: 住宅資材用 (housing materials) and 金属用 (metal-cutting) chip saws.
  - Kanefusa, Freud, Stanley B&D and Starrett were not usable.
* **Market reports (T5)** name wood as the largest application, with 36-56% of value.
  - They disagree with each other: Market.us says stone is the largest, at 41.2%.
  - None gives units, and none splits the steel-blade class by application.

## Data points

### A. US Economic Census, industry by products, NAICS 332216 (saw blade and handtool manufacturing), T1

Value of shipments, $1,000.

| # | NAPCS line (label as printed) | 2017 | 2022 |
|---|---|---|---|
| A1 | 2050300003 "Manufacturing of power circular saw blades for woodworking, solid tooth" | 96,679 (RSE 12.3%) | 267,632 (CV 1.9%) |
| A2 | 2050300006 "Manufacturing of power circular saw blades for woodworking, inserted tooth" | 13,316 (RSE 22.1%) | 61,218 (CV 7.2%) |
| A3 | 2050325003 "Manufacturing of power circular saw blades for metalworking (including metal teeth and cutting segments)" | 160,617 (RSE 36.0%) | 101,489 (CV 21.1%) |
| A4 | 2050325012 "all other power saw blades (excluding woodworking and metalworking)". Context only: not limited to circular blades. | 107,873 | 866,015 |
| A5 | 2050325006 metalworking **band** saw blades. Context: the other blade route for metal cutting. | 168,309 | 184,576 |

**Wood share of wood + metal circular blades, by value:**
* 2022: (267,632 + 61,218) / (267,632 + 61,218 + 101,489) = **0.764**
* 2017: (96,679 + 13,316) / (96,679 + 13,316 + 160,617) = 109,995 / 270,612 = **0.406**

The metalworking line has a high sampling error (RSE 36% in 2017, CV 21% in 2022). That error accounts for much of the 2017-2022 swing.

Products-by-industry check: US output of these products comes almost entirely from NAICS 332216, so the industry table is not missing producers.
* Woodworking power saw blades (2050300000): 100% in both years.
* Metalworking group (2050325000): 98.1% in 2017.

How to look up:
https://data.census.gov/table?q=EC2200NAPCSINDPRD&n=332216
- Table: "Industry by Products Statistics for the U.S." (Economic Census 2022, Manufacturing).
- Filter to NAICS 332216.
- Read the column "Sales, value of shipments, or revenue of NAPCS collection code ($1,000)" for rows 2050300003, 2050300006 and 2050325003.
- For 2017, use table EC1700NAPCSINDPRD.

### B. US imports by HTS10 suffix of 8202.39, T1

Number of blades (unit "NO").

| # | HTS10 (label as printed) | 2022 | 2023 |
|---|---|---|---|
| B1 | 8202.39.00.10 "With diamond working parts" | 15,356,159 | 11,499,854 |
| B2 | 8202.39.00.40 "Diamond sawblade cores" | 195,716 | 132,561 |
| B3 | 8202.39.00.70 "Other" | 21,404,429 | 17,831,038 |
| B4 | 8202.31.00.00 "With working part of steel" (context) | 39,412,011 ($226.6M) | 18,879,280 ($160.4M) |

**Diamond share of 8202.39 units:**
* 2022: 15.36 / 36.96 = 0.416
* 2023: 11.50 / 29.46 = 0.390
* Pooled 2022-23: 26.86 / 66.42 = **0.404**

Cores are 0.5% of units. Diamond blades are for masonry, concrete, stone and tile, so they are neither wood nor metal.

How to look up:
https://usatrade.census.gov/
- Select Imports, then HTS 10-digit.
- Commodities: 8202390010, 8202390040, 8202390070, 8202310000.
- Measures: General Imports Value and First Unit of Quantity.
- Time: annual 2022 and 2023. Country: World total.

HTS labels:
https://hts.usitc.gov/search?query=8202.39

### C. China exports by national 8-digit line, 2019, T4

Source: Zhiyan (chyxx.com), citing China Customs; by value.

| # | Line as printed | Export value | Unit price |
|---|---|---|---|
| C1 | "带有天然或合成金刚石、立方氮化硼制的圆锯片及部件" (circular blades with diamond/CBN working parts) | **16.37亿元** | 61.43 元/kg |
| C2 | "未列名圆锯片，包括部件" (other circular blades incl. parts, n.e.s.) | **23.72亿元** | 47.12元 |
| C3 | "带有钢制工作部件的圆锯片" (steel working part; the 8202.31 line) | 12.34亿元 | 56.33 元/kg |

Diamond share of China's 8202.39 export value = 16.37 / (16.37 + 23.72) = **0.408**, consistent with the US unit share in B.

Locator: table of main tool export items, 2019.
https://www.chyxx.com/industry/202012/917122.html

### D. Market reports (T5, world, all by value)

| # | Publisher, year | Printed statement | Scope |
|---|---|---|---|
| D1 | Future Market Insights, Circular Saw Blade Market (base year 2025) | Woodworking "56.3% market share"; "Carbide-Tipped: 50.0%" | circular only |
| D2 | Market.us, Circular Saw Blade Market (2023) | "Stone Cutting ... capturing more than a 41.2% share"; "Carbide Saw Blades ... more than a 55.2% share" | circular only |
| D3 | Growth Market Reports (2025) | Carbide "approximately 43.5% of total revenue"; "Steel Saw Blades ... approximately 21.5%"; wood "the largest application segment" (no %) | circular only |
| D4 | Consegic (2022) | "the wood cutting segment held the highest market share" (no %) | circular only |
| D5 | IMARC, Saw Blades Market (2025) | "Wood Cutting: 45.8%" (circular blades are 26.2% of the whole market) | all saw types |
| D6 | Future Market Insights, Saw Blades Market (2026) | "Wood cutting ... 36.5% share" | all saw types |

URLs:
- D1: https://www.futuremarketinsights.com/reports/circular-saw-blade-market
- D2: https://market.us/report/circular-saw-blade-market/
- D3: https://growthmarketreports.com/report/circular-saw-blade-market
- D4: https://www.consegicbusinessintelligence.com/circular-saw-blade-market
- D5: https://www.imarcgroup.com/saw-blades-market
- D6: https://www.futuremarketinsights.com/reports/saw-blades-market

Checked, but no split in the free text:
- Stratview: returned HTTP 403.
- MRFR: says construction is "the major consumer" and woodworking second.
- Coherent MI: names wood as the lead segment, with no percentage.
- QYResearch and Bezos (China): list application categories, but the values are blank in the free previews.

### E. Negative findings (official sources with no application split)

* **Eurostat PRODCOM** (T1): 25732030 "Circular saw blades with steel working parts (including slotting or slitting saw blades)" and 25732050 "...non-steel working parts". Split by material only, in KG. Dataset DS-059358:
  https://ec.europa.eu/eurostat/comext/newxtweb/
* **EU CN8**: 82023100 and 82023900 have no further subdivision.
* **Japan METI 生産動態統計**, survey form 05401 (空気動工具、作業工具、のこ刃、機械刃物及び自動車用機械工具月報).
  - It appears to report のこ刃 as one product. This is inferred from the item numbering; pages 2-3 of the item list were not read.
  - https://www.e-stat.go.jp/surveyitems/surveyforms/05401
  - The JTA production tables (jta-tool.jp) could not be reached.
* **US HTS 8202.31.00.00** has no statistical suffixes.

### F. Context: abrasive cut-off wheels vs metal-cutting circular blades

* **US production, 2022 (A5 vs A3):** metalworking band blades ($185M) are worth more than metalworking circular blades ($101M). This supports the view that most metal cutting uses routes other than circular blades.
* **Cut-off wheel market size (T5 reports)** varies with definition:
  - "cutting discs" US$14.43bn (2025, The Insight Partners)
  - "cutting abrasive disc" USD 4.2bn (2025, Verified Market Reports)
  - "cutting wheel" US$2.5bn (2024, Fact.MR)
* The US Economic Census does not break out cut-off wheels. NAICS 327910 shows only "nonmetallic abrasives" ($1.01bn, 2022).
* No source was found that directly compares the size of the cut-off wheel market with metal-cutting circular blades.

## Recommendation

### HS 8202.39 (other, ~33M/yr)

Split in two stages.

1. **Diamond share (stone, masonry, tile) = 0.40 of units** (range 0.39-0.42).
   - Source: US HTS10 imports 2022-23, pooled share 0.404.
   - Cross-check: China's 2019 export value share, 0.408.
   - This is the one well-sourced, unit-based fraction.
   - The remaining 0.60 is mostly carbide-tipped blades.
2. **Wood vs metal within the non-diamond part.** No source splits this directly.
   - The only official figure is the US 2022 Census wood share of 0.764 (by value, all blade materials).
   - Wood fraction of 8202.39 = 0.596 x 0.764 = **0.46**.
   - Range 0.24-0.57. The low end uses the 2017 Census share (0.406); the high end uses 0.596 x 0.96.

### HS 8202.31 (steel, ~72M/yr)

- **Wood share: central 0.76, range 0.76-0.96.**
  - 0.76 is the US 2022 Census wood share (by value, US production).
  - Treat it as a lower bound for the unit share. Metal-cutting blades have higher unit values, so value weighting overstates metal's share of blade counts.
- **Top of the range (cross-check, not in the central value):**
  - Only 3.7% (2022) and 4.3% (2023) of US 8202.31 import units came from Japan, Germany, Taiwan and the Netherlands.
  - These countries supply HSS cold-saw blades, at unit values of $18-89 per blade, compared with China's $1.9-2.4.
  - This is a country-mix proxy rather than a price rule, but it is indirect, so it sets the range, not the central value.
- **Do not use the 2017 Census share (0.41) as the low end.** It is value-weighted and its metal line has an RSE of 36%. It is the weak point a reviewer would raise.

### Main caveat

Every official application split is **by value, US production only, and pooled across blade materials.** No official, company-filing or association source gives a unit-based, world, steel-only split.
- US production leans toward industrial blades, because most consumer blades are imported.
- So the wood fraction by units is almost certainly higher than by value.
- The swing from 0.41 (2017) to 0.76 (2022) shows how large the sampling error in the metalworking line is.

### Second caveat: classification practice

Italy shipped 9.2M blades to the US under 8202.31 in 2022 at $12 each. That suggests some carbide-tipped wood blades are declared as "working part of steel". If so, 8202.31 leans further toward wood, not metal.

## Appendix: raw API calls for scripts

Census calls need `&key=` appended. Never write the key into a file.
- https://api.census.gov/data/2022/ecnnapcsind?get=NAPCS2022,NAPCS2022_LABEL,NAPCSDOL,NAPCSDOL_CV&for=us:*&NAICS2022=332216
- https://api.census.gov/data/2017/ecnnapcsind?get=NAPCS2017,NAPCS2017_LABEL,NAPCSDOL,NAPCSDOL_S&for=us:*&NAICS2017=332216
- https://api.census.gov/data/2022/ecnnapcsprd?get=NAICS2022,NAPCSDOL,NAICSALL_PCT&for=us:*&NAPCS2022=2050300000
- https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,GEN_VAL_YR,GEN_QY1_YR,UNIT_QY1&time=2023-12&I_COMMODITY=8202390010&COMM_LVL=HS10
- https://api.census.gov/data/timeseries/intltrade/imports/hs?get=CTY_CODE,CTY_NAME,GEN_VAL_YR,GEN_QY1_YR&time=2022-12&I_COMMODITY=8202310000&COMM_LVL=HS10
- https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-059358?format=JSON&freq=A&reporter=EU27_2020&product=25732030&indicators=PRODQNT
