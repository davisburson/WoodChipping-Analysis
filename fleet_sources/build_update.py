"""Assemble the fleet-size sourcing results into a workbook-ready xlsx.

PM-final values = researcher round-2 values with final-critic corrections applied.
"""
import csv, glob, os
from openpyxl import Workbook
from openpyxl.styles import Font, Alignment, PatternFill
from openpyxl.utils import get_column_letter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = r"C:\Users\BursonTimothyD\Desktop\R\Woodchipping\fleet_sources\Fleet_Size_Sources_Update.xlsx"
ACCESSED = "2026-09-26"

# ---------------------------------------------------------------- final values
# (id, metric, sheet_cell, current, recommended, low, high, unit, type, grade, status,
#  data_points_used, source_ids, derivation, note)
IB = [
 ("IB01","Chainsaw market revenue, all types","InstalledBase C6",4334.2,"RETIRE",None,None,"$M/yr","-","-","Retire",
  "-","S37","Unit-based method (IB06) replaces revenue / price.","Reference only: world HS 846781 import value $1.48-1.61bn (2021-22, CIF, petrol only)."),
 ("IB02","Chainsaw market revenue, electric","InstalledBase C7",1500,"RETIRE",None,None,"$M/yr","-","-","Retire",
  "-","S38","Unit-based method (IB07) replaces revenue / price.","EU extra-EU electric chainsaw imports EUR 139-164M/yr (2022-25)."),
 ("IB04","Average unit price, petrol","InstalledBase C9",350,"RETIRE",None,None,"$","-","-","Retire",
  "-","S39","No longer a denominator.","Trade unit values: China FOB $50-55, world import avg ~$108 CIF - $350 is high for the unit-weighted global mix, which is why the revenue method undercounted."),
 ("IB05","Average unit price, electric","InstalledBase C10",160,"RETIRE",None,None,"$","-","-","Retire",
  "-","S39","No longer a denominator.",""),
 ("IB06","Annual units sold, petrol chainsaws","InstalledBase C11 (change CALC -> INPUT)",8.10,15,12,18,"M/yr","INPUT","B","Accept",
  'traded 10.35 [DP044] + China domestic 3.1 [DP021] + EU-made sold in EU 0.8 [DP022] + US domestic 0.4 [DP342] + other 0.3 [DP343] = 14.95 ~ 15',
  "S37","Sum of de-duplicated traded units and untraded domestic sales.",
  "US T1 check: US imports HTS 8467.81 1.23M/yr (2019-22) + ~0.4M domestic = ~1.6M, matching CARB-scaled 1.7M. China domestic demand is the only T5 component (~20%)."),
 ("IB07","Annual units sold, electric chainsaws","InstalledBase C12 (change CALC -> INPUT)",9.375,10,8,12,"M/yr","INPUT","B","Accept (final-critic correction 9 -> 10)",
  'EU apparent consumption 4.1 [DP344: mean of 2023 (0.589 PRODCOM DP041 + 3.13 net imports DP014 = 3.72) and 2024 (0.405 + 4.09 = 4.49)] + US imports 3.75 [DP051, 2019-24 mean] + rest of world 2 [DP345] = 9.85 ~ 10',
  "S38","Regional sum.","US now T1 (tariff-line imports). Rest-of-world component is an assumption."),
 ("IB08","Battery share of electric chainsaw stock","InstalledBase C13",0.8,0.5,0.3,0.8,"fraction","INPUT","C","FLAG FOR USER",
  'value share = 3.6/(3.6 + 1.1) = 0.77 [DP027]; unit share = (0.77/2.75)/((0.77/2.75) + 0.23) = 0.55 [price ratio 2.75, DP346]; stock lags sales -> 0.5 [DP347]',
  "S40","Value share / price ratio, lagged.","No T1 source anywhere splits battery vs corded chainsaws (EU CN8 and US HTS10 both confirmed to lack the split). CARB 2018 survey asked the question but tables are not published online."),
 ("NEW_pro_share","Professional share of petrol chainsaw SALES","(new cell, feeds IB09)",None,0.25,0.15,0.5,"fraction","INPUT","B","Accept (round 3)",
  'mean(0.25 [DP030], 0.20 [DP318 = (0.109/5.7)/((0.109/5.7)+(0.891/11.9)) from DP031, DP315, DP339], 0.35 [DP382: DP032 re-converted, midpoint 0.20-0.50], 0.23 [DP383: DP033 re-converted, 0.19-0.27], 0.15 [DP034], 0.14 [DP319 = (0.4/4)/((0.4/4)+0.6) from DP038]) = 1.32/6 = 0.22 -> 0.25 [DP341]',
  "S77","Mean of converted data points, rounded up.","~13% of saws IN USE are professional (pros scrap faster). Freedonia (T5): forestry is the largest chainsaw market by value."),
 ("IB09","Stock lifespan (stock / annual sales), chainsaws","InstalledBase C14",8,"10.35 petrol / 8.5 electric",7.1,11.4,"yr","INPUT","B","Accept (round 3)",
  'petrol = (1 - 0.25 [NEW_pro_share]) x 11.9 [DP315] + 0.25 x 5.7 [DP339: CARB C2 mean(6.3, 5.1)] = 8.925 + 1.425 = 10.35 [DP316]; electric = (1 + 22.69)/2.782 = 8.5 [DP340]',
  "S41; S77","Steady-state stock per unit shipped from survival curves, weighted by NEW_pro_share.",
  "Sensitivity: pro share 0.10 -> 11.3 yr; 0.50 -> 8.8 yr. Low end 7.1 yr = alternative reading of CARB sales (preempt category); critic judged the 10.35 reading the only one consistent with CARB's own survival curves. Add a second cell for electric or rely on the cohort stock (IB11)."),
 ("IB10","Installed base, petrol chainsaw","InstalledBase C15",64.78,155,106,197,"M units","CALC","B","Accept (round 3)",
  'IB06 15 x IB09 10.35 = 155.25 ~ 155 [DP317]',
  "S37; S41; S77","=C11*C14 (unchanged formula).",
  "Cross-checks: US 13-25M (CARB x population); EU 30-45M; EPA NONROAD US 7.3M is a lower bound (1990s sales basis). Chain demand: 145M loops/yr x 58 h is consistent with ~10-20% of saws in use being professional."),
 ("IB11","Installed base, battery chainsaw","InstalledBase C16",60,32.5,20,48,"M units","INPUT (cohort)","C","Accept + FLAG split",
  'electric stock: EU 25 [DP379: apparent consumption 2017-25 26.2 (DP041, DP014) x 0.85 [DP377] + 3 [DP378] = 25.3] + US 25 [DP381: Census imports 2017-25 29.95 [DP380] x 0.85 = 25.5] + RoW 15 [DP348] = 65; IB11 = 65 x IB08 0.5 [DP027: value share 3.6/(3.6+1.1) = 0.77; units (0.77/2.75)/((0.77/2.75)+0.23) = 0.55 with price ratio 2.75 DP346; stock lag -> 0.5 DP347] = 32.5',
  "S38; S40","Electric stock by cohort (sales growing fast, so sales x life overstates) x battery share.",
  "Change formula: electric stock can no longer be C12*C14 because EU imports quadrupled 2019-25. Enter 65 as an INPUT 'Electric chainsaw stock (cohort)' and keep C16 = stock x C13. HTS .40 may include electric pole saws."),
 ("IB12","Installed base, corded chainsaw","InstalledBase C17",15,32.5,20,48,"M units","INPUT (cohort)","C","Accept + FLAG split",
  'electric stock: EU 25 [DP379: apparent consumption 2017-25 26.2 (DP041, DP014) x 0.85 [DP377] + 3 [DP378] = 25.3] + US 25 [DP381: Census imports 2017-25 29.95 [DP380] x 0.85 = 25.5] + RoW 15 [DP348] = 65; IB12 = 65 x (1 - IB08 0.5 [DP027: value share 3.6/(3.6+1.1) = 0.77; units (0.77/2.75)/((0.77/2.75)+0.23) = 0.55 with price ratio 2.75 DP346; stock lag -> 0.5 DP347]) = 32.5',"S38; S40","As IB11.",""),
 ("IB13","Global households owning 10+ power tools","InstalledBase C21",231.9,"RETIRE",None,None,"M households","-","-","Retire",
  "-","S42","No method uses it any more (Method B replaced by T1 US stock counts).","Unsourced US figure extrapolated globally - removing it removes a reviewer target."),
 ("IB14","Circular saw (skillsaw) installed base","InstalledBase K26",264.37,183,140,215,"M units","INPUT","B","Accept",
  'flow 2019 = 39.34 CN [DP144] + 2.45 EU prod [DP349] + 1.64 MX [DP150] + 0.14 TW [DP350] + 6.9 CN domestic [DP197: 39.34 x 0.15/0.85] = 50.5; flow 2022 = 47.11 [DP145] + 2.16 [DP349] + 4.16 [DP150] + 0.14 [DP350] + 1.19 VN [DP200] + 8.3 [DP197] = 63.1; circular share 0.27 = mean(0.295 [DP173], 0.246 [DP148]); sales = mean(50.5, 63.1) x 0.27 = 15.3 M/yr; (a) 15.3 x 12 [DP141] x 0.95 [(10.04 DP133 / 0.87 DP135) / 12.1 DP137] = 174; (b) US stock = mean(58.5 [DP174 = 5.13 DP172 x 12 x 0.95], 63.0 [0.48 DP140 x 131.2 DP189]) = 60.7; US share = (5.13 - 0.3 [DP351: 0.88 x 0.295]) / 15.3 = 0.316; 60.7/0.316 = 192; IB14 = mean(174, 192) = 183 [DP175]',
  "S43","One global flow x two stock/flow factors (NOT two independent methods - describe it that way).",
  "Sales 15.3M/yr; life 12 yr (CPSC 2003, no published derivation). China domestic share rests on T5 (LeadLeo 2021). Block 3: set J26 = 1 (Method A only) or enter as INPUT."),
 ("IB15","Mitre saw (dropsaw) installed base","InstalledBase K27",60.90,52,44,70,"M units","INPUT","B","Accept (final-critic correction 60 -> 52)",
  'US flow 1.80 M/yr [DP384: 2019-24 mean] x 12 [DP141, borrowed from circular saw] x 0.95 [(10.04 DP133 / 0.87 DP135) / 12.1 DP137] = 20.5 US stock; / US share 0.465 [3.162 DP156 / (5.59 DP154 + 1.205 DP155)] = 44.1 and / 0.34 [DP156] = 60.3; midpoint 52',
  "S44","US direct unit count scaled by US share.","Uses the full 2019-24 series, not the 2019-22 DIY-boom peak. Life borrowed from circular saw."),
 ("IB16","Table saw installed base","InstalledBase K28",30.78,25.5,21.6,29.5,"M units","INPUT","B","Accept",
  '10.04 [DP133] / 0.465 [3.162 DP156 / (5.59 DP154 + 1.205 DP155)] = 21.6 and / 0.34 [DP156] = 29.5; midpoint 25.5',
  "S45","Single method with a range.",
  "'Current' is the Tools CSV value (21.55 + 9.23 = 30.78M); the workbook K28 shows 33.0M - the two are out of sync. Life 12 yr (CPSC lives 10/17/24 by type weighted by sales mix)."),
 ("IB17","Bandsaw (woodworking) installed base","InstalledBase K29",30.73,7,5,10,"M units","INPUT","B","Accept (final-critic correction 8 -> 7)",
  '(a) (5.59 [DP154] + 1.205 [DP155]) x 0.075 [DP157] x 15 [DP142] = 7.7 [DP161]; (b) US flow 0.147 [DP385] + 0.004 [DP386] = 0.151 x 15 [DP142] x 0.95 [(10.04 DP133 / 0.87 DP135) / 12.1 DP137] = 2.15 / US share 0.465-0.34 [DP156, DP154, DP155] = 4.6-6.3, midpoint 5.45; IB17 = mean(7.7, 5.45) = 6.6 ~ 7',
  "S46","Two routes (trade-share and US tariff-line).","Life 15 yr (CPSC 2003)."),
 ("IB18","Axe (all types) installed base","InstalledBase K30",1142.1,284,160,550,"M units","INPUT","C","Accept (non-binding)",
  'household route: 0.28bn owning households [DP250: 2.1bn DP275 / 4.7 x 46% (mean of 53.2 DP272, 45.5 DP387, 40.7 DP388) + urban 31M + high-income 30-60M incl. US 11.1M DP231] x 1.5 axes/hh [DP366] = 0.42bn [DP251]; trade route: 32M/yr [DP249: China 49.6M DP276 x (1 - 0.65 machete share DP248) + rest from DP232/DP233] x 14 yr [DP368] = 0.46bn [DP249]; combined mean(0.42, 0.46) = 0.44bn; IB18 = 0.44bn x 1142.1/1770.3 [DP367] = 283.9 ~ 284M',
  "S47","Two-route bracket.","Axes are non-binding in the model (handles treated non-binding). Axes per household, axe life (14 yr) and the axe:hatchet split are unsourced."),
 ("IB19","Hatchet installed base","InstalledBase K31",628.2,156,90,300,"M units","INPUT","C","Accept (non-binding)",
  'combined 0.44bn axes+hatchets = mean(0.42 household route [DP251], 0.46 trade route [DP249]); IB19 = 0.44bn x 628.2/1770.3 [DP367] = 156.1 ~ 156M',"S48","As IB18.","No source separates hatchets from axes."),
 ("IB20","Wood chipper fleet in EQUIVALENT 300 kW units (Spinelli & Magagnotti 2014 reference machines; output assumed linear in power)","InstalledBase K32",0.928,0.13,0.06,0.22,"M equiv. units","INPUT","C","Accept (round 3)",
  'US 2020 (LPG duplicate counted once): A residential 95k [DP256] x 4.5 kW; B 36,392 [DP262] x 13.2 kW; C 74,460 [DP398] x 56.5 kW; D 37,928 [DP399] x 191.1 kW (NR-006e base pops DP204/DP205/DP207 x growth 1.68 SI [DP253] / 1.63 diesel); US eq300 (/300 kW [DP260]): A 1.42k, B 1.60k, C 14.02k, D 24.16k; world = A x3 [DP370] + B x4 + C x4 [1/0.248 GDP share, DP369] + D x6.1 [1/0.164 FAO chip share, DP306 from DP305] = 4.3 + 6.4 + 56.1 + 147.3 = 214.1k; remove 40% of C and D [DP371]: 4.3 + 6.4 + 0.6 x (56.1 + 147.3) = 132.7k [DP312] = 0.13M',
  "S49","Sum(population x kW) / 300 kW.",
  "0.19M on the workbook's PR30 204.4 kW basis. Capacity cross-check: world chip output 270M m3 / ~23k m3 solid per reference machine-year = only 12-20k machines actually needed at the paper's utilisation, so the population figure is an upper bound on what is currently working. >=100 hp class supplies ~65% of capacity; small/residential <5%. Tractor-PTO (+3-8%) and stationary mill chippers (<7%) excluded. The grinder deduction is judgement. Power-weighted life ~25 yr (EPA NR-005d). R_Input_Tools.csv's 12,060 is replaced."),
 ("IB21","Wood/log splitter installed base","InstalledBase K33",9.43,8.2,5,12,"M units","INPUT","B","Accept (final-critic correction 11 -> 8.2)",
  '10.0M surviving traded splitters [DP245: HS 846596 world exports 2008-24 (DP241-DP244, DP280, DP225-DP228) x survival at median life 12 yr (DP374)] x 0.758 log-splitter share [DP290] x 1.2 untraded domestic [DP372] x 0.9 re-export correction [DP373] = 8.2 [DP291]',
  "S50","Cumulative flow with scrappage.","Annual units sold 0.87M/yr; life 12 yr (T1 bracket EPA NR-005d 7.6 - CARB 14.3). Current 9.43M lies inside the range."),
 ("SP1","Table saws that are industrial","InstalledBase D37",0.3,0.18,0.18,0.35,"fraction","INPUT","B","Accept",
  'cabinet 1.46M / 8.2M US table saws in use 2017 [DP134] = 0.178 ~ 0.18',"S51","Direct T1 share.","0.35 if contractor saws are counted as industrial; CPSC notes no clear consumer/professional line."),
 ("SP2","Bandsaws that are industrial","InstalledBase D38",0.4,0.14,0.05,0.4,"fraction","INPUT","C","FLAG FOR USER",
  'industrial import-unit share f = (0.004 .68 [DP386] + 0.008 used .12 [DP352]) / (0.147 .64 [DP385] + 0.004 .68 + 0.008) = 0.0755; stock share = f x 2 / (f x 2 + (1 - f) x 1) with industrial:consumer life ratio 2 [DP353] = 0.151/1.076 = 0.14',
  "S52","US import mix adjusted for life.","0.4 has no support; 0.14 is the data-based suggestion but rests on a life-ratio assumption and misses domestically built industrial machines."),
 ("SP3","Axes that are splitting or felling","InstalledBase D39",0.75,0.75,None,None,"fraction","INPUT","C","FLAG FOR USER",
  '0.75 = team assumption [DP376] (no data)',"S53","Unchanged.","No data found. Non-binding."),
]

