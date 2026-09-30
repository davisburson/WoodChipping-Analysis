"""Build the minimal set of data points that feed each final estimate.

Inputs : all_datapoints_linked.csv, build_update.py (final values/derivations), evidence/critique .md files.
Outputs: final_inputs_map.csv, final_datapoints.csv (flags are written separately to final_inputs_flags.md).
"""
import csv, os
HERE = os.path.dirname(os.path.abspath(__file__))

with open(os.path.join(HERE, "all_datapoints_linked.csv"), encoding="utf-8") as f:
    rdr = csv.DictReader(f)
    COLS = rdr.fieldnames
    DP = {r["dp_id"]: r for r in rdr}

CARB = "https://ww2.arb.ca.gov/sites/default/files/2020-09/SORE2020_Technical_Documentation_2020_09_09_Final_Cleaned_ADA.pdf"
NR005 = "https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081RV.pdf"
CT = "https://comtradeapi.un.org/public/v1/preview/C/A/HS"
TL = "https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS"
PRC = "https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-059358?format=JSON&freq=A&reporter=EU27_2020&indicators=PRODQNT&product="
CMX = "https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=EU27_2020&partner=EXT_EU27_2020&product=84672210&indicators=SUPPLEMENTARY_QUANTITY"

def NS(text):
    return "NO SOURCE - assumption: " + text

