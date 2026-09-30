"""Source-traceability pass: builds all_datapoints_linked.csv, value_dp_map.csv,
source_urls_for_register.csv. Values are never touched; only url and derived_from."""
import csv, re, os
HERE = os.path.dirname(os.path.abspath(__file__))
rows = list(csv.DictReader(open(os.path.join(HERE, 'all_datapoints.csv'), encoding='utf-8')))
fields = list(rows[0].keys())
R = {r['dp_id']: r for r in rows}
orig = {k: v['url'] for k, v in R.items()}

TL = 'https://comtradeapi.un.org/public/v1/previewTariffline/C/A/HS?reporterCode=842&flowCode={f}&period={y}&cmdCode={c}'
CT = 'https://comtradeapi.un.org/public/v1/preview/C/A/HS?{rep}period={y}&cmdCode={c}&flowCode={f}&partnerCode=0'
CEN_I = 'https://api.census.gov/data/timeseries/intltrade/imports/hs?get={g}&time={y}-12&COMM_LVL=HS10{c}'
CEN_E = 'https://api.census.gov/data/timeseries/intltrade/exports/hs?get={g}&time={y}-12&COMM_LVL=HS10{c}'
EPA_NR006E = 'https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P10081T6.pdf'
EPA_GROWTH = 'https://nepis.epa.gov/Exe/ZyPDF.cgi?Dockey=P100UXJK.pdf'
SORE = 'https://ww2.arb.ca.gov/sites/default/files/2020-09/SORE2020_Technical_Documentation_2020_09_09_Final_Cleaned_ADA.pdf'
J = ' ; '

def yrs(a, b, excl=()):
    return [y for y in range(a, b + 1) if y not in excl]

def tl(codes, years, f='M'):
    return J.join(TL.format(f=f, y=y, c=','.join(codes)) for y in years)

def ct(code, years, f, rep=None):
    rp = f'reporterCode={rep}&' if rep else ''
    return J.join(CT.format(rep=rp, y=y, c=code, f=f) for y in years)

def cen_i(codes, years, g='I_COMMODITY,GEN_VAL_YR,GEN_QY1_YR,UNIT_QY1', cty=False):
    if cty: g = g + ',CTY_CODE,CTY_NAME'
    c = ''.join(f'&I_COMMODITY={x}' for x in codes)
    return J.join(CEN_I.format(g=g, y=y, c=c) for y in years)

def cen_e(codes, years, g='E_COMMODITY,ALL_VAL_YR,QTY_1_YR,DF', cty=False):
    if cty: g = g + ',CTY_CODE,CTY_NAME'
    c = ''.join(f'&E_COMMODITY={x}' for x in codes)
    return J.join(CEN_E.format(g=g, y=y, c=c) for y in years)

def eu_trade(prod, years, ind='SUPPLEMENTARY_QUANTITY', flow=1):
    return J.join(f'https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=EU27_2020&partner=EXT_EU27_2020&product={prod}&flow={flow}&indicators={ind}&time={y}' for y in years)

def eu_prodcom(prod, ind='PRODQNT'):
    return f'https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-059358?format=JSON&freq=A&reporter=EU27_2020&product={prod}&indicators={ind}'

