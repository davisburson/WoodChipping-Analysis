# IB06 input A: non-EU, non-China importers of HS 846781, with the kg/unit rule.
# Data: Comtrade preview JSON saved from the IB06 card links (m_2022.json, m_2023.json).
import json, sys
EU = {40,56,100,191,196,203,208,233,246,251,276,300,348,372,380,428,440,442,470,528,616,620,642,703,705,724,752}
EXCL = EU | {156}          # EU27 (input B/D) and China (input C) are covered elsewhere
K = 5.8                    # kg per saw, China 2023 exports 62,169,907 kg / 10,694,869 units
for f in sys.argv[1:]:
    recs = [r for r in json.load(open(f))['data'] if r['reporterCode'] not in EXCL]
    total = changed = 0
    for r in recs:
        q, w = r['qty'] or 0, r['netWgt'] or 0
        if q > 0 and w > 0 and not 3 <= w / q <= 10:
            total += w / K; changed += 1
        else:
            total += q
    print(f, len(recs), 'reporters', changed, 'changed', round(total))