# ------------------------------------------------------------------ new rows (DP339+)
# fields: target, quantity, value, unit, geography, year, tier, source_type, citation, url, locator, verified,
#         derivation, value_model_unit, model_unit, notes, derived_from
NEW = [
 ("IB09", "CARB Table C2 professional (commercial/vendor mean) steady-state stock per unit shipped", "5.7", "years", "California", "2020", "T1",
  "derived from regulatory model", "CARB (2020) SORE2020 Technical Documentation, Appendix C Table C2", CARB,
  "Table C2 'Chainsaw Survival Rates' (doc p.70-71; PDF p.74-75)", "read_primary (via DP058 derivation)",
  "commercial (1+26.49)/4.355 = 6.3; vendor (1+16.96)/3.5 = 5.1; professional = mean(6.3, 5.1) = 5.7", "5.7", "years",
  "The 5.7 used in IB09 = (1-p) x 11.9 + p x 5.7 had no row of its own; components appear only in DP058/DP315 derivation text.", ""),
 ("IB09", "CARB Table C2 electric chainsaw steady-state stock per unit shipped", "8.5", "years", "California", "2020", "T1",
  "derived from regulatory model", "CARB (2020) SORE2020 Technical Documentation, Appendix C Table C2", CARB,
  "Table C2 (doc p.70-71; PDF p.74-75)", "read_primary (via DP058 derivation)",
  "(1 + 22.69) / 2.782 = 8.5", "8.5", "years",
  "Electric life 8.5 appears only inside DP058/DP315/DP316 text; given its own row. Independent of pro share.", ""),
 ("NEW_pro_share", "Upward adjustment of mean converted pro-share proxies (0.22 -> 0.25) for non-US forestry/farm use", "0.25", "pro share of sales", "World", "2026", "C-assumption",
  "analyst judgement", "Round-3 critic (round3_critique_chipper_mix.md, section b)",
  NS("pro share of petrol chainsaw sales set to 0.25 rather than the 0.22 mean of converted proxies; judgement (equals the only T1 sales-share figure, DP030)"),
  "round3_critique_chipper_mix.md (b) 'Is p = 0.30 justified?'", "n/a", "mean of converted proxies 0.22 -> 0.25", "0.25", "fraction",
  "The rounding-up step is judgement.", "ASSUMPTION: upward shift for non-US forestry/farm use"),
 ("IB06", "US-made petrol chainsaws sold in the US", "0.4", "million units/yr", "USA", "2019-2022", "C-assumption", "analyst judgement", "chainsaw_evidence.md Round 2",
  NS("US domestic production sold domestically ~0.4M/yr (STIHL Virginia Beach output unpublished); bracketed by CARB-scaled US sales 1.66M (DP007) minus US imports 1.23M (DP052)"),
  "chainsaw_evidence.md s.1 and Round 2; final_critique_chainsaw.md F4", "n/a", "", "0.4", "million units/yr",
  "Final critic: 'The 0.4M domestic term is still unsourced.'", "ASSUMPTION"),
 ("IB06", "Other untraded domestic petrol chainsaw sales (Brazil, Japan, other producers)", "0.3", "million units/yr", "World", "2021-2023", "C-assumption", "analyst judgement", "chainsaw_evidence.md Round 2",
  NS("other untraded domestic petrol chainsaw sales ~0.3M/yr"), "chainsaw_evidence.md Round 2", "n/a", "", "0.3", "million units/yr", "", "ASSUMPTION"),
 ("IB07", "EU27 apparent consumption of electric chainsaws (PROD + extra-EU IMP - extra-EU EXP), 2023-24 mean", "4.1", "million units/yr", "EU27", "2023-2024", "T1-derived",
  "official statistics (derived)", "Eurostat PRODCOM DS-059358 prccode 28241123; Eurostat Comext DS-045409 CN 84672210",
  PRC + "28241123 ; " + CMX + "&flow=1&time=2023 ; " + CMX + "&flow=1&time=2024 ; " + CMX + "&flow=2&time=2023 ; " + CMX + "&flow=2&time=2024",
  "DP041 derivation (apparent consumption series); DP014 locator (imports); DP016 derivation (net imports 2024 4.09)", "read_primary (via DP041/DP014)",
  "2023: 0.589 + 3.13 = 3.72; 2024: 0.405 + 4.09 = 4.49; mean = 4.1", "4.1", "million units/yr (EU only)",
  "EU component of IB07 = 10 (final critic F3: EU ~4.1 + US 3.75 + RoW 2).", "DP041 DP014"),
 ("IB07", "Rest-of-world electric chainsaw sales (UK, Japan, Canada, Australia, China etc.)", "2", "million units/yr", "RoW", "2023", "C-assumption", "analyst judgement", "chainsaw_evidence.md s.2",
  NS("rest-of-world electric chainsaw sales ~2M/yr"), "chainsaw_evidence.md s.2 and Round 2", "n/a", "", "2", "million units/yr", "", "ASSUMPTION"),
 ("IB08", "Cordless:corded electric OPE unit price ratio", "2.75", "ratio", "World", "2020-2021", "C-assumption", "analyst judgement",
  "chainsaw_evidence.md Round 2 (Greenworks battery chainsaw ex-factory RMB 636-764 vs EU electric chainsaw import unit values EUR 31-48)",
  NS("cordless:corded unit price ratio 2.5-3x (central 2.75) used to convert Frost & Sullivan value share 0.77 to unit share 0.55"),
  "chainsaw_evidence.md Round 2 'What this implies'; final_critique_chainsaw.md F1", "n/a",
  "(0.77/2.75)/((0.77/2.75)+0.23) = 0.55", "2.75", "ratio", "", "ASSUMPTION"),
 ("IB08", "Installed-stock lag: battery share of electric chainsaw STOCK vs 2020 SALES", "0.5", "fraction", "World", "2020s", "C-assumption", "analyst judgement", "chainsaw_evidence.md Round 2",
  NS("installed battery share lags the ~0.55 2020 sales share because most of the electric stock was bought when corded saws dominated; set to 0.5"),
  "chainsaw_evidence.md s.5 and Round 2", "n/a", "0.55 (sales) -> 0.5 (stock)", "0.5", "fraction", "No T1 battery/corded split exists (EU CN8 or US HTS10).", "ASSUMPTION"),
 ("IB11;IB12", "Rest-of-world electric chainsaw stock", "15", "million units", "RoW", "2024", "C-assumption", "analyst judgement", "chainsaw_evidence.md s.4 and Round 3",
  NS("rest-of-world electric chainsaw stock ~15M"), "chainsaw_evidence.md s.4, Round 2, Round 3", "n/a", "", "15", "million units", "", "ASSUMPTION"),
 ("IB14", "EU27 sold production of hand-held electric saws (PRODCOM 28241123 chain + 28241125 circular + 28241127 other)", "2.45", "million units", "EU27", "2019", "T1",
  "official statistics", "Eurostat PRODCOM DS-059358, prccodes 28241123, 28241125, 28241127",
  PRC + "28241123 ; " + PRC + "28241125 ; " + PRC + "28241127",
  "2019: 0.461 (28241123, DP041) + 0.491 (28241125, DP149) + 1.500 (28241127, DP149 locator) = 2.45; 2022: 2.16 (DP151 derivation)", "read_primary (via DP149/DP041)",
  "2019 2.45; 2022 2.16", "2.45", "million units/yr",
  "EU production term in the global HS 8467.22 consumption base (43.57M 2019 / 53.57M 2022). The 2022 28241127 component is not in any locator.", "DP149 DP041"),
 ("IB14", "World imports of HS 846722 from Taiwan (mirror)", "0.138", "million units", "Taiwan", "2019", "T1", "official trade statistics",
  "UN Comtrade database, HS 846722, flow M, partner 490 (Taiwan), all reporters", CT + "?period=2019&cmdCode=846722&flowCode=M&partnerCode=490",
  "esaw_src/m_490_846722.json, sum of qty over 87 reporter rows = 138,452", "read_primary",
  "138,452 units = 0.14M (used for both 2019 and 2022)", "0.14", "million units/yr", "Taiwan is not a Comtrade reporter; mirror imports used.", ""),
 ("IB14", "US exports HS 846722 electric hand-held saws (all types)", "0.884", "million units", "USA", "2019", "T1", "official trade statistics",
  "UN Comtrade database, HS 846722, reporter 842, flow X, partner World", CT + "?reporterCode=842&period=2019&cmdCode=846722&flowCode=X&partnerCode=0",
  "esaw_src/c_2019_846722_X.json reporter 842: qty 883,536", "read_primary",
  "circular share ~0.295 x 0.88 = ~0.26 -> ~0.3M circular re-exports; US circular consumption = 5.13 - 0.3 = 4.8M", "0.3", "million units/yr (circular)",
  "DP202 notes 'US exports 0.88M (not a separate row)'.", ""),
 ("SP2", "US imports HTS 8465.91.00.12 used band saws (units)", "0.008", "million units/yr", "USA", "2019-2024", "T1", "official trade statistics",
  "UN Comtrade tariff-line data (US-reported HTS 10-digit), reporter 842, flow M, summed over partners",
  TL + "?reporterCode=842&flowCode=M&period=2019&cmdCode=8465910012 ; " + TL + "?reporterCode=842&flowCode=M&period=2021&cmdCode=8465910012 ; " + TL + "?reporterCode=842&flowCode=M&period=2022&cmdCode=8465910012 ; " + TL + "?reporterCode=842&flowCode=M&period=2024&cmdCode=8465910012",
  "esaw_src/tl/s_8465910012_YYYY.json: 2019 6,759; 2021 7,986; 2022 9,798; 2024 12,944 (2020 and 2023 not retrieved)", "read_primary",
  "2019-22 mean ~0.008M/yr", "0.008", "million units/yr", "Used band-saw term in DP300 (0.004+0.008)/(0.151+0.008).", ""),
 ("SP2", "Industrial:consumer bandsaw service-life ratio", "2", "ratio", "World", "n/a", "C-assumption", "analyst judgement", "final_critique_esaw_manual.md s.1 SP2",
  NS("industrial bandsaw service life ~2x consumer life (converts ~7% industrial import-unit share to ~0.10-0.15 stock share)"),
  "final_critique_esaw_manual.md s.1", "n/a", "0.07 x ~2 = 0.12", "2", "ratio", "", "ASSUMPTION"),
 ("POOL_blade_skillsaw;POOL_blade_dropsaw;POOL_blade_tablesaw;POOL_blade_bandsaw", "US share of global saw-blade consumption", "0.33", "fraction", "USA", "2019-2024", "C-assumption", "analyst judgement",
  "esaw_evidence.md Round 2; final_critique_esaw_manual.md s.1",
  NS("US share of global circular and band saw blade consumption 0.33 (0.30-0.40), borrowed from US shares of the saw fleets (0.316 circular, 0.34 HS 846591)"),
  "final_critique_esaw_manual.md 'US-to-global scaling factors'", "n/a", "", "0.33", "fraction", "Final critic: 'borrowed from the saw-fleet shares, so it is an unsourced step'.", "ASSUMPTION"),
 ("POOL_chain", "HS 820240 exports of chain-producing countries, 2022-23 mean (CN, US, CA, BR)", "CN 11.57; US 2.20; CA 1.93; BR 1.79", "kt/yr", "CN/US/CA/BR", "2022-2023", "T1", "official trade statistics",
  "UN Comtrade HS 820240, flow X, partner World, motCode 0, customsCode C00",
  CT + "?period=2022&cmdCode=820240&flowCode=X&partnerCode=0 ; " + CT + "?period=2023&cmdCode=820240&flowCode=X&partnerCode=0",
  "chainparts_ct_820240_X_2022/2023.json netWgt: CN 11,350,521/11,779,661 kg; US 2,515,360/1,881,278; CA 2,326,550/1,527,122; BR 2,005,469/1,583,997", "read_primary",
  "2022-23 means: CN 11.57, US 2.20, CA 1.93, BR 1.79 kt (sum 17.49 kt)", "17.49", "kt/yr",
  "Weights flagged isNetWgtEstimated=True by Comtrade. DP063 holds only the 2023 aggregate (29,948 t incl. CH-reported and SE gross).", ""),
 ("POOL_chain", "Domestic retention of saw chain (made and used in-country, not in HS 820240 exports)", "10", "kt/yr", "World", "2022-2023", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 2",
  NS("domestic retention ~10 kt/yr (China 3-6, US 2-5, Brazil 0.5-2, other 0-1 kt); China floor 2.35 kt from DP078, US export floor ~2.2 kt from DP095/DP131 are supporting only"),
  "chainparts_evidence.md Round 2 'Untraded chain'", "n/a", "", "10", "kt/yr", "", "ASSUMPTION"),
 ("POOL_chain", "Share of HS 820240 mass that is saw-chain loops/reels", "0.90", "fraction", "World", "2023", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 2",
  NS("0.90 (0.85-0.95) of HS 820240 mass is loop/reel saw chain; the rest is harvester chain, bar+chain sets (CBP HQ H322527, DP108) and parts"),
  "chainparts_evidence.md Round 2 'Deduction for other items'", "n/a", "", "0.90", "fraction", "", "ASSUMPTION"),
 ("POOL_chain_spares", "Spare chains held per residential saw", "0.1", "chains per saw", "World", "2026", "D-assumption", "analyst judgement", "spares_evidence.md s.3; spares_critique.md 2(b)",
  NS("0.1 spare chains per residential saw (range 0.03-0.5); workbook value retained; no survey exists and the supply-arithmetic bound does not bind"),
  "spares_critique.md 2(b)", "n/a", "", "0.1", "chains per saw", "", "ASSUMPTION"),
 ("POOL_chain_wear", "Wear state (fraction of life remaining) of residential spare chains", "0.9", "fraction", "World", "2026", "D-assumption", "analyst judgement", "spares_evidence.md s.3-4",
  NS("residential spare chains are mostly unused (bundled or bought ahead), wear state ~0.9"),
  "spares_evidence.md s.3 'Wear'", "n/a", "", "0.9", "fraction", "", "ASSUMPTION"),
 ("POOL_chain_total", "Supply-chain stock held = 2 months of annual production (ToolCapacity convention)", "2", "months", "USA (proxy)", "2019-2026", "T1",
  "official statistics / company filing (supporting)",
  "Workbook ToolCapacity convention (2/12 x annual production); supported by US Census Monthly Wholesale Trade I/S ratios (NAICS 4237 hardware 2.06, 4238 machinery 2.66, Jul 2026 SA), Census ARTS NAICS 444 (1.93 mo, 2022) and Blount FY2015 10-K (2.55 mo finished goods)",
  "https://www.census.gov/wholesale/index.html ; https://www.census.gov/programs-surveys/arts.html",
  "Monthly Wholesale Trade inventories/sales ratios; ARTS 2022 NAICS 444", "read_secondary (project spare-parts inventory notes; not re-read this session)",
  "2 months / 12 = 2/12 of annual production", "0.1667", "fraction of annual production",
  "Workbook parameter, not derived in this fleet round; evidence layers per project spare-parts inventory notes.", ""),
 ("POOL_two_stroke_oil", "Outboard / marine 2T oil use", "45", "million litres/yr", "World", "c.2023", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 2 (outboard note)",
  NS("outboard/marine 2T oil ~45 M L/yr (20-100): judgement between FAO fishing-fleet estimate 20-80 (central 40, DP115) and US pleasure-craft 9-31 M L (DP089)"),
  "chainparts_evidence.md Round 2 'Outboard / marine basis'", "n/a", "", "45", "million litres/yr", "", "DP115 DP089 ; ASSUMPTION: outboard 2T share and oil ratio"),
 ("POOL_two_stroke_oil", "Other recreational 2T oil use (snowmobiles, off-road motorcycles, PWC, mopeds)", "20", "million litres/yr", "World", "c.2023", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 2",
  NS("other recreational 2T oil ~20 M L/yr (10-40)"), "chainparts_evidence.md Round 2 table", "n/a", "", "20", "million litres/yr", "", "ASSUMPTION"),
 ("POOL_two_stroke_oil_ownerstock", "2-stroke motorcycle/scooter/3-wheeler fleet (derived, not counted)", "20", "million units", "World", "c.2023", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 3; round3_critique_oil_chain.md A4",
  NS("2T two/three-wheeler fleet ~20M (6-50) = 100 M L/yr 2T motorcycle oil (DP112) / ~5 L oil per bike-yr; circular, no fleet count found"),
  "round3_critique_oil_chain.md A4", "n/a", "100 / 5 = 20M bikes x 1.0 L held (DP100) = 20 M L", "20", "million units", "", "DP112 ; ASSUMPTION: ~5 L oil per bike-yr"),
 ("POOL_two_stroke_oil_ownerstock", "Owner-held 2T oil, other recreational", "4", "million litres", "World", "c.2023", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 3",
  NS("other recreational owner-held 2T oil ~4 M L (2-10)"), "chainparts_evidence.md Round 3 table", "n/a", "", "4", "million litres", "", "ASSUMPTION"),
 ("POOL_two_stroke_oil_ownerstock", "Owner-held 2T oil, snowblowers / pumps / sprayers", "1", "million litres", "World", "c.2023", "C-assumption", "analyst judgement", "round3_critique_oil_chain.md A6-A7",
  NS("snowblowers/pumps/sprayers owner-held 2T oil ~1 M L (0.5-3), judgement anchored on NR-006e US populations (DP125)"),
  "round3_critique_oil_chain.md A6", "n/a", "", "1", "million litres", "", "DP125 ; ASSUMPTION: litres held per unit"),
 ("IB18;IB19", "Axes/hatchets per axe-owning household", "1.5", "units per household", "World", "n/a", "C-assumption", "analyst judgement", "manualpto_evidence.md",
  NS("1.5 axes per owning household (range 1-2)"), "manualpto_evidence.md household route", "n/a", "0.28bn x 1.5 = 0.42bn", "1.5", "units per household", "", "ASSUMPTION"),
 ("IB18;IB19", "Workbook axe:hatchet split (current InstalledBase K30 1142.1 : K31 628.2)", "1142.1 : 628.2", "ratio", "World", "n/a", "C-assumption", "workbook value",
  "Chipping_V6R.xlsx InstalledBase K30/K31 (current values)", NS("axe:hatchet split taken from the workbook's current values 1142.1/1770.3 = 0.645 and 628.2/1770.3 = 0.355; no source separates hatchets"),
  "build_update.py IB18/IB19 'current'", "n/a", "axe share 0.645; hatchet share 0.355", "0.645", "fraction axes", "", "ASSUMPTION"),
 ("IB18;IB19;Life_axe", "Axe/hatchet stock life", "14", "years", "World", "n/a", "C-assumption", "analyst judgement", "manualpto_evidence.md",
  NS("axe life 14 yr (mid of 10-18 yr); Fiskars 25-yr warranty (DP240) is context only"), "manualpto_evidence.md trade route", "n/a", "", "14", "years", "", "ASSUMPTION"),
 ("IB20", "US share of world GDP (current US$), 2020", "0.248", "fraction", "USA/World", "2020", "T1", "official statistics",
  "World Bank WDI NY.GDP.MKTP.CD (US $21.1T / world $84.9T, 2020)", "https://data.worldbank.org/indicator/NY.GDP.MKTP.CD",
  "2020 values, as checked by round-3 critic", "read_secondary (critic check; not re-opened this session)", "1/0.248 = x4.0 US->world for classes B and C", "4.0", "scaling factor", "", ""),
 ("IB20", "Residential chipper US->world scaling and mean power", "3", "scaling factor", "World", "2020", "C-assumption", "analyst judgement", "manualpto_evidence.md Round 3; mp/equiv.py",
  NS("residential chippers scaled US->world x3 at 6 hp (4.5 kW) mean power"), "mp/equiv.py agg['A_resid']", "n/a", "95k x 3 = 285k x 4.5 kW", "3", "scaling factor", "Critic: unsourced but ~2% of equivalents.", "ASSUMPTION"),
 ("IB20", "Share of >=25 hp chipper/grinder capacity removed as stump/horizontal/tub grinders", "0.40", "fraction", "World", "2020", "C-assumption", "analyst judgement", "round3_critique_chipper_mix.md (a)",
  NS("40% (20-60%) of classes C and D removed as grinders; EPA SCC is 'Chippers/Grinders'"), "round3_critique_chipper_mix.md (a)", "n/a", "0.6 x 203.4k + 10.7k = 133k", "0.40", "fraction", "", "ASSUMPTION"),
 ("IB21", "Untraded domestic log-splitter sales uplift", "1.2", "multiplier", "World", "2024", "C-assumption", "analyst judgement", "manualpto_evidence.md",
  NS("x1.2 (1.0-1.4) for untraded domestic splitter sales (US, EU, Chinese makers selling at home)"), "manualpto_evidence.md survivors section", "n/a", "", "1.2", "multiplier", "", "ASSUMPTION"),
 ("IB21", "Export/import reporting (re-export) correction for HS 846596", "0.9", "multiplier", "World", "2024", "C-assumption", "analyst judgement", "manualpto_evidence.md; final_critique_esaw_manual.md",
  NS("x0.9 re-export / reporting correction on HS 846596 world exports"), "DP291 derivation", "n/a", "", "0.9", "multiplier", "", "ASSUMPTION"),
 ("IB21;Life_splitter", "Log-splitter median stock life used in the survival model", "12", "years", "World", "n/a", "C-assumption", "analyst judgement", "manualpto_evidence.md",
  NS("median life 12 yr, chosen as the middle of the T1 bracket 7.6 yr (EPA NR-005d, DP224) to 14.3 yr (CARB stock/sales, DP284)"),
  "manualpto_evidence.md 'I took 12 yr as the middle'", "n/a", "", "12", "years", "The bracket ends are range-only inputs.", "ASSUMPTION"),
 ("Life_chipper", "NONROAD median life hours by hp bin and chipper activity/load factors", "4-stroke 200/400/750/1500/3000 h; diesel 2500/4667/7000 h", "hours at full load", "USA", "2010", "T1",
  "regulatory model input", "US EPA (2010) NR-005d, EPA-420-R-10-016, Table 1; Appendix A SCC 2265004066 / 2270004066", NR005,
  "Table 1 p.3 (life hours: 4-stroke <6 hp 200, 6-16 400, 16-25 750, 25-50 1500, >50 3000; diesel <=50 hp 2500, 51-300 4667, >300 7000); Appendix A: SI chippers 488 h/yr LF 0.78, diesel 465 h/yr LF 0.43",
  "read_primary (as encoded in mp/equiv.py)", "life (yr) = hours / (h/yr x LF); weighted by class kW (DP262-DP264, DP256) with scalings x3/x4/x4/x5.5 -> 25.0 yr", "25.0", "years (kW-weighted)",
  "DP214 (1.97 yr) and DP215 (23.3 yr) are two cells of this table.", ""),
 ("SP3", "Share of axes that are splitting or felling axes", "0.75", "fraction", "World", "n/a", "C-assumption", "team assumption", "Workbook InstalledBase D39 (team assumption)",
  NS("0.75 of axes are splitting/felling (team assumption; no data found; non-binding)"), "build_update.py SP3", "n/a", "", "0.75", "fraction", "", "ASSUMPTION"),
]
NEWID = {}
for i, t in enumerate(NEW):
    did = f"DP{339 + i}"
    row = dict(zip(["target_id", "quantity", "value", "unit", "geography", "year", "tier", "source_type", "citation", "url", "locator", "verified",
                    "derivation_to_model_unit", "value_model_unit", "model_unit", "notes", "derived_from"], t))
    row["dp_id"] = did
    row["source_file"] = "final_inputs (new row)"
    DP[did] = row
    NEWID[t[1]] = did