# ---------------------------------------------------------------- 1a primary URL fixes
FIX = {
 # Comtrade tariff-line (US-reported HTS10); YYYY -> years actually used
 'DP051': tl(['8467220040'], yrs(2015, 2024)),
 'DP052': tl(['8467810000'], yrs(2015, 2024)),
 'DP053': tl(['8202403000'], yrs(2019, 2024)),
 'DP054': tl(['8202406030'], yrs(2015, 2024)),
 'DP055': tl(['8202406060'], yrs(2020, 2024)),
 'DP172': tl(['8467220020'], [2019, 2020, 2022, 2023, 2024]),
 'DP173': tl(['8467220020', '8467220040', '8467220070', '8467220090'], [2019, 2020, 2022, 2023, 2024]),
 'DP176': tl(['8465910047'], [2019, 2020, 2021, 2022, 2024]),
 'DP177': tl(['8465910036'], yrs(2019, 2024)),
 'DP180': tl(['8465910064', '8465910068'], [2019, 2020, 2021, 2022, 2024]),
 'DP181': tl(['8465910078'], [2019, 2020, 2021, 2022, 2024]),
 'DP183': tl(['8202390070'], [2019, 2020, 2021, 2022, 2024]),
 'DP184': tl(['8202390010'], [2019, 2020, 2021, 2022, 2024]),
 'DP185': tl(['8202310000'], [2019, 2020, 2021, 2022, 2024]),
 'DP187': tl(['8202200060'], yrs(2019, 2022)),
 'DP289': tl(['8465960015'], yrs(2019, 2023)),
 'DP290': tl(['8465960015', '8465960025', '8465960030', '8465960040', '8465960051'], yrs(2019, 2023)),
 'DP293': tl(['8465960025'], yrs(2019, 2023)),
 'DP295': tl(['8201406010'], yrs(2019, 2023)),
 'DP296': tl(['8201403000'], yrs(2019, 2023)),
 'DP297': tl(['8201406080'], yrs(2019, 2023)),
 'DP298': tl(['8201403000', '8201406010', '8201406080'], yrs(2020, 2023)),
 'DP299': tl(['8465910064'], yrs(2019, 2023)),
 'DP300': tl(['8465910064', '8465910068', '8465910012'], yrs(2019, 2023)),
 'DP301': tl(['8467220020'], [2021]),
 'DP302': tl(['8465910047'], [2023]),
 'DP303': tl(['8202390070'], yrs(2019, 2024)),
 'DP304': tl(['8202200060'], yrs(2020, 2024)),
 # US Census API: key removed (a free key must be appended as &key=... to run)
 'DP035': cen_i(['8467810000'], [2023], cty=True),
 'DP036': cen_i(['8467220040'], yrs(2017, 2025)),
 'DP037': cen_i(['8467810000'], yrs(2017, 2025)),
 'DP092': cen_i(['8202406030'], yrs(2019, 2025), g='I_COMMODITY,GEN_VAL_YR,GEN_QY1_YR,UNIT_QY1,AIR_WGT_YR,VES_WGT_YR'),
 'DP093': cen_i(['8202406060'], yrs(2019, 2025)),
 'DP094': cen_i(['8202403000'], yrs(2019, 2025)),
 'DP095': cen_e(['8202400000'], yrs(2019, 2025)),
 'DP096': cen_i(['8202406030'], [2023], g='I_COMMODITY,GEN_VAL_YR,GEN_QY1_YR,VES_WGT_YR', cty=True),
 'DP130': cen_i(['8202406030', '8202406060', '8202403000'], yrs(2022, 2024)) + J + cen_e(['8202400000'], yrs(2022, 2024)),
 'DP131': cen_e(['8202400000'], [2023], g='E_COMMODITY,ALL_VAL_YR,QTY_1_YR,VES_WGT_YR,AIR_WGT_YR', cty=True),
 'DP246': cen_i(['8465960015'], yrs(2015, 2024)),
 'DP247': cen_i(['8201403000', '8201406010', '8201406080'], yrs(2015, 2024)),
 'DP266': cen_i(['8465960025'], [2024], cty=True),
 'DP267': cen_e(['8465960025'], [2024]),
 'DP268': cen_i(['8436800020'], [2024], cty=True),
 'DP269': cen_i(['8465960015'], yrs(2014, 2024)),
 'DP270': cen_i(['8201406010', '8201403000', '8201406080'], yrs(2014, 2024)),
 # Comtrade annual HS6 (bare endpoints made reproducible)
 'DP020': ct('846781', yrs(2021, 2023), 'M'),
 'DP044': ct('846781', yrs(2021, 2023), 'M'),
 'DP124': ct('846789', [2023], 'X', 156),
 'DP147': ct('846722', [2019, 2022], 'M', 842) + J + ct('846722', [2019, 2022], 'M'),
 'DP150': ct('846722', [2019, 2022], 'X', 484),
 'DP156': ct('846591', [2019, 2022], 'M', 842) + J + ct('846591', [2019, 2022], 'M'),
 'DP164': ct('820239', [2022], 'M', 842),
 'DP165': ct('820231', [2019, 2022], 'X'),
 'DP167': ct('820220', [2022], 'M', 842) + J + ct('820220', [2022], 'X', 842),
 'DP168': ct('820220', [2022], 'X'),
 'DP225': ct('846596', [2019], 'X'),
 'DP226': ct('846596', [2021], 'X'),
 'DP227': ct('846596', [2022], 'X'),
 'DP228': ct('846596', [2023], 'X'),
 'DP229': ct('846596', [2022], 'M', 842),
 'DP232': ct('820140', [2022], 'X'),
 'DP233': ct('820140', [2022], 'M', 842),
 'DP241': ct('846596', [2008], 'X'),
 'DP242': ct('846596', [2010], 'X'),
 'DP243': ct('846596', [2011], 'X'),
 'DP244': ct('846596', [2024], 'X'),
 'DP259': ct('843680', [2022], 'X', 156),
 'DP276': ct('820140', [2021], 'X', 156),
 'DP277': ct('820140', [2021], 'X', 842),
 'DP280': ct('846596', yrs(2012, 2023), 'X'),
 'DP281': ct('846596', [2022], 'M'),
 # Eurostat bare endpoints
 'DP016': eu_trade('84672210', yrs(2018, 2025)) + J + eu_trade('84672210', yrs(2018, 2025), flow=2),
 'DP148': eu_trade('84672230', [2019, 2022]),
 'DP149': eu_prodcom('28241125'),
 'DP157': eu_trade('84659110,84659120,84659190', [2019, 2022]),
 'DP162': eu_trade('84659110', [2019, 2022], ind='SUPPLEMENTARY_QUANTITY,QUANTITY_IN_100KG'),
 'DP169': eu_prodcom('25732020'),
 'DP230': eu_prodcom('28491275'),
 # local-file / placeholder references -> public documents
 'DP122': EPA_NR006E,
 'DP123': SORE,
 'DP125': EPA_NR006E,
 'DP219': 'https://doi.org/10.3390/f15071101',
 'DP287': EPA_GROWTH,
 'DP308': EPA_GROWTH,
 'DP309': EPA_NR006E,
 # dead / blocked links replaced (original kept second where it is only bot-blocked)
 'DP115': 'https://doi.org/10.4060/cd0683en ; https://openknowledge.fao.org/handle/20.500.14283/cd0683en',
 'DP279': 'https://hts.usitc.gov/reststop/file?release=currentRelease&filename=Chapter%2082 ; ' + orig['DP279'],
}

