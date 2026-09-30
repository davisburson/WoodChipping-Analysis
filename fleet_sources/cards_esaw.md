# Calculation cards: electric woodworking saws, blades and spares (revision 2, 2026-09-29)

Every input below was re-queried or re-opened on 2026-09-29: Census and Comtrade data were pulled fresh, and the CPSC PDFs were re-downloaded and read. Earlier esaw work was used only to find sources; none of its corrections are carried over. Inputs, values and locators are also in `fleet_sources/cards_esaw_inputs.csv`.

**Revision 2** applies the reproducibility check (`cards_esaw_check.md`). Every number in revision 1 reproduced; the changes are:
- **Instructions:** the USA Trade Online and Comtrade instructions are fixed.
- **SHARE_846591:** the range low is now 0.34.
- **IB17 and SP2:** IB17 drops used/rebuilt band saws, which were a double count (4.3M; SP2 becomes 0.10).
- **POOL_blade_circ:** the central value is now the pool total only; the per-saw split has moved to a model-allocation line. A weight-based share has been added to the range.
- **POOL_blade_band:** the central value is now the raw total, because every price rule that makes a difference drops a known producer (Brazil).
- **Other:** rough sizes for China's domestic market are added, and one Fine Woodworking item is added to the spare-blade range.
- **Variant B:** a new section with two blade pools is at the end.

**All central values exclude China's home market** (sales of Chinese-made goods inside China, which are not imports anywhere). Where sized, this would add 7-20% to the saw cards, about 16% to circular blades and about 3% to bandsaw blades. The only source is LeadLeo (T5), so these additions are never in a central value.

## How to use the lookup sections

Each card ends with **How to look up each input**. Portals (all opened 2026-09-29):

| Portal | Address | Login? |
|---|---|---|
| UN Comtrade+ (Trade Data) | https://comtradeplus.un.org/TradeFlow | None to view. The links on the cards pre-set every filter and run the preview automatically ("1 to 25 of ~165 Results"). Use the column filter on **Reporter** to find a single country such as the USA. Summing about 138 reporter rows is not practical on screen: use **Download** (needs a free Comtrade account) or the machine-readable queries in the appendix. |
| US Census USA Trade Online | https://usatradeonline.census.gov | "Build a report" opens without an account; free registration is only needed to save reports. |
| Eurostat Data Browser (Comext DS-045409) | https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en | None. Set the filters with **Customise your dataset**. |
| USITC Harmonized Tariff Schedule (code descriptions) | https://hts.usitc.gov/ | None. |

**Comtrade settings that stay the same on every card** (pre-set by the links):
- Goods / Annual / HS
- Partners = World; 2nd partner = World
- Modes of transport = TOTAL; Customs codes = TOTAL
- Breakdown = Classic; Aggregate by = None

Columns: quantity = **Qty** (unit in **Qty Unit**; "u" = items); value = **Trade Value (US$)**; weight = **Net Weight (kg)**.

**One rule used on every "world imports" figure (the EU swap).** "Reporters: All" returns each EU member separately, and their imports include trade between members: goods landing in the Netherlands and re-shipped to Germany are counted twice.
- **Rule:** delete the 27 EU-member rows and add the single row for reporter **European Union** (Comtrade code 97), which counts only imports from outside the EU.
- The EU row is not part of "Reporters: All"; it has its own link on each card.
- No producing country is dropped.
- **Effect** (HS 846722, 2022): the 27 member rows, $1,381M of imports, are replaced by the EU row, $613.5M, so world import value falls from $3,587M to $2,819M.

**EU27 members** (rows to delete): Austria, Belgium, Bulgaria, Croatia, Cyprus, Czechia, Denmark, Estonia, Finland, France, Germany, Greece, Hungary, Ireland, Italy, Latvia, Lithuania, Luxembourg, Malta, Netherlands, Poland, Portugal, Romania, Slovakia, Slovenia, Spain, Sweden.

**USA Trade Online standard settings** (cards say "standard settings + code"):
1. Go to https://usatradeonline.census.gov and click **Build a report**. It opens on **Exports**: click the dataset box at the top ("Harmonized System / District Level / Exports") and choose **Imports**.
2. **Commodity:** the 10-digit code given on the card.
3. **Country:** **World Total**. Where a card says "by country", use **Individual Countries → Select All** instead.
4. **Time:** **Annually**, 2022 and 2023.
5. **Measures:** **Quantity 1 (Gen)**. Where a card uses value, add **Customs Value (Gen) ($US)**. For the $2-per-item rule, add **Customs Unit Value (Gen)**, which is value ÷ quantity, ready-made.
6. Click Generate.

## Summary

| Card | Result | Range | Current sheet |
|---|---|---|---|
| SHARE_846722: US share of world electric hand-saw imports (units) | 0.371 | 0.366-0.375 | — |
| SHARE_846591: US share of world woodworking sawing-machine imports (units) | 0.375 | 0.34-0.38 | — |
| IB14_sales: circular saws sold/yr | 12.5M | 8.7-17.4M | — |
| IB14: installed circular saws (skillsaw) | 150M | 105-208M | 183M (Tools CSV 264.4M) |
| IB15: installed mitre saws (dropsaw) | 47.5M | 40-61M | 52M (Tools CSV 60.9M) |
| IB16: installed table saws | 26.8M | 20-34M | 25.5M (Tools CSV 30.78M) |
| SP1: industrial share of table saws | 0.18 | 0.18-0.35 | 0.18 |
| IB17: installed bandsaws | 4.3M | 3.5-8.3M | 7M (Tools CSV 30.73M) |
| SP2: industrial share of bandsaws | 0.10 | 0.04-0.10 | 0.14 |
| POOL_blade_circ: carbide-tipped circular blades/yr, **total** | 33.4M | 25-72M | 36.5M (25.6 / 7.3 / 3.6) |
| (model allocation, ASSUMPTION) skillsaw / dropsaw / tablesaw | 22.3 / 7.1 / 4.0M | — | 25.6 / 7.3 / 3.6M |
| POOL_blade_band: non-metal-cutting bandsaw blades/yr (raw; includes non-wood) | 113M | 11-144M | 12M |
| SPARES_blade: owner spare blades per saw (ASSUMPTION) | skillsaw 0.575, dropsaw 0.435, tablesaw 0.425, bandsaw 0.373 | see card | 0.575 / 0.435 / 0.435 / 0.425 |
| SPARES_motor: repairable/spare motors per saw (ASSUMPTION) | 0.05 | 0-0.10 | 0.05 |
| Variant B: two blade pools (small / large) | 22.3 / 11.0M (allocation of the same 33.4M total) | — | — |

