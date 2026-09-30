# Calculation cards: chainsaws and saw chain (revision 2, after reproducibility check; reformatted for reading 2026-09-29)

Every input was re-opened on 2026-09-29 (raw data re-queried, PDFs re-read). This version changes only layout and links: every number, equation, range and judgement is identical to the previous version (saved as `cards_chainsaw_v2_backup.md`).

## How to use the lookup sections

Each card ends with **How to look up each input**: the source, its web address written out, the settings to choose, and where to read the number. All portals below were opened and checked on 2026-09-29.

| Portal | Address | Login? |
|---|---|---|
| UN Comtrade+ (Trade Data) | https://comtradeplus.un.org/TradeFlow | None to view. The links on the cards open the page with all filters already set; click **Preview** (the button labelled "500 records max") to show the rows. If **Download** asks you to sign in, a free Comtrade account is enough. |
| Eurostat Data Browser (Comext DS-045409, PRODCOM DS-059358) | https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en and https://ec.europa.eu/eurostat/databrowser/view/ds-059358/default/table?lang=en | None. Filters cannot be pre-set in a link (the browser ignores filter parameters in the address; tested), so set them with **Customise your dataset**. The table takes 10-20 s to load. Alternative portal for the same Comext data: Easy Comext, https://ec.europa.eu/eurostat/comext/newxtweb/ |
| US Census USA Trade Online | https://usatrade.census.gov (redirects to usatradeonline.census.gov) | "Build a report" opened without an account on 2026-09-29; an emailed authorization code is only needed to save reports. If the site asks you to register, it is free. There is no other no-login Census portal for HS10 trade quantities (USITC DataWeb also needs a free account). |
| US Census Business and Industry Time Series | https://www.census.gov/econ/currentdata/ | None. |

**Comtrade settings that stay the same on every card** (already set by the links): Type of product = Goods; Frequency = Annual; Classification = HS; Partners = World (code 0); 2nd partner = World; Modes of transport = TOTAL modes of transport; Customs codes = TOTAL customs procedure codes; Breakdown mode = Classic; Aggregate by = None. The result table's quantity column is **Qty** (unit in **Qty Unit**, "u" = units) and weight is **Net Weight (kg)**.

**EU27 members** (to delete when a card says "except EU27"): Austria, Belgium, Bulgaria, Croatia, Cyprus, Czechia, Denmark, Estonia, Finland, France, Germany, Greece, Hungary, Ireland, Italy, Latvia, Lithuania, Luxembourg, Malta, Netherlands, Poland, Portugal, Romania, Slovakia, Slovenia, Spain, Sweden.

**Sums over many rows.** Where an input is a sum over many reporters, the portal shows one row per country; download the table (or copy the preview) into a spreadsheet, delete the excluded rows, and sum the stated column. The totals are recorded in `fleet_sources/cards_chainsaw_inputs.csv`; IB06 input A (which also needs the kg-per-unit rule) is reproduced by `fleet_sources/cards_ib06_rule.py`, run on the machine-readable queries in the appendix.

Machine-readable query addresses (raw data for scripts) are collected in the appendix at the end, not on the cards.

## Summary

| Card | Result | Range | Current sheet |
|---|---|---|---|
| IB06 petrol chainsaws sold/yr | 13.98M | 12.4-17.1M | 15M |
| IB07_EUUS electric sold/yr, EU + US | 6.32M | 5.8-6.4M | — |
| IB07_ROW electric sold/yr, rest of world | 4.83M | 4.0-6.1M | — |
| IB07 electric chainsaws sold/yr | 11.2M | 9.8-12.5M | 10M |
| NEW_pro_share professional share of petrol sales | 0.31 | 0.25-0.40 | 0.25 |
| IB09 petrol stock per unit sold | 10.56 yr | 9.91-10.96 | 10.35 |
| IB10 installed petrol chainsaws | 148M | 122-187M | 155M |
| IB11+IB12 installed electric, EU + US | 38.8M | 34-70M | 65M |
| IB08 battery share (assumption) | 0.5 | 0.3-0.8 | 0.5 |
| POOL_chain_production loops/yr | 127.5M | 93-176M | 145M |
| POOL_chain_spares owner spares (professional only) | 24.6M | 18-138M | — |
| POOL_chain_wear | 0.5 | 0.4-0.6 | 0.5 |
| POOL_chain_total | 139M | 96-364M | 168M |

Card order: IB06, IB07_EUUS, IB07_ROW, IB07, NEW_pro_share, IB09, IB10, IB11+IB12, IB08, POOL_chain_production, POOL_chain_spares, POOL_chain_wear, POOL_chain_total.

---

## IB06: Petrol chainsaws sold worldwide per year = 13.98M (range 12.4-17.1M)

*Method:* saws crossing a border (counted at the importer) plus saws sold in the country that made them, for the two producers that publish figures; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | Imports, all reporters except EU27 and China (after rule) | 7.720M | 6.579M | UN Comtrade (Input A below) |
| B | EU27 imports from outside the EU | 2,990,453 | 2,510,226 | Eurostat Comext (Input B below) |
| C | China domestic demand (includes China's imports) | "需求量约为326.4万台" (3.264M) | 3.264M* | Zhiyan / chyxx.com (Input C below) |
| D | EU sold production minus extra-EU exports | 1,567,918 − 482,934 = 1,084,984 | 1,025,029 − 473,113 = 551,916 | Eurostat PRODCOM and Comext (Inputs D1, D2 below) |
| | **Total** | **15.059M** | **12.906M** | **Mean 13.98M** |

\*C: 2022 only; carried to 2023.

**Equation:** 2022: 7.720 + 2.990 + 3.264 + 1.085 = 15.059M. 2023: 6.579 + 2.510 + 3.264 + 0.552 = 12.906M. Mean = 13.98M.

China (reporter 156) is left out of A because C, being apparent consumption, already contains China's imports (115,691 in 2022; 90,854 in 2023).

**Cleaning rule (A):** where a reporter's kg per unit (netWgt / qty) is outside 3-10 kg, units = netWgt / 5.8 kg (China's 2023 export mean: 62,169,907 kg / 10,694,869 units; see Input A-rule below). Records with a quantity but no weight are kept as reported (Australia, Mexico, Ghana; Bolivia in 2023); a record with weight but no quantity counts zero (Malaysia 2023, 400 t). Effect: 60 of 133 reporters changed in 2022, 68 of 131 in 2023. Largest changes: India 2,714,926 -> 176,328 (2022) and 2,475,646 -> 186,365 (2023), at 0.38-0.44 kg/unit, i.e. parts; Indonesia 119,059 -> 518,144 and Thailand 66,732 -> 429,889 (2022), at 25-37 kg/unit; Japan 2023 397,529 -> 196,512 (2.87 kg/unit). Script (15 lines): `fleet_sources/cards_ib06_rule.py`, run on the two saved query files.

```python
EXCL = EU27_codes | {156}; K = 5.8
for r in records (reporterCode not in EXCL):
    q, w = r.qty or 0, r.netWgt or 0
    total += w / K if (q > 0 and w > 0 and not 3 <= w/q <= 10) else q
```

Sensitivity of A: divisor 5.0 / 6.5 kg moves A by +0.35 / −0.24M (2022) and +0.34 / −0.23M (2023); a band of 2-15 or 4-8 kg moves it by at most ±0.24M.