POOLS = [
 ("POOL_chain","Saw chain loops - annual global production","ToolCapacity C7",512.26,145,110,200,"M loops/yr","INPUT","B","Accept (round 3)",
  '(producer exports: CH 13.35 [DP389] + CN 11.57 + US 2.20 + CA 1.93 + BR 1.79 [DP355] + SE net 0.34 [DP106] = 31.2 kt + domestic retention 10 kt [DP356]) x 0.90 loop share [DP357] / 0.255 kg per loop [DP390: from DP096] = 145.4 M [DP097]',
  "S71","Tonnes / kg per loop.",
  "512M would need 3.5x all world trade (see Chain_explainer tab). US Census 2023: imports 13.4M loop-equivalents (incl. 7.95M m reel chain, 7.08M m from STIHL CH); implied US consumption 14-23% of world, matching US fleet share. US domestic sales of US-made chain remain unsourced. Supply-chain term falls ~70%, but the total chain pool barely moves (see Pool_check)."),
 ("POOL_chain_spares","Owner spare chains: commercial share per SAW / spares per professional saw / spares per residential saw","ToolCapacity I7:K7","0.1 / 2 / 0.1","0.10 / 1.5 / 0.1",None,None,"share; chains per saw","INPUT","C","Accept (round 4)",
  'commercial share per saw = 0.25 [NEW_pro_share] x 5.7 [DP339] / 10.35 [IB09] x 155 [IB10] / 220 [IB10 155 + electric stock 65] = 0.097 ~ 0.10 [DP336]; pro spares = 2.5 chains in rotation - 1 on saw -> 1-2, midpoint 1.5 [DP325]; residential spares 0.1 [DP358]',
  "S72","Guidance-based central values.",
  "No owner survey of spare chains exists anywhere found. Professional guidance points to 1-1.5. Residential saws run ~13 h/yr (EPA) x 11.9-yr stock life = ~155 h, ~2.7 chain lives. Owner spares = 22M pro saws x 1.5 + 198M residential x 0.1 = 53M whole chains."),
 ("POOL_chain_wear","Wear state (fraction of life remaining): chains on saws / professional spares / residential spares","Parameters C56 (chain row only) + new spare-wear inputs",0.5,"0.5 / 0.5 / 0.9",0.4,0.6,"fraction","INPUT","C","Accept (round 4) - method change",
  'on-saw 0.5 and professional-spare 0.5 = renewal-theory mean remaining life [DP331]; residential spares 0.9 [DP359]',
  "S72","Analytical.",
  "Method change: the workbook applies wear only to installed chains (ToolCapacity R7) and counts owner spares as whole chains. Wear-weighting spares puts the whole pool in new-chain equivalents; the round-4 critic confirmed this is consistent with the ToolCapacity pool definition. Fleet spares for chain are 0 in the workbook (G7 = 0)."),
 ("POOL_chain_total","Saw chain pool (new-chain equivalents)","ToolCapacity N7",195.8,168,129,314,"M chains","CALC","C","Accept (round 4)",
  'supply chain 145 [POOL_chain] x 2/12 [DP360] = 24.2 + pro spares 22M saws (0.10 [DP336] x 220) x 1.5 [DP325] x 0.5 [DP331] = 16.5 + residential spares 198M x 0.1 [DP358] x 0.9 [DP359] = 17.8 + chains on saws 220M [IB10 155 DP317 + electric 65] x 0.5 [DP331] = 110; total 168.5',
  "S71; S72","Sum of terms.",
  "-14% vs current 196M. At 58.16 h per chain: 9.8bn chain-hours, ~45 h per installed saw (current ~81). Under the current convention (spares whole) the total is 187M."),
 ("POOL_two_stroke_oil","Two-stroke oil - annual global production (all air-cooled-usable 2T oil)","ToolCapacity C8",1177.14,300,145,535,"M L/yr","INPUT","C","FLAG FOR USER (scope + soft constraint)",
  'motorcycle/3-wheeler 100 [DP112: 1.45 Mt x ~6% 2T share / 0.87 kg/L] + outboard/marine 45 [DP361 from DP115, DP089] + handheld petrol OPE 131 [DP088: chainsaw 33 + trimmer 35 + blower 51 + other 12, from sales DP078/DP079 x lifetime oil DP086/DP087] + other recreational 20 [DP362] = 296 ~ 300 [DP090]',
  "S73","Segment sum.",
  "Segments explicit: motorcycles/scooters/3-wheelers 100, outboards/marine 45, chainsaws 33, trimmers/brushcutters 35, blowers 51, other lawn & garden 12, other recreational 20. Current 1,177 = Kline's total two-wheeler lubricant market (mostly 4-stroke) / 0.9175 kg/L - a scope error. Supply-chain term = 2/12 x 300 = 50M L. 4T motor oil substitutes at ~1:25 with extra wear."),
 ("POOL_two_stroke_oil_ownerstock","Two-stroke oil already held by owners (one-time stock: bottles, premix cans, equipment tanks, oil-injection reservoirs)","ToolCapacity L8 (owner spares) or new input",0,110,50,255,"M L (one-time)","INPUT","C","Accept (round 3; user-requested scope)",
  'handheld/lawn fleet (155 petrol chainsaws [IB10, DP317] + 180 other 2T lawn/garden [DP123: ~28 M/yr sales (DP124 China 13.7M + others) x 6.1-7 yr]) = 335M x 0.18 L [DP103] = 60.3 + motorcycles 20M [DP363] x 1.0 L [DP100] = 20 + outboards ~9M x 2 L = 18 [DP125] + snowmobiles 6 [DP098, 3.5 L DP099] + other recreational 4 [DP364] + snowblowers/pumps/sprayers 1 [DP365] = 109.3 ~ 110 [DP397]',
  "S78","Holder count x litres held.",
  "If entered through the existing owner-spares term: 110M L / 155M petrol chainsaws = 0.71 L per installed petrol chainsaw (critic: 0.69 on a slightly different fleet). Litres on hand per unit is judgement from retail bottle sizes. Total oil available at T0 ~160M L."),
 ("POOL_battery","Chainsaw-usable battery packs - annual global production","ToolCapacity C11",38.82,88,27,145,"M packs/yr","INPUT","C","FLAG FOR USER (scope)",
  '2,630M cells (2024) [DP392] / 9 cells per pack [DP393] = 292M packs x 0.75 chainsaw-capable platforms [DP394] = 219M x 0.4 brand match [DP395] = 87.7 ~ 88 [DP396]',
  "S74","Cells / cells-per-pack x platform and brand-match factors.",
  "Adopted per user (88M/yr). Brand-match factor and the model's 2.5 packs per installed battery saw are both unsourced. Only feeds supply-chain stock (2/12 x production)."),
 ("POOL_blade_skillsaw","Circular-saw blades (carbide-tipped), skillsaw share","ToolCapacity C12",5.0,25.6,21,28,"M blades/yr","INPUT","C","Accept (final-critic correction)",
  'global carbide circular blades = 12.06 M/yr [DP391] / 0.33 US share [DP354] = 36.5 M/yr; fleet = IB14 183 + IB15 52 + IB16 25.5 = 260.5; skillsaw = 36.5 x 183/260.5 = 25.6',
  "S75","US units / US share, fleet-proportional split.","Re-based on carbide-tipped blades to match the model's 180-240 h blade life. Adding steel wood blades would raise the total. Fleet-proportional split is an assumption."),
 ("POOL_blade_dropsaw","Circular-saw blades (carbide-tipped), dropsaw share","ToolCapacity C13",2.5,7.3,6,8.5,"M blades/yr","INPUT","C","Accept (final-critic correction)",
  'global carbide circular blades = 12.06 M/yr [DP391] / 0.33 US share [DP354] = 36.5 M/yr; fleet = IB14 183 + IB15 52 + IB16 25.5 = 260.5; dropsaw = 36.5 x 52/260.5 = 7.3',"S75","As above.",""),
 ("POOL_blade_tablesaw","Circular-saw blades (carbide-tipped), tablesaw share","ToolCapacity C14",3.0,3.6,3,4.2,"M blades/yr","INPUT","C","Accept (final-critic correction)",
  'global carbide circular blades = 12.06 M/yr [DP391] / 0.33 US share [DP354] = 36.5 M/yr; fleet = IB14 183 + IB15 52 + IB16 25.5 = 260.5; tablesaw = 36.5 x 25.5/260.5 = 3.6',"S75","As above.",""),
 ("POOL_blade_bandsaw","Bandsaw blades (wood) - annual global production","ToolCapacity C15",13.38,12,12,63,"M blades/yr","INPUT","C","Accept, flag inference",
  '4.03 M/yr [DP304: US HTS 8202.20.00.60 excl. Mexico+Brazil food blades, 2020-24] / 0.33 US share [DP354] = 12.2 ~ 12',
  "S76","US units ex food blades / US share.","Arithmetic gives 12.2 -> 12 (current 13.38 is close). Wood/food split is a unit-value inference, not a published split."),
 ("POOL_knives_woodchipper","Knives per chipper","ToolCapacity E52",2,2,2,10,"knives/chipper","INPUT","C","Retain",
  '2 = Spinelli & Magagnotti 2014 tractor-powered closed-drum chipper [DP217]',"S34","-","Annual knife production: no data."),
]