Card order: SHARE_846722, SHARE_846591, IB14_sales, IB14, IB15, IB16, SP1, IB17, SP2, POOL_blade_circ, POOL_blade_band, SPARES_blade, SPARES_motor, then Variant B.

---

## SHARE_846722: US share of world imports of electric hand saws (HS 846722), by units = 0.371 (range 0.366-0.375)

*Method:* US imported saws divided by world imported saws (after the EU swap rule) for each year; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US imports, Qty | 17,989,165.906 | 13,870,431 | UN Comtrade, reporter USA (Input A below) |
| B | Sum of Qty, all reporters except the 27 EU members (incl. USA) | 33,703,778 | 27,876,962 | UN Comtrade, Reporters: All (Input B below) |
| C | EU (reporter 97) imports from outside the EU, Qty | 14,215,764 | 10,012,188.145 | UN Comtrade, reporter European Union (Input C below) |

**Equation:**
- 2022: 17,989,166 / (33,703,778 + 14,215,764) = 17,989,166 / 47,919,542 = 0.3754.
- 2023: 13,870,431 / (27,876,962 + 10,012,188) = 13,870,431 / 37,889,150 = 0.3661.
- Mean = **0.371**.

**Cleaning rule:** the EU swap only. Rows with a blank Qty count as zero: 1 reporter in 2022 (Dominican Rep., $1.9M) and 3 in 2023 ($1.2M in total). The effect is negligible.

**Not in the number:** saws sold in the country that made them, above all China's home market, plus EU and Japanese production sold at home. These are not imports anywhere, so they are outside both the numerator and the denominator. They are sized on the cards that use this share.

**Cross-checks:** on a value basis the US share is higher (0.454 / 0.424), because the US pays more per saw: $71 per unit, against $54 for the UK and $17 for Mexico (2022). Units are used because the cards count saws.

**Weak point:** the share covers all electric hand saws (circular, chain, jig/reciprocating, other); the cards assume the US share of circular saws alone is the same.

### How to look up each input

**A and B. HS 846722 imports, all reporters (UN Comtrade+)**

2022:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846722&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

2023:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846722&Partners=0&Reporters=all&period=2023&AggregateBy=none&BreakdownMode=classic

Settings (pre-set; the preview runs on opening): Commodity 846722 / Period 2022 (then 2023) / Reporters: All / Partners: World / Trade flows: Imports.

Where to read:
- **A:** filter the Reporter column to "USA" and read **Qty**.
- **B:** **Download** (free login) or use the appendix query. Delete the 27 EU-member rows and sum **Qty** over the remaining 138 rows (2022) or 139 rows (2023).

**C. EU imports from outside the EU (UN Comtrade+)**

2022 (change the period to 2023 for 2023):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846722&Partners=0&Reporters=97&period=2022&AggregateBy=none&BreakdownMode=classic

Settings: as above, but Reporter: European Union. Read the single row, column **Qty**: 14,215,764 for 2022 (checked on the portal 2026-09-29).

---

## SHARE_846591: US share of world imports of woodworking sawing machines (HS 846591), by units = 0.375 (range 0.34-0.38)

*Method:* as SHARE_846722, but for HS 846591 (non-hand-held woodworking saws: table, mitre, band, scroll, panel and sawmill saws).

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US imports, Qty | 3,185,079 | 2,026,887 | UN Comtrade, reporter USA |
| B | Sum of Qty, all reporters except the 27 EU members (incl. USA) | 5,664,598 | 4,014,312 | UN Comtrade, Reporters: All |
| C | EU (reporter 97) imports from outside the EU, Qty | 2,733,685 | 1,446,191 | UN Comtrade, reporter European Union |

**Equation:**
- 2022: 3,185,079 / (5,664,598 + 2,733,685) = 3,185,079 / 8,398,283 = 0.3793.
- 2023: 2,026,887 / (4,014,312 + 1,446,191) = 2,026,887 / 5,460,503 = 0.3712.
- Mean = **0.375**.

**Cleaning rule:** the EU swap only. Rows with a blank Qty count as zero. There are 65 such reporters in 2022 and 70 in 2023, holding $165.2M and $161.8M of import value (8% and 11% of the world total). The largest are Viet Nam, New Zealand, Japan, Korea and Norway.

**Range:**
- **Low 0.34:** the blank-Qty rows are given the 2022 world mean value per unit, $235 (= $1,975.2M / 8,398,283 units). This adds 0.70M units (2022) and 0.69M units (2023) to the denominator, giving shares of 0.350 (2022) and 0.330 (2023), mean 0.340.
- **High 0.38:** the 2022 value.

**Cross-checks:** on a value basis the share is 0.384 / 0.373, nearly the same.

**Weak point:** the cards assume the US share of each saw type (table, mitre, band) equals its share of all HS 846591 machines. Table saws are a North-American format, so for table saws the true US share is probably higher.

### How to look up each input

As SHARE_846722, with commodity 846591. The same download note applies to B.

2022 (all reporters):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846591&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

2023 (all reporters):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846591&Partners=0&Reporters=all&period=2023&AggregateBy=none&BreakdownMode=classic

EU row, 2022 (change the period for 2023):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846591&Partners=0&Reporters=97&period=2022&AggregateBy=none&BreakdownMode=classic

Where to read:
- **A:** the USA row, **Qty**.
- **B:** the sum of **Qty** after deleting the 27 EU members.
- **C:** the European Union row, **Qty**.
- For the range: the blank-Qty rows show a Trade Value but an empty Qty.

---

## IB14_sales: electric hand-held circular saws sold worldwide per year = 12.5M (range 8.7-17.4M)

*Method:* US imports of circular saws divided by the US share of world electric hand-saw imports; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US general imports, HTS 8467.22.00.20 "ELECTRIC HAND SAWS, CIRCULAR TYPE" (No.) | 5,379,000 | 3,906,520 | US Census, USA Trade Online (Input A below) |
| B | US share of world HS 846722 imports | 0.3754 | 0.3661 | SHARE_846722 card |