**Not in the number:** saws made and sold in the same country outside China and the EU (US, Brazil, Japan): no official series, roughly +1-2M/yr. The US makes saws: US domestic exports (Census DF=1, Schedule B 8467.81.0000) were 401,088 (2022) and 333,466 (2023), but US domestic sales of them are unsourced. Germany's extra-EU exports are suppressed in Comext (no DE record, CN 84678100 flow 2), so D overstates EU domestic sales by up to D itself (0.55-1.08M). US re-exports (43,560 / 32,841) are counted twice (−0.04M).

**Range:** low 12.35M = 2023 total with D set to zero; high 17.06M = 2022 total + 2M (top of the unsourced domestic sales).

**Cross-checks:**
- China: Zhiyan's 2022 exports "1033.88万台" (10.34M) match Comtrade China 2022 exports (10.35M); demand 3.264M = production 13.487M − exports 10.339M + imports 0.116M.
- US imports (in A): 1,168,928 (2022), 589,058 (2023); CARB California 2018 gas sales 201,000 (SORE2020 Table 9) × ~8 (US/CA population) ≈ 1.6M, consistent with 2022.

**Weak point:** C is a consultancy (T5) figure for 2022 only, and it is 23% of the total.

### How to look up each input

**A. Imports of petrol chainsaws, all non-EU27, non-China reporters (UN Comtrade+)**

2022:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846781&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

2023:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846781&Partners=0&Reporters=all&period=2023&AggregateBy=none&BreakdownMode=classic

Settings (pre-set by the links): Commodity 846781 / Period 2022 (then 2023) / Reporters: All / Partners: World / Trade flows: Imports. Click **Preview**; about 160 reporter rows are returned (set "Show" to the largest page size, or download).

Where to read: one row per reporter; columns **Qty** and **Net Weight (kg)**. To get A: download the table, delete the 27 EU members and China, then for each remaining row use Qty, except where Qty and Net Weight are both non-zero and Net Weight / Qty is outside 3-10, in which case use Net Weight / 5.8; sum. Result: 7,719,960 (2022) and 6,579,384 (2023), as recorded in `cards_chainsaw_inputs.csv` and reproduced by `cards_ib06_rule.py`. The US row gives the cross-check figures 1,168,928 / 589,058; the China row gives China's imports 115,691 / 90,854.

**A-rule. Divisor 5.8 kg: China's 2023 petrol-chainsaw exports (UN Comtrade+)**

https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=X&CommodityCodes=846781&Partners=0&Reporters=156&period=2023&AggregateBy=none&BreakdownMode=classic

Settings: Commodity 846781 / Period 2023 / Reporter: China / Partners: World / Trade flows: Exports. Click **Preview**. Read the single row: **Qty** 10,694,869 and **Net Weight (kg)** 62,169,907. (Change period to 2022 for the cross-check figure 10.35M.)