def N(prefix):
    hits = [v for k, v in NEWID.items() if k.startswith(prefix)]
    assert len(hits) == 1, (prefix, hits)
    return hits[0]

P57 = N("CARB Table C2 professional"); E85 = N("CARB Table C2 electric"); PRO_ADJ = N("Upward adjustment")
USDOM = N("US-made petrol"); OTHDOM = N("Other untraded domestic petrol"); EU41 = N("EU27 apparent consumption"); ROW2 = N("Rest-of-world electric chainsaw sales")
PRAT = N("Cordless:corded"); LAG = N("Installed-stock lag"); ROW15 = N("Rest-of-world electric chainsaw stock")
EUPROD = N("EU27 sold production of hand-held"); TW = N("World imports of HS 846722 from Taiwan"); USX = N("US exports HS 846722")
USED12 = N("US imports HTS 8465.91.00.12"); LIFER = N("Industrial:consumer"); BLS = N("US share of global saw-blade")
PRODX = N("HS 820240 exports of chain-producing"); RET = N("Domestic retention"); F90 = N("Share of HS 820240 mass")
RESSP = N("Spare chains held per residential"); RESW = N("Wear state (fraction of life remaining) of residential")
M2 = N("Supply-chain stock held"); OUT45 = N("Outboard / marine"); REC20 = N("Other recreational 2T oil use"); MOTO = N("2-stroke motorcycle")
REC4 = N("Owner-held 2T oil, other recreational"); SNOW1 = N("Owner-held 2T oil, snowblowers"); AXHH = N("Axes/hatchets per")
AXRAT = N("Workbook axe:hatchet"); AXL = N("Axe/hatchet stock life"); GDP = N("US share of world GDP"); RES3 = N("Residential chipper")
GR40 = N("Share of >=25 hp"); X12 = N("Untraded domestic log-splitter"); X09 = N("Export/import reporting"); SPL12 = N("Log-splitter median stock life")
NRT = N("NONROAD median life hours"); SP3R = N("Share of axes that are splitting")