**Equation:**
- 2022: 5,379,000 / 0.3754 = 14.33M.
- 2023: 3,906,520 / 0.3661 = 10.67M.
- Mean = **12.50M/yr**.

**Not in the number:** saws sold in China, the main producer, which are not imports.
- LeadLeo (2021, T5) charts China's 2020 power-tool exports at 288.8M units, 85% of production. Domestic sales are therefore about 15/85 = 0.18 × exports.
- China's 2022 HS 846722 exports were 47.1M units (Comtrade), so about 8.3M electric hand saws a year are sold in China.
- About 0.30 of those would be circular saws (the US mix: 5.379 / 17.989), giving **+2.5M/yr (+20%)**.
- EU and Japanese production sold at home is not estimated.

**Range:**
- **Low 8.7M:** the same method run on the EU instead of the US. EU extra-EU imports of CN 84672230 circular saws (3,000,075 / 1,928,951) are divided by the EU share of world 846722 imports (0.297 / 0.264), giving 10.11M / 7.30M, mean 8.71M.
- **High 17.4M:** the 2019-23 mean of US imports (5.52M, 1.19 × the 2022-23 mean; 2019-21 were 4.79 / 6.12 / 7.39M), divided by 0.371, gives 14.9M. Adding China's domestic sales (+2.5M) gives 17.4M.
- Only the high end includes the China term (T5, range only, rule 4).

**Cross-checks:** the EU-side estimate (8.7M/yr) is 30% below the US-side one. The EU buys relatively fewer circular saws per hand saw: circular saws are 21% of EU 846722 imports against 30% of US imports.

**Weak point:** the whole world is scaled from the US mix, and the EU-side check gives 30% less.

### How to look up each input

**A. US imports, HTS 8467.22.00.20 (USA Trade Online)**

https://usatradeonline.census.gov

Standard settings, Commodity 8467220020. Read Quantity 1 (Gen): 5,379,000 (2022) and 3,906,520 (2023). For the range, add Time = 2019, 2020 and 2021.

**B.** From the SHARE_846722 card.

**Range-low input: EU circular-saw imports, CN 84672230 (Eurostat Data Browser)**

https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en

Settings (Customise your dataset):
- Frequency: Annual; TIME_PERIOD: 2022, 2023
- REPORTER: European Union - 27 countries (EU27_2020)
- PARTNER: Extra-EU27 (EXT_EU27_2020)
- FLOW: IMPORT; PRODUCT: 84672230
- INDICATORS: SUPPLEMENTARY_QUANTITY

Read 3,000,075 (2022) and 1,928,951 (2023). The EU share = SHARE_846722 input C / (B + C).

**Not-in-the-number inputs.**
- LeadLeo (头豹), 2021 *China Electric Tool Industry* report (PDF): https://pdf.dfcfw.com/pdf/H3_AP202105031489322281_1.pdf . Chart on PDF p.24 showing 2020 exports "28,880" (万台, i.e. 288.8M units) and "85%" of production.
- China's HS 846722 exports, 2022: https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=X&CommodityCodes=846722&Partners=0&Reporters=156&period=2022&AggregateBy=none&BreakdownMode=classic (Qty 47,108,709.69).

---

## IB14: installed circular saws (skillsaw) = 150M (range 105-208M)

*Method:* steady-state stock = sales per year × CPSC's estimated useful life.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Circular saws sold per year | 12.50M (8.7-17.4) | 2022-23 | IB14_sales card |
| B | Estimated useful product life, portable circular power saws | "12" (years) | 2001-03 | CPSC (2003), *Hazard Screening Report: Power Tools and Workshop Equipment*, Table 1 (cont.), row "Portable circular power saws", code 832 (Input B below) |

**Equation:** 12.50 × 12 = **150.0M**. Low: 8.71 × 12 = 104.5M. High: 17.37 × 12 = 208M.

**B has no published method.** Table 1 says the derivations are in the Methodology Section, but that section (PDF pp.16-17) covers only NEISS, the death-certificate and incident files, and the Injury Cost Model. Nothing explains the product lives. CPSC also calls its in-use estimates "very imprecise" (PDF p.14). B is nonetheless the only published life for this product.

**Not in the number:**
- **Life uncertainty.** CPSC's other published lives for similar saws span 10 yr (bench table saws, CPSC 2023, with a stated model) to 15 yr (bench/table and band saws, CPSC 2003). At 10 / 15 yr, IB14 = 125 / 188M.
- **Stock-vs-sales lag.** Sales were higher in 2019-21, so the stock in use is probably above 12 × the 2022-23 flow. The range high covers this.

**Cross-checks:** US only. CPSC 2003 gives "50" million portable circular saws in use in 2001 (48% of households). Today's US imports give 4.64M/yr × 12 = 55.7M.

**Weak point:** the 12-yr life, which has no published method and scales the result one-for-one.

### How to look up each input

**A.** From the IB14_sales card.

**B. CPSC (2003), *Hazard Screening Report: Power Tools and Workshop Equipment* (PDF)**

https://www.cpsc.gov/s3fs-public/pdfs/2003h054.pdf

Where to read:
- Table 1 (continued), printed p.10 (PDF p.10), row "Portable circular power saws" (code 832): "% of Households" 48%, "# of Products in Use (millions)" 50, "Estimated Useful Product Life (Years)" 12.
- "very imprecise": PDF p.14, note under Table 3.

---

## IB15: installed mitre saws (dropsaw) = 47.5M (range 40-61M)

*Method:* US mitre-saw imports ÷ US share of world sawing-machine imports = world sales; × a 12-yr life borrowed from IB14 (see the weak point).

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US general imports, HTS 8465.91.00.47 "MITER SAWS,WOODWORKING MACHINES,NEW" (No.) | 1,783,097 | 1,194,964 | US Census, USA Trade Online (Input A below) |
| B | US share of world HS 846591 imports | 0.3793 | 0.3712 | SHARE_846591 card |
| C | Life: CPSC portable circular saw, 12 yr | "12" | 2001-03 | IB14 card, input B |

**Equation:** sales are 1,783,097 / 0.3793 = 4.70M (2022) and 1,194,964 / 0.3712 = 3.22M (2023), mean 3.96M/yr. Stock = 3.96 × 12 = **47.5M**.