LIVES = [
 ("Life_chainsaw_petrol","Stock lifespan, petrol chainsaw","InstalledBase C14",8,10.35,7.1,11.4,"yr","B",'(1 - 0.25 [NEW_pro_share]) x 11.9 [DP315] + 0.25 x 5.7 [DP339] = 10.35 [DP316]'),
 ("Life_chainsaw_electric","Stock lifespan, electric chainsaw","(new cell)",8,8.5,7,9,"yr","B",'CARB C2 electric (1 + 22.69)/2.782 = 8.5 [DP340]'),
 ("Life_circular","Stock lifespan, circular saw","InstalledBase E26",15,12,10,15,"yr","C",'12 = CPSC 2003 Table 1 portable circular saw [DP141]'),
 ("Life_mitre","Stock lifespan, mitre saw","InstalledBase E27",15,12,10,15,"yr","C",'12 = CPSC 2003 portable circular saw life [DP141], borrowed for mitre saws'),
 ("Life_table","Stock lifespan, table saw","InstalledBase E28",15,12,10,17,"yr","B",'0.79 x 10 + 0.12 x 17 + 0.09 x 24 = 12.1 ~ 12 [DP137]'),
 ("Life_band","Stock lifespan, bandsaw","InstalledBase E29",15,15,12,20,"yr","C",'15 = CPSC 2003 Table 1 band saws [DP142]'),
 ("Life_axe","Stock lifespan, axe/hatchet","InstalledBase E30:E31",18,14,10,18,"yr","C",'14 = mid of 10-18 yr [DP368]'),
 ("Life_chipper","Stock lifespan, chipper (power-weighted equivalent fleet)","InstalledBase E32",15,25,10,25,"yr","C",'kW-weighted NONROAD median life, life = life hours [DP375: NR-005d Table 1; DP214, DP215] / (h/yr x LF) per hp bin; class lives A 0.5, B 1.7, C 21.7, D 29.3 yr; weights = world kW on the IB20 final basis: A 95k [DP256] x3 [DP370] x 4.5 kW, B 36,392 [DP262] x4 [DP369] x 13.2 kW, C 74,460 [DP398] x4 x 56.5 kW x 0.6, D 37,928 [DP399] x6.1 [DP306] x 191.1 kW x 0.6 [DP371] = 25.1 ~ 25 yr'),
 ("Life_splitter","Stock lifespan, log splitter","InstalledBase E33",15,12,7.6,14.3,"yr","B",'12 = middle of T1 bracket 7.6-14.3 yr [DP374]'),
]