# ------------------------------------------------------------------ round-2 rows (PM decisions): clean one-quantity rows
CEN_E = "https://api.census.gov/data/timeseries/intltrade/imports/hs?get=I_COMMODITY,GEN_VAL_YR,GEN_QY1_YR,UNIT_QY1&COMM_LVL=HS10&I_COMMODITY=8467220040&time="
def tl(code, years):
    return " ; ".join(f"{TL}?reporterCode=842&flowCode=M&period={y}&cmdCode={code}" for y in years)
NEW2 = [
 ("IB11;IB12;POOL_chain_spares;POOL_chain_total", "Electric chainsaw average survival factor applied to 2017-25 cohorts", "0.85", "fraction", "EU/USA", "2017-2025", "C-assumption", "analyst approximation",
  "chainsaw_evidence.md s.4 and Round 3 (approximation to CARB SORE2020 Table C2 electric survival)",
  NS("average survival 0.85 of 2017-25 electric chainsaw cohorts (approximation to CARB SORE2020 Table C2 electric survival curve, not integrated cohort by cohort)"),
  "chainsaw_evidence.md s.4 (EU cohort) and Round 3 (US cohort)", "n/a", "", "0.85", "fraction", "", "ASSUMPTION"),
 ("IB11;IB12;POOL_chain_spares;POOL_chain_total", "EU electric chainsaws in stock from pre-2017 cohorts", "3", "million units", "EU27", "2025", "C-assumption", "analyst judgement",
  "DP023 derivation (critic)", NS("~3M EU electric chainsaws surviving from pre-2017 cohorts (EU imports 1.2-1.5M/yr 2010-16 per DP014 locator)"),
  "DP023 derivation_to_model_unit", "n/a", "", "3", "million units", "", "ASSUMPTION"),
 ("IB11;IB12;POOL_chain_spares;POOL_chain_total", "EU27 electric chainsaw stock, cohort sum of apparent consumption", "25", "million units", "EU27", "2025", "T1-derived",
  "official statistics (derived)", "Eurostat PRODCOM DS-059358 prccode 28241123 + Comext DS-045409 CN 84672210 (split from DP023)",
  PRC + "28241123 ; " + CMX + "&flow=1 ; " + CMX + "&flow=2",
  "DP041 derivation: EU apparent consumption 2017-25 = 1.53, 1.68, 1.63, 1.68, 2.89, 3.48, 3.72, 4.49, ~5.1 (sum 26.2M)", "read_primary (via DP041/DP014)",
  "26.2 x 0.85 + 3 = 25.3 ~ 25", "25", "million units (EU only)", "One-quantity replacement for the stock half of DP023.", "DP041 DP014 ; ASSUMPTION: survival 0.85; pre-2017 residual 3M"),
 ("IB11;IB12;POOL_chain_spares;POOL_chain_total", "US imports of electric chain saws (HTS 8467.22.00.40), cumulative 2017-2025", "29.95", "million units", "USA", "2017-2025", "T1",
  "US Census Bureau international trade (HS10)", "US Census Bureau, International Trade API, imports HS10 8467220040 (split from DP036)",
  " ; ".join(CEN_E + f"{y}-12" for y in range(2017, 2026)),
  "GEN_QY1_YR (No.): 2017 2.083M; 2018 2.333M; 2019 2.791M; 2020 4.072M; 2021 5.467M; 2022 3.052M; 2023 2.990M; 2024 4.064M; 2025 3.106M", "read_primary (via DP036)",
  "sum 2017-25 = 29.95M", "29.95", "million units", "Queried with the user's key via environment variable only; key not stored. Series matches Comtrade tariff-line DP051 for overlapping years.", ""),
 ("IB11;IB12;POOL_chain_spares;POOL_chain_total", "US electric chainsaw stock, round-3 cohort model on Census imports", "25", "million units", "USA", "2025", "T1-derived",
  "official statistics (derived)", "US Census Bureau HTS 8467.22.00.40 imports 2017-25 x survival (split from DP036; supersedes final-critic DP057 23M per PM)",
  " ; ".join(CEN_E + f"{y}-12" for y in range(2017, 2026)),
  "chainsaw_evidence.md Round 3 'Census API results'", "read_primary (via DP036)",
  "29.95 x 0.85 = 25.5 ~ 25", "25", "million units (US only)", "May include electric pole saws with chains.", "ASSUMPTION: survival 0.85"),
 ("NEW_pro_share", "Chain-demand constraint re-converted to a professional share of SALES with CARB 11.9 (critic)", "0.35", "pro share of sales", "World", "2024", "T4-derived",
  "analyst derivation", "round3_critique_chipper_mix.md (b) point 3, re-converting DP032",
  "https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081RV.pdf",
  "NR-005d Table 6 (13 / 303 h/yr); stock share 0.107 (EPA hours) to 0.32 (CARB survey hours)", "read_primary (critic re-computation)",
  "stock share f -> sales share (f/5.7)/((f/5.7)+((1-f)/11.9)) = 0.20 (f 0.107) to 0.50 (f 0.32); midpoint 0.35", "0.35", "pro share of sales",
  "Replaces DP032's stale 0.21 (12.7 basis). Circular with the stock it divides by; single weight only.", "DP032 DP315"),
 ("NEW_pro_share", "Forestry-workforce proxy re-converted to a professional share of SALES with CARB 11.9 (critic)", "0.23", "pro share of sales", "World", "2017-2019", "T2-derived",
  "analyst derivation", "round3_critique_chipper_mix.md (b) point 4, re-converting DP033", "https://doi.org/10.3390/f12091219",
  "abstract: forestry & logging 8.05M workers; stock pro share 10-15% (assumption)", "abstract_only",
  "stock share 0.10-0.15 -> sales share 0.19-0.27 with 11.9/5.7; midpoint 0.23", "0.23", "pro share of sales",
  "Replaces DP033's stale 0.24 (12.7 basis).", "DP033 DP315 ; ASSUMPTION: ~1 saw per worker plus arborists/farm users -> stock share 10-15%"),
 ("IB15", "US imports HTS 8465.91.00.47 miter saws (units), 2019-24 mean", "1.80", "million units/yr", "USA", "2019-2024", "T1", "official trade statistics",
  "UN Comtrade tariff-line data (US-reported HTS 10-digit), reporter 842, flow M, summed over partners (replaces DP176/DP302)",
  tl("8465910047", range(2019, 2025)),
  "2019 1.837M; 2020 2.149M; 2021 2.556M; 2022 1.784M; 2023 1.195M; 2024 1.300M", "read_primary",
  "(1.837+2.149+2.556+1.784+1.195+1.300)/6 = 1.80", "1.80", "million units/yr", "Full 2019-24 series is less DIY-boom-biased than 2019-22 (2.08).", ""),
 ("IB17;SP2", "US imports HTS 8465.91.00.64 new band saws < $1,000 (units), 2019-22 mean", "0.147", "million units/yr", "USA", "2019-2022", "T1", "official trade statistics",
  "UN Comtrade tariff-line data (US-reported HTS 10-digit), reporter 842, flow M, summed over partners (clean row replacing DP299)",
  tl("8465910064", range(2019, 2023)),
  "2019 129,715; 2020 172,904; 2021 163,448; 2022 123,190", "read_primary", "589,257 / 4 = 0.147", "0.147", "million units/yr", "", ""),
 ("IB17;SP2", "US imports HTS 8465.91.00.68 new band saws >= $1,000 (units), 2019-22 mean", "0.0035", "million units/yr", "USA", "2019-2022", "T1", "official trade statistics",
  "UN Comtrade tariff-line data (US-reported HTS 10-digit), reporter 842, flow M, summed over partners (clean row replacing DP180)",
  tl("8465910068", range(2019, 2023)),
  "DP180 locator: 2019 0.002M; 2020 0.002M; 2021 0.004M; 2022 0.006M", "read_primary", "(0.002+0.002+0.004+0.006)/4 = 0.0035 ~ 0.004", "0.004", "million units/yr", "", ""),
 ("IB18;IB19", "Malawi rural households owning an axe, IHPS 2016", "45.5", "% of households", "Malawi (rural)", "2016", "T1", "national household survey",
  "National Statistical Office Malawi (2017) Integrated Household Panel Survey 2016, Household Socio-economic Characteristics Report",
  "https://microdata.worldbank.org/index.php/catalog/2936/download/47122", "Table 7.2a p.64, row Axe, rural 2016 (2010/2013/2016 rural 51.5/50.7/45.5)", "read_primary (via DP273 locator)",
  "", "0.455", "fraction", "Rural value used in DP250's 46% mean; replaces national 42.4 (DP273).", ""),
 ("IB18;IB19", "Ethiopia rural households owning an axe (Gejera), ESS 2015/16", "40.7", "% of households", "Ethiopia (rural)", "2016", "T1", "national household survey",
  "Central Statistical Agency & World Bank (2017) LSMS-ISA Ethiopia Socioeconomic Survey (ESS) 2015/2016 Survey Report",
  "https://documents1.worldbank.org/curated/en/344201591693425413/pdf/2015-2016.pdf", "Table 3.4 p.25, row Axe, column rural 40.7 (country 33.5)", "read_primary (via DP274 locator)",
  "", "0.407", "fraction", "Rural value used in DP250's 46% mean; replaces national 33.5 (DP274).", ""),
 ("POOL_chain", "Switzerland-reported exports of HS 820240, 2022-23 mean", "13.35", "kt/yr", "Switzerland", "2022-2023", "T1", "official trade statistics",
  "UN Comtrade HS 820240, reporter 757 (Switzerland), flow X, partner World",
  CT + "?reporterCode=757&period=2022&cmdCode=820240&flowCode=X&partnerCode=0 ; " + CT + "?reporterCode=757&period=2023&cmdCode=820240&flowCode=X&partnerCode=0",
  "chainparts_critique.md item 4 table: 2022 15,316 t (USD 375.9M); 2023 11,378 t (USD 355.1M); isNetWgtEstimated=True", "read_primary (critic)",
  "(15.316 + 11.378)/2 = 13.35 kt", "13.35", "kt/yr",
  "Mirror imports (DP077: 15,354 / 11,577 t) corroborate the level and the 2023 drop.", ""),
 ("POOL_chain", "Central saw-chain mass per loop-equivalent (net)", "0.255", "kg/loop", "World", "2023", "T1-derived",
  "official statistics (derived) + assumption", "US Census HS10 8202406030 Swiss reel imports 2023 (DP096) with net/gross and loop-length adjustments",
  "https://api.census.gov/data/timeseries/intltrade/imports/hs ; https://www.census.gov/foreign-trade/reference/definitions/index.html",
  "Swiss reel 7,083,329 m / 1,807,942 kg vessel weight = 0.255 kg/m gross (DP096); gross includes packing (DP132)", "read_primary (via DP096)",
  "0.255 kg/m gross x ~0.90 net/gross (net 0.22-0.24 kg/m) x ~1.1 m per loop (2 x DL x pitch, world mean 1.05-1.15 m) = 0.252 ~ 0.255 kg/loop (net range 0.23-0.28)",
  "0.255", "kg/loop", "Replaces the direct use of 0.255 kg/m as kg/loop.", "DP096 ; ASSUMPTION: net/gross 0.90; 1.1 m per loop"),
 ("POOL_blade_skillsaw;POOL_blade_dropsaw;POOL_blade_tablesaw", "US imports HTS 8202.39.00.70 excluding partners with unit value < $2 (carbide-tipped blades), 2019-22 mean", "12.06", "million units/yr", "USA", "2019-2022", "T1",
  "official trade statistics", "UN Comtrade tariff-line data (US-reported HTS 10-digit), reporter 842, flow M, summed over partners (clean row replacing DP303)",
  tl("8202390070", range(2019, 2023)),
  "Excluding Canada ($0.60-0.85) and Luxembourg ($0.27-0.33): 12.65/11.56/13.67/10.34M (2019-22)", "read_primary", "mean 2019-22 = 12.06", "12.06", "million units/yr", "", ""),
 ("POOL_battery", "Global power-tool lithium-ion cell shipments, 2024", "2.63", "billion cells", "World", "2024", "T4", "Industry analyst (EVTank white paper) via repost",
  "EVTank / Ivy Economic Research Institute, China Power Tool Industry White Paper (2025), reported by Sohu 2025 (clean row replacing DP121)",
  "https://www.sohu.com/a/868971942_121155505", "'全球电动工具用锂电池出货量同比增长25.4%达到26.3亿颗' (2024: 2.63bn, +25.4% y/y; 2023 = 2.10bn)", "read_secondary",
  "2.63bn / 9 cells per pack = 292M packs", "2630", "million cells", "", ""),
 ("POOL_battery", "Li-ion cells per power-tool battery pack", "9", "cells per pack", "World", "2024", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 2",
  NS("central 9 cells per pack (range 7-10)"), "chainparts_evidence.md Round 2 'POOL_battery'", "n/a", "", "9", "cells per pack", "", "ASSUMPTION"),
 ("POOL_battery", "Share of packs on chainsaw-capable platforms", "0.75", "fraction", "World", "2024", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 2",
  NS("central 0.75 of power-tool packs belong to platforms that include a chainsaw (range 0.7-0.8)"), "chainparts_evidence.md Round 2", "n/a", "", "0.75", "fraction", "", "ASSUMPTION"),
 ("POOL_battery", "Brand-match factor (packs matching the brand of installed battery chainsaws)", "0.4", "fraction", "World", "2024", "C-assumption", "analyst judgement", "chainparts_evidence.md Round 2",
  NS("central brand-match factor 0.4 (range 0.3-0.5); overlaps the platform filter (final critic F7)"), "chainparts_evidence.md Round 2", "n/a", "", "0.4", "fraction", "", "ASSUMPTION"),
 ("POOL_battery", "Chainsaw-usable battery packs, annual global production (2024 cell basis)", "88", "million packs/yr", "World", "2024", "T4-derived", "derived",
  "EVTank 2.63bn cells x pack/platform/brand factors (replaces DP091 derivation)", "https://www.sohu.com/a/868971942_121155505", "Derivation", "n/a",
  "2630M cells / 9 = 292M packs x 0.75 = 219M x 0.4 = 87.7 ~ 88 (same factors on 2023's 2.10bn give 70)", "88", "million packs/yr", "", "ASSUMPTION: 9 cells/pack; 0.75 platform share; 0.4 brand match"),
 ("POOL_two_stroke_oil_ownerstock", "Owner-held 2T oil stock, recomputed on final IB10 = 155M", "109.3", "million litres", "World", "c.2023", "T6-derived", "derived",
  "Critic components (round3_critique_oil_chain.md A7) with handheld fleet 155 + 180 = 335M", "https://ww2.arb.ca.gov/sites/default/files/2020-09/SORE2020_Technical_Documentation_2020_09_09_Final_Cleaned_ADA.pdf ; https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081T6.pdf",
  "Derivation", "n/a", "335 x 0.18 = 60.3 + 20 + 18 + 6 + 4 + 1 = 109.3 -> 110", "110", "million litres (one-time)", "Replaces DP129 (built on 159M saws).", ""),
 ("IB20;Life_chipper", "US commercial chippers 25-100 hp, 2020, LPG duplicate counted once", "74460", "units", "USA", "2020", "T1-derived", "regulatory model (derived)",
  "US EPA (2010) NR-006e Appendix A, SCC 2265004066 / 2270004066; growth EPA-420-R-18-010 (clean row replacing DP263)", "https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081T6.pdf",
  "HPavg: gas 35.1, 60.77, 80; diesel 25, 37.2, 47.12, 61.07, 84.47", "read_primary (critic)",
  "SI (984+4199+39) x 1.68 + diesel (11+178+1891+7053+31166) x 1.63 = 74,460; mean 56.5 kW; US eq300 14.02k", "0.0745", "million units", "", "DP205 DP207 DP253"),
 ("IB20;Life_chipper", "US commercial chippers >= 100 hp, 2020, LPG duplicate counted once", "37928", "units", "USA", "2020", "T1-derived", "regulatory model (derived)",
  "US EPA (2010) NR-006e Appendix A, SCC 2265004066 / 2270004066; growth EPA-420-R-18-010 (clean row replacing DP264)", "https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081T6.pdf",
  "HPavg: SI 119; diesel 121.3, 241.7, 434.4, 702.9, 947.8, 1095", "read_primary (critic)",
  "SI 1005 x 1.68 + diesel (9868+5958+5053+1144+187+23) x 1.63 = 37,928; mean 191.1 kW; US eq300 24.16k", "0.0379", "million units", "", "DP205 DP207 DP253"),
]
for t in NEW2:
    did = f"DP{339 + len(NEW)}"
    NEW.append(t)
    row = dict(zip(["target_id", "quantity", "value", "unit", "geography", "year", "tier", "source_type", "citation", "url", "locator", "verified",
                    "derivation_to_model_unit", "value_model_unit", "model_unit", "notes", "derived_from"], t))
    row["dp_id"] = did; row["source_file"] = "final_inputs (new row)"
    DP[did] = row; NEWID[t[1]] = did