Why 12 yr: a mitre saw is a circular-saw head (same universal motor and blade type) on a pivoting arm, and no published life exists for mitre saws.

**Not in the number:** mitre saws sold in China, which are not imports.
- China exported 5.48M HS 846591 machines in 2022.
- At LeadLeo's 15/85 domestic ratio, and with mitre saws at 0.56 of the mix (as in US 846591 units: 1.783 / 3.185), that is about 0.54M/yr.
- This would add **+6.5M (+14%)** to the stock.

**Range:**
- **Low 39.6M:** 3.96 × 10 yr (the CPSC 2023 bench table saw life).
- **High 60.8M:** the 2019-23 mean of US imports (1.90M; 2019-21 were 1.82 / 2.15 / 2.56M) divided by the 2022-23 mean share 0.375 (one mean share, because 2019-21 shares were not pulled), × 12.

**Cross-checks:** none are independent; no country publishes a mitre-saw stock.

**Weak point:** the life (C) is borrowed from the circular saw, and 2022-23 imports are 22% below the 2019-23 mean.

### How to look up each input

**A.** https://usatradeonline.census.gov , standard settings, Commodity 8465910047. Read Quantity 1 (Gen): 1,783,097 (2022) and 1,194,964 (2023). Add 2019-2021 for the range.

**B.** SHARE_846591 card. **C.** IB14 card.

---

## IB16: installed table saws = 26.8M (range 20-34M)

*Method:* CPSC's modelled US stock of table saws in use ÷ US share of world sawing-machine imports.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | US table saws in use | "1003.9" (in 10,000s) = 10.039M | 2021 | CPSC Supplemental NPR, 88 FR (1 Nov 2023), Table 3, row 2021 (Input A below) |
| B | US share of world HS 846591 imports | 0.3752 (mean of 0.3793 and 0.3712) | 2022-23 | SHARE_846591 card |

**Equation:** 10.039 / 0.3752 = **26.75M**.

**Years:** A exists only to 2021, CPSC's last modelled year, so it is paired with the 2022-23 share (rule 5). A comes from CPSC's Product Population Model (shipments × product-failure rates), which is a documented method, unlike the CPSC 2003 lives.

**Not in the number:** table saws sold in China, which are not imports. On the IB15 reasoning this is about 0.16M/yr, or about +2M stock (+7%).

**Range:** a judgement on B only. A US share of table saws of 0.30-0.50 gives 20.1-33.5M.
- Table saws are a North-American format. CPSC says about 99% of US imports come from China and Taiwan, and European shops use sliding and panel saws.
- So B is more likely too low than too high, which would push the result down.

**Cross-checks:**
- CPSC estimates US shipments of "746,000 to 995,000" a year for 2018-20.
- CPSC's footnote 21 says table saws enter under HTS 8465.91.00.36 (tilting arbor table saws: 538,434 in 2022, 330,105 in 2023) and 8465.91.00.78 ("Sawing machines, woodworking, NESOI": 515,802 / 286,140).
- .36 + .78 = 1.05M (2022) and 0.62M (2023), which brackets CPSC's shipments. The .78 line also holds other saw types.

**Weak point:** B, the assumption that the US share of table saws equals its share of all woodworking saws.

### How to look up each input

**A. CPSC, *Safety Standard Addressing Blade-Contact Injuries on Table Saws*, Supplemental NPR, Federal Register 88 (210), 1 Nov 2023 (PDF)**

https://www.govinfo.gov/content/pkg/FR-2023-11-01/pdf/2023-23898.pdf

Where to read:
- Table 3, "Estimated table saw blade-contact injuries per 10,000 table saws in use, 2010-2021", printed p.74916 (PDF p.8), row 2021, column "Table saws in use estimate (in 10,000s)": 1003.9.
- Shipments and footnote 21: printed p.74926 (PDF p.18).

**B.** SHARE_846591 card.

**Cross-check imports:** https://usatradeonline.census.gov , standard settings, Commodities 8465910036 and 8465910078.

---

## SP1: industrial share of table saws = 0.18 (range 0.18-0.35)

*Method:* cabinet saws as a share of all US table saws in use (CPSC).

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | US table saws in use, by type | "about 8.2 million ... including about 5.35 million bench saws (about 65 percent), 1.4 million contractor saws (about 17 percent), and 1.46 million cabinet saws (about 18 percent)" | 2017 | CPSC Supplemental NPR (2023), printed p.74926 |

**Equation:** 1.46 / (5.35 + 1.40 + 1.46) = 1.46 / 8.21 = **0.178**.

The same figures reappear on printed p.74937 (PDF p.29) with differently rounded percentages ("65.25 / 17.1 / 17.65 percent"). This card quotes p.74926.

**Not in the number:** industrial saw types outside CPSC's population, such as sliding panel saws and production rip saws, which CPSC's consumer-product model does not count.

**Range:**
- **High 0.35** = contractor + cabinet saws (2.86 / 8.21). CPSC (2017 NPR) says "although most cabinet and contractor saws are used by professionals or in commercial settings, they are available for sale to consumers, and many serious consumer woodworkers and hobbyists also use these saws". It adds that "we have little information on the proportion of occupational purchasers for contractor saws and cabinet saws". So 0.35 is an upper bound.
- The central uses cabinet saws only, because the model's "industrial" tablesaw is the heavy induction-motor machine class.

**Cross-checks:** cabinet saws are 9% of units sold (CPSC 2023) but 18% of units in use, consistent with their longer life (24 yr against 10 for bench saws).

**Weak point:** the definition of "industrial" (cabinet only, or cabinet + contractor) moves the value by 2×.

### How to look up each input

**A.** https://www.govinfo.gov/content/pkg/FR-2023-11-01/pdf/2023-23898.pdf , printed p.74926 (PDF p.18), the paragraph beginning "Staff calculated an average product life of 10 years for bench saws, 17 years for contractor saws, and 24 years for cabinet saws".

**Range-high quotes: CPSC, Table Saws NPR, Federal Register 82 (91), 12 May 2017 (PDF)**

https://www.govinfo.gov/content/pkg/FR-2017-05-12/pdf/2017-09098.pdf

