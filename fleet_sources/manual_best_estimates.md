# Wood chippers, chipper knives, log splitters, axes and hatchets: current best estimates (2026-09-29, revision 2)

This is the single reference for the chipper, knife, splitter and axe figures. Each card follows `CARD_STANDARD.md`. Every value on the cards was re-read at its source on 2026-09-29: trade data were re-queried from the Census and Comtrade APIs (the same data the portals show), FAOSTAT was re-downloaded, and each PDF was re-opened. The inputs are also listed in `manual_inputs.csv`.

**Revision 2 (2026-09-29), after the reproducibility check (`manual_check.md`, rule 13).** Revision 1 is saved as `manual_best_estimates_rev1_backup.md`. The changes are:
1. **IB20_equiv:** the petrol and LPG hp subtotals are corrected (796,260 / 412,427; the total is unchanged). The capacity cross-check now uses a sourced loose-to-solid factor (2.80, FAO/ITTO/UNECE 2020) and is worded on mean annual output. The paper is flagged as paywalled.
2. **IB21_sales:** the EU swap is now applied to the export-side range high (0.86M, was 0.98M). The 2023 exports are re-read as 1,262,677 (query date 2026-09-29). The KN_supply cross-check gets its missing locator (Table 5).
3. **LIFE_splitter (PM decision):** the central is now EPA NR-005d's 7.6 yr, range 5.8-12.45 yr. The claim that CARB's 107,033 is survey-calibrated is removed, and 19.5 yr becomes an upper bound. IB21 is recomputed at **4.8M** (range 3.6-10.8M).
4. **KN_per_chipper:** 6 knives per unit is stated as the midpoint of 10 disposable and 2 re-usable. A by-machine count (2.2-4.3M knives mounted) is added as a cross-check. The unverified Mihelič cross-check is dropped.
5. **Axes:** the sourced central is now the combined axes + hatchets figure (**204M**, card AXE_total). The axe:hatchet split and SP3 move to an explicit model allocation (ASSUMPTION) line.

Cards CHIP_growth, CHIP_share, KN_spares, KN_supply, AXE_hh (now AXE_total) and AXE_sales were reproduced by the critic unchanged. The revised parts of IB20_equiv, IB21_sales, LIFE_splitter, IB21, KN_per_chipper and AXE_total were re-checked by the critic on 2026-09-29 ("Re-check 2" in `manual_check.md`). Two items are left open for the PM: the knife life quoted on KN_per_chipper, and the axe allocation total (see that file).

## Current best estimates