SURV = N("Electric chainsaw average survival"); EURES = N("EU electric chainsaws in stock from pre-2017"); EUST = N("EU27 electric chainsaw stock")
USIMP = N("US imports of electric chain saws"); USST = N("US electric chainsaw stock"); CH35 = N("Chain-demand constraint re-converted")
FAO23 = N("Forestry-workforce proxy"); MIT = N("US imports HTS 8465.91.00.47"); B64 = N("US imports HTS 8465.91.00.64"); B68 = N("US imports HTS 8465.91.00.68")
MW = N("Malawi rural households owning an axe, IHPS"); ET = N("Ethiopia rural"); CHX = N("Switzerland-reported"); KGL = N("Central saw-chain mass")
CARB12 = N("US imports HTS 8202.39.00.70"); CELLS = N("Global power-tool lithium-ion cell shipments, 2024"); CPP = N("Li-ion cells per")
PLAT = N("Share of packs on chainsaw-capable"); BM = N("Brand-match factor"); P88 = N("Chainsaw-usable battery packs"); OWN = N("Owner-held 2T oil stock, recomputed")
CC = N("US commercial chippers 25-100 hp"); CD = N("US commercial chippers >= 100 hp")

DP[EUST]["derived_from"] = f"DP041 DP014 {SURV} {EURES}"
DP[USST]["derived_from"] = f"{USIMP} {SURV}"
DP[P88]["derived_from"] = f"{CELLS} {CPP} {PLAT} {BM}"
DP[OWN]["derived_from"] = f"DP317 DP123 DP124 DP103 {MOTO} DP100 DP125 DP098 DP099 {REC4} {SNOW1}"
DP[EU41]["derived_from"] = "DP041 DP014"