# ---------------------------------------------------------------- 1b derived rows
# dp -> (inputs, assumption text or None)
DER = {
 'DP056': ('DP053 DP054 DP055 DP110 DP082 DP005 DP006', 'US fleet ~41M (petrol ~18M + electric ~23M) from chainsaw team'),
 'DP057': ('DP051 DP036 DP058 DP315', 'pre-2015 cohorts 1.0-1.6M/yr; -15% for pole saws/re-exports'),
 'DP069': ('DP063 DP060 DP061 DP064 DP065 DP066 DP067', 'domestic retention 5-15 kt (US, China, Brazil)'),
 'DP082': ('DP063 DP060 DP061 DP077 DP078 DP106 DP108 DP064 DP065 DP066 DP067 DP110', 'domestic retention ~10 kt; 5-15% harvester chain/sets deduction'),
 'DP088': ('DP078 DP079 DP086 DP087', 'commercial shares 15/25/30% and 25:1-50:1 mix ratio; trimmer/blower/other sales split'),
 'DP090': ('DP088 DP083 DP112 DP071 DP072 DP114 DP089 DP115', 'other recreational 20 M L/yr; outboard 2T share'),
 'DP091': ('DP121', '7-10 cells per pack; 0.7-0.8 chainsaw-capable platforms; 0.3-0.5 brand-match factor'),
 'DP097': ('DP063 DP060 DP061 DP077 DP078 DP106 DP108 DP092 DP093 DP094 DP095 DP096 DP110', 'domestic retention ~10 kt; 0.90 non-loop deduction'),
 'DP102': ('DP044 DP021 DP022 DP052 DP009 DP024 DP079', 'non-chainsaw 2-stroke stock/sales ~9 yr; ~28M/yr non-chainsaw sales'),
 'DP104': ('DP102 DP103 DP098 DP099 DP100 DP101 DP122 DP125 DP126', 'litres held per unit by segment'),
 'DP110': ('DP067', '100 ft reel; drive-link spacing = 2 x pitch (3/8 in); 72 DL loop'),
 'DP111': ('DP060 DP061 DP063 DP077 DP108 DP064 DP065 DP066 DP067 DP110', 'domestic retention 5-15 kt; 0.24-0.25 kg/loop'),
 'DP116': ('DP074 DP073 DP086', 'chainsaw share of roundwood 30-45%; 0.3-0.6 L fuel/m3; 40-50:1 mix; 10-30 M L residential/arborist'),
 'DP117': ('DP112 DP113 DP114 DP115 DP116 DP088', 'segment 2T shares; other handheld OPE 40 M L'),
 'DP129': ('DP102 DP103 DP098 DP099 DP100 DP101 DP122 DP123 DP124 DP125 DP126 DP127 DP128', '0.18 L on hand per handheld/lawn unit; handheld/lawn fleet 340M'),
 'DP151': ('DP144 DP145 DP148 DP149 DP150', 'circular share of 846722 = EU import mix 0.281/0.211'),
 'DP152': ('DP151 DP141', None),
 'DP153': ('DP140 DP143 DP139 DP144 DP146', 'US share of world = US share of China exports (0.36); ownership rate constant since 2001'),
 'DP158': ('DP133 DP154 DP155 DP156', 'US share 0.34'),
 'DP159': ('DP154 DP155 DP133 DP135 DP177 DP156', None),
 'DP160': ('DP154 DP155 DP157 DP141', 'mitre life 12 yr borrowed from circular saw'),
 'DP161': ('DP154 DP155 DP157 DP142', None),
 'DP166': ('DP163 DP165', 'US share of world 820231 imports by mass 23.6%'),
 'DP174': ('DP172 DP141 DP133 DP135 DP137 DP140 DP143', None),
 'DP175': ('DP144 DP145 DP147 DP150 DP200 DP148 DP173 DP197 DP198 DP141 DP174 DP153', 'China domestic share from LeadLeo (T5)'),
 'DP178': ('DP176 DP141 DP133 DP135 DP137', 'miter life 12 yr borrowed from circular saw'),
 'DP179': ('DP178 DP154 DP155 DP156 DP177 DP135 DP159', None),
 'DP186': ('DP183 DP174 DP153 DP156 DP158', 'US share of circular-type saw fleet 0.33 (0.30-0.40)'),
 'DP188': ('DP187', 'US share 0.33 (0.30-0.40)'),
 'DP196': ('DP166 DP164 DP184 DP185 DP193', 'share of steel blades that are metal-cutting ~0.5'),
 'DP201': ('DP144 DP145 DP148 DP200 DP198 DP141 DP137', 'China-domestic circular share = export mix'),
 'DP202': ('DP147 DP140 DP143 DP144 DP198', 'US exports 0.88M (not a separate row)'),
 'DP209': ('DP205 DP206 DP207', 'large-chipper fleet scales with industrial roundwood (FAO GFP 2023 is this row\'s own source)'),
 'DP210': ('DP208', 'fleet scales with industrial roundwood (FAO GFP 2023 is this row\'s own source)'),
 'DP212': ('DP211 DP189', 'CA households ~13.1M (CA DOF E-5, not re-verified)'),
 'DP222': ('DP221 DP189', 'CA households ~13.1M (CA DOF E-5, not re-verified)'),
 'DP234': ('DP232 DP233', '18-yr axe life (workbook, unsourced)'),
 'DP238': ('DP237 DP235', 'Malawi axe-ownership rate transferred to all farms worldwide'),
 'DP245': ('DP225 DP226 DP227 DP228 DP241 DP242 DP243 DP244 DP280 DP224 DP284', 'pre-2008 flow 0.3M/yr; 2015-17 China imputed 0.57M/yr'),
 'DP248': ('DP276 DP232 DP233', 'two-component mass mixture (machete 0.51 kg, axe 1.07 kg)'),
 'DP249': ('DP276 DP248 DP232 DP233', 'axe life 10-18 yr (unsourced)'),
 'DP250': ('DP275 DP272 DP273 DP274 DP231', '4.7/4.5 persons per household; urban ownership ~20%; high-income wood users 30-60M'),
 'DP251': ('DP250', '1.5 axes per owning household (range 1-2)'),
 'DP254': ('DP205 DP206 DP207 DP253', None),
 'DP255': ('DP204 DP253', None),
 'DP256': ('DP286 DP285 DP189', 'CA households ~13.1M'),
 'DP257': ('DP254 DP307', 'US share of world GDP ~0.25 (World Bank WDI, this row\'s own source)'),
 'DP258': ('DP255 DP256 DP257', 'US GDP share 0.25; lower residential ownership outside US'),
 'DP262': ('DP204 DP253', None),
 'DP263': ('DP205 DP206 DP207 DP253', None),
 'DP264': ('DP205 DP206 DP207 DP253', None),
 'DP265': ('DP262 DP263 DP264 DP260', 'chipper output linear in power'),
 'DP278': ('DP276 DP232 DP233', '18-yr axe life (unsourced)'),
 'DP284': ('DP221 DP223', None),
 'DP291': ('DP245 DP290', 'untraded domestic x1.2; re-export correction x0.9'),
 'DP292': ('DP225 DP226 DP227 DP228 DP244 DP290', None),
 'DP294': ('DP293', 'small-chipper life 5-9 yr; US share 0.25-0.40'),
 'DP298': ('DP295 DP296 DP297', None),
 'DP300': ('DP299 DP180', 'industrial life ~2x consumer'),
 'DP309': ('DP207 DP308', None),
 'DP311': ('DP305 DP310 DP260', '100-200M m3 unrecorded forest/arborist energy chips'),
 'DP312': ('DP262 DP263 DP264 DP265 DP309 DP306 DP307 DP257 DP256', '40% of >=25 hp classes removed as stump/horizontal/tub grinders (judgement, 20-60%)'),
 'DP316': ('DP315 DP058 DP030 DP031 DP318 DP032 DP033 DP034 DP319', 'pro share p = 0.25 (mean of converted proxies)'),
 'DP317': ('DP316 DP044 DP021 DP022 DP040 DP052', 'IB06 = 15M includes US domestic 0.4M + other 0.3M (unsourced)'),
 'DP318': ('DP031 DP315 DP058', None),
 'DP319': ('DP038', 'dealer:retail unit price ratio r = 3-5'),
}
ASSUME = {
 'DP103': 'owner-held 2T oil ~0.18 L per handheld/lawn unit (judgement from retail bottle sizes; no survey found)',
 'DP271': 'PTO (tractor-driven) and stationary mill chippers - no population source found; excluded from fleet',
 'DP313': 'PTO tractor chippers ~20-50k units x ~100 kW = 7-17k equiv-300 kW (critic order-of-magnitude)',
 'DP314': 'stationary mill chippers ~2-5k machines, ~2-13k equiv-300 kW (critic order-of-magnitude on FAOSTAT volumes)',
}