# Sources register rows (workbook Sources tab schema)
SOURCES = [
 ("S37","Petrol chainsaw annual units sold (replaces revenue)","InstalledBase C11","Official statistics","UN Comtrade HS 846781 (units, net weight); Eurostat Comext CN 84678100 & PRODCOM 28241260 (DS-059358); US imports HTS 8467.81 via Comtrade tariff-line; CARB SORE2020 cross-check; Zhiyan/chyxx 2023 (China domestic, T5)","https://comtradeapi.un.org/public/v1/preview/C/A/HS?cmdCode=846781 ; https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-059358","Sourced","High","China domestic demand is T5 (~20% of total); seek an official figure.","India's reported 'units' are parts (0.4-0.7 kg each) - use weight-equivalent."),
 ("S38","Electric chainsaw annual units sold and stock (cohort)","InstalledBase C12, C16, C17","Official statistics","Eurostat Comext CN 84672210 & PRODCOM 28241123; US imports HTS 8467.22.00.40 (Comtrade tariff-line, US Census data); CARB SORE2020 Table 7/9","https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409 ; https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode=M&cmdCode=8467220040","Partial","High","Rest-of-world electric stock (~15M) is an assumption.",""),
 ("S40","Battery share of electric chainsaws","InstalledBase C13","Industry report","Chervon Holdings HKEX Global Offering prospectus (17 Dec 2021), Industry Overview (Frost & Sullivan), cordless 77% of electric OPE value 2020","https://www1.hkexnews.hk/listedco/listconews/sehk/2021/1217/2021121700005.pdf","OPEN","Medium","No T1 split exists; run 0.3-0.8 sensitivity.","Value share converted to units with an estimated price ratio."),
 ("S41","Chainsaw stock lifespan","InstalledBase C14","Regulatory report","CARB (2020) SORE2020 Technical Documentation, Appendix C Table C2 survival curves; CARB (2021) SORE amendments SRIA (89% residential in CA)","https://ww2.arb.ca.gov/sites/default/files/2020-09/SORE2020_Technical_Documentation_2020_09_09_Final_Cleaned_ADA.pdf","Sourced","High","State the 50/50 residential/professional weighting as an assumption; sensitivity 7.8-10.8 yr.","Stock per unit shipped: residential 11.9, commercial 6.3, vendor 5.1, electric 8.3."),
 ("S42","Households owning 10+ power tools","InstalledBase C21","-","RETIRED - no longer used","","Retired","None","Delete",""),
 ("S43","Circular saw installed base","InstalledBase K26","Regulatory report","Marcy, Rutherford & Mills (2003) CPSC Hazard Screening Report: Power Tools (48% of US households, 50M in use, 12-yr life); US imports HTS 8467.22.00.20 (Comtrade tariff-line); UN Comtrade HS 846722; Eurostat Comext 84672230; LeadLeo (2021) China domestic share (T5)","https://www.cpsc.gov/s3fs-public/pdfs/2003h054.pdf ; https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode=M&cmdCode=8467220020","Sourced","High","Describe as one global flow x two stock/flow factors.",""),
 ("S44","Mitre saw installed base","InstalledBase K27","Official statistics","US imports HTS 8465.91.00.47 miter saws (Comtrade tariff-line, 2019-24); UN Comtrade HS 846591; CPSC (2023) SNPR for US share basis","https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode=M&cmdCode=8465910047","Sourced","Medium","",""),
 ("S45","Table saw installed base and industrial share","InstalledBase K28, D37","Regulatory report","CPSC (2023) Safety Standard Addressing Blade-Contact Injuries on Table Saws, Supplemental NPR, 88 FR 74908, Table 3 and Sec. 4; Industrial Economics Inc. for CPSC (2016) Table Saws Market Research Report","https://www.govinfo.gov/content/pkg/FR-2023-11-01/pdf/2023-23898.pdf","Sourced","Medium","",""),
 ("S46","Bandsaw installed base","InstalledBase K29","Official statistics","UN Comtrade HS 846591; Eurostat Comext 84659110; US imports HTS 8465.91.00.64/.68 (Comtrade tariff-line); CPSC (2003) 15-yr life","https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode=M&cmdCode=8465910064","Partial","Medium","",""),
 ("S47","Axe installed base","InstalledBase K30","Peer-reviewed","Stoner et al. (2021) Nat Commun 12:5793; NSO Malawi IHS3 2010-11 & IHPS 2016; CSA Ethiopia ESS 2015/16; UN Comtrade HS 820140; US imports HTS 8201.40 (machete split)","https://www.nature.com/articles/s41467-021-26036-x ; https://microdata.worldbank.org/index.php/catalog/2936","Partial","Low","Non-binding in model; axes per household unsourced.",""),
 ("S48","Hatchet installed base","InstalledBase K31","Peer-reviewed","As S47, split by workbook axe:hatchet ratio","","Partial","Low","No source separates hatchets.",""),
 ("S49","Wood chipper fleet (300 kW equivalents)","InstalledBase K32","Regulatory report","Spinelli R, Magagnotti N (2014) Determining long-term chipper usage, productivity and fuel consumption, Biomass and Bioenergy 66:442-449 (reference machines); US EPA (2010) NR-006e (EPA-420-R-10-017) chipper/grinder populations by hp bin; US EPA (2018) EPA-420-R-18-010 growth index; FAOSTAT wood chips and particles (scaling and capacity cross-check); US Census HTS 8465.96.0025 imports","https://doi.org/10.1016/j.biombioe.2014.04.016 ; https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081T6.pdf","Partial","Medium","Grinder share of EPA category is judgement.","R_Input_Tools.csv value 12,060 is replaced."),
 ("S50","Log splitter installed base","InstalledBase K33","Official statistics","UN Comtrade HS 846596 exports 2008-24; US imports HTS 8465.96.0015 vs .0025 (Comtrade tariff-line); US EPA (2010) NR-005d median life; CARB SORE2020","https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode=M&cmdCode=8465960015 ; https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081RV.pdf","Sourced","Low","",""),
 ("S51","Table saws that are industrial","InstalledBase D37","Regulatory report","CPSC (2023) SNPR 88 FR 74908 Sec. 4 (cabinet saws 18% of saws in use)","https://www.govinfo.gov/content/pkg/FR-2023-11-01/pdf/2023-23898.pdf","Sourced","Medium","",""),
 ("S52","Bandsaws that are industrial","InstalledBase D38","Official statistics","US imports HTS 8465.91.00.64/.68/.12 unit mix (Comtrade tariff-line)","","OPEN","Medium","Decide 0.14 vs 0.4.",""),
 ("S53","Axes that are splitting or felling","InstalledBase D39","Internal assumption","Team assumption","","Needs source","Low","None found; non-binding.",""),
 ("S77","Professional share of petrol chainsaw sales","(new, feeds IB09)","Regulatory report","US EPA NONROAD population/sales (1998); CARB (2021) SORE SRIA (89% resident-owned); FAO/ILO forestry & logging employment (8.05M); Husqvarna Group Annual Report 2024 (dealer channel share); UN Comtrade unit values; Freedonia (2021, T5, qualitative)","https://dof.ca.gov/media/docs/forecasting/economics/major-regulations/major-regulations-table/SORE_Sep_2021_SRIA_ADA.pdf","Partial","High","Mean of heterogeneous proxies; state as such.",""),
 ("S78","Two-stroke oil held by owners (one-time)","ToolCapacity L8","Internal derivation","CARB SORE2020 (trimmer/blower stock/sales); US EPA NONROAD NR-006e (2-stroke outboards 8.92M US); ISMA snowmobile registrations; ICCT (2011) two-wheeler fleet; manufacturer reservoir capacities; retail bottle sizes (T6)","https://ww2.arb.ca.gov/sites/default/files/2020-09/SORE2020_Technical_Documentation_2020_09_09_Final_Cleaned_ADA.pdf","Partial","Medium","Litres held per unit is judgement.",""),
 ("S71","Saw chain annual production","ToolCapacity C7","Official statistics","UN Comtrade HS 820240 exports/imports 2022-23 incl. Switzerland mirror data; US Census Bureau international trade (HS10 8202.40 imports and exports, 2019-2025); Oregon Products spec sheets (loop mass); US CBP ruling HQ H322527 (scope); Blount International 10-K FY2014 (context)","https://comtradeapi.un.org/public/v1/preview/C/A/HS?period=2023&cmdCode=820240&flowCode=X ; https://www.customsmobile.com/rulings/docview?doc_id=HQ+H322527","Sourced","High","US domestic chain output unsourced (2-5 kt).",""),
 ("S72","Owner spare chains","ToolCapacity I7:K7","Peer-reviewed","Martin A. (2022) Chain Saw Chains: Analyzing Sharpening Options and Practices, Arboriculture & Urban Forestry 48(4):233","https://auf.isa-arbor.com/content/48/4/233","Partial","Low","",""),
 ("S73","Two-stroke oil annual production","ToolCapacity C8","Industry report","Kline via Lubes'n'Greases (6 Jul 2018) motorcycle oil 1.45 Mt; US EPA NR-005d; Hwang & Davis (2009) ORNL/TM-2009/222; FAO SOFIA 2024 fishing fleet; UN Comtrade 846781/846789","https://lubesngreases.com/lubereport-asia/motorcycle-oil-demand-to-grow ; https://info.ornl.gov/sites/publications/files/Pub21386.pdf","OPEN","High","Scope and soft-constraint decision owed; no direct published global 2T volume.","Replaces 1,177 (all motorcycle lubricant)."),
 ("S74","Battery pack annual production","ToolCapacity C11","Industry report","EVTank / Ivy Economic Research Institute China Power Tool Industry White Paper 2025 (2.63bn cells 2024); OPEI shipment data via Caitong Securities (2024); Chervon prospectus (F&S)","https://www.sohu.com/a/868971942_121155505","OPEN","Low","Scope (dedicated vs platform packs) owed.",""),
 ("S75","Circular saw blade annual production","ToolCapacity C12:C14","Official statistics","US imports HTS 8202.39.00.70 / .10, 8202.31 (Comtrade tariff-line, US Census data)","https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode=M&cmdCode=8202390070","Partial","High","Fleet-proportional split is an assumption.",""),
 ("S76","Bandsaw blade annual production","ToolCapacity C15","Official statistics","US imports HTS 8202.20.00.60 (Comtrade tariff-line) with unit-value exclusion of food blades","https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode=M&cmdCode=8202200060","Partial","Medium","Wood vs food split inferred.",""),
]