# ------------------------------------------------------------------ groups (in equation order)
G = {}
G["PRO"] = ["DP030", "DP318", "DP031", "DP315", P57, CH35, "DP032", FAO23, "DP033", "DP034", "DP319", "DP038", PRO_ADJ]
G["IB09P"] = ["DP316", "DP315", P57] + G["PRO"]
G["IB06"] = ["DP044", "DP021", "DP022", USDOM, OTHDOM]
G["IB10"] = ["DP317"] + G["IB06"] + G["IB09P"]
G["IB08"] = ["DP027", PRAT, LAG]
G["ELEC65"] = [EUST, "DP041", "DP014", SURV, EURES, USST, USIMP, ROW15]
G["SF095"] = ["DP133", "DP135", "DP137"]
G["USSH"] = ["DP156", "DP154", "DP155"]
G["IB14"] = ["DP175", "DP144", EUPROD, "DP149", "DP041", "DP150", TW, "DP145", "DP200", "DP197", "DP173", "DP148", "DP141"] + G["SF095"] + \
            ["DP174", "DP172", "DP140", "DP189", USX]
G["IB15"] = [MIT, "DP141"] + G["SF095"] + G["USSH"]
G["IB16"] = ["DP133"] + G["USSH"]
G["CHAIN"] = ["DP097", CHX, PRODX, "DP106", RET, F90, KGL, "DP096"]
G["CHIPPOP"] = ["DP256", "DP286", "DP285", "DP189", RES3, "DP262", "DP204", CC, CD, "DP205", "DP207", "DP253", GDP, "DP306", "DP305", GR40]
G["IB20"] = ["DP312"] + G["CHIPPOP"] + ["DP260"]
G["AXE"] = ["DP251", "DP250", "DP275", "DP272", MW, ET, "DP231", AXHH, "DP249", "DP276", "DP248", "DP232", "DP233", AXL, AXRAT]

PROEQ = (f"mean(0.25 [DP030], 0.20 [DP318 = (0.109/5.7)/((0.109/5.7)+(0.891/11.9)) from DP031, DP315, {P57}], 0.35 [{CH35}: DP032 re-converted, midpoint 0.20-0.50], "
         f"0.23 [{FAO23}: DP033 re-converted, 0.19-0.27], 0.15 [DP034], 0.14 [DP319 = (0.4/4)/((0.4/4)+0.6) from DP038]) = 1.32/6 = 0.22 -> 0.25 [{PRO_ADJ}]")
ELEQ = (f"EU 25 [{EUST}: apparent consumption 2017-25 26.2 (DP041, DP014) x 0.85 [{SURV}] + 3 [{EURES}] = 25.3] + US 25 [{USST}: Census imports 2017-25 29.95 [{USIMP}] x 0.85 = 25.5] "
        f"+ RoW 15 [{ROW15}] = 65")