for k, v in FIX.items():
    R[k]['url'] = v

def is_http(u):
    return u.strip().startswith('http')

resolved = {}
def resolve(dp, stack=()):
    if dp in resolved: return resolved[dp]
    if dp in stack: return []
    r = R[dp]
    out = []
    if dp in DER:
        own = r['url'] if is_http(r['url']) and dp not in ('DP309',) else ''
        if dp in FIX: own = FIX[dp]
        if own: out += [x.strip() for x in own.split(' ; ')]
        for i in DER[dp][0].split():
            out += resolve(i, stack + (dp,))
    elif dp in ASSUME:
        out = []
    else:
        out = [x.strip() for x in r['url'].split(' ; ') if is_http(x)]
    seen = []
    for u in out:
        if u and u not in seen: seen.append(u)
    resolved[dp] = seen
    return seen

for dp, (ins, asm) in DER.items():
    R[dp]['derived_from'] = ins + (f' ; ASSUMPTION: {asm}' if asm else '')
for dp in DER:
    R[dp]['url'] = J.join(resolve(dp))
for dp, txt in ASSUME.items():
    R[dp]['url'] = f'NO SOURCE - assumption: {txt}'
    R[dp]['derived_from'] = 'ASSUMPTION: ' + txt

# ---------------------------------------------------------------- 1d checks
bad = []
for r in rows:
    u = r['url']
    if not (u.startswith('http') or u.startswith('NO SOURCE')): bad.append((r['dp_id'], 'nohttp', u[:80]))
    if re.search(r'[?&]key=', u) or 'REDACT' in u or 'YYYY' in u or 'XXXX' in u: bad.append((r['dp_id'], 'key/placeholder', u[:80]))
    tier = r['tier'].lower()
    if ('deriv' in tier or 'assum' in tier) and not r['derived_from']: bad.append((r['dp_id'], 'derived w/o derived_from', tier))