# R_Input_Tools preview (absolute units)
TOOLS_CUR = {}
with open(r"C:\Users\BursonTimothyD\Desktop\R\Woodchipping\Chipping V6 - R_Input_Tools.csv", encoding="utf-8") as f:
    for r in csv.DictReader(f):
        TOOLS_CUR.setdefault(r["tool_id"], float(r["installed_base_med"]))
SP2, SP1, SP3 = 0.14, 0.18, 0.75
AXE = 284e6
NEW_TOOLS = {
 "chainsaw_petrol": (155e6, "IB10"), "chainsaw_battery": (32.5e6, "IB11"), "chainsaw_corded": (32.5e6, "IB12"),
 "axe_splitting": (AXE*SP3/2, "IB18 x SP3 / 2"), "axe_felling": (AXE*SP3/2, "IB18 x SP3 / 2"),
 "axe_and_hatchet": (AXE*SP3/2, "same stock as felling axe"), "hatchet": (156e6, "IB19"),
 "bandsaw_industrial": (7e6*SP2, "IB17 x SP2 (0.14, flagged)"), "bandsaw_residential": (7e6*(1-SP2), "IB17 x (1-SP2)"),
 "skillsaw": (183e6, "IB14"), "dropsaw": (52e6, "IB15"),
 "tablesaw_residential": (25.5e6*(1-SP1), "IB16 x (1-SP1)"), "tablesaw_industrial": (25.5e6*SP1, "IB16 x SP1"),
 "woodchipper": (0.13e6, "IB20, 300 kW equivalents"), "woodsplitter": (8.2e6, "IB21"),
}