IB08EQ = f"IB08 0.5 [DP027: value share 3.6/(3.6+1.1) = 0.77; units (0.77/2.75)/((0.77/2.75)+0.23) = 0.55 with price ratio 2.75 {PRAT}; stock lag -> 0.5 {LAG}]"
T = [
 ("IB06", "15 M/yr", f"traded 10.35 [DP044] + China domestic 3.1 [DP021] + EU-made sold in EU 0.8 [DP022] + US domestic 0.4 [{USDOM}] + other 0.3 [{OTHDOM}] = 14.95 ~ 15", G["IB06"]),
 ("IB07", "10 M/yr", f"EU apparent consumption 4.1 [{EU41}: mean of 2023 (0.589 PRODCOM DP041 + 3.13 net imports DP014 = 3.72) and 2024 (0.405 + 4.09 = 4.49)] + US imports 3.75 [DP051, 2019-24 mean] + rest of world 2 [{ROW2}] = 9.85 ~ 10",
  [EU41, "DP041", "DP014", "DP051", ROW2]),
 ("IB08", "0.5", f"value share = 3.6/(3.6 + 1.1) = 0.77 [DP027]; unit share = (0.77/2.75)/((0.77/2.75) + 0.23) = 0.55 [price ratio 2.75, {PRAT}]; stock lags sales -> 0.5 [{LAG}]", G["IB08"]),
 ("NEW_pro_share", "0.25", PROEQ, G["PRO"]),
 ("IB09", "10.35 petrol / 8.5 electric", f"petrol = (1 - 0.25 [NEW_pro_share]) x 11.9 [DP315] + 0.25 x 5.7 [{P57}: CARB C2 mean(6.3, 5.1)] = 8.925 + 1.425 = 10.35 [DP316]; electric = (1 + 22.69)/2.782 = 8.5 [{E85}]",
  G["IB09P"] + [E85]),
 ("IB10", "155 M units", "IB06 15 x IB09 10.35 = 155.25 ~ 155 [DP317]", G["IB10"]),
 ("IB11", "32.5 M units", f"electric stock: {ELEQ}; IB11 = 65 x {IB08EQ} = 32.5", G["ELEC65"] + G["IB08"]),
 ("IB12", "32.5 M units", f"electric stock: {ELEQ}; IB12 = 65 x (1 - {IB08EQ}) = 32.5", G["ELEC65"] + G["IB08"]),
 ("IB14", "183 M units",
  f"flow 2019 = 39.34 CN [DP144] + 2.45 EU prod [{EUPROD}] + 1.64 MX [DP150] + 0.14 TW [{TW}] + 6.9 CN domestic [DP197: 39.34 x 0.15/0.85] = 50.5; "
  f"flow 2022 = 47.11 [DP145] + 2.16 [{EUPROD}] + 4.16 [DP150] + 0.14 [{TW}] + 1.19 VN [DP200] + 8.3 [DP197] = 63.1; circular share 0.27 = mean(0.295 [DP173], 0.246 [DP148]); "
  f"sales = mean(50.5, 63.1) x 0.27 = 15.3 M/yr; (a) 15.3 x 12 [DP141] x 0.95 [(10.04 DP133 / 0.87 DP135) / 12.1 DP137] = 174; "
  f"(b) US stock = mean(58.5 [DP174 = 5.13 DP172 x 12 x 0.95], 63.0 [0.48 DP140 x 131.2 DP189]) = 60.7; US share = (5.13 - 0.3 [{USX}: 0.88 x 0.295]) / 15.3 = 0.316; 60.7/0.316 = 192; "
  f"IB14 = mean(174, 192) = 183 [DP175]", G["IB14"]),
 ("IB15", "52 M units", f"US flow 1.80 M/yr [{MIT}: 2019-24 mean] x 12 [DP141, borrowed from circular saw] x 0.95 [(10.04 DP133 / 0.87 DP135) / 12.1 DP137] = 20.5 US stock; "
  f"/ US share 0.465 [3.162 DP156 / (5.59 DP154 + 1.205 DP155)] = 44.1 and / 0.34 [DP156] = 60.3; midpoint 52", G["IB15"]),
 ("IB16", "25.5 M units", "10.04 [DP133] / 0.465 [3.162 DP156 / (5.59 DP154 + 1.205 DP155)] = 21.6 and / 0.34 [DP156] = 29.5; midpoint 25.5", G["IB16"]),
 ("IB17", "7 M units", f"(a) (5.59 [DP154] + 1.205 [DP155]) x 0.075 [DP157] x 15 [DP142] = 7.7 [DP161]; (b) US flow 0.147 [{B64}] + 0.004 [{B68}] = 0.151 x 15 [DP142] x 0.95 [(10.04 DP133 / 0.87 DP135) / 12.1 DP137] = 2.15 "
  f"/ US share 0.465-0.34 [DP156, DP154, DP155] = 4.6-6.3, midpoint 5.45; IB17 = mean(7.7, 5.45) = 6.6 ~ 7",
  ["DP161", "DP154", "DP155", "DP157", "DP142", B64, B68] + G["SF095"] + ["DP156"]),
 ("IB18", "284 M units",
  f"household route: 0.28bn owning households [DP250: 2.1bn DP275 / 4.7 x 46% (mean of 53.2 DP272, 45.5 {MW}, 40.7 {ET}) + urban 31M + high-income 30-60M incl. US 11.1M DP231] x 1.5 axes/hh [{AXHH}] = 0.42bn [DP251]; "
  f"trade route: 32M/yr [DP249: China 49.6M DP276 x (1 - 0.65 machete share DP248) + rest from DP232/DP233] x 14 yr [{AXL}] = 0.46bn [DP249]; combined mean(0.42, 0.46) = 0.44bn; "
  f"IB18 = 0.44bn x 1142.1/1770.3 [{AXRAT}] = 283.9 ~ 284M", G["AXE"]),
 ("IB19", "156 M units", f"combined 0.44bn axes+hatchets = mean(0.42 household route [DP251], 0.46 trade route [DP249]); IB19 = 0.44bn x 628.2/1770.3 [{AXRAT}] = 156.1 ~ 156M", G["AXE"]),
 ("IB20", "0.13 M equiv. 300 kW units",
  f"US 2020 (LPG duplicate counted once): A residential 95k [DP256] x 4.5 kW; B 36,392 [DP262] x 13.2 kW; C 74,460 [{CC}] x 56.5 kW; D 37,928 [{CD}] x 191.1 kW "
  f"(NR-006e base pops DP204/DP205/DP207 x growth 1.68 SI [DP253] / 1.63 diesel); US eq300 (/300 kW [DP260]): A 1.42k, B 1.60k, C 14.02k, D 24.16k; "
  f"world = A x3 [{RES3}] + B x4 + C x4 [1/0.248 GDP share, {GDP}] + D x6.1 [1/0.164 FAO chip share, DP306 from DP305] = 4.3 + 6.4 + 56.1 + 147.3 = 214.1k; "
  f"remove 40% of C and D [{GR40}]: 4.3 + 6.4 + 0.6 x (56.1 + 147.3) = 132.7k [DP312] = 0.13M", G["IB20"]),
 ("IB21", "8.2 M units", f"10.0M surviving traded splitters [DP245: HS 846596 world exports 2008-24 (DP241-DP244, DP280, DP225-DP228) x survival at median life 12 yr ({SPL12})] x 0.758 log-splitter share [DP290] x 1.2 untraded domestic [{X12}] x 0.9 re-export correction [{X09}] = 8.2 [DP291]",
  ["DP291", "DP245", "DP241", "DP242", "DP243", "DP280", "DP225", "DP226", "DP227", "DP228", "DP244", SPL12, "DP290", X12, X09]),
 ("SP1", "0.18", "cabinet 1.46M / 8.2M US table saws in use 2017 [DP134] = 0.178 ~ 0.18", ["DP134"]),
 ("SP2", "0.14", f"industrial import-unit share f = (0.004 .68 [{B68}] + 0.008 used .12 [{USED12}]) / (0.147 .64 [{B64}] + 0.004 .68 + 0.008) = 0.0755; stock share = f x 2 / (f x 2 + (1 - f) x 1) with industrial:consumer life ratio 2 [{LIFER}] = 0.151/1.076 = 0.14",
  [B68, USED12, B64, LIFER]),
 ("SP3", "0.75", f"0.75 = team assumption [{SP3R}] (no data)", [SP3R]),
]
BLADE_EQ = f"global carbide circular blades = 12.06 M/yr [{CARB12}] / 0.33 US share [{BLS}] = 36.5 M/yr; fleet = IB14 183 + IB15 52 + IB16 25.5 = 260.5; "
BLADE_DPS = [CARB12, BLS] + G["IB14"] + G["IB15"] + G["IB16"]
SPARE_EQ_DPS = ["DP336"] + G["IB10"] + G["ELEC65"] + ["DP325", RESSP]
T += [
 ("POOL_chain", "145 M loops/yr", f"(producer exports: CH 13.35 [{CHX}] + CN 11.57 + US 2.20 + CA 1.93 + BR 1.79 [{PRODX}] + SE net 0.34 [DP106] = 31.2 kt + domestic retention 10 kt [{RET}]) x 0.90 loop share [{F90}] / 0.255 kg per loop [{KGL}: from DP096] = 145.4 M [DP097]",
  G["CHAIN"]),
 ("POOL_chain_spares", "0.10 / 1.5 / 0.1", f"commercial share per saw = 0.25 [NEW_pro_share] x 5.7 [{P57}] / 10.35 [IB09] x 155 [IB10] / 220 [IB10 155 + electric stock 65] = 0.097 ~ 0.10 [DP336]; pro spares = 2.5 chains in rotation - 1 on saw -> 1-2, midpoint 1.5 [DP325]; residential spares 0.1 [{RESSP}]",
  SPARE_EQ_DPS),
 ("POOL_chain_wear", "0.5 / 0.5 / 0.9", f"on-saw 0.5 and professional-spare 0.5 = renewal-theory mean remaining life [DP331]; residential spares 0.9 [{RESW}]", ["DP331", RESW]),
 ("POOL_chain_total", "168 M chains", f"supply chain 145 [POOL_chain] x 2/12 [{M2}] = 24.2 + pro spares 22M saws (0.10 [DP336] x 220) x 1.5 [DP325] x 0.5 [DP331] = 16.5 + residential spares 198M x 0.1 [{RESSP}] x 0.9 [{RESW}] = 17.8 + chains on saws 220M [IB10 155 DP317 + electric 65] x 0.5 [DP331] = 110; total 168.5",
  G["CHAIN"] + [M2] + SPARE_EQ_DPS + ["DP331", RESW]),
 ("POOL_two_stroke_oil", "300 M L/yr", f"motorcycle/3-wheeler 100 [DP112: 1.45 Mt x ~6% 2T share / 0.87 kg/L] + outboard/marine 45 [{OUT45} from DP115, DP089] + handheld petrol OPE 131 [DP088: chainsaw 33 + trimmer 35 + blower 51 + other 12, from sales DP078/DP079 x lifetime oil DP086/DP087] + other recreational 20 [{REC20}] = 296 ~ 300 [DP090]",
  ["DP090", "DP112", OUT45, "DP115", "DP089", "DP088", "DP078", "DP079", "DP086", "DP087", REC20]),
 ("POOL_two_stroke_oil_ownerstock", "110 M L (one-time)", f"handheld/lawn fleet (155 petrol chainsaws [IB10, DP317] + 180 other 2T lawn/garden [DP123: ~28 M/yr sales (DP124 China 13.7M + others) x 6.1-7 yr]) = 335M x 0.18 L [DP103] = 60.3 + motorcycles 20M [{MOTO}] x 1.0 L [DP100] = 20 + outboards ~9M x 2 L = 18 [DP125] + snowmobiles 6 [DP098, 3.5 L DP099] + other recreational 4 [{REC4}] + snowblowers/pumps/sprayers 1 [{SNOW1}] = 109.3 ~ 110 [{OWN}]",
  [OWN] + G["IB10"] + ["DP123", "DP124", "DP103", MOTO, "DP112", "DP100", "DP125", "DP098", "DP099", REC4, SNOW1]),
 ("POOL_battery", "88 M packs/yr", f"2,630M cells (2024) [{CELLS}] / 9 cells per pack [{CPP}] = 292M packs x 0.75 chainsaw-capable platforms [{PLAT}] = 219M x 0.4 brand match [{BM}] = 87.7 ~ 88 [{P88}]",
  [P88, CELLS, CPP, PLAT, BM]),
 ("POOL_blade_skillsaw", "25.6 M blades/yr", BLADE_EQ + "skillsaw = 36.5 x 183/260.5 = 25.6", BLADE_DPS),
 ("POOL_blade_dropsaw", "7.3 M blades/yr", BLADE_EQ + "dropsaw = 36.5 x 52/260.5 = 7.3", BLADE_DPS),
 ("POOL_blade_tablesaw", "3.6 M blades/yr", BLADE_EQ + "tablesaw = 36.5 x 25.5/260.5 = 3.6", BLADE_DPS),
 ("POOL_blade_bandsaw", "12 M blades/yr", f"4.03 M/yr [DP304: US HTS 8202.20.00.60 excl. Mexico+Brazil food blades, 2020-24] / 0.33 US share [{BLS}] = 12.2 ~ 12", ["DP304", BLS]),
 ("POOL_knives_woodchipper", "2 knives/chipper", "2 = Spinelli & Magagnotti 2014 tractor-powered closed-drum chipper [DP217]", ["DP217"]),
 ("Life_chainsaw_petrol", "10.35 yr", f"(1 - 0.25 [NEW_pro_share]) x 11.9 [DP315] + 0.25 x 5.7 [{P57}] = 10.35 [DP316]", G["IB09P"]),
 ("Life_chainsaw_electric", "8.5 yr", f"CARB C2 electric (1 + 22.69)/2.782 = 8.5 [{E85}]", [E85]),
 ("Life_circular", "12 yr", "12 = CPSC 2003 Table 1 portable circular saw [DP141]", ["DP141"]),
 ("Life_mitre", "12 yr", "12 = CPSC 2003 portable circular saw life [DP141], borrowed for mitre saws", ["DP141"]),
 ("Life_table", "12 yr", "0.79 x 10 + 0.12 x 17 + 0.09 x 24 = 12.1 ~ 12 [DP137]", ["DP137"]),
 ("Life_band", "15 yr", "15 = CPSC 2003 Table 1 band saws [DP142]", ["DP142"]),
 ("Life_axe", "14 yr", f"14 = mid of 10-18 yr [{AXL}]", [AXL]),
 ("Life_chipper", "25 yr",
  f"kW-weighted NONROAD median life, life = life hours [{NRT}: NR-005d Table 1; DP214, DP215] / (h/yr x LF) per hp bin; class lives A 0.5, B 1.7, C 21.7, D 29.3 yr; "
  f"weights = world kW on the IB20 final basis: A 95k [DP256] x3 [{RES3}] x 4.5 kW, B 36,392 [DP262] x4 [{GDP}] x 13.2 kW, C 74,460 [{CC}] x4 x 56.5 kW x 0.6, D 37,928 [{CD}] x6.1 [DP306] x 191.1 kW x 0.6 [{GR40}] = 25.1 ~ 25 yr",
  [NRT, "DP214", "DP215", "DP256", "DP286", "DP285", "DP189", RES3, "DP262", "DP204", CC, CD, "DP205", "DP207", "DP253", GDP, "DP306", "DP305", GR40]),
 ("Life_splitter", "12 yr", f"12 = middle of T1 bracket 7.6-14.3 yr [{SPL12}]", [SPL12]),
]