Where to read: printed p.22237 (PDF p.48), alternative "4. Exempt Contractor and Cabinet Saws From a Product Safety Rule".

---

## IB17: installed bandsaws = 4.3M (range 3.5-8.3M)

*Method:* new US bandsaw imports ÷ US share of world sawing-machine imports = world sales; × the CPSC band-saw life.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A1 | US imports, HTS 8465.91.00.64 "BAND SAWS,WOODWORKING,NEW, VALUED UNDER $1,000" (No.) | 123,193 | 82,817 | USA Trade Online |
| A2 | US imports, HTS 8465.91.00.68 "BAND SAWS,WOODWORKING,NEW,VALUED $1,000 OR OVER EA" (No.) | 5,869 | 3,610 | USA Trade Online |
| B | US share of world HS 846591 imports | 0.3793 | 0.3712 | SHARE_846591 card |
| C | Estimated useful product life, band saws | "15" (years) | 2001-03 | CPSC (2003), Table 1 (cont.), row "Band saws" (code 842) |

**Equation:**
- New US bandsaws: 123,193 + 5,869 = 129,062 (2022); 82,817 + 3,610 = 86,427 (2023).
- World sales: 129,062 / 0.3793 = 0.340M (2022); 86,427 / 0.3712 = 0.233M (2023); mean 0.287M/yr.
- Stock = 0.287 × 15 = **4.30M**.

Used or rebuilt band saws (HTS 8465.91.00.12: 9,789 / 10,958) are left out. They were counted once already when sold new elsewhere, so including them (+7-11%) would be a double count.