DECISIONS = [
 ("1","Chipper productivity in R_Input_Pathways.csv (P5)","The CSV carries 363.53 kg/h labelled 'portable segment'. The reference paper (Spinelli & Magagnotti 2014, 185-335 kW) reports 39-88 m3 loose chips/h (~10-30 t/h), and the workbook's own Productivity PR30 has 27,674 kg/h at 204.4 kW. The fleet here is expressed in 300 kW equivalents (0.13M) or 204.4 kW equivalents (0.19M) - pair it with the matching large-chipper throughput, not 363.5 kg/h.","High for P5"),
 ("2","Two-stroke oil owner-held stock - where it enters","New one-time input (110M L) or owner-spares term at 0.71 L per petrol chainsaw. With it, oil gives ~360 h per petrol saw vs ~52 h of chain - oil no longer binds.","Low now"),
 ("3","Battery share of electric chainsaws (IB08)","No T1 split exists anywhere; 0.5 is a value-share inference. Run 0.3-0.8 sensitivity.","Medium"),
 ("4","Chain spares wear-weighting (method change)","Round 4 recommends counting owner spares in new-chain equivalents (pro 0.5, residential 0.9) rather than whole chains; this needs a small formula change in ToolCapacity row 7. Without it the pool is 187M instead of 168M. Residential spares remain grade D (0.03-0.5).","High - chain binds"),
 ("5","SP2 industrial bandsaw share","Data suggest 0.14 (0.05-0.4) vs current 0.4.","Low"),
 ("6","SP3 axe type split","No data; axes non-binding.","None"),
 ("7","Re-run the model","Update R_Input_Tools.csv (preview tab) and regenerate pools from ToolCapacity.","-"),
 ("8","Workbook/CSV mismatch","Table saws: workbook K28 = 33.0M vs Tools CSV 30.78M; chippers: workbook 0.93M vs CSV 12,060. Resolve when applying this update.","-"),
]