def dedup(seq):
    out = []
    for s in seq:
        if s not in out:
            out.append(s)
    return out

USED = {}
maprows = []
for tid, val, eq, ids in T:
    ids = dedup(ids)
    for i in ids:
        assert i in DP, (tid, i)
        USED.setdefault(i, []).append(tid)
    maprows.append((tid, val, eq, " ".join(ids)))

with open(os.path.join(HERE, "final_inputs_map.csv"), "w", encoding="utf-8", newline="") as f:
    w = csv.writer(f)
    w.writerow(["target_id", "final_value", "equation", "dp_ids"])
    w.writerows(maprows)

def key(d): return int(d[2:])
with open(os.path.join(HERE, "final_datapoints.csv"), "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=COLS + ["used_by"])
    w.writeheader()
    for did in sorted(USED, key=key):
        r = {c: DP[did].get(c, "") for c in COLS}
        r["used_by"] = " ".join(USED[did])
        w.writerow(r)

old = [d for d in USED if key(d) <= 338]
new = [d for d in USED if key(d) > 338]
print("targets", len(maprows), "| rows kept from 338:", len(old), "| new rows:", len(new), "| total", len(USED))
print("new rows defined:", len(NEW), "unused new:", [f"DP{339+i}" for i in range(len(NEW)) if f"DP{339+i}" not in USED])