| Quantity | Best estimate | Range | Current value (workbook / last build) | Status | Card |
|---|---|---|---|---|---|
| **Wood chippers, in 300 kW equivalent units** | **0.28M** | 0.17-0.33M | 0.13M (R CSV: 12,060) | Checked (subtotals and cross-check fixed in rev 2) | IB20_equiv |
| ...the same fleet in 204.4 kW equivalent units | 0.41M | 0.25-0.49M | 0.19M | Checked | IB20_equiv |
| US growth in chipper numbers since the NONROAD base year | 1.79 / 1.75 (petrol-LPG / diesel) | — | 1.68 / 1.63 (read off a graph) | Checked | CHIP_growth |
| US share of world wood-chip production | 0.163 | 0.135-0.190 | — | Checked | CHIP_share |
| Knives per chipper (the mounted set) | 6 per 300 kW unit (midpoint of 10 disposable and 2 re-usable) | 2-10 | 2 | Checked (re-check 2); knife-life figure open | KN_per_chipper |
| Spare knife sets owned per chipper | 1 set | 0-2 | 1 (implied by the R CSV's 2 per chipper) | Checked; manufacturer guidance, not measured | KN_spares |
| Chipper knives supplied per year, world | 5.86M knives | 5.5-6.2M | none | Checked | KN_supply |
| Log splitters sold per year, world | 0.63M | 0.62-0.86M | 0.87M | Checked (range high fixed in rev 2) | IB21_sales |
| Log splitter stock per unit sold | **7.6 yr** (EPA median life, used as a proxy) | 5.8-12.45 | 12 yr | Checked (re-check 2; central is a PM decision) | LIFE_splitter |
| **Log splitters in use** | **4.8M** | 3.6-10.8M | 8.2M (R CSV: 9.43M) | Checked (re-check 2) | IB21 |
| **Axes + hatchets in use (combined, sourced)** | **204M** | 141-278M | 440M (284 + 156) | Checked | AXE_total |
| ...model allocation: axes (IB18) / hatchets (IB19) | 131M / 72M | — | 284M / 156M | ASSUMPTION (unsourced split); allocation total open | AXE_total |
| ...model allocation: SP3, share of axes that are splitting or felling | 0.75 | 0.5-1.0 | 0.75 | ASSUMPTION; no data exist | AXE_total |
| Axes sold per year, world (cross-check only) | 13.9M | 11.5-16.2M | — | Checked | AXE_sales |

**How each figure is built, in one line each:**
- **Chippers:** US EPA engine counts by power band, grown to 2022-23 with EPA's own growth measure (landscaping businesses), scaled to the world by the US share of world wood-chip production, then converted to 300 kW machines.
- **Chipper knives:** US imports of the one tariff line that isolates chipper knives, divided by the US share of world imports of wood-working knives.
- **Log splitters:** US imports of log splitters divided by the US share of world imports of the parent code, times EPA's median engine life.
- **Axes:** rural people who cook mainly with polluting fuels, times axe-owning households per rural person in the two African surveys that publish it. This gives axes and hatchets combined; the split between them is a model allocation.

**User decisions applied:** the chipper fleet is counted in equivalent reference units, assuming output rises in proportion to power (reference = the paper's machines, mean 300 kW). Knife pools are raw counts with no life adjustment.

**Model inconsistency (flag only; the model is not changed):** the Pathways CSV runs P5 at 363.53 kg/h. The reference chippers produce 39-88 m³ of loose chips per hour (Spinelli & Magagnotti 2014, Table 2), which at roughly 0.3 t per m³ of loose chips is about 12-26 t/h, 30-70 times more.

## How to use the lookup sections

Each card ends with **How to look up each input**. Portals (all opened 2026-09-29):

| Portal | Address | Login? |
|---|---|---|
| UN Comtrade+ (Trade Data) | https://comtradeplus.un.org/TradeFlow | None to view. The links on the cards set every filter. Summing about 130 reporter rows needs **Download** (free Comtrade account) or the appendix query. |
| US Census USA Trade Online | https://usatradeonline.census.gov | "Build a report" opens without an account. |
| FAOSTAT Forestry Production and Trade | https://www.fao.org/faostat/en/#data/FO | None. |
| US Census data.census.gov (County Business Patterns) | https://data.census.gov/table/CBP2022.CB2200CBP?codeset=naics~561730&g=010XX00US | None. |
| US Census CBP 1998 and 2000 files | https://www.census.gov/programs-surveys/cbp/data/datasets.html | None. |
| USITC Harmonized Tariff Schedule | https://hts.usitc.gov/ | None. |

**Comtrade settings and the EU swap rule** are the same as in `esaw_best_estimates.md`: Goods / Annual / HS / Partners World / 2nd partner World / mode and customs TOTAL / Breakdown Classic / Aggregate by None. The **EU swap rule** applies to every world import or export total: delete the 27 EU-member rows and add the single row for reporter **European Union** (code 97), which counts only imports from outside the EU. No producing country is dropped. The EU27 members are Austria, Belgium, Bulgaria, Croatia, Cyprus, Czechia, Denmark, Estonia, Finland, France, Germany, Greece, Hungary, Ireland, Italy, Latvia, Lithuania, Luxembourg, Malta, Netherlands, Poland, Portugal, Romania, Slovakia, Slovenia, Spain and Sweden. If you filter by code, note that Comtrade codes Italy as **380**, not 381.

**Why value shares, not unit shares, on these cards.** Most reporters give HS 820140 and HS 820820 quantities in kg only, not items. For HS 846596, 59 reporters give no item count, and the UK's 2022 row is 4.03M "items" at 0.4 kg each. A value share uses every reporter with no cleaning rule (rule 11).

**USA Trade Online standard settings:** Build a report → dataset **Imports** → Commodity = the 10-digit code → Country **World Total** (or **Individual Countries → Select All**) → Time **Annually**, 2022 and 2023 → Measures **Quantity 1 (Gen)** (and **Customs Value (Gen)** where stated) → Generate.

---

## CHIP_growth: growth in US commercial chipper numbers since the NONROAD base year = 1.79 (petrol and LPG, from 1998) and 1.75 (diesel, from 2000), 2022-23 mean

*Method:* EPA's own surrogate for commercial lawn and garden engines, the count of US landscaping establishments (NAICS 561730), in 2022-23 divided by the count in each engine type's base year.

| # | Input | Value as printed | Year | Source and locator |
|---|---|---|---|---|
| A | Surrogate rule: "The number of landscaping establishments for each state, as reported in the U.S. Census Bureau County Business Patterns Database (NAICS code 561730), serve as historical growth surrogates for Commercial Lawn & Garden equipment." | as printed | 2018 | US EPA (2018), *Nonroad Engine Population Growth Estimates in MOVES2014b*, EPA-420-R-18-010, sec. 3, printed p.7 |
| B | US establishments, NAICS 561730 | 65,341 | 1998 | Census CBP 1998, US file, column `est` |
| C | US establishments, NAICS 561730 | 67,053 | 2000 | Census CBP 2000, US file, column `est` |
| D | US establishments, NAICS 561730 | 117,109 (2022); 117,969 (2023) | 2022-23 | Census CBP, table CB2200CBP / CB2300CBP, "Number of establishments", row "All establishments" |

**Equation:**
- Petrol and LPG (1998 base): 117,109 / 65,341 = 1.7923 (2022); 117,969 / 65,341 = 1.8054 (2023).
- Diesel (2000 base): 117,109 / 67,053 = 1.7465 (2022); 117,969 / 67,053 = 1.7593 (2023).

**Not in the number:** EPA used this surrogate only up to 2014 and human population after that; this card applies it straight through to 2022-23, which keeps it to one observed series.

**Cross-checks:** EPA's own index, read off Fig. 4.4 of the same report (national average), is about 1.68 at 2020 (±0.05).

**Weak point:** chippers are counted by landscaping businesses, but most chipper power is in large forestry and biomass machines (see IB20_equiv).

### How to look up each input

**A.** https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P100UXJK.pdf . Sec. 3, printed p.7 (the paragraph after Table 3.5); Fig. 4.4 is on printed p.10.

**B, C. Census CBP 1998 and 2000 national files**

https://www.census.gov/programs-surveys/cbp/data/datasets.html

Choose 1998 (and then 2000) and open the **U.S.** complete file (`cbp98us.txt`, `cbp00us.txt`). Find the row with `naics` = 561730 and read `est`: 65341 (1998) and 67053 (2000).

**D. data.census.gov**

2022: https://data.census.gov/table/CBP2022.CB2200CBP?codeset=naics~561730&g=010XX00US

2023: https://data.census.gov/table/CBP2023.CB2300CBP?codeset=naics~561730&g=010XX00US

Where to read: the first row (United States / 561730 Landscaping services / All establishments / All establishments), column **Number of establishments**: 117,109 (2022) and 117,969 (2023). Both were checked on the portal on 2026-09-29.

---

## CHIP_share: US share of world wood-chip production = 0.163 (range 0.135-0.190)

*Method:* US production of "Wood chips and particles" divided by world production (FAOSTAT), each year; 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | United States of America, Wood chips and particles, Production (m³) | 52,000,000 | 33,257,000 | FAOSTAT Forestry Production and Trade |
| B | World, Wood chips and particles, Production (m³) | 273,240,086 | 246,100,920 | same |

**Equation:** 52.000 / 273.240 = 0.1903 (2022); 33.257 / 246.101 = 0.1351 (2023); mean **0.163**.

**Why this scaling:** chips are the product the machines make, and FAOSTAT publishes it for both the US and the world in the same table. This is one sourced factor applied to every power band (rule 7).

**Cross-checks:** the US share of world industrial roundwood production is 0.1875 (2022) and 0.1698 (2023) (FAOSTAT, item Industrial roundwood: US 383,960,687 / 325,483,299 m³; world 2,048,329,346 / 1,916,665,182 m³). This is used for the IB20_equiv range.

**Weak point:** US chip production fell 36% from 2022 to 2023, so the two years give ×5.3 and ×7.4 to the world.

### How to look up each input

https://www.fao.org/faostat/en/#data/FO

Settings:
- Countries: United States of America
- Regions: World > (List)
- Elements: Production Quantity
- Items: Wood chips and particles (for the cross-check, also Industrial roundwood)
- Years: 2022, 2023

Click **Show Data** and read the **Value** column (m³).

---

## IB20_equiv: wood chippers worldwide, in 300 kW equivalent units = 0.28M (range 0.17-0.33M); 0.41M at 204.4 kW

*Method:* total kW of US commercial chippers and stump grinders (EPA NONROAD base-year counts × each band's mean power), grown to 2022-23 (CHIP_growth), divided by the US share of world chip production (CHIP_share), divided by 300 kW; 2022-23 mean.

| # | Input | Value | Year | Source |
|---|---|---|---|---|
| A | US base-year populations and mean hp by power band, SCC 22xx004066 "Chippers/Stump Grinders (com)" | table below | 1998 (petrol, LPG) / 2000 (diesel) | US EPA (2010), NR-006e, EPA-420-R-10-017, Appendix A |
| B | Growth to 2022 / 2023 | 1.7923 / 1.8054 (petrol, LPG); 1.7465 / 1.7593 (diesel) | 2022-23 | CHIP_growth card |
| C | US share of world wood-chip production | 0.1903 / 0.1351 | 2022-23 | CHIP_share card |
| D | Reference machine power = mean of 335, 335, 335, 330, 280, 185 kW = 300 kW | "Power kW 335 335 335 330 280 185" | 2013 | Spinelli & Magagnotti (2014), *Biomass and Bioenergy* 66:442-449, Table 1 |

Input A, as printed (HPavg in hp, population in units):

| SCC | Bands (HPavg: population) | Units | Σ HPavg × pop (hp) |
|---|---|---|---|
| 2265004066 4-stroke petrol | 3.5: 34; 9.791: 1,678; 15.32: 6,916; 20.05: 13,034; 35.1: 984; 60.77: 4,199; 80: 39; 119: 1,005 | 27,889 | 796,260 |
| 2267004066 LPG | 35.1: 984; 60.77: 4,199; 80: 39; 119: 1,005 | 6,227 | 412,427 |
| 2270004066 diesel | 25: 11; 37.2: 178; 47.12: 1,891; 61.07: 7,053; 84.47: 31,166; 121.3: 9,868; 241.7: 5,958; 434.4: 5,053; 702.9: 1,144; 947.8: 187; 1095: 23 | 62,532 | 8,997,921 |

**Equation:** (1 hp = 0.7457 kW)
- 2022: (1,208,686 × 1.7923 + 8,997,921 × 1.7465) × 0.7457 = 13.334M kW (US). ÷ 0.1903 = 70.07M kW (world). ÷ 300 = **233.6k**.
- 2023: (1,208,686 × 1.8054 + 8,997,921 × 1.7593) × 0.7457 = 13.432M kW. ÷ 0.1351 = 99.40M kW. ÷ 300 = **331.3k**.
- Mean = **282k (0.28M)**. At the workbook's 204.4 kW: 282.4k × 300 / 204.4 = **0.41M**.

**Cleaning rule:** none. The LPG rows repeat the petrol rows band for band (984 / 4,199 / 39 / 1,005) and may be a copied allocation, but they are printed by EPA, so they stay in (they are 4.1% of US kW).

**Not in the number:**
- **Grinders and stump grinders.** The SCC is "Chippers/Stump Grinders", and EPA's Appendix B code is "26 Chippers/ Grinders". The diesel bands of 300 hp and more (HPavg 434-1,095 hp) are mostly horizontal and tub grinders, which make hog fuel, not chunks. They carry 31% of US kW. Stump grinders sit mainly in the 25-100 hp bands. No source separates them; rough size −30% to −50%.
- **Residential chippers** (no EPA population rows): about +2% of kW.
- **Tractor-PTO chippers** (not an engine in NONROAD) and stationary mill chippers: + a few % each, no census.

**Range:**
- **Low 0.17M:** scaling by the US share of world industrial roundwood instead (CHIP_share cross-check: 237.1k / 263.7k, mean 250.4k), with the ≥300 hp diesel bands removed (× 0.687).
- **High 0.33M:** the 2023 single-year value.
- At 204.4 kW: 0.25-0.49M.

**Cross-checks:**
- US alone: 44.4k (2022) and 44.8k (2023) 300 kW equivalents; about 97k engines at base year.
- **Capacity:**
  - The six reference machines averaged 62,570 m³ of loose chips a year (Table 2, mean of the "Output" row).
  - World chip production averaged 259.67M m³ solid (2022-23, FAOSTAT).
  - FAO/ITTO/UNECE (2020) gives a median of 2.80 m³ of loose chips per m³ of solid wood.
  - So 259.67M × 2.80 / 62,570 = 11.6k reference machines, each at the paper's mean annual output, would make every chip FAO records.
  - The stock of 0.28M is about 24 times that. This is consistent with the stock counting idle, low-use and grinder engines, and with most FAO chips coming from stationary mill chippers.

**Weak point:** the grinder and stump-grinder share inside EPA's chipper code, which no source separates. After that, the one-factor US-to-world scaling: most FAO chips come from stationary mill chippers outside NONROAD, so the US share of chip *production* need not equal its share of *mobile* chipper power. FAOSTAT's 2024 US value (31.8M m³) confirms the lower 2023 level.

### How to look up each input

**A. US EPA (2010), *Nonroad Engine Population Estimates*, NR-006e (PDF)**

https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081T6.pdf

Where to read: Appendix A, "Base Year U.S. Population Estimates in Final NONROAD2008a".
- SCC 2265004066 and 2267004066 are on printed pp.A7-A8.
- SCC 2270004066 is on printed pp.A19-A20.
- Columns are **HPavg** and **Population**. The HPmax column is misprinted in the LPG rows, so use HPavg.
- The SCC-to-code 26 "Chippers/ Grinders" mapping is in Appendix B.

**B, C.** From the CHIP_growth and CHIP_share cards.

**D. Spinelli, R. & Magagnotti, N. (2014), "Determining long-term chipper usage, productivity and fuel consumption", *Biomass and Bioenergy* 66:442-449**

https://doi.org/10.1016/j.biombioe.2014.04.016

This link opens a paywalled page, and no open copy was found. The table rows used are therefore quoted in full on the cards and in `manual_inputs.csv`.

Where to read:
- Table 1, row "Power kW", printed p.444.
- Capacity cross-check and P5 flag: Table 2, rows "Output m³ y⁻¹" (107,381 / 121,460 / 28,249 / 43,173 / 56,815 / 18,345) and "Productivity m³ h⁻¹" (88 / 62 / 63 / 51 / 39 / 49), printed p.445.

**Capacity cross-check factor. FAO, ITTO and United Nations (2020), *Forest product conversion factors*, Rome (PDF)**

https://www.fao.org/3/ca7952en/ca7952en.pdf

Where to read: chapter 3 "Wood particles", printed p.17 (PDF p.29): "the median volume of wood particles per cubic metre of solid wood is 2.80 m3 for chips". The by-country table on printed p.19 (PDF p.31), WOOD CHIPS row "m3 loose to solid m3", runs from 2.33 to 3.76 across reporters; the European table on the same page prints no chip value for this row.

---

## KN_per_chipper: knives mounted on a chipper = 6 per 300 kW equivalent unit (range 2-10) — carried / in use

*Method:* the mean number of knives in the mounted set of the six reference machines.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Knives per machine, units 1-6 | "Knives n° 10 10 10 2 2 2"; "Knives Type Disposable Re-usable" | 2013 | Spinelli & Magagnotti (2014), Table 1 |
| B | Small PTO chippers (portable class): CX350 / CX550 / CX951 | "(2) 2.5 x 3.25 x 5/16 in." / "(4) 2.5 x 3.25 x 5/16 in." / "(2) 4.5 x 9 x 5/8 in." | 2012 | Pequea, *Operator's Manual Wood Chipper Model CX951*, Specifications |

**Equation:** (10 + 10 + 10 + 2 + 2 + 2) / 6 = **6 knives per set**. One set is mounted per machine.

**What the 6 is:** the midpoint of two designs. Units 1-3 (one make and model, independent engine) ran ten short disposable knives; units 4-6 (one make, tractor-driven) ran two full-length re-usable knives. The paper says the drum and knife type are "not inherent characteristics" of the machine types, and 6 is the mean only because it sampled three of each.

**Why count per equivalent unit:** the model counts chippers as 300 kW equivalent units (IB20_equiv) and uses a knife life derived from the same paper's machines (workbook Lifetimes L33: 100.6 h; the R input CSV carries 117.19 h, which `woodchipper_knife_life_sources.md` flags as having no recorded provenance — reconcile in the knife-life work, not here). Knives per reference machine is therefore the consistent basis: knives × life then describes the reference machines' cutting capacity.

**Range:** 2 (re-usable full-length knives; also small PTO chippers) to 10 (disposable mini-knives).

**Cross-checks:**
- **Counted by machine instead:**
  - US commercial chipper engines grown to 2022-23 (IB20_equiv input A × CHIP_growth): 34,116 × 1.7923 + 62,532 × 1.7465 = 170.4k (2022); 34,116 × 1.8054 + 62,532 × 1.7593 = 171.6k (2023).
  - Divided by the US chip share (CHIP_share, 0.1903 / 0.1351): 0.90M and 1.27M machines, mean 1.08M.
  - At 2-4 knives per machine (the Pequea rows), that is **2.2-4.3M knives mounted**, against 0.28M × 6 = **1.7M** on the equivalent-unit basis.
  - The by-machine count is higher because most real chippers are small two- to four-knife machines, each worth only a fraction of a 300 kW unit. Their knives cut far less wood per hour, so the model's capacity is carried by the per-equivalent-unit count.

**Weak point:** 6 is a two-design midpoint, not a fleet census; the answer moves between 2 and 10 with the knife design assumed.

### How to look up each input

**A.** https://doi.org/10.1016/j.biombioe.2014.04.016 . Table 1, rows "Knives n°" and "Knives Type", printed p.444. Drum and knife text: sec. 2, printed pp.443-444.

**B.** https://www.pequea.com/wp-content/uploads/2019/05/CX951-Ops-Manual.pdf . "Specifications", printed p.2 (PDF p.4), row "Knives".

---

## KN_spares: spare knife sets owned per chipper = 1 set (range 0-2) — owned, not mounted; manufacturer guidance

*Method:* manufacturers' recommendation to owners. It measures what owners are advised to **own**; no survey of what they actually hold was found.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Bandit Industries (maker of drum and disc chippers) | "At least one set of spare knives are recommended to be on hand to avoid downtime for knife sharpening." | accessed 2026 | Bandit Industries, Parts page |
| B | Pequea (PTO chippers) | "It is good to keep an extra set of knives on hand to use while the other set is being sharpened." | 2012 | Pequea CX951 Operator's Manual, "Maintenance & Service: Knives", printed p.13 |

**Equation:** spares = **1 set** per chipper = 6 knives per 300 kW equivalent unit (KN_per_chipper). With the set on the machine, that is 12 knives per unit in the owner pool.

**Not in the number:** dealer and distributor stock. It is a supply-chain term, sized from KN_supply if the pool equation uses months of supply.

**Range:** 0 (owners who buy knives only as needed) to 2 sets (Bandit's "at least one").

**Cross-checks:** the reference contractors changed knife sets 52-265 times a year (Table 2, "Knives changes"). For re-usable knives a change means swapping in a sharpened set, so at least one spare set is in rotation. That is consistent with A and B.

**Weak point:** this is advice on what to own, not a measured holding.

### How to look up each input

**A.** https://banditchippers.com/parts/ . Knife paragraph on the page (quoted text).

**B.** https://www.pequea.com/wp-content/uploads/2019/05/CX951-Ops-Manual.pdf . Printed p.13 (PDF p.15), "Knives".

---

## KN_supply: chipper knives supplied per year, world = 5.86M knives (range 5.5-6.2M)

*Method:* US imports of the tariff line that isolates chipper knives divided by the US share of world imports of HS 820820 (knives for wood-working machines) by value; 2022-23 mean. Raw count (user decision).

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US imports, HTS 8208.20.00.60 "KNVS A CTNG BLDS FOR WOODCHIPPERS OV 15.2CM L" (No.) | 1,643,942 | 1,501,318 | USA Trade Online |
| B | US import value, HS 820820 (US$) | 67,213,987 | 63,496,612 | UN Comtrade, reporter USA |
| C | World import value, HS 820820, after the EU swap (US$) | 220,789,522 + 34,185,454.651 = 254,974,977 | 199,984,598 + 31,893,557.825 = 231,878,156 | UN Comtrade, all reporters + European Union |

**Equation:**
- US share = 67,213,987 / 254,974,977 = 0.2636 (2022); 63,496,612 / 231,878,156 = 0.2738 (2023).
- World = 1,643,942 / 0.2636 = 6.236M (2022); 1,501,318 / 0.2738 = 5.483M (2023).
- Mean = **5.86M knives/yr**.

**Line choice:** 8208.20.00.60 is the only national line found that isolates chipper knives. The other 8208.20 lines are .30 (veneer knives over 73.7 cm) and .90 ("other"). The largest suppliers in 2022 were Sweden (764,538), Austria (294,859), Vietnam (184,320), China (163,596) and Switzerland (119,401).

**Not in the number:**
- Chipper knives 15.2 cm long or shorter, which fall in .90 "other" (6.19M US units in 2022, mixed with planer and moulder knives). Small portable-chipper knives (Pequea's 2.5 × 3.25 in.) are in this group.
- Knives made and sold inside China, the EU and the US, which are not imports.
- The line also counts mill (stationary) chipper knives, which are not for mobile machines.

**Range:** the single-year values, 5.48M (2023) and 6.24M (2022).

**Cross-checks:**
- 5.86M knives ÷ 0.28M equivalent units ≈ 21 knives per unit per year. That is near the rate of the paper's re-usable-knife machines. A set of 2 re-usable knives is retired after 18 edge lives (Table 5, "Sharpenings n° 17.0", plus the new edge), so 143 / 265 / 52 changes give 16 / 29 / 6 knives/yr. It is far below the disposable machines (97 and 80 changes × 10 = 970 and 800 knives/yr).
- US share of HS 820820 (0.26-0.27) is close to its share of HS 846596 (0.28-0.39).

**Weak point:** the US value share covers all wood-working machine knives, not chipper knives alone.

### How to look up each input

**A.** https://usatradeonline.census.gov , standard settings, Commodity 8208200060, World Total, Quantity 1 (Gen). For the supplier list, use Individual Countries → Select All. Line text: https://hts.usitc.gov/search?query=8208.20.00

**Cross-check inputs:** https://doi.org/10.1016/j.biombioe.2014.04.016 (paywalled; values quoted on the card).
- Table 2, row "Knives changes", printed p.445: 97 / 80 / – / 143 / 265 / 52.
- Table 5 "Estimating knife management cost", row "Sharpenings n°", printed p.447: 17.0 (re-usable), 0.0 (disposable).

**B, C. HS 820820 imports (UN Comtrade+)**

All reporters, 2022 (change the period for 2023):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820820&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

European Union, 2022:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820820&Partners=0&Reporters=97&period=2022&AggregateBy=none&BreakdownMode=classic

Where to read: **Trade Value (US$)**.
- **B:** the USA row.
- **C:** delete the 27 EU members, sum the remaining rows (131 in each year), and add the European Union row.

---

## IB21_sales: log splitters sold worldwide per year = 0.63M (range 0.62-0.86M)

*Method:* US log-splitter imports divided by the US share of world HS 846596 imports by value (EU swap); 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US imports, HTS 8465.96.00.15 "LOG SPLITTERS,WOODWORKING" (No.) | 239,813 | 180,763 | USA Trade Online |
| B | US import value, HS 846596 (US$) | 192,251,444 | 110,503,313 | UN Comtrade, reporter USA |
| C | World import value, HS 846596, after the EU swap (US$) | 392,265,283 + 106,833,596.863 = 499,098,880 | 278,789,424 + 115,276,273.987 = 394,065,698 | UN Comtrade, all reporters (124 / 125 non-EU rows) + European Union |

**Equation:**
- US share = 192,251,444 / 499,098,880 = 0.3852 (2022); 110,503,313 / 394,065,698 = 0.2804 (2023).
- World = 239,813 / 0.3852 = 622.6k (2022); 180,763 / 0.2804 = 644.6k (2023).
- Mean = **633.6k/yr**.

**Line choice:** HS 846596 also holds chippers (.25), hogs (.30) and other splitting and slicing machines (.40, .51). A takes log splitters only; the share is taken on the whole code (the same share is assumed for log splitters).

**Not in the number:**
- Splitters sold in the country that made them. China exported 0.96M (2022) and 1.05M (2023) HS 846596 units. EU production (PRODCOM 28491275) is suppressed for EU27.
- A rough size, using the power-tool ratio from the saw cards (15/85, LeadLeo), is +0.17M/yr for China.

**Range:**
- **Low 0.62M:** the 2022 value.
- **High 0.86M:** the export side, with the same EU swap.
  - World exports of HS 846596 = non-EU reporters (987,265 items in 2022; 1,065,769 in 2023) + EU reporter 97 (33,870; 21,317) = 1,021,135 and 1,087,086 items.
  - Multiply by the log-splitter share of US HS 846596 units (239,813 / 312,779 = 0.767; 180,763 / 207,646 = 0.871).
  - This gives 0.783M (2022) and 0.946M (2023), mean **0.86M**.
  - Queried 2026-09-29. Gross 2023 exports now read 1,262,677, not revision 1's 1,269,329, probably a data revision.

**Cross-checks:** the unit share in 2023, the one year without the UK misreport (205,870 / 791,038 = 0.260), gives 180,763 / 0.260 = 0.695M.

**Weak point:** the import side (0.63M) sits 27% below the export side (0.86M). Much of the gap is reporters that give value but no count.

### How to look up each input

**A.** https://usatradeonline.census.gov , standard settings, Commodity 8465960015. Read Quantity 1 (Gen). For the range, also read 8465960025, 8465960030, 8465960040 and 8465960051.

**B, C. HS 846596 imports (UN Comtrade+)**

All reporters, 2022 (change the period for 2023):
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846596&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic

European Union, 2022:
https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=846596&Partners=0&Reporters=97&period=2022&AggregateBy=none&BreakdownMode=classic

Where to read: **Trade Value (US$)**.
- **B:** the USA row.
- **C:** delete the 27 EU members, sum the rest, and add the EU row (106,833,596.863 in 2022).

Range high: the same links with **Trade flows: Exports** (Flows=X in the link).
- About 72-80 reporter rows need summing, so use **Download** or the appendix query.
- Delete the 27 EU members and sum **Qty** over the remaining rows (55 in 2022, 48 in 2023).
- Then add the European Union row's Qty (33,870 in 2022; 21,317 in 2023).

---

## LIFE_splitter: log splitters in use per unit sold = 7.6 yr (range 5.8-12.45) — EPA median life used as a proxy (PM decision, revision 2)

*Method:* EPA NONROAD median life for a 6-16 hp 4-stroke wood splitter: hours of life at full load ÷ (hours of use per year × load factor).

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Expected engine life, 4-stroke gasoline, HP 2 (6-16 hp) | "400" (hours at full load) | 2010 | US EPA (2010), NR-005d, EPA-420-R-10-016, Table 1 |
| B | SCC 2265004060 "4-Stroke Wood Splitters (Residential)": load factor, activity | "0.69 76" (fraction of power; hours/year) | 2010 | same, Appendix A |
| C | Median-life formula | Median Lifetime (years) = Median Life (hrs) ÷ [Activity (hrs/yr) × Load Factor] (printed as a fraction) | 2010 | same, printed p.2 |
| D | CARB survival curves, lawn mower (Table C1, residential, post-recession column) | table as printed, ages 1-40 | 2020 | CARB (2020), *SORE2020 Technical Documentation*, Appendix C (range high only) |

**Equation:** 400 / (76 × 0.69) = **7.63 yr**.

**What this measures:** a median scrappage age, used here as a proxy for stock per unit sold. They are not the same quantity; they agree only when sales are steady and the survival curve is roughly symmetric.

**Why EPA for the centre:** EPA's life is a documented national value, on the formula NONROAD itself uses. CARB publishes no survival curve for splitters, so the chainsaw method (IB09) cannot be applied.

**Not in the number (upper bound):**
- CARB's California ratio is 107,033 petrol splitters in use (Table 7) ÷ 5,480 petrol sales (Table 9, "approximate estimates") = 19.5 yr.
- This is an upper bound, not a central. The 107,033 is carried forward from CARB's earlier surveys (132,337 in 2001, Table A3; 129,093 in 2012, Table A4). CARB's own weighted 2018 survey shows only 11,025 petrol splitters (Table A5). The stock is falling while sales are flat, and stock ÷ current sales then overstates stock per unit sold.
- On total sales (5,480 + 2,000 electric) the ratio is 14.3 yr.

**Range:**
- **5.8-10.1 yr (cross-check span):** CARB's own gas stock ÷ gas sales (Tables 7 and 9) for the eight products that have an Appendix C curve (lawn mower, chainsaw, trimmer, leaf blower, generator, pressure washer, pumps, air compressor). They run from 5.81 (leaf blower: 1,446,774 / 249,000) to 10.07 (lawn mower: 3,665,918 / 364,000).
- **High 12.45 yr:** input D, the stock-per-unit-sold of CARB's lawn-mower residential curve. Lawn mowers are the closest engine class (CARB Table 14 average hp: splitter 4.08 / 7.31, mower 3.84 / 5.42). Using the IB09 method, Σ cum(0..40) / peak = 17.949 / 1.442 = 12.45.
- The ends are not averaged into the centre (rule 7).
- The central 7.6 sits inside the 5.8-10.1 span.

**Weak point:** the splitter's own use per year (76 h in EPA) is not surveyed. At 38 h/yr the EPA life would double.

### How to look up each input

**A, B, C. US EPA (2010), *Median Life, Annual Activity, and Load Factor Values for Nonroad Engine Emissions Modeling*, NR-005d (PDF)**

https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081RV.pdf

Where to read:
- A: Table 1 "Expected Engine Life in Hours at Full Load", printed p.3, row 4-stroke Gasoline, column HP 2 (6-16 hp per Table 2): 400.
- B: Appendix A, printed p.A3 (PDF p.25), row 2265004060. Text extraction can shift this table by one row; read the PDF page.
- C: printed p.2.

**D and the Not-in-the-number inputs. CARB (2020), *SORE2020 Technical Documentation* (PDF)**

https://ww2.arb.ca.gov/sites/default/files/2020-09/SORE2020_Technical_Documentation_2020_09_09_Final_Cleaned_ADA.pdf

Where to read:
- D: Table C1 "Lawn Mower Survival Rates", printed pp.70-71 (PDF pp.73-74), post-recession Residential column. Multiply the rates cumulatively from age 1 (cum(0) = 1), sum ages 0-40, and divide by the peak (1.442).
- Table 7, printed p.16: row "Wood Splitters" 107,033.
- Table 9, printed p.21: row "Wood Splitter" 5,480 / 2,000.
- Tables A3 (2001, 132,337), A4 (2012, 129,093) and A5 (2018 weighted, 11,025): row "Wood Splitters", printed pp.63-64 (PDF pp.66-67).
- Table 14 average horsepower: printed p.27 (PDF p.30).

---

## IB21: log splitters in use = 4.8M (range 3.6-10.8M)

*Method:* steady-state stock = sales per year × stock per unit sold.

| # | Input | Value | Source |
|---|---|---|---|
| A | Sales per year | 0.6336M (0.62-0.86) | IB21_sales card |
| B | Stock per unit sold | 7.63 yr (5.81-12.45) | LIFE_splitter card |

**Equation:** 0.6336 × 7.63 = **4.83M**.

**Range:** an envelope, each input at its own range end.
- Low: 0.6226 (2022 sales) × 5.81 = 3.6M.
- High: 0.8646 (export-side sales) × 12.45 = 10.8M.

**Not in the number:**
- Splitters sold at home by their makers (China, EU; see IB21_sales): about +0.17M/yr × 7.6 = +1.3M.
- At CARB's California stock ÷ sales (19.5 yr, an upper bound; LIFE_splitter), the stock would be 12.4M.
- Manual (lever and foot) splitters may enter under the same US line.

**Cross-checks:** US stock alone = mean US imports 0.210M × 7.63 = 1.6M.

**Weak point:** the life. Across the range (5.8-12.45 yr) the result moves by 2.1×.

### How to look up each input

Both inputs come from the IB21_sales and LIFE_splitter cards.

---

## AXE_total: axes and hatchets in use, combined = 204M (range 141-278M)

*Method:* rural people who cook mainly with polluting fuels (Stoner et al.) × axe-owning households per rural person, averaged over the two LSMS surveys that publish axe ownership (Malawi IHS3, Ethiopia ESS). One tool per owning household.

| # | Input | Value as printed | Year | Source |
|---|---|---|---|---|
| A | Rural population mainly using polluting fuels | "2.1 billion [1.8–2.4] in 2020" | 2020 | Stoner et al. (2021), *Nature Communications* 12:5793, p.3 |
| B1 | Malawi, rural households owning an axe | "Rural ... 53.2" (column Axe) | 2010/11 | NSO Malawi (2012), IHS3 Household Socio-economic Characteristics Report, Table 7.7 |
| B2 | Malawi, mean rural household size | "Rural 4.6" | 2010/11 | same, Table 2.2 |
| C1 | Ethiopia, rural households owning an axe | "Axe (Gejera) 33.5 40.7 30.0 9.2" (country / rural / small town / large town) | 2015/16 | CSA and World Bank (2017), *Ethiopia Socioeconomic Survey 2015/16 Report*, Table 3.4 |
| C2 | Ethiopia, mean rural household size | "Average household size is higher in rural areas (5.2 persons per household)" | 2015/16 | same, sec. 2.1.1 |

**Equation:**
- Axe-owning households per rural person: Malawi 0.532 / 4.6 = 0.1157; Ethiopia 0.407 / 5.2 = 0.0783; mean 0.0970.
- × 2.1bn = **203.6M axes and hatchets combined**.

**Years:** the surveys are the latest rounds with a published axe tabulation (rule 5 cannot be met). Neither survey has a separate hatchet item, so this counts households with at least one axe or hatchet. It is the sourced central (rule 4).

**Model allocation (ASSUMPTION; not sourced).** The model needs separate rows, so the combined 203.6M is split as follows.
- **Axes vs hatchets:** the workbook ratio 1,142 : 628. Axes (IB18) = 203.6 × 1142/1770 = **131.4M**; hatchets (IB19) = 203.6 × 628/1770 = **72.2M**.
- **SP3 = 0.75** (share of axes that are splitting or felling axes; range 0.5-1.0). Splitting + felling axes = 131.4 × 0.75 = 98.5M. The workbook's pattern (current 428.3M per row = 1,142 × 0.75 / 2) gives **49.3M** each for the axe_splitting, axe_felling and axe_and_hatchet rows, and 72.2M for hatchet. **These rows are not additive:** axe_and_hatchet is the same physical stock as axe_felling (workbook InstalledBase note on row H47; the technique uses a felling axe already counted), so the four rows sum to 220M while the distinct stock is 203.6M (98.5M splitting + felling, 32.9M other axes, 72.2M hatchets).
- Neither split has a source: no survey, trade line (US HTS 8201.40.60.10 is "axes and adzes" together) or manufacturer figure separates axes by type, or axes from hatchets.
- The model pools the `handle` component across all four rows and axes are non-binding (handle life 9,999 h), so the split does not move results.

**Not in the number:**
- Tools beyond the first per household (the report tables give ownership only): at 1.5 per household, +102M.
- Urban polluting-fuel users (0.7bn, mostly charcoal) and high-income wood-heating households: roughly +20-60M households.
- Rural households outside Africa: the rates may not transfer; direction unknown.

**Range:** low 1.8bn × 0.0783 = 141M; high 2.4bn × 0.1157 = 278M.

**Cross-checks:** AXE_sales (13.9M/yr) implies 204 / 13.9 = 14.7 years of stock per axe sold, a plausible life for a hand tool.

**Weak point:** two African ownership rates applied to rural Asia (most of the 2.1bn).

### How to look up each input

**A.** https://www.nature.com/articles/s41467-021-26036-x . Results, "Progress towards universal clean fuel use", p.3 (PDF p.3), second column.

**B1, B2.** https://www.resakss.org/sites/default/files/Malawi%20NSO%202012%20Integrated%20Household%20Survey%202010%20-%202011%20-%20Household.pdf
- B1: Table 7.7 "Proportion of agricultural tools and equipment by background characteristics", printed p.110 (PDF p.127), row Rural, column Axe.
- B2: Table 2.2, printed p.13 (PDF p.30), row Rural.

**C1, C2.** https://documents1.worldbank.org/curated/en/344201591693425413/pdf/2015-2016.pdf
- C1: Table 3.4 "Household Assets", printed p.25 (PDF p.38), row "Axe (Gejera)", column Rural. Read the PDF page itself: text extraction can shift this table by one row onto "Pick axe (Geso)" (38.7 / 47.8).
- C2: sec. 2.1.1, PDF p.20.

---

## AXE_sales: axes and adzes sold worldwide per year = 13.9M (range 11.5-16.2M) — cross-check only

*Method:* US imports of axes and adzes divided by the US share of world HS 820140 imports by value (EU swap); 2022-23 mean.

| # | Input | 2022 | 2023 | Source |
|---|---|---|---|---|
| A | US imports, HTS 8201.40.60.10 "AXES AND ADZES, AND PARTS THEROF, OF BASE METAL" (No.) | 5,144,398 | 2,964,747 | USA Trade Online |
| B | US import value, HS 820140 (US$) | 68,436,957 | 43,541,584 | UN Comtrade, reporter USA |
| C | World import value, HS 820140, after the EU swap (US$) | 177,854,431 + 37,091,602.449 = 214,946,034 | 140,577,535 + 28,963,385.697 = 169,540,921 | UN Comtrade, all reporters + EU |

**Equation:** share 0.3184 / 0.2568; world 16.16M (2022) and 11.54M (2023); mean **13.9M/yr**.

**Why not used for the stock:** stock = sales × life, and no axe life is published.

**Not in the number:** axes made and sold at home (China, India, local smiths). The share is on all of HS 820140, which includes machetes (US 8201.40.30: 2,325,303 / 2,158,687) and bill hooks (8201.40.60.80: 3,516,011 / 2,078,217).

**Weak point:** the US mix is axe-heavy, while world trade is machete-heavy, so the share may not transfer.

### How to look up each input

**A.** https://usatradeonline.census.gov , standard settings, Commodity 8201406010 (and 8201403000, 8201406080 for the Not-in-the-number figures).

**B, C.** https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820140&Partners=0&Reporters=all&period=2022&AggregateBy=none&BreakdownMode=classic and https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=820140&Partners=0&Reporters=97&period=2022&AggregateBy=none&BreakdownMode=classic (change the period for 2023). Read **Trade Value (US$)**; for C, apply the EU swap.

---

## Appendix: machine-readable queries (for scripts)

Census addresses need `&key=<your key>` appended (free key: https://api.census.gov/data/key_signup.html). Change `2022` to `2023` for the other year.

**US HTS10 imports** (8465960015, 8465960025, 8465960030, 8465960040, 8465960051, 8208200060, 8201406010, 8201403000, 8201406080):
- https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,I_COMMODITY_SDESC,GEN_QY1_YR,UNIT_QY1,GEN_VAL_YR&time=2022-12&COMM_LVL=HS10&I_COMMODITY=8465960015
- All lines of a heading: `&I_COMMODITY=820820*`
- By country: https://api.census.gov/data/timeseries/intltrade/imports/hs?get=CTY_CODE,CTY_NAME,GEN_QY1_YR,GEN_VAL_YR&time=2022-12&COMM_LVL=HS10&I_COMMODITY=8208200060

**Comtrade world imports** (cmdCode 846596, 820820, 820140):
- All reporters: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=846596&flowCode=M&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- EU: https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2022&cmdCode=846596&flowCode=M&reporterCode=97&partnerCode=0&partner2Code=0&motCode=0&customsCode=C00
- Exports (IB21_sales range): replace `flowCode=M` with `flowCode=X`.

**County Business Patterns** (CHIP_growth):
- https://api.census.gov/data/1998/cbp?get=ESTAB&for=us:*&NAICS1997=561730
- https://api.census.gov/data/2000/cbp?get=ESTAB&for=us:*&NAICS1997=561730
- https://api.census.gov/data/2022/cbp?get=ESTAB&for=us:*&NAICS2017=561730 (and 2023)

**FAOSTAT bulk** (CHIP_share): https://bulks-faostat.fao.org/production/Forestry_E_All_Data_(Normalized).zip — rows Area "United States of America" / "World", Item "Wood chips and particles" (1619) or "Industrial roundwood" (1865), Element "Production", Years 2022-2023.

**EU PRODCOM splitting machines (returns an empty, suppressed set):** https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-059358?format=JSON&freq=A&reporter=EU27_2020&product=28491275&indicators=PRODQNT&time=2022&time=2023