# ---------------------------------------------------------------- write workbook
HDR = Font(bold=True, color="FFFFFF"); FILL = PatternFill("solid", fgColor="44546A")
FLAG = PatternFill("solid", fgColor="FCE4D6")
WRAP = Alignment(wrap_text=True, vertical="top")

def sheet(wb, name, headers, rows, widths, flag_col=None):
    ws = wb.create_sheet(name)
    ws.append(headers)
    for c in ws[1]:
        c.font = HDR; c.fill = FILL; c.alignment = WRAP
    for r in rows:
        ws.append(list(r))
    for i, w in enumerate(widths, 1):
        ws.column_dimensions[get_column_letter(i)].width = w
    for row in ws.iter_rows(min_row=2):
        for c in row: c.alignment = WRAP
        if flag_col is not None and "FLAG" in str(row[flag_col].value):
            for c in row: c.fill = FLAG
    ws.freeze_panes = "B2"
    return ws

wb = Workbook(); wb.remove(wb.active)

readme = wb.create_sheet("README")
lines = [
 "Fleet-size sourcing update for Chipping_V6R.xlsx",
 f"Compiled {ACCESSED}. Three research rounds, each checked by a critic. Round 3 followed user direction (chipper power-equivalents, owner-held 2T oil, pro/homeowner mix, battery 88M/yr).",
 "",
 "TABS",
 "  InstalledBase_update  One row per InstalledBase ID (IB01-IB21, SP1-SP3). 'Sheet and cell' says where the value goes.",
 "                        Recommended values follow the workbook's single-estimate rule; Low/High are a sensitivity range, not model inputs.",
 "  Lifetimes_stock       Stock lifespans (years) used in the installed-base derivations (Block 3 column E, IB09).",
 "  ToolCapacity_update   Consumable pools: annual production (ToolCapacity Section A column C) and related inputs.",
 "  Sources_update        Rows in the Sources-tab schema. S37-S53 rewritten in place; S71-S76 are new.",
 "  R_Input_Tools_preview installed_base_med per tool_id implied by the recommended values (absolute units).",
 "  Decisions_owed        Items where the evidence cannot settle the value - a modelling or scope call for the team.",
 "  Pool_check            Chain / oil / battery pool totals under the ToolCapacity rule, current vs recommended.",
 "  Chain_explainer       Why saw-chain production fell from 512M to 145M loops/yr, and what the round-4 spares work changed.",
 "  TRACEABILITY          Every value row lists DP IDs (DataPoints tab) and the source URLs behind them. Every DataPoints row has a URL,",
 "                        or NO SOURCE - ... stating the assumption; derived rows list the DP IDs they are built from (derived_from).",
 "                        Census API URLs need your own free key appended (&key=...) to re-run.",
 "  DataPoints            ONLY the data points that enter the final arithmetic (one row per input figure). Each value row's Data points used column gives the equation with [DP IDs]. The full research log is all_datapoints_linked.csv in this folder.",
 "",
 "GRADES (journal defensibility)",
 "  A  T1/T2 anchored and independently triangulated (none reached A)",
 "  B  T1 anchored, single method or one unsourced scaling step",
 "  C  dominated by assumptions - run as sensitivity",
 "",
 "TIERS: T1 official/regulatory, T2 peer-reviewed, T3 company filing, T4 industry association/trade press, T5 market report, T6 consumer web.",
 "",
 "STRUCTURAL CHANGES NEEDED IN THE WORKBOOK",
 "  Block 1: IB06/IB07 become INPUTs (units sold); IB01, IB02, IB04, IB05 retire. Electric stock is a cohort sum (INPUT 63M) x IB08.",
 "  Block 2: IB13 retires.",
 "  Block 3: revenue/price and Method B are replaced. Enter installed base as INPUT (K26:K33) with the derivation text, or restructure to",
 "           units-sold x stock-life. Where the value is a cohort / US-count scaling it is not simply F x E.",
 "  ToolCapacity C7, C8, C11-C15: new annual-production values.",
 "",
 "Evidence narratives, critiques and raw data points are in fleet_sources/ next to this file.",
 "US 10-digit import counts were obtained via UN Comtrade's public tariff-line endpoint (US-reported data; sums verified against HS6 totals).",
]
for l in lines: readme.append([l])
readme.column_dimensions["A"].width = 140

# ---- traceability: DP IDs and URLs per value
DP = {}
with open(os.path.join(HERE, "final_datapoints.csv"), encoding="utf-8") as f:
    DP_ROWS = list(csv.DictReader(f))
for r in DP_ROWS:
    DP[r["dp_id"]] = r
VMAP = {}
with open(os.path.join(HERE, "final_inputs_map.csv"), encoding="utf-8") as f:
    for r in csv.DictReader(f):
        VMAP[r["target_id"]] = (r["dp_ids"], "")

RETIRED = {"IB01","IB02","IB04","IB05","IB13"}
def trace(tid):
    if tid in RETIRED:
        return "", "RETIRED - no value carried; no source needed"
    ids, note = VMAP.get(tid, ("", "NOT MAPPED"))
    urls = []
    for i in ids.split():
        for u in DP.get(i, {}).get("url", "").split(" ; "):
            u = u.strip()
            if u and u not in urls:
                urls.append(u)
    if not urls and note:
        urls = [note]
    return ids, "\n".join(urls)

def with_trace(rows):
    out = []
    for r in rows:
        ids, urls = trace(r[0])
        out.append(tuple(r[:13]) + (ids, urls) + tuple(r[13:]))
    return out

H = ["ID","Metric","Sheet and cell","Current value","Recommended value","Low","High","Unit","Type","Grade","Status",
     "Data points used","Source ID","DP IDs (DataPoints tab)","Source URLs","Derivation","Note"]
W = [14,40,26,11,13,8,8,12,12,7,22,60,12,22,60,40,60]
sheet(wb, "InstalledBase_update", H, with_trace(IB), W, flag_col=10)
LIVES_T = []
for r in LIVES:
    ids, urls = trace(r[0])
    LIVES_T.append(tuple(r) + (ids, urls))
sheet(wb, "Lifetimes_stock", ["ID","Metric","Sheet and cell","Current","Recommended","Low","High","Unit","Grade","Basis","DP IDs","Source URLs"],
      LIVES_T, [22,36,22,9,12,8,8,6,7,60,22,60])
sheet(wb, "ToolCapacity_update", H, with_trace(POOLS), W, flag_col=10)
REG_URL = {}
with open(os.path.join(HERE, "source_urls_for_register.csv"), encoding="utf-8") as f:
    for r in csv.DictReader(f):
        REG_URL[r["source_id"]] = r["url"]
SOURCES = [tuple(x[:5]) + ((REG_URL.get(x[0]) or x[5]),) + tuple(x[6:]) for x in SOURCES]
sheet(wb, "Sources_update", ["ID","Parameter","Sheet and cell","Class","Citation","URL or DOI","Status","Impact","Action required","Notes"],
      [(s[0],s[1],s[2],s[3],s[4],s[5],s[6],s[7],s[8],s[9]) for s in SOURCES], [7,34,22,18,80,60,12,8,40,40])