**B. EU27 imports from outside the EU, CN 84678100 (Eurostat Comext, via Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en

Settings (Customise your dataset): Frequency: Annual / TIME_PERIOD: 2022, 2023 / REPORTER: European Union - 27 countries (EU27_2020) / PARTNER: Extra-EU27 (from 2020) (EXT_EU27_2020) / FLOW: IMPORT (flow 1) / PRODUCT: 84678100 / INDICATORS: SUPPLEMENTARY_QUANTITY.

Where to read: the EU27 row, columns 2022 and 2023: 2,990,453 and 2,510,226.

**C. China domestic demand (Zhiyan / chyxx.com, web article)**

https://www.chyxx.com/industry/1158292.html

Locator: article "2023年中国油锯行业市场发展概况": the lead paragraph, and section "四、发展现状", paragraph beginning "据资料显示，2022年，我国油锯产量约为1348.71万台". Read "需求量约为326.4万台" (3.264M). The cross-check export figure "1033.88万台" is in the same article.

**D1. EU sold production, PRODCOM 28241260 (Eurostat Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-059358/default/table?lang=en

Settings: TIME_PERIOD: 2022, 2023 / REPORTER: European Union - 27 countries (EU27_2020) / PRODUCT: 28241260 "Chainsaws with a self-contained non-electric motor" / INDICATORS: Sold production quantity (PRODQNT).

Where to read: EU27 row: 1,567,918 (2022) and 1,025,029 (2023).

**D2. EU27 exports to outside the EU, CN 84678100 (Eurostat Comext, via Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en

Settings: as B, but FLOW: EXPORT (flow 2).

Where to read: EU27 row: 482,934 (2022) and 473,113 (2023). (Setting REPORTER to Germany shows no record: the suppression noted under "Not in the number".)

**Not-in-the-number figures: US exports of petrol chainsaws, Schedule B 8467.81.0000 (USA Trade Online)**

https://usatrade.census.gov

Settings: Build a report / dataset: Harmonized System, District-level data, **Exports** / Commodity: 10 digits, 8467810000 / Country: World Total / Domestic/Foreign: Domestic Exports (for 401,088 / 333,466), then Foreign Exports (re-exports 43,560 / 32,841) / Time: Annually, 2022 and 2023 / Measures: Quantity 1. Click Generate and read the Quantity 1 cell for each year.

**Cross-check: CARB California 2018 gas chainsaw sales (document)**

See IB09, cross-check source (SORE2020 Technical Documentation, Table 9).

---

## IB07_EUUS: Electric chainsaws sold per year, EU + US = 6.32M (range 5.8-6.4M)

*Method:* EU apparent consumption (extra-EU imports + EU production − extra-EU exports) plus US imports minus US re-exports; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | EU27 extra-EU imports, CN 84672210 | 3,605,971 | 3,793,674 | Eurostat Comext (Input A below) |
| B | EU sold production, PRODCOM 28241123 "Electromechanical chainsaws" | 563,505 | 588,869 | Eurostat PRODCOM (Input B below) |
| C | EU27 extra-EU exports, CN 84672210 | 692,131 | 660,503 | Eurostat Comext (Input C below) |
| D | US general imports, HTS 8467.22.00.40 "ELECTRIC HAND SAWS, CHAIN TYPE" (No.) | 3,051,515 | 2,989,631 | US Census, USA Trade Online (Input D below) |
| E | US re-exports (foreign merchandise, DF=2), Schedule B 8467.22.0040 | 320,080 | 272,217 | US Census, USA Trade Online (Input E below) |

**Equation:** 2022: (3.606 + 0.564 − 0.692) + (3.052 − 0.320) = 3.477 + 2.731 = 6.209M. 2023: (3.794 + 0.589 − 0.661) + (2.990 − 0.272) = 3.722 + 2.717 = 6.440M. Mean = 6.32M.

(EU production minus exports is negative here: EU exports include re-exported imports. Only the three-term sum is meaningful.)

**Not in the number:** electric pole saws inside HTS 8467.22.00.40 (chain type): no source; judgement up to ~20% of the US term (−0.55M). US domestic production: US domestic exports (DF=1) were only 50,837 / 51,409.

**Range:** low 5.8M (6.32 − 0.2 × 2.72 mean US term, for pole saws); high 6.44M (2023 value).

**Cross-checks:** CARB SORE2020 Table 9: California 2018 electric chainsaw sales 144,000; × ~8 (US/CA population) ≈ 1.2M, about half the 2018 US import figure (2,332,727).

**Weak point:** the US line may include pole saws.

### How to look up each input

**A. EU27 imports from outside the EU, CN 84672210 (Eurostat Comext, via Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en

Settings: Frequency: Annual / TIME_PERIOD: 2022, 2023 (select all years if you also want the IB11+IB12 series) / REPORTER: European Union - 27 countries (EU27_2020) / PARTNER: Extra-EU27 (from 2020) (EXT_EU27_2020) / FLOW: IMPORT (flow 1) / PRODUCT: 84672210 "Chainsaws ... with self-contained electric motor" / INDICATORS: SUPPLEMENTARY_QUANTITY.

Where to read: EU27 row: 3,605,971 (2022) and 3,793,674 (2023).

**B. EU sold production, PRODCOM 28241123 (Eurostat Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-059358/default/table?lang=en

Settings: TIME_PERIOD: 2022, 2023 / REPORTER: European Union - 27 countries (EU27_2020) / PRODUCT: 28241123 "Electromechanical chainsaws" / INDICATORS: Sold production quantity (PRODQNT).

Where to read: EU27 row: 563,505 (2022) and 588,869 (2023).

**C. EU27 exports to outside the EU, CN 84672210 (Eurostat Comext, via Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en

Settings: as A, but FLOW: EXPORT (flow 2).

Where to read: EU27 row: 692,131 (2022) and 660,503 (2023).

**D. US imports, HTS 8467.22.00.40 (USA Trade Online)**

https://usatrade.census.gov

Settings: Build a report / dataset: Harmonized System, District-level data, **Imports** / Commodity: 10 digits, 8467220040 / Country: World Total / Time: Annually, 2022 and 2023 / Measures: **Quantity 1 (Gen)** (general imports, first unit of quantity; the figure the card uses). Click Generate.

Where to read: Quantity 1 (Gen) for each year: 3,051,515 (2022) and 2,989,631 (2023).

**E. US re-exports, Schedule B 8467.22.0040 (USA Trade Online)**

https://usatrade.census.gov

Settings: Build a report / dataset: Harmonized System, District-level data, **Exports** / Commodity: 10 digits, 8467220040 / Country: World Total / Domestic/Foreign: **Foreign Exports** (DF=2) / Time: Annually, 2022 and 2023 / Measures: Quantity 1. Click Generate.

Where to read: Quantity 1 for each year: 320,080 (2022) and 272,217 (2023). Switching Domestic/Foreign to Domestic Exports gives the "Not in the number" figures 50,837 / 51,409.

**Cross-check: CARB California 2018 electric chainsaw sales (document)**

See IB09, cross-check source (SORE2020 Technical Documentation, Table 9). The 2018 US import figure (2,332,727) is Input D with Time = 2018.

---

## IB07_ROW: Electric chainsaws sold per year outside the EU and US = 4.83M (range 4.0-6.1M)

*Method:* import weight of all electric hand saws (HS 846722) by every reporter except the EU27 and US, × electric chainsaws per tonne of HS 846722 in EU extra-EU imports; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | HS 846722 import netWgt, all reporters except EU27 and US (137 / 138 reporters) | 62,840 t | 51,800 t | UN Comtrade (Input A below) |
| B | EU extra-EU imports: CN 84672210 units / HS 846722 weight | 3,605,971 / (544,947.49 × 100 kg) = 66.2 per t | 3,793,674 / (357,425.48 × 100 kg) = 106.1 per t | Eurostat Comext (Input B below) |

**Equation:** 2022: 62,840 × 66.2 = 4.16M. 2023: 51,800 × 106.1 = 5.50M. Mean = 4.83M.

Largest importers in A (t, 2022 / 2023): Canada 10,265 / 7,654; UK 9,043 / 9,311; Australia 5,560 / no weight; Japan 3,899 / 3,680; Brazil 2,969 / 2,698; Türkiye 1,392 / 2,384; Ukraine 1,767 / 2,321.

**Cleaning rule:** none; reporters without a weight count zero (2022: Bolivia, Dominican Rep., Liberia, Mexico; 2023: Australia, Bolivia, Cameroon, Colombia, Ecuador, Mexico, Seychelles). Weights flagged as Comtrade estimates are 60% (2022) and 46% (2023) of A.

**Not in the number:** Australia 2023 has no weight (at its 2022 5,560 t: +0.6M); re-export hubs are counted twice (UAE 1,595 / 2,320 t, Hong Kong 247 / 201 t, Singapore 55 / 61 t: about −0.15M); China's domestic electric chainsaw sales (China makes them; no series).

**Range:** low 4.0M = 2022 value less hubs; high 6.1M = 2023 value 5.50 + Australia 0.59.

**Cross-checks:** B moves from 66 to 106 per tonne between years (chainsaws were 27.5% of EU HS 846722 import weight in 2022 and 37.0% in 2023), which is why the two years differ.

**Weak point:** B assumes the rest of the world imports the same mix of electric saws as the EU.

### How to look up each input

**A. HS 846722 import weight, all reporters except EU27 and USA (UN Comtrade+)**

2022:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846722&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

2023:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846722&Partners=0&Reporters=all&period=2023&AggregateBy=none&BreakdownMode=classic

Settings (pre-set): Commodity 846722 / Period 2022 (then 2023) / Reporters: All / Partners: World / Trade flows: Imports. Click **Preview**.

Where to read: column **Net Weight (kg)**, one row per reporter. To get A: download the table, delete the 27 EU members and the USA, sum Net Weight (kg) over the remaining rows (blank weight counts zero) and divide by 1,000: 62,840 t (2022) and 51,800 t (2023), as recorded in `cards_chainsaw_inputs.csv`. The largest-importer and re-export-hub figures above are individual rows of the same table.

**B. EU units per tonne (Eurostat Comext, via Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en

Settings: Frequency: Annual / TIME_PERIOD: 2022, 2023 / REPORTER: European Union - 27 countries (EU27_2020) / PARTNER: Extra-EU27 (from 2020) (EXT_EU27_2020) / FLOW: IMPORT (flow 1) / PRODUCT: 846722 **and** 84672210 / INDICATORS: QUANTITY_IN_100KG **and** SUPPLEMENTARY_QUANTITY.

Where to read: product 846722, QUANTITY_IN_100KG: 544,947.49 (2022) and 357,425.48 (2023); product 84672210, SUPPLEMENTARY_QUANTITY: 3,605,971 and 3,793,674 (same as IB07_EUUS A). B = units / (100-kg figure × 100 kg), in units per tonne.

---

## IB07: Electric chainsaws sold worldwide per year = 11.2M (range 9.8-12.5M)

| # | Input | Value | Source |
|---|---|---|---|
| A | EU + US | 6.32M (5.8-6.44) | IB07_EUUS card |
| B | Rest of world | 4.83M (4.0-6.1) | IB07_ROW card |

**Equation:** 6.32 + 4.83 = 11.15M. Low 5.8 + 4.0 = 9.8M; high 6.44 + 6.09 = 12.5M.

**Not in the number:** China domestic sales (no series).

**Cross-checks:** growth continued after the window: EU extra-EU imports were 4.61M (2024) and 5.30M (2025); US imports 4.06M (2024).

**Weak point:** IB07_ROW's mix assumption.

### How to look up each input

A and B come from the IB07_EUUS and IB07_ROW cards. The cross-check figures are IB07_EUUS inputs A (Eurostat, TIME_PERIOD 2024 and 2025) and D (USA Trade Online, Time 2024), with the same settings.

---

## NEW_pro_share: professional share of petrol chainsaw sales = 0.31 (range 0.25-0.40)

*Method:* CARB's 2022 California ownership inventory, restricted to petrol saws, converted from a share of stock to a share of sales with the Table C2 stock-per-sale ratios.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | California chainsaws owned by residents | "Chainsaws 2,315,631 41.7 89.1" (population, % ZEE, % owned by residents) | 2022 | CARB (2021) SORE SRIA, Table A-8 (Input A below) |
| B | ... owned by non-landscaping businesses | "Chainsaws 126,693 5.9 4.9" | 2022 | same, Table A-5 (Input B below) |
| C | ... owned by landscapers | "Chainsaws 156,092 3.0 6.0" | 2022 | same, Table A-6 (Input C below) |
| D | Stock per unit sold: residential 12.71, professional 5.72 yr | derived | 2020 | IB09 card (segment ratios only; they do not depend on this card's p) |

**Equation:** petrol stock = stock × (1 − ZEE share). Residents 2,315,631 × 0.583 = 1,350,013; professional 126,693 × 0.941 + 156,092 × 0.970 = 119,218 + 151,409 = 270,627. Professional share of petrol stock s = 270,627 / 1,620,640 = 0.167. Sales share p = (s / 5.72) / (s / 5.72 + (1 − s) / 12.71) = 0.02919 / (0.02919 + 0.06554) = **0.308**.

(Government-owned chainsaws, 305 in Table A-7, are omitted; they change p by <0.001.)

**Not in the number:** the world outside California. In forestry-heavy developing economies saws are bought mostly for paid work, so the world share is likely higher; the 0.40 upper end is judgement, not sourced.

**Range:** low 0.25 = EPA figure below (a lower bound, see cross-check); high 0.40 = judgement for the world mix.

**Cross-checks:** US EPA NR-006A (1998), Table 2: "Chainsaws 75.00 93.5 / 25.00 6.5" (residential / commercial, % of sales and % of population), i.e. 0.25 of sales. It covers lawn-and-garden chainsaws only (SCC 22xx004020/21); logging chainsaws >6 hp are a separate category that EPA treats as 100% commercial, so 0.25 understates the all-saw share.

**Weak point:** California is an urban, residential market; the world figure is an extrapolation.

### How to look up each input

**A, B, C. CARB (2021) SORE Amendments, Standardized Regulatory Impact Assessment (PDF)**

https://dof.ca.gov/media/docs/forecasting/economics/major-regulations/major-regulations-table/SORE_Sep_2021_SRIA_ADA.pdf

Where to read: A = Table A-8, printed p.14 (PDF p.24), row "Chainsaws". B = Table A-5, printed p.13 (PDF p.23), row "Chainsaws". C = Table A-6, printed p.13 (PDF p.23), row "Chainsaws". Government-owned (305) = Table A-7.

**D.** From the IB09 card.

**Cross-check: US EPA NR-006A (1998) (PDF)**

https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P100NNRX.PDF

Where to read: Table 2, PDF p.6, row "Chainsaws".

---

## IB09: Petrol chainsaw stock lifespan (years of stock per unit sold) = 10.56 yr (range 9.91-10.96)

*Method:* for each CARB user segment, stock in use per unit sold = sum of the cumulative survival curve (ages 0-40) divided by its peak; petrol = sales-weighted mix of residential and professional segments.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Year-over-year survival rates, chainsaw, post-recession columns (Residential, Commercial, Vendor, Electric) | table below | 2020 | CARB SORE2020 Technical Documentation, Table C2 (Input A below) |
| B | Rule of use: "Population (Age=x) = Population (Age=x-1)*Survival Rate (Age = x)" | as printed | 2020 | same, Appendix C intro (Input B below) |
| C | Professional share of sales p = 0.308 (0.25-0.40) | derived | | NEW_pro_share card |

Table C2, post-recession columns (only Commercial age 1 differs from pre-recession: 3.045 vs 2.741):

| Age | Res | Com | Vend | Elec | | Age | Res | Com | Vend | Elec |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1.350 | 3.045 | 3.500 | 2.600 | | 12 | 0.853 | 0.935 | 0.500 | 0.750 |
| 2 | 1.100 | 1.412 | 0.997 | 1.070 | | 13 | 0.841 | 0.909 | 0.400 | 0.700 |
| 3 | 1.030 | 1.013 | 0.900 | 0.990 | | 14 | 0.837 | 0.813 | 0.400 | 0.700 |
| 4 | 1.002 | 0.869 | 0.750 | 0.970 | | 15 | 0.850 | 0.647 | 0.350 | 0.700 |
| 5 | 0.972 | 0.786 | 0.700 | 0.940 | | 16 | 0.885 | 0.337 | 0.350 | 0.600 |
| 6 | 0.950 | 0.729 | 0.700 | 0.850 | | 17 | 0.943 | 0.300 | 0.350 | 0.600 |
| 7 | 0.933 | 0.691 | 0.600 | 0.800 | | 18 | 1.000 | 0.300 | 0.300 | 0.600 |
| 8 | 0.917 | 0.679 | 0.600 | 0.800 | | 19 | 1.000 | 0.300 | 0.300 | 0.500 |
| 9 | 0.902 | 0.706 | 0.600 | 0.750 | | 20 | 0.999 | 0.300 | 0.250 | 0.500 |
| 10 | 0.885 | 0.783 | 0.600 | 0.750 | | 21 | 0.862 | 0.300 | 0.250 | 0.500 |
| 11 | 0.800 | 0.881 | 0.600 | 0.750 | | 22 | 0.506 | 0.300 | 0.250 | 0.500 |
| | | | | | | 23-40 | 0.500 | 0.300 | 0.250 | 0.500 |

**Equation:** cum(0) = 1; cum(x) = cum(x−1) × rate(x). Ratio = Σ cum(0..40) / max cum.

| Segment | Σ cum(0..40) | Peak (age) | Stock per unit sold (yr) |
|---|---|---|---|
| Residential | 19.475 | 1.533 (age 4) | **12.71** |
| Commercial | 27.476 | 4.355 (age 3) | **6.31** |
| Vendor | 17.959 | 3.500 (age 1) | **5.13** |
| Electric | 23.198 | 2.782 (age 2) | **8.34** |

Professional = (6.31 + 5.13) / 2 = 5.72 (equal weights; unsourced, but Commercial alone gives a petrol ratio of 10.74 and Vendor alone 10.38). Petrol = (1 − 0.308) × 12.71 + 0.308 × 5.72 = 8.79 + 1.76 = **10.56 yr**.

Why divide by the peak: early rates exceed 1 because CARB counts a model year from the year it is made, and "some may be in various stages of distribution for a few years before they are sold" (sec. 4.1.2). The peak is therefore the full number of that model year's units once late sales finish, i.e. one year's sales. The ratio counts saws **in use**; units still in the distribution channel are excluded.

**Correction:** the earlier sheet value 11.9 for residential summed cum only to about age 18 (Σ ≈ 17.25) instead of age 40 (18.475); (1 + 18.475) / 1.533 = 12.71.

**Not in the number:** saws in the distribution channel (unsold): 1 − cum/peak = 0.35 of a year's residential sales at age 0, 0.12 at age 1, 0.03 at age 2, about 0.5 yr of sales in total (+~7M petrol saws in IB10).

**Range:** p = 0.40 gives 9.91 yr; p = 0.25 gives 10.96 yr.

**Cross-checks:** CARB's own 2018 California figures give gas stock / gas sales = (1,417,055 + 763,029) / 201,000 = 10.85 yr (Tables 7 and 9), against 10.56 at p = 0.308.

**Weak point:** Table C2 is fitted to California surveys (2001, 2012, 2018); professional saws in heavy forestry use may retire faster than CARB's commercial/vendor curves.

### How to look up each input

**A, B, distribution-lag quote, and cross-check. CARB (Sept 2020) *SORE2020 Technical Documentation* (PDF)**

https://ww2.arb.ca.gov/sites/default/files/2020-09/SORE2020_Technical_Documentation_2020_09_09_Final_Cleaned_ADA.pdf

Where to read:
- A: Appendix C, Table C2 "Chainsaw Survival Rates", printed pp.71-72 (PDF pp.74-75), post-recession columns.
- B: Appendix C introduction, printed p.70 (PDF p.73).
- Distribution-lag quote: sec. 4.1.2 Survival Rate, printed p.17 (PDF p.20).
- Cross-check: Table 7, printed p.16 (PDF p.19), rows "Chainsaws" 1,417,055 and "Chainsaws Preempt" 763,029 (gasoline); Table 9, printed p.21 (PDF p.24), row "Chainsaw" 201,000 (gas) and 144,000 (electric). The electric stock 1,286,314 used in IB11+IB12 is also in Table 7.

**C.** From the NEW_pro_share card.

---

## IB10: Installed petrol chainsaws = 148M (range 122-187M)

*Method:* steady-state stock = annual sales × years of stock per unit sold.

| # | Input | Value | Source |
|---|---|---|---|
| A | Petrol sales per year | 13.98M (12.35-17.06) | IB06 card |
| B | Stock per unit sold | 10.56 yr (9.91-10.96) | IB09 card |

**Equation:** 13.98 × 10.56 = 147.6M. Low 12.35 × 9.91 = 122.4M; high 17.06 × 10.96 = 187.0M.

**Not in the number:** saws in the distribution channel, about 0.5 yr of sales (+7M; IB09 card). Growth: the ratio assumes flat sales; petrol sales were higher in 2021 and roughly flat before, so the bias is small.

**Cross-checks:** of the 147.6M, professional saws = 13.98 × 0.308 × 5.72 = 24.6M (17% of stock).

**Weak point:** IB06's China term (T5) and the professional share, which enter multiplicatively.

### How to look up each input

Both inputs come from other cards (IB06, IB09); there is nothing to look up directly.

---

## IB11+IB12: Installed electric chainsaws, EU + US = 38.8M (range 34-70M)

*Method:* cohort sum for 2023: each year's EU and US net supply (same five series as IB07_EUUS) × the Table C2 electric survival weight for its age.

| # | Input | Value | Source |
|---|---|---|---|
| A | Yearly EU (2003-2023) and US (2010-2023) net supply | table below | IB07_EUUS card series A-E, all years (Input A below) |
| B | Survival weight by age w(a) = cum(a) / 2.782 | table below | IB09 card, Electric column |

| Year | Age | w | EU imports | EU prod. | EU exports | EU net | US imports | US re-exp. | US net | EU × w (M) | US × w (M) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 2003 | 20 | 0.003 | 473,755 | 1,043,364 | 272,255 | 1,244,864 | | | | 0.004 | |
| 2004 | 19 | 0.006 | 560,768 | 740,148 | 354,937 | 945,979 | | | | 0.005 | |
| 2005 | 18 | 0.012 | 692,765 | 752,395 | 284,329 | 1,160,831 | | | | 0.013 | |
| 2006 | 17 | 0.019 | 903,042 | 873,818 | 290,606 | 1,486,254 | | | | 0.029 | |
| 2007 | 16 | 0.032 | 1,031,333 | 1,301,447 | 414,126 | 1,918,654 | | | | 0.061 | |
| 2008 | 15 | 0.053 | 1,090,156 | 576,851 | 308,742 | 1,358,265 | | | | 0.072 | |
| 2009 | 14 | 0.076 | 933,051 | 515,935 | 172,409 | 1,276,577 | | | | 0.097 | |
| 2010 | 13 | 0.109 | 1,208,016 | 517,631 | 205,233 | 1,520,414 | 857,550 | 6,471 | 851,079 | 0.165 | 0.093 |
| 2011 | 12 | 0.155 | 1,418,287 | 443,877 | 289,462 | 1,572,702 | 795,292 | 12,232 | 783,060 | 0.244 | 0.122 |
| 2012 | 11 | 0.207 | 1,349,350 | 473,274 | 274,276 | 1,548,348 | 1,161,317 | 11,101 | 1,150,216 | 0.321 | 0.238 |
| 2013 | 10 | 0.276 | 1,306,569 | 278,306 | 274,581 | 1,310,294 | 1,158,846 | 22,998 | 1,135,848 | 0.362 | 0.314 |
| 2014 | 9 | 0.368 | 1,294,216 | 184,183 | 273,928 | 1,204,471 | 1,182,652 | 28,397 | 1,154,255 | 0.444 | 0.425 |
| 2015 | 8 | 0.491 | 1,140,536 | 416,289 | 241,557 | 1,315,268 | 1,620,283 | 32,969 | 1,587,314 | 0.646 | 0.779 |
| 2016 | 7 | 0.614 | 1,235,204 | 360,645 | 230,602 | 1,365,247 | 1,987,434 | 15,045 | 1,972,389 | 0.838 | 1.211 |
| 2017 | 6 | 0.767 | 1,400,307 | 442,191 | 310,544 | 1,531,954 | 2,083,249 | 20,807 | 2,062,442 | 1.175 | 1.582 |
| 2018 | 5 | 0.903 | 1,440,381 | 493,237 | 249,035 | 1,684,583 | 2,332,727 | 80,287 | 2,252,440 | 1.521 | 2.033 |
| 2019 | 4 | 0.960 | 1,463,099 | 460,660 | 292,843 | 1,630,916 | 2,791,192 | 78,267 | 2,712,925 | 1.566 | 2.605 |
| 2020 | 3 | 0.990 | 1,596,859 | 606,976 | 527,194 | 1,676,641 | 4,072,294 | 105,898 | 3,966,396 | 1.660 | 3.927 |
| 2021 | 2 | 1.000 | 2,872,383 | 650,599 | 635,991 | 2,886,991 | 5,466,847 | 207,918 | 5,258,929 | 2.887 | 5.259 |
| 2022 | 1 | 0.935 | 3,605,971 | 563,505 | 692,131 | 3,477,345 | 3,051,515 | 320,080 | 2,731,435 | 3.250 | 2.553 |
| 2023 | 0 | 0.359 | 3,793,674 | 588,869 | 660,503 | 3,722,040 | 2,989,631 | 272,217 | 2,717,414 | 1.338 | 0.977 |
| | | | | | | | | | **Sum (M)** | **16.70** | **22.12** |

**Equation:** EU 16.70M + US 22.12M = **38.8M** (end-2023). Weights: cum(a) from the IB09 electric column, divided by its peak 2.782 (age 2); e.g. age 0 = 1 / 2.782 = 0.359, age 1 = 2.6 / 2.782 = 0.935. The Census source returns nothing for this line before 2010.

**Not in the number:** rest of world: no yearly series for a cohort sum; at EU + US's own stock-to-sales relation (38.8 / 6.32 = 6.1 yr) IB07_ROW's 4.83M/yr would imply ~30M. Units in the distribution channel (IB09 card; mostly the 2023 cohort, ~+4M). US cohorts before 2010 (~+0.2M); EU before 2003 (+0.004M). Electric pole saws in the US HTS line (up to −20% of the US term, judgement).

**Range:** low ~34M (38.8 − 0.2 × 22.12 US term for pole saws); high ~70M (+ rest of world ~30M + channel units).

**Cross-checks:** at steady state, IB07_EUUS 6.32M/yr × 8.34 yr = 52.7M; the cohort sum is lower because EU and US sales doubled after 2020. CARB's California 2018 electric stock / sales = 1,286,314 / 144,000 = 8.9 yr (Tables 7 and 9).

**Weak point:** no rest-of-world series, and the US HTS line may include pole saws.

### How to look up each input

**A. The five yearly series.** Use exactly the portal settings of IB07_EUUS inputs A-E, but select every year in the time dimension instead of 2022-2023:
- EU imports and EU exports: Eurostat Data Browser, https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en (TIME_PERIOD 2003-2023; FLOW IMPORT, then EXPORT).
- EU production: Eurostat Data Browser, https://ec.europa.eu/eurostat/databrowser/view/ds-059358/default/table?lang=en (TIME_PERIOD 2003-2023).
- US imports and US re-exports: USA Trade Online, https://usatrade.census.gov (Time: Annually, 2010-2023).

Each cell of the table above is one year's value in the EU27 row (Eurostat) or the Quantity 1 (Gen) / Quantity 1 cell (Census).

**B.** From the IB09 card (Electric column). The CARB cross-check figures are in the IB09 source, Tables 7 and 9.

---

## IB08: Battery share of the electric chainsaw stock = 0.5 (range 0.3-0.8) — ASSUMPTION

**Exception to rule 4:** no sourced central value exists; this card carries a labelled assumption. No T1 source splits battery from corded chainsaws in sales or stock (EU CN 84672210, US HTS 8467.22.00.40 and CARB SORE all report electric as one category).

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Global OPE market by energy source (context only; value, all OPE, not chainsaw units) | 2020: cordless US$3.6bn, corded US$1.1bn, gas-driven US$16.6bn | 2020 | Frost & Sullivan, in Chervon Holdings HKEX prospectus (Input A below) |

**Equation:** IB11 (battery) = 0.5 × 38.8 = 19.4M; IB12 (corded) = 19.4M.

**Context, not blended in:** cordless = 3.6 / (3.6 + 1.1) = 77% of electric OPE value in 2020; cordless units cost more, so its unit share is lower, and the stock lags sales.

**Weak point:** the whole value is an assumption.

### How to look up each input

**A. Chervon Holdings HKEX prospectus, 17 Dec 2021 (PDF)**

https://www1.hkexnews.hk/listedco/listconews/sehk/2021/1217/2021121700005.pdf

Where to read: Industry Overview, chart "Global OPE Market Breakdown by Energy Source", printed p.106 (PDF p.114).

---

## POOL_chain_production: saw-chain loops produced per year = 127.5M (range 93-176M)

*Method:* exports of saw chain (HS 820240) by producing countries, divided by a sourced mass per loop, plus US domestic exports counted by item as a floor on US output; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | Gross exports (netWgt) of reporters whose exports exceed their imports | 31,049 t | 28,138 t | UN Comtrade (Input A below) |
| B | Mass per loop: Japan imports, netWgt 386,164 kg / altQty 1,613,491 items = 0.2393 kg | — | 0.2393 kg* | UN Comtrade (Input B below) |
| C | US domestic exports (DF=1), Schedule B 8202.40.0000 "CHN SW BLDS (LNGTHS O CT TO SZ) A PTS, BS MTL" (No.) | 4,526,147 | 3,148,701 | US Census, USA Trade Online (Input C below) |

\*B: 2023 only: Japan reported no item count in 2022.

A, by country (t): 2022 Switzerland 15,316, China 11,351, Canada 2,327, Brazil 2,005, UAE 36, Rwanda 11, Kazakhstan 3. 2023 China 11,780, Switzerland 11,378, Sweden 1,798, Brazil 1,584, Canada 1,527, Malaysia 64, Australia 7, New Zealand 0.

**Equation:** (31,049 + 28,138) / 2 = 29,594 t; 29,594,000 kg / 0.2393 kg = 123.65M loops. C: (4,526,147 + 3,148,701) / 2 = 3.84M. Total = 123.65 + 3.84 = **127.5M loops**.

C is a floor on US output: it counts only chain the US exports, one item per record unit (a reel counts as one item), and none of the US-made chain sold in the US. The US is a net importer, so the rule for A drops it; C is its only entry.

**Cleaning rule (A):** a reporter counts as a producer in a year if its exported weight exceeds its imported weight; its gross exports are then counted. Effect: 7 reporters kept in 2022, 8 in 2023; dropped gross exports 6.4 kt (2022) and 5.6 kt (2023). Largest drops: USA 2,515 / 1,881 t (covered by C), Sweden 1,630 t in 2022 (kept in 2023), Belgium 1,743 t in 2023 (dropped by 9 t: imports 1,752 t; 2022 reported no weight), Singapore 585 / 438 t, Germany 517 / 411 t. Sensitivity: keeping the two knife-edge cases (Sweden 2022, Belgium 2023) adds ~1.7 kt/yr (+7M loops).

**Data quality of A:** about 60% of A's weight is Comtrade-estimated (63% in 2022, 58% in 2023): Switzerland, Canada, Sweden and Brazil are flagged `isNetWgtEstimated`. China is also flagged but reports a quantity in kg equal to its netWgt, so it is treated as reported. Brazil 2022 reports an alternative quantity of 8,733,672 kg against netWgt 2,005,469 kg (unresolved; 2023 agrees: 1,698,623 vs 1,584,000).

**Not in the number:** chain made and used in the same country (China, US, Brazil): no official series; judgement +6-14 kt (+25-60M loops). Non-loop content in HS 820240 (parts, bar+chain sets, harvester chain): unsourced, perhaps 5-15% (subtracts).

**Range:** low 93M = 29.6 kt × 0.9 / 0.30 kg + 3.84M (10% non-loop content removed; the heavier US-implied mass below); high 176M = (29.6 + 10 + 1.7) kt / 0.2393 kg + 3.84M.

**Cross-checks:**
- Switzerland: mirror imports from Switzerland (all reporters, partner 757) are 15,354 t (2022) and 11,577 t (2023), matching; about two-thirds of that mirror weight is reported, not estimated, so the check is independent.
- US imports by count (Census HS10, 2022 / 2023): 8202.40.3000 1,866,577 / 1,948,501 items; 8202.40.6060 8,210,190 / 4,895,022 items; 8202.40.6030 reel chain 8,264,280 / 7,952,562 m. At an assumed 1.2 m per loop that is ~15M loop-equivalents/yr, 12% of the world figure. US import weight (Comtrade, estimated) 4.76 / 4.31 kt implies ~0.30 kg per item, heavier than B because .6060 includes parts and bar+chain sets.

**Weak point:** B is one importer's mix in one year; a 0.30 kg loop would cut the result by 20%.

### How to look up each input

**A. Saw-chain exports and imports by reporter, HS 820240 (UN Comtrade+).** Four tables (exports and imports, each year):

Exports 2022:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=X&CommodityCodes=820240&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

Exports 2023:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=X&CommodityCodes=820240&Partners=0&Reporters=all&period=2023&AggregateBy=none&BreakdownMode=classic

Imports 2022:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820240&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

Imports 2023:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820240&Partners=0&Reporters=all&period=2023&AggregateBy=none&BreakdownMode=classic

Settings (pre-set): Commodity 820240 / Period 2022 (then 2023) / Reporters: All / Partners: World / Trade flows: Exports (then Imports). Click **Preview**.

Where to read: column **Net Weight (kg)**. To get A for a year: download the export and import tables, match rows by reporter, keep reporters whose export Net Weight exceeds their import Net Weight, and sum those reporters' export Net Weight; divide by 1,000: 31,049 t (2022) and 28,138 t (2023), as recorded in `cards_chainsaw_inputs.csv`. The by-country list above and the dropped reporters are rows of the same tables. (No script is provided for this sum; the estimation flags `isNetWgtEstimated` are in the machine-readable query output, see appendix.)

**B. Japan's saw-chain imports, 2023 (UN Comtrade+)**

https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820240&Partners=0&Reporters=392&period=2023&AggregateBy=none&BreakdownMode=classic

Settings: Commodity 820240 / Period 2023 / Reporter: Japan / Partners: World / Trade flows: Imports. Click **Preview**.

Where to read: the single row: **Net Weight (kg)** 386,164 and **Alternate Quantity** 1,613,491 (Alt Qty Unit "u", items). Checked on the portal 2026-09-29.

**C. US domestic exports of saw chain, Schedule B 8202.40.0000 (USA Trade Online)**

https://usatrade.census.gov

Settings: Build a report / dataset: Harmonized System, District-level data, **Exports** / Commodity: 10 digits, 8202400000 / Country: World Total / Domestic/Foreign: **Domestic Exports** (DF=1) / Time: Annually, 2022 and 2023 / Measures: Quantity 1. Click Generate.

Where to read: Quantity 1 for each year: 4,526,147 (2022) and 3,148,701 (2023).

**Cross-check: mirror imports from Switzerland (UN Comtrade+)**

2023 (change period to 2022 for the 2022 figure):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820240&Partners=757&Reporters=all&period=2023&AggregateBy=none&BreakdownMode=classic

Settings: Commodity 820240 / Reporters: All / Partners: Switzerland / Trade flows: Imports. Download and sum **Net Weight (kg)** over all rows: 15,354 t (2022) and 11,577 t (2023).

**Cross-check: US imports of saw chain by count (USA Trade Online)**

https://usatrade.census.gov

Settings: Build a report / dataset: Harmonized System, District-level data, **Imports** / Commodity: 10 digits, 8202403000, 8202406060 and 8202406030 / Country: World Total / Time: Annually, 2022 and 2023 / Measures: Quantity 1 (Gen). Read one Quantity 1 (Gen) cell per code and year. The US import weight (4.76 / 4.31 kt) is the USA row of the Imports tables under A.

---

## POOL_chain_spares: owner spare chains = 24.6M chains, professional saws only (range 18-138M)

*Method:* professional saws × spares per professional saw. Residential spares are unsourced, so under rule 4 they are outside the central value.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Professional petrol saws in stock | 24.6M (17.7-39.0) | | IB06 13.98M × NEW_pro_share 0.308 × IB09 professional 5.72 yr |
| B | Spares per professional saw = 1 (range 1-2) | "... must always be readily available in the forest. It should contain ... a spare chain (7)"; and "Wear out two or three chains on the same sprocket by regularly changing the chains" | 1980 | FAO/ILO (1980) *Chain Saws in Tropical Forests* (Input B below) |
| | (same input, second source) | "Recommended extra equipment: ... Extra chain" | 2016 | USDA Forest Service, National Sawyer Training Module 2.1 (Input B below) |

**Equation:** 24.6 × 1 = **24.6M**.

B = 1 is conservative: the FAO kit and the USFS list each name one spare, and FAO's two-to-three-chain rotation implies 1-2 spares. (The US interagency NFES Chain Saw Kit 000340 and Tool Roll Kit 000342 list no chain, because incident chains come from the fire cache: NWCG/NIFC *NFES Catalog Part 1*; see lookup below.)

**Not in the number:** spares held for residential and electric saws (161.8M saws = IB10 147.6 − 24.6 + IB11+IB12 38.8). No survey of spare chains held exists; at an assumed 0.05-0.3 per saw, +8-49M.

**Range:** low 17.7M × 1 = 18M (IB06 low, p = 0.25). High, all at one pairing (IB06 high 17.06M, p = 0.40): professional saws 17.06 × 0.40 × 5.72 = 39.0M × 2 = 78.1M, plus residential spares 0.3 × 200M other saws (IB10 at that pairing 169.1 − 39.0 + electric high 70) = 60.0M; total 138M.

**Weak point:** the residential term, left out of the centre, could be as large as the professional one.

### How to look up each input

**A.** From the IB06, NEW_pro_share and IB09 cards.

**B, first source. FAO/ILO (1980) *Chain Saws in Tropical Forests*, FAO Training Series No. 2 (PDF)**

https://www.fao.org/fileadmin/templates/library/pdf/210327.com.pdf

Where to read: sec. 3.1, printed p.6 (PDF p.14), tool kit item 7 ("a spare chain"); sec. 12.8 item 2, printed p.82 (PDF p.90) (chain rotation).

**B, second source. USDA Forest Service, *National Sawyer Training, Module 2.1 Chain Saw Basics, Maintenance, and Operation*, Student Guide: Prework (PDF)**

https://www.bchw.org/files/sawyer-training-mod-02.1-pw-final.pdf

Where to read: PDF p.16, "Recommended extra equipment" list.

**Context: NWCG/NIFC *NFES Catalog Part 1*, Incident Kit Section (PDF)**

https://gacc.nifc.gov/oncc/logistics/equipment_supplies/docs/Kits.pdf

Where to read: printed pp.203-204 (PDF pp.9-10), kits 000340 and 000342.

---

## POOL_chain_wear: mean remaining life of chains on saws = 0.5 (range 0.4-0.6) — ANALYTICAL

*Method:* renewal theory. A chain replaced when worn out has, on a randomly observed saw, a uniformly distributed age, so its mean remaining life is half a full life (≥ 0.5 if chain life varies: E[L²] / 2E[L]). Standard result: e.g. S. M. Ross, *Introduction to Probability Models*, chapter on renewal theory (limiting distribution of age and excess life).

No empirical source; stated as a derivation. Range ±0.1 is judgement.

**Cross-check:** Martin (2022), *Arboriculture & Urban Forestry* 48(4):233: 77% (n = 493) of chains retired by arborist crews could still be sharpened (mean 4.54 more sharpenings).

**Weak point:** the bias runs upward: residential saws (about 85% of saws) often retire with a lightly used original chain, so their chains hold more than 0.5 of their life, and 0.5 is conservative-low.

### How to look up each input

**Derivation:** any edition of Ross, *Introduction to Probability Models*, renewal-theory chapter (no link; textbook).

**Cross-check. Martin (2022), *Arboriculture & Urban Forestry* 48(4):233 (journal article)**

https://doi.org/10.48044/jauf.2022.017

Where to read: abstract, p.233 (Results).

---

## POOL_chain_total: saw-chain pool at T0 = 139M chains (range 96-364M)

*Method:* the workbook's pool equation: supply-chain stock (2 months of production) + owner spares + chains on installed saws × wear.

| # | Input | Value | Source |
|---|---|---|---|
| A | Annual production | 127.5M loops | POOL_chain_production card |
| B | Supply-chain months = 2 (range 2-4.9) | 2/12 | Chipping V6 workbook; evidence from Blount 10-K and US Census wholesale survey (Input B below) |
| C | Owner spares | 24.6M | POOL_chain_spares card |
| D | Installed saws (petrol + electric) | 147.6 + 38.8 = 186.4M | IB10 card; IB11+IB12 card |
| E | Wear state | 0.5 | POOL_chain_wear card |

**Equation:** 127.5 × 2/12 + 24.6 + 186.4 × 0.5 = 21.2 + 24.6 + 93.2 = **139.1M**.

B = 2 months is below either sourced layer on its own (2.34-2.55); the layers add along the chain (maker's finished goods + wholesaler), so 2 is conservative. The high end, 4.9 months, is the manufacturer and wholesale layers summed (2.55 + 2.34).

**Not in the number:** residential spare chains (POOL_chain_spares: +8-49M); chain on rest-of-world electric saws (~30M saws × 0.5 = +15M) and on saws still in the distribution channel (~11M saws × 0.5 = +5M); a "fleet spares" term (dealer or service-shop stock), which the workbook sets to 0.

**Range:** an envelope, each term at its own end (not one consistent scenario). Low: 93 × 2/12 + 17.7 + (122.4 + 34.4) × 0.4 = 15.5 + 17.7 + 62.7 = 96M. High: 176 × 4.9/12 + 138 + (187.0 + 70) × 0.6 = 72.0 + 138.1 + 154.2 = 364M.

**Cross-checks:** chains on saws (93.2M) are 67% of the pool; production enters only through the 21.2M supply-chain term.

**Weak point:** the wear state (0.5) and the installed-saw count set most of the pool; neither is observed directly.

### How to look up each input

**A, C, D, E.** From the cards named in the table.

**B, workbook value.** Chipping V6 workbook, sheet Parameters, cell C57 (value 2 months), referenced by ToolCapacity!D7 (`=Parameters!$C$57`).

**B, evidence layer (i), manufacturer: Blount International FY2015 10-K (SEC filing, HTML)**

https://www.sec.gov/Archives/edgar/data/1001606/000100160616000080/blt2015-12x31x10k.htm

Where to read: Note 5 Inventories, "Finished goods 128,266" ($000, 31 Dec 2015); Consolidated Statements of Income, "Cost of goods sold 603,137". 128,266 / 603,137 × 12 = 2.55 months. (FY2015 is the last filing; Blount went private in 2016.)

**B, evidence layer (ii), wholesale: US Census Monthly Wholesale Trade, inventories/sales ratio (Census Time Series portal)**

https://www.census.gov/econ/currentdata/dbsearch?programCode=MWTS&startYear=2022&endYear=2023&categories[]=4237&categories[]=4238&dataType=IR&geoLevel=US&adjusted=1&notAdjusted=0&errorData=0

The link opens the form with the settings below already chosen; click **GET DATA**. (If it opens blank, start from https://www.census.gov/econ/currentdata/ and set them by hand.)

Settings: Survey: Monthly Wholesale Trade: Sales and Inventories / Start 2022, End 2023 / Categories: 4237 Hardware, and Plumbing and Heating Equipment and Supplies; 4238 Machinery, Equipment, and Supplies / Item: Inventories/Sales Ratio / Geographic level: U.S. Total / Seasonally Adjusted.

Where to read: one table per category, 24 monthly ratios (Jan 2022-Dec 2023); average the 24 values: 4237 = 2.34, 4238 = 2.55 (checked on the portal 2026-09-29).

---

## Appendix: Machine-readable queries (for scripts)

These return raw data (JSON), not a formatted page; they are what `cards_ib06_rule.py` and the reproducibility check used. UN Comtrade and Eurostat need no key. **Census addresses need `&key=<your key>` appended** (free key: https://api.census.gov/data/key_signup.html). At Census, `_YR` fields at `time=YYYY-12` are calendar-year totals.

**IB06**
- A, 2022: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=846781&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- A, 2023: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=846781&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- A-rule (China 2023 exports): https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=846781&flowCode=X&partnerCode=0&reporterCode=156
- B: https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=EU27_2020&partner=EXT_EU27_2020&product=84678100&flow=1&indicators=SUPPLEMENTARY_QUANTITY&time=2022&time=2023
- D1: https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-059358?format=JSON&freq=A&reporter=EU27_2020&product=28241260&indicators=PRODQNT&time=2022&time=2023
- D2: https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=EU27_2020&partner=EXT_EU27_2020&product=84678100&flow=2&indicators=SUPPLEMENTARY_QUANTITY&time=2022&time=2023
- Not in the number, US exports (Census; change time for 2022): https://api.census.gov/data/timeseries/intltrade/exports/hs?get=E_COMMODITY,QTY_1_YR,DF&time=2023-12&COMM_LVL=HS10&E_COMMODITY=8467810000

**IB07_EUUS** (A-C queries return all years, which IB11+IB12 also uses)
- A and C (flows 1 and 2): https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=EU27_2020&partner=EXT_EU27_2020&product=84672210&flow=1&flow=2&indicators=SUPPLEMENTARY_QUANTITY
- B: https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-059358?format=JSON&freq=A&reporter=EU27_2020&product=28241123&indicators=PRODQNT
- D, 2022 (Census): https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,I_COMMODITY_SDESC,GEN_QY1_YR,GEN_VAL_YR&time=2022-12&COMM_LVL=HS10&I_COMMODITY=8467220040
- D, 2023 (Census): https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,I_COMMODITY_SDESC,GEN_QY1_YR,GEN_VAL_YR&time=2023-12&COMM_LVL=HS10&I_COMMODITY=8467220040
- E, 2022 (Census): https://api.census.gov/data/timeseries/intltrade/exports/hs?get=E_COMMODITY,QTY_1_YR,ALL_VAL_YR,DF&time=2022-12&COMM_LVL=HS10&E_COMMODITY=8467220040
- E, 2023 (Census): https://api.census.gov/data/timeseries/intltrade/exports/hs?get=E_COMMODITY,QTY_1_YR,ALL_VAL_YR,DF&time=2023-12&COMM_LVL=HS10&E_COMMODITY=8467220040

**IB07_ROW**
- A, 2022: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=846722&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- A, 2023: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=846722&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- B: https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=EU27_2020&partner=EXT_EU27_2020&product=846722&product=84672210&flow=1&indicators=QUANTITY_IN_100KG&indicators=SUPPLEMENTARY_QUANTITY&time=2022&time=2023

**IB11+IB12:** the IB07_EUUS queries above; for the US series change `time=` to each year 2010-2023 (nothing is returned before 2010).

**POOL_chain_production**
- A, exports 2022: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=820240&flowCode=X&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- A, exports 2023: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=820240&flowCode=X&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- A, imports 2022: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=820240&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- A, imports 2023: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=820240&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- B: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=820240&flowCode=M&partnerCode=0&reporterCode=392
- C, 2022 (Census): https://api.census.gov/data/timeseries/intltrade/exports/hs?get=E_COMMODITY,E_COMMODITY_SDESC,QTY_1_YR,UNIT_QY1,ALL_VAL_YR,DF&time=2022-12&COMM_LVL=HS10&E_COMMODITY=8202400000
- C, 2023 (Census): https://api.census.gov/data/timeseries/intltrade/exports/hs?get=E_COMMODITY,E_COMMODITY_SDESC,QTY_1_YR,UNIT_QY1,ALL_VAL_YR,DF&time=2023-12&COMM_LVL=HS10&E_COMMODITY=8202400000
- Cross-check, Swiss mirror (change period for 2022): https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=820240&flowCode=M&partnerCode=757&motCode=0&customsCode=C00&partner2Code=0
- Cross-check, US imports by count (Census; change I_COMMODITY and time): https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,I_COMMODITY_SDESC,GEN_QY1_YR,UNIT_QY1&time=2023-12&COMM_LVL=HS10&I_COMMODITY=8202406030

**POOL_chain_total**
- B, wholesale layer (Census): https://api.census.gov/data/timeseries/eits/mwts?get=cell_value,data_type_code,category_code,seasonally_adj,time_slot_id&time=from+2022-01+to+2023-12&data_type_code=IR