**Not in the number:**
- Industrial bandsaws built and used in the same country (EU, Japan, Taiwan, China's furniture industry). EU band-saw production is suppressed in PRODCOM, so there is no figure.
- Bandsaw mills are excluded by definition (HTS .27 "Sawmill machines").

**Range:**
- **Low 3.5M:** the 2023 flow × 15.
- **High 8.3M:** the same method run on the EU. EU extra-EU imports of CN 84659110 band saws (220,438 / 114,399) are divided by the EU share of world 846591 imports (0.326 / 0.265), giving 0.555M/yr, × 15.

**Cross-checks:** the EU-side estimate (8.3M) is about 1.9× the US-side one; the US buys few bandsaws relative to its table and mitre saws.

**Weak point:** C has no published method (as for IB14), and the US and EU sides differ by about 1.9×.

### How to look up each input

**A1, A2.** https://usatradeonline.census.gov , standard settings, Commodities 8465910064 and 8465910068. Read Quantity 1 (Gen). For the excluded used saws, use 8465910012.

**B.** SHARE_846591 card.

**C.** https://www.cpsc.gov/s3fs-public/pdfs/2003h054.pdf , Table 1 (continued), printed p.10 (PDF p.10), row "Band saws" (842), column "Estimated Useful Product Life (Years)": 15.

**Range-high input.** Eurostat Data Browser, https://ec.europa.eu/eurostat/databrowser/view/ds-045409/default/table?lang=en , settings as the IB14_sales range input but with PRODUCT 84659110. EU share = SHARE_846591 input C / (B + C).

---

## SP2: industrial share of bandsaws in use = 0.10 (range 0.04-0.10)

*Method:* the share of new US bandsaw imports valued at $1,000 or more (the industrial class), converted from a share of sales to a share of units in use with CPSC's cabinet-to-bench table-saw life ratio.

| # | Input | Value | Year | Source |
|---|---|---|---|---|
| A | US bandsaw imports valued ≥ $1,000 (HTS .68) | 5,869 / 3,610 | 2022 / 2023 | IB17 card, A2 |
| B | All new US bandsaw imports (.64 + .68) | 129,062 / 86,427 | 2022 / 2023 | IB17 card |
| C | Life ratio, industrial to consumer = cabinet 24 yr / bench 10 yr = 2.4 | "10 years for bench saws ... 24 years for cabinet saws" | 2023 | CPSC SNPR, printed p.74926 (see SP1) |

**Equation:**
- Sales share f = mean(5,869 / 129,062 = 0.0455; 3,610 / 86,427 = 0.0418) = 0.0436.
- In-use share = f × 2.4 / (f × 2.4 + (1 − f)) = 0.1047 / (0.1047 + 0.9564) = **0.099**.

C is a table-saw ratio applied to bandsaws by analogy. It is the only sourced industrial-vs-consumer life ratio for a woodworking saw. Without it the share is 0.044.

**Not in the number:** industrial bandsaws built and used in the same country (see IB17). These would raise the share; no figure exists, so the range stops at the sourced value.

**Range:** low 0.044 = the sales share (equal lives); high 0.10 = the central.

**Cross-checks:** US value per unit is $189 for .64 and $3,339 for .68 (2022), so the $1,000 line separates hobby from industrial machines cleanly.

**Weak point:** C is borrowed from table saws.

### How to look up each input

A, B: IB17 card (codes 8465910068 and 8465910064; add Customs Unit Value (Gen) for the cross-check). C: SP1 card link.

---

## POOL_blade_circ: carbide-tipped circular saw blades supplied per year = 33.4M (range 25-72M)

*Method:* US imports of carbide-tipped circular blades (after one price rule) ÷ US share of world HS 820239 imports by value; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US imports, HTS 8202.39.00.70 "CIRCULAR SAW BLADES OF BASE METAL, AND PARTS NESOI" (No.), after the rule | 10,293,897 (raw 21,404,429) | 8,162,254 (raw 17,831,038) | USA Trade Online, by country (Input A below) |
| B | US import value, HS 820239 (US$) | 267,978,275 | 211,511,772 | UN Comtrade, reporter USA |
| C | World import value, HS 820239, after the EU swap rule (US$) | 833,914,098 + 97,252,889 = 931,166,987 | 721,418,434 + 81,443,587 = 802,862,021 | UN Comtrade, Reporters: All, and European Union |

**Line choice.** HS 8202.39 covers circular blades "Other, including parts" (not steel-edged). Its US suffixes are .10 diamond, .40 diamond cores and .70 other. Carbide-tipped wood blades, the blades the model's 180/240 h life refers to, are in .70. No finer HTS line exists (checked in HTS 2022, ch.82).

**Equation:**
- US share = 267,978,275 / 931,166,987 = 0.2878 (2022); 211,511,772 / 802,862,021 = 0.2634 (2023).
- World = 10,293,897 / 0.2878 = 35.77M (2022); 8,162,254 / 0.2634 = 30.98M (2023).
- Mean = **33.4M/yr**.

**Cleaning rule (A):** drop country records whose Customs Unit Value (Gen) is below $2.00 per item.
- **Why:** the HTS10 description explicitly includes "and parts". Records this cheap are carbide tips and parts, not blades; the cheapest mainstream blade supplier, China, is at $5.25-5.81.
- **Effect:** 4 of 39 countries are dropped in 2022 and 3 of 36 in 2023, removing 11.11M items (52%) and 9.67M (54%).
- **Largest drops:**
  - Canada: 7,082,016 at $0.84 (2022) and 7,831,669 at $0.65 (2023).
  - Luxembourg: 3,634,355 at $0.27 and 1,806,623 at $0.33.
  - Switzerland: 351,394 at $0.69 (2022).
  - India: 42,767 and 30,492.
- **Sensitivity:** a $1.50 threshold gives the same result. A $3.00 threshold also drops Sweden 2023 (0.50M at $2.93), lowering 2023 by 1.9M and the mean by 0.9M. The result moves by ≤ 3% across $1.50-$3.00.

**Model allocation (ASSUMPTION, not part of the central value):** the model needs one pool per saw. Splitting the total in proportion to the installed fleets (IB14 150.0 / IB15 47.5 / IB16 26.75 of 224.3M = 0.669 / 0.212 / 0.119) gives skillsaw 22.3M, dropsaw 7.1M and tablesaw 4.0M. No source splits blade sales by saw type. Variant B at the end offers a two-pool alternative.

**Not in the number:**
- Blades made and sold inside China, which are not imports. At LeadLeo's 15/85 ratio, China's HS 820239 exports ($857M, 2022) imply about $151M sold at home, or 16% of world import value. That is roughly **+5M blades**, though China's 820239 trade is mostly diamond blades.
- Blades made and sold inside the EU and the US: no figure.
- Carbide blades for metal cutting and panel saws inside .70, which would subtract: unknown, plausibly up to 20% (judgement).

**Range:**
- **Low 25M:** A ÷ the saw-import share 0.371 (SHARE_846722) instead of B/C, i.e. if the US takes the same share of blades as of saws.
- **High 72M:** A ÷ the US share of world HS 820239 imports by net weight, 0.143 (2022) and 0.115 (2023), giving 71.8M / 71.1M, mean 71.5M. The raw A (no price rule) gives about the same, 71.0M.

**Cross-checks:** 33.4M blades × about 200 h / 224M saws ≈ 30 h of cutting per saw per year.

**Weak point:** the denominator. The value share mixes diamond and construction blades (.10 diamond is 56% of US 820239 value) with wood blades. A weight share doubles the result, and about 73% of world HS 820239 net weight (including the US row) is flagged by Comtrade as estimated (isNetWgtEstimated).

### How to look up each input

**A. US imports by country, HTS 8202.39.00.70 (USA Trade Online)**

https://usatradeonline.census.gov

Standard settings, Commodity 8202390070, Country: **Individual Countries → Select All**, Measures: Quantity 1 (Gen) and **Customs Unit Value (Gen)**. Generate, drop the countries below $2.00, and sum Quantity 1 (Gen). World Total gives the raw 21,404,429 / 17,831,038.

**B and C. HS 820239 imports (UN Comtrade+)**

All reporters, 2022 (change the period for 2023):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820239&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

European Union, 2022 (change the period for 2023):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820239&Partners=0&Reporters=97&period=2022&AggregateBy=none&BreakdownMode=classic

Where to read: column **Trade Value (US$)**; the range high uses **Net Weight (kg)**.
- **B:** the USA row.
- **C:** Download (free login) or the appendix query. Sum all rows after deleting the 27 EU members, then add the European Union row.
- Value, not Qty, is used because most reporters give HS 820239 quantities in kg, not items.

---

## POOL_blade_band: non-metal-cutting bandsaw blades supplied per year = 113M (range 11-144M); includes food/meat and sawmill blades

*Method:* all US imports of non-metal-cutting bandsaw blades (no price rule; see the choice below) ÷ US share of world HS 820220 imports by value; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US imports, HTS 8202.20.00.60 "BANDSAW BLADES EXC MTL CTTING, PARTS, BASE METAL" (No.), raw | 22,751,498 | 23,577,041 | USA Trade Online (Input A below) |
| B | US import value, HS 820220 (US$) | 103,459,375 | 94,525,139 | UN Comtrade, reporter USA |
| C | World import value, HS 820220, after the EU swap rule (US$) | 438,152,317 + 55,894,670 = 494,046,987 | 435,331,780 + 39,132,986 = 474,464,766 | UN Comtrade, Reporters: All, and European Union |

**Equation:**
- US share = 0.2094 (2022); 0.1992 (2023).
- World = 22,751,498 / 0.2094 = 108.6M (2022); 23,577,041 / 0.1992 = 118.3M (2023).
- Mean = **113.5M/yr**.

**Threshold sensitivity** (drop country records below a Customs Unit Value per item; value-share denominator):

| Rule | 2022 kept | 2023 kept | World mean | Countries dropped |
|---|---|---|---|---|
| No rule (raw) | 22,751,498 | 23,577,041 | **113.5M** | none |
| $1.00 | 16,474,923 | 7,586,482 | 58.4M | Brazil 2022 ($0.88); Mexico 2023 ($0.86) |
| $1.50 | 5,363,569 | 2,274,490 | 18.5M | Brazil and Mexico, both years; Singapore 2023 ($1.03) |
| $2.00 | 5,344,816 | 2,274,490 | 18.5M | as $1.50, + India 2022 ($1.55) |

**Choice (one line):** the raw total, because it is the only option that is stable and drops no producer. Every threshold from $1.00 up drops Brazil, where Starrett makes wood-cutting band blades as well as meat blades (rule 11). The results also swing 6× between $1 and $2, and at $2 Sweden (2,803,360 at $2.12, 52% of what is kept in 2022) survives by 12 cents.

**Not in the number** (all subtract, and none has a source):
- Food and meat band blades (Mexico and Brazil, at $0.86-1.26 per blade, are 77-90% of US units).
- Sawmill band blades. These are wood blades, but for bandmills, not the model's bandsaws.
- The wood-blade share of A is unknown. The $2-rule figure (18.5M) is one reading of it, not a sourced split.
- Blades made and sold inside China: about +3% (China's HS 820220 exports of $85M × 15/85 = $15M, against $494M of world imports).
- US-made blades: the US is a net exporter of HS 820220 by item count (31.7M exported against 27.4M imported in 2022, Comtrade Alternate Quantity).

**Range:**
- **Low 11.4M:** the $2 rule, 2023 value.
- **High 144M:** raw A ÷ the US share of world HS 820220 imports by net weight, 0.169 / 0.154.

**Cross-checks:**
- 113M blades / 4.3M bandsaws (IB17) = 26 blades per saw per year, implausible for woodworking bandsaws alone. This confirms that most of A is non-wood or sawmill use.
- The $2-rule figure gives 4.3 blades per saw per year.

**Weak point:** there is no sourced wood/non-wood split of HTS 8202.20.00.60. The central is a raw upper-bound total, and the model's value should be read as a ceiling.

### How to look up each input

**A.** https://usatradeonline.census.gov , standard settings, Commodity 8202200060, World Total. For the sensitivity table, use Individual Countries → Select All and add Customs Unit Value (Gen).

**B, C.** As POOL_blade_circ, with commodity 820220:

https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820220&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820220&Partners=0&Reporters=97&period=2022&AggregateBy=none&BreakdownMode=classic

(Change the period for 2023.)

**Starrett, Brazil:** L.S. Starrett Co. Form 10-K, FY2022, https://www.sec.gov/Archives/edgar/data/93676/000009367622000022/scx-20220630.htm (Item 1 and Item 2 Properties): its Itu, Brazil subsidiary manufactures band saw blades, and since FY2021 it has been Starrett's consolidated saw plant. That Starrett's range includes wood-cutting band blades rests on its product pages (the reproducibility critic's check), not on the 10-K. This is cited only to show that Brazil produces the product; no figure from it enters the card.

---

## SPARES_blade: owner spare blades per saw — ASSUMPTION (no sourced central value)

**Exception to rule 4:** no survey, census or manufacturer figure for spare blades *owned* per saw was found. The workbook values are kept as labelled assumptions, except where a commercial share is sourced on another card.

**What the card counts:** blades that are **owned but not mounted** (spares).
- The blade mounted on each saw is **in use** and is counted by the installed-saw × wear term, not here.
- Saws are sold with exactly one mounted blade: e.g. the DeWalt DWE575SB circular saw ("(1) Carbide Tipped 7-1/4 in Circular Saw Blade") and the DWE7491RS table saw ("(1) 10" 24-Tooth Carbide Blade").
- So a new saw brings **zero** spares.

| Saw | Commercial share of owners | Spares per commercial owner | Spares per residential owner | Spares per saw |
|---|---|---|---|---|
| Skillsaw | 0.15 (assumption) | 1.0 (assumption) | 0.5 (assumption) | 0.15 × 1.0 + 0.85 × 0.5 = **0.575** |
| Dropsaw | 0.37 (assumption) | 0.75 (assumption) | 0.25 (assumption) | 0.37 × 0.75 + 0.63 × 0.25 = **0.435** |
| Tablesaw | **0.35** (sourced: contractor + cabinet share, SP1 card range high; sheet 0.37) | 0.75 (assumption) | 0.25 (assumption) | 0.35 × 0.75 + 0.65 × 0.25 = **0.425** |
| Bandsaw | **0.099** (SP2 card; sheet 0.14) | 1.5 (assumption) | 0.25 (assumption) | 0.099 × 1.5 + 0.901 × 0.25 = **0.373** |

**Trade guidance (T4; used in the range only, not the centre).** Both items are advice on blades to **own**, not measurements:
- **Bandsaw:** Fine Woodworking #252 (Roland Johnson, 2016): "a set of three blades gives you enough versatility and performance to get any job done well", i.e. 1 mounted + 2 spares for an engaged woodworker.
- **Table saw:** Fine Woodworking, "The 3 Table Saw Blades You Need" (Mike Farrington, 23 Nov 2020) recommends a core set of three (80T plywood, 24T rip, 40T general), again 1 mounted + 2 spares.

**Range (judgement):** commercial owners 0.5-2 spares; residential owners 0-1 (0-2 for table saws and bandsaws, per Fine Woodworking). Per saw:

| Saw | Range |
|---|---|
| Skillsaw | 0.08-1.15 |
| Dropsaw | 0.19-1.37 |
| Tablesaw | 0.18-2.0 |
| Bandsaw | 0.05-2.0 |

**Weak point:** every per-owner count is unsourced, and so are the commercial shares for skillsaws and dropsaws.

### How to look up each input

- DeWalt DWE575SB box contents: https://www.dewalt.com/product/dwe575sb/7-14-in-lightweight-circular-saw-with-electric-brake ("Includes" list).
- DeWalt DWE7491RS box contents: https://www.dewalt.com/product/dwe7491rs/10-in-jobsite-table-saw-32-12-in-rip-capacity-and-rolling-stand ("Includes" list).
- Fine Woodworking, "Essential bandsaw blades": https://www.finewoodworking.com/project-guides/shop-machines/essential-bandsaw-blades (opening paragraph).
- Fine Woodworking, "The 3 Table Saw Blades You Need": https://www.finewoodworking.com/project-guides/shop-machines/the-3-tablesaw-blades-you-need
- Tablesaw and bandsaw commercial shares: SP1 and SP2 cards.

---

## SPARES_motor: repairable / spare motors per saw = 0.05 — ASSUMPTION (range 0-0.10)

This applies to circular, mitre, table and band saw motors (workbook ToolCapacity "repairable / spares rate").
- A search for spare or replacement-motor stocking by service centres or retailers found only parts-retailer listings (motors sold as individual replacement parts), with no quantity or rate.
- No sourced value exists, so 0.05 is kept as an assumption. The range, 0-0.10, is judgement.

**Weak point:** entirely unsourced.

### How to look up each input

Example parts listing (shows that motors are sold as spares; gives no rate): https://www.fix.com/parts/power-tool/table-saw/motors/ (returns HTTP 403 to automated requests; not verified to load in a browser).

---

## Variant B: two blade pools (for comparison with the three pools above)

Variant B keeps the same sourced total (POOL_blade_circ, 33.4M/yr) but allocates it to two physical blade classes instead of three saw types:
- **SMALL:** 7-1/4" (165-190 mm) blades, used by circular saws (skillsaw).
- **LARGE:** 10" and 12" (250-315 mm) blades, one shared pool for table saws and mitre saws.

**12" blades:** a 12" mitre blade does not fit a 10" table saw. Variant B treats LARGE as fully shared, which overstates substitutability by the share of large-class saws that are 12" mitre saws. That share is unsourced; if half of mitre saws were 12", it would be 32% of large-class saws.

**Search for a sourced small/large split.** None was found:
- HTS 8202.39.00 has only .10 diamond / .40 diamond cores / .70 other, with no diameter lines. CN 82023900 is a single line.
- Retailers and manufacturers publish no sales mix by diameter.
- Industry reports give value by blade type or material, not diameter.

The split is therefore an explicit assumption (fleet-based).

### POOL_blade_small and POOL_blade_large = 22.3M / 11.0M per year (model allocation of the 33.4M total; ASSUMPTION)

| # | Input | Value | Source |
|---|---|---|---|
| A | Carbide circular blades supplied per year (total) | 33.4M (25-72) | POOL_blade_circ card |
| B | Small-class fleet share = skillsaws / all circular-blade saws = 150.0 / 224.3 | 0.669 | IB14, IB15, IB16 cards (ASSUMPTION: blades bought in proportion to saws owned) |

**Equation:** SMALL = 33.4 × 0.669 = **22.3M**; LARGE = 33.4 × 0.331 = **11.0M** (= dropsaw 7.1 + tablesaw 4.0 in variant A).

**Cross-check (weight, not used in the number).** US Census shipping weight gives an independent handle on the mix.
- For the countries kept by the $2 rule, vessel + air shipping weight per item is 0.56 kg (2022) and 0.47 kg (2023), including packaging.
- Retail specifications (T6) give 0.22 kg for a 7-1/4" Diablo D0724X and 0.82-0.91 kg for a 10" Diablo D1060X.
- On those masses the small share is (0.86 − 0.52) / (0.86 − 0.22) ≈ 0.54 gross, or about 0.66 if packaging is 15% of shipping weight.
- This is consistent with the fleet-based 0.669 but too uncertain (packaging, T6 masses, 12" blades) to replace it.

**Weak point:** the split is unsourced, and LARGE assumes 10" and 12" blades are interchangeable.

**Model note (one line):** variant B would make `blade_dropsaw` and `blade_tablesaw` one shared component in the Tools CSV, pooled by `build_component_pools()`, as `chain` already is.

### How to look up each input

- A and B: from the cards named.
- Shipping weight: https://usatradeonline.census.gov , standard settings, Commodity 8202390070, Individual Countries → Select All. Add the measures for vessel and air shipping weight (kg) and for vessel and air value, and scale each country's items by (vessel + air value) / Customs Value (Gen).
- Retail masses (T6; read from search-result snippets, because both sites return HTTP 403 to automated requests; not verified in a browser): https://www.zoro.com/diablo-7-14-24-teeth-circular-saw-blade-d0724x/i/G6637736/ (0.49 lb) and https://www.raptorsupplies.com/pd/diablo/d1060x (1.8-2.0 lb).

### Side-by-side: variant A (three pools) and variant B (two pools)

| | Variant A: three pools | Variant B: two pools |
|---|---|---|
| Pools (M blades/yr) | skillsaw 22.3 / dropsaw 7.1 / tablesaw 4.0 | small 22.3 / large 11.0 |
| Sourced input | total 33.4M (US .70 imports, $2 rule, value share) | the same total |
| Assumed inputs | two splits: fleet shares 0.669 / 0.212 / 0.119 | one split: 0.669 / 0.331; plus large-class interchangeability |
| Physical realism | a dropsaw cannot use a tablesaw blade, even though both are 10" | matches blade sizes; 10" blades serve both saws |
| Weak point | the split between dropsaw and tablesaw is unsourced and artificial | 12" mitre blades do not fit 10" table saws, so shared use is overstated |

---

## Appendix: machine-readable queries (for scripts)

Comtrade needs no key. **Census addresses need `&key=<your key>` appended** (free key: https://api.census.gov/data/key_signup.html). Change `time=2022-12` to `2023-12`, or `period=2022` to `2023`, for the other year.

**SHARE_846722, SHARE_846591 and the blade shares** (replace cmdCode with 846722, 846591, 820239 or 820220):
- All reporters: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=846722&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- European Union: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=846722&flowCode=M&reporterCode=97&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00

**US HTS10 imports** (replace I_COMMODITY with 8467220020, 8465910047, 8465910036, 8465910078, 8465910064, 8465910068 or 8465910012):
- https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,I_COMMODITY_SDESC,GEN_QY1_YR,UNIT_QY1,GEN_VAL_YR&time=2022-12&COMM_LVL=HS10&I_COMMODITY=8467220020

**Blade imports by country** (8202390070, 8202200060). Keep only country rows: drop CTY_CODE "-" (the total row), codes starting with 0, and codes containing X (the regional groups).
- https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,CTY_CODE,CTY_NAME,GEN_QY1_YR,GEN_VAL_YR&time=2022-12&COMM_LVL=HS10&I_COMMODITY=8202390070

**Variant B shipping weight:**
- https://api.census.gov/data/timeseries/intltrade/imports/hs?get=CTY_CODE,CTY_NAME,GEN_QY1_YR,GEN_VAL_YR,VES_WGT_YR,AIR_WGT_YR,VES_VAL_YR,AIR_VAL_YR&time=2022-12&COMM_LVL=HS10&I_COMMODITY=8202390070

**EU circular and band saw imports (IB14_sales and IB17 ranges):**
- https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=EU27_2020&partner=EXT_EU27_2020&product=84672230&product=84659110&flow=1&indicators=SUPPLEMENTARY_QUANTITY&time=2022&time=2023

**China exports (not-in-the-number items)** (cmdCode 846722, 846591, 820239 or 820220):
- https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=846722&flowCode=X&reporterCode=156&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