for r in wb["Sources_update"].iter_rows(min_row=2):
    pass
tool_rows = []
for tid, cur in TOOLS_CUR.items():
    new, deriv = NEW_TOOLS[tid]
    tool_rows.append((tid, cur, round(new, 2), f"{(new/cur-1)*100:+.0f}%", deriv))
sheet(wb, "R_Input_Tools_preview", ["tool_id","installed_base_med (current CSV)","installed_base_med (recommended)","Change","Derivation"],
      tool_rows, [22,22,24,9,36])
sheet(wb, "Decisions_owed", ["#","Decision","What the evidence says","Model sensitivity"], DECISIONS, [4,36,100,20])

# Pool check: pool totals with the ToolCapacity rule (supply chain + owner spares + installed x wear)
WEAR = 0.5
def chain_pool(prod, installed):
    sc = prod*2/12; sp = installed*(0.1*2+0.9*0.1); iw = installed*WEAR
    return sc, sp, iw, sc+sp+iw
rows = []
sc, sp, iw, t = chain_pool(512.26, 139.78)
rows.append(("Chain - current workbook", 512.26, 139.78, round(sc,1), round(sp,1), round(iw,1), round(t,1), round(t*58.16/1000,2), round(t*58.16/139.78,1), "M chains; spares whole, on-saw x0.5; life 58.16 h"))
inst = 155 + 65; pro_saws = 0.10*inst; res_saws = inst - pro_saws
sc = 145*2/12; sp = pro_saws*1.5*0.5 + res_saws*0.1*0.9; iw = inst*0.5; t = sc + sp + iw
rows.append(("Chain - recommended (round 4)", 145, inst, round(sc,1), round(sp,1), round(iw,1), round(t,1), round(t*58.16/1000,2), round(t*58.16/inst,1), "M new-chain equivalents; spares wear-weighted; life 58.16 h"))
o = 1177.14*2/12
rows.append(("Two-stroke oil - current", 1177.14, 64.78, round(o,1), 0, 0, round(o,1), round(o*348.89/1000,2), round(o*348.89/64.78,1), "M L; 348.9 h/L"))
rows.append(("Two-stroke oil - recommended", 300, 155, 50.0, 110, 0, 160.0, round(160*348.89/1000,2), round(160*348.89/155,1), "M L incl. 110M L owner-held; 348.9 h/L"))
b0 = 38.82*2/12 + 60*2.5*WEAR
rows.append(("Battery - current", 38.82, 60, round(38.82*2/12,1), 0, round(60*2.5*WEAR,1), round(b0,1), round(b0*186.67/1000,2), round(b0*186.67/60,1), "M packs; 186.7 h/pack"))
b = 88*2/12 + 32.5*2.5*WEAR
rows.append(("Battery - recommended", 88, 32.5, round(88*2/12,1), 0, round(32.5*2.5*WEAR,1), round(b,1), round(b*186.67/1000,2), round(b*186.67/32.5,1), "M packs; 186.7 h/pack"))
sheet(wb, "Pool_check", ["Pool","Annual production","Installed saws (M)","Supply-chain stock","Owner spares / held","Installed x wear","TOTAL units","Pool hours (bn)","Hours per installed saw","Units / basis"],
      rows, [30,12,12,12,12,12,12,12,14,36])
ws = wb["Pool_check"]
ws.append([])
ws.append(["Reading: chain still binds first (~45 h per saw vs ~360 h of oil and ~320 h of battery). The recommended chain pool (168M new-chain equivalents) is 14% below the current 196M: production fell ~72%, but the larger fleet adds chains on saws and owner spares. Round-4 inputs: commercial share 0.10 per saw, 1.5 spares per professional saw, 0.1 per residential saw, spares wear-weighted (0.5 pro, 0.9 residential). Simplified: ToolCapacity also allocates pools between tools."])

EXPL = [
 ("What the workbook had", "512.26M saw-chain loops/yr (ToolCapacity C7), source not recorded; it supplied 85M of the 196M-chain pool via 2 months of supply-chain stock."),
 ("Check 1 - world trade", "World exports of HS 820240 are 31-37 kt/yr (UN Comtrade 2022-23), ~120-150M loops at ~0.25 kg per loop. 512M loops would be ~128 kt/yr, 3.5x all world trade in saw chain, at an implied ~$1.5 per loop vs ~$6 wholesale. The pattern matches a market-report revenue figure divided by an assumed unit price - the same failure mode as the revenue/price fleet estimates."),
 ("Check 2 - US counts", "US Census HS10: US imports ~13.4M loop-equivalents (2023) and US exports 3.1-4.5M items/yr; implied US consumption is 14-23% of a 145M world total, in line with the US share of the chainsaw fleet."),
 ("Check 3 - hours of use", "At the model's 58.16 h per chain, 512M loops = ~30bn saw-hours/yr, i.e. ~210 h per saw on the workbook's 140M-saw fleet - every saw working like a professional's. EPA NR-005d: residential saws 13 h/yr, commercial 303 h/yr. 145M loops = ~8.4bn h/yr, consistent with ~10-20% of saws in use being professional (independently estimated at ~13% in round 3)."),
 ("Why the pool barely moves", "Pool = supply-chain stock + owner spares + chains on saws x wear. Production only feeds the first. The recommended fleet is larger (220M vs 140M saws), so chains on saws and owner spares rise, and the total pool goes from 196M to ~198M chains. Hours per installed saw fall from ~81 to ~52 because more saws share the pool."),
 ("Round 4 - owner spares", "No survey of spare chains held exists. Professional guidance (FAO/ILO 1980, USFS, NWCG, FISA, HSE) supports 1-1.5 spares per professional saw; residential 0.1 is unsupported either way (range 0.03-0.5). Commercial share is 0.10 per saw across all 220M saws. Wear-weighting spares gives a pool of 168M new-chain equivalents, 14% below the current 196M."),
 ("What now matters for chain", "Chain life (58.16 h) and the on-saw wear state (0.5) drive ~65% of the pool; residential spares are the widest-range input. Production is well pinned (B)."),
]
sheet(wb, "Chain_explainer", ["Point","Explanation"], EXPL, [26,140])

# DataPoints: the linked, ID'd register
cols = list(DP_ROWS[0].keys())
dp_rows = [[r[k] for k in cols] for r in DP_ROWS]
ws = sheet(wb, "DataPoints", cols, dp_rows, [8,22,16,40,10,14,12,8,8,16,60,40,30,14,50,12,14,50,20,22])
ui = cols.index("url") + 1
for row in ws.iter_rows(min_row=2):
    u = str(row[ui-1].value or "")
    if u.startswith("http") and " " not in u:
        row[ui-1].hyperlink = u
        row[ui-1].font = Font(color="0563C1", underline="single")

# coverage report
missing = [r[0] for r in IB + POOLS + LIVES if not trace(r[0])[1] or trace(r[0])[1] == "NOT MAPPED"]
nolink = [r["dp_id"] for r in DP_ROWS if not (r["url"].startswith("http") or r["url"].startswith("NO SOURCE"))]
print("values without trace:", missing)
print("datapoints without link or explicit NO SOURCE:", nolink)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
wb.save(OUT)
print("wrote", OUT, "datapoints:", len(DP_ROWS))