print('problems:', bad)

with open(os.path.join(HERE, 'all_datapoints_linked.csv'), 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=fields); w.writeheader(); w.writerows(rows)
changed = [r['dp_id'] for r in rows if r['url'] != orig[r['dp_id']]]
print('url changed:', len(changed), 'derived_from filled:', sum(1 for r in rows if r['derived_from']))

# ---------------------------------------------------------------- 2 value -> DP map
VMAP = [
 ('IB06', 'DP044 DP020 DP011 DP015 DP013 DP012 DP043 DP021 DP042 DP022 DP040 DP052 DP037', '15 M/yr = de-duplicated traded 10.35M + China domestic 3.1M (T5, DP021/DP042) + EU-made sold in EU 0.8M + US domestic 0.4M + other 0.3M. US domestic 0.4M and other 0.3M: NO SOURCE - assumption.'),
 ('IB07', 'DP014 DP023 DP041 DP051 DP036', '10 M/yr = EU apparent consumption 3.7-4.5M + US 3.75M (tariff-line) + rest of world ~2M (NO SOURCE - assumption).'),
 ('IB08', 'DP027 DP118', '0.5: Frost & Sullivan cordless share of electric OPE value (77%) converted to units with an estimated price ratio and lagged for stock (conversion is an assumption). No T1 source splits battery vs corded chainsaws.'),
 ('NEW_pro_share', 'DP030 DP031 DP318 DP032 DP033 DP320 DP034 DP035 DP038 DP319 DP039', '0.25 = mean of converted proxies (~0.22) rounded up for non-US forestry; the rounding-up step is judgement.'),
 ('IB09', 'DP315 DP058 DP316 DP321 DP009 DP318', '10.35 petrol = 0.75 x 11.9 + 0.25 x 5.7 (CARB Table C2 integrals, DP058/DP315); electric 8.5 (DP058). Supersedes 12.7 (DP024/DP045).'),
 ('IB10', 'DP317 DP316 DP044 DP021 DP022 DP052 DP001 DP005 DP025', '155M = IB06 15 x IB09 10.35 (DP317). DP001/DP005/DP025 are cross-checks only.'),
 ('IB11', 'DP016 DP057 DP051 DP036 DP014 DP027 DP118', '32.5M = electric stock ~65M (EU ~25M DP016 cohort; US ~25M DP057 cohort; rest of world ~15M NO SOURCE - assumption) x IB08 0.5.'),
 ('IB12', 'DP016 DP057 DP051 DP036 DP014 DP027 DP118', '32.5M = electric stock ~65M x (1 - IB08). Rest-of-world 15M is NO SOURCE - assumption.'),
 ('IB14', 'DP175 DP144 DP145 DP147 DP150 DP200 DP148 DP173 DP197 DP198 DP141 DP174 DP139 DP140 DP143 DP201 DP202', '183M = mean of flow x life (174M) and US stock / US share (192M) (DP175). China domestic share is T5 (DP197/DP198).'),
 ('IB15', 'DP176 DP302 DP141 DP154 DP155 DP156 DP177 DP135 DP133 DP178 DP179', '52M final-critic value: 2019-24 mean of US miter imports (DP176 + DP302 for 2023) 1.80M x 12 x 0.95 / US share 0.34-0.465, cross-checked by miter:table ratio. 12-yr life borrowed from circular saw (assumption).'),
 ('IB16', 'DP133 DP154 DP155 DP156 DP135 DP137 DP158 DP159', '25.5M = CPSC US 10.04M in use / US share 0.34-0.465.'),
 ('IB17', 'DP154 DP155 DP157 DP142 DP161 DP299 DP180', '7M = mean of trade-share route (7.7M, DP161) and US tariff-line route (DP299 .64 imports x 15 yr / US share).'),
 ('IB18', 'DP275 DP272 DP273 DP274 DP231 DP250 DP251 DP232 DP233 DP276 DP248 DP249 DP295 DP296 DP297 DP298', '290M = 0.45bn axes+hatchets x workbook axe share 1142/1770. Axes per household (1.5), axe life (14 yr) and the axe:hatchet split are NO SOURCE - assumption.'),
 ('IB19', 'DP275 DP272 DP273 DP274 DP231 DP250 DP251 DP232 DP233 DP276 DP248 DP249 DP295 DP296 DP297 DP298', '160M = 0.45bn x 628/1770. Hatchet:axe split (workbook ratio) is NO SOURCE - assumption; no source separates hatchets.'),
 ('IB20', 'DP312 DP262 DP263 DP264 DP265 DP309 DP308 DP253 DP305 DP306 DP307 DP260 DP310 DP311 DP257 DP256 DP286 DP285 DP313 DP314', '0.13M equivalent 300 kW units (DP312). 40% grinder removal is judgement (NO SOURCE - assumption); PTO/mill chippers excluded (DP313/DP314 assumptions). Capacity floor 12-20k (DP311).'),
 ('IB21', 'DP291 DP245 DP290 DP289 DP292 DP225 DP226 DP227 DP228 DP241 DP242 DP243 DP244 DP280 DP224 DP284', '8.2M = 10.0M traded survivors x 0.758 log-splitter share x 1.2 domestic x 0.9. The x1.2 untraded domestic factor is NO SOURCE - assumption.'),
 ('SP1', 'DP134', '0.18 = cabinet saws 1.46M of 8.2M US saws in use 2017 (CPSC SNPR).'),
 ('SP2', 'DP300 DP299 DP180 DP162', '0.12 = ~7% industrial share of US band-saw import units x ~2 longer industrial life. Life ratio is NO SOURCE - assumption.'),
 ('SP3', '', 'NO SOURCE - assumption: 0.75 of axes are splitting/felling (team assumption; no data found; non-binding).'),
 ('POOL_chain', 'DP097 DP060 DP061 DP063 DP077 DP078 DP106 DP108 DP092 DP093 DP094 DP095 DP096 DP130 DP131 DP110 DP056 DP111 DP064 DP065 DP066 DP067', '145M loops/yr (DP097). Domestic retention ~10 kt (US domestic chain output 2-5 kt) is NO SOURCE - assumption.'),
 ('POOL_two_stroke_oil', 'DP090 DP088 DP083 DP112 DP071 DP072 DP114 DP089 DP115 DP086 DP087 DP078 DP079 DP117 DP116', '300M L/yr (DP090). Other recreational 20M L and commercial-share inputs are NO SOURCE - assumption. Critic alternative 210 (DP117).'),
 ('POOL_two_stroke_oil_ownerstock', 'DP129 DP102 DP103 DP098 DP099 DP100 DP101 DP122 DP123 DP124 DP125 DP126 DP127 DP128', '110M L (DP129). Litres held per unit 0.18 (DP103) is NO SOURCE - assumption (judgement).'),
 ('POOL_battery', 'DP121 DP091 DP075 DP119', '88M packs/yr = DP091 70M (on 2023 cells 2.10bn = 2.63/1.254 from DP121) x 2.63/2.10. Cells per pack, platform share and brand-match factor are NO SOURCE - assumption. Floor 27M from DP075/DP119.'),
 ('POOL_blade_skillsaw', 'DP303 DP183 DP193 DP186 DP175 DP179 DP133', '25.6M = 12.06M (DP303) / US share 0.33 = 36.5M x 183/260.5. US share 0.33 and fleet-proportional split are NO SOURCE - assumption.'),
 ('POOL_blade_dropsaw', 'DP303 DP183 DP193 DP186 DP175 DP179 DP133', '7.3M = 36.5 x 52/260.5. US share and fleet split are NO SOURCE - assumption.'),
 ('POOL_blade_tablesaw', 'DP303 DP183 DP193 DP186 DP175 DP179 DP133', '3.6M = 36.5 x 25.5/260.5. US share and fleet split are NO SOURCE - assumption.'),
 ('POOL_blade_bandsaw', 'DP187 DP304 DP194 DP188', '13M ~ 4.03M non-food blades (DP304) / US share 0.33 = ~12M. US share and wood/food split by unit value are NO SOURCE - assumption / inference.'),
 ('POOL_knives_woodchipper', 'DP217 DP218 DP219', '2 knives/chipper (Spinelli & Magagnotti 2014, industrial 2-10); no source for portable chippers.'),
 ('Life_chainsaw_petrol', 'DP316 DP315 DP058 DP318', '10.35 yr (see IB09).'),
 ('Life_chainsaw_electric', 'DP058 DP315 DP009 DP321', '8.5 yr (CARB Table C2 electric).'),
 ('Life_circular', 'DP141', '12 yr, CPSC 2003 Table 1 (no published method).'),
 ('Life_mitre', 'DP141', '12 yr borrowed from circular saw - NO SOURCE - assumption for mitre saws specifically.'),
 ('Life_table', 'DP137 DP138 DP133 DP135', '12 yr: CPSC 2023 SNPR 12.1 sales-weighted; stock/flow 11.5.'),
 ('Life_band', 'DP142', '15 yr, CPSC 2003 (no published method).'),
 ('Life_axe', 'DP240', 'NO SOURCE - assumption: 14 yr (mid of 10-18). DP240 (Fiskars 25-yr warranty) is context only, not a life estimate.'),
 ('Life_chipper', 'DP214 DP215 DP263 DP264 DP265', '25 yr: EPA NR-005d median lives weighted by kW (weighting is this analysis).'),
 ('Life_splitter', 'DP224 DP284', '12 yr within T1 bracket 7.6 (EPA NR-005d) to 14.3 (CARB stock/sales).'),
]
with open(os.path.join(HERE, 'value_dp_map.csv'), 'w', newline='', encoding='utf-8') as f:
    w = csv.writer(f); w.writerow(['target_id', 'dp_ids', 'notes'])
    for t, d, n in VMAP:
        for i in d.split(): assert i in R, i
        w.writerow([t, d, n])

# ---------------------------------------------------------------- 3 register URLs
REG = [
 ('S34', 'https://doi.org/10.1016/j.biombioe.2014.04.016'),
 ('S48', 'https://www.nature.com/articles/s41467-021-26036-x ; https://www.resakss.org/sites/default/files/Malawi%20NSO%202012%20Integrated%20Household%20Survey%202010%20-%202011%20-%20Household.pdf ; https://microdata.worldbank.org/index.php/catalog/2936 ; https://documents1.worldbank.org/curated/en/344201591693425413/pdf/2015-2016.pdf ; '
         + ct('820140', [2022], 'X') + ' ; ' + ct('820140', [2021], 'X', 156)),
 ('S52', tl(['8465910064', '8465910068', '8465910012'], yrs(2019, 2023))),
 ('S53', 'NO SOURCE - assumption: share of axes that are splitting or felling (0.75) is a team assumption; no data found'),
]
with open(os.path.join(HERE, 'source_urls_for_register.csv'), 'w', newline='', encoding='utf-8') as f:
    w = csv.writer(f); w.writerow(['source_id', 'url']); w.writerows(REG)
print('done')
