# Final-inputs trace: flags (round 2, after PM decisions)

`build_final_inputs.py` builds this trace from `all_datapoints_linked.csv` and the final equations.

## Summary
- **Targets:** 40.
- **Data points kept from the original 338:** 102.
- **New rows:**
  - DP339-DP376 were created in round 1.
  - DP377-DP399 were created for the PM decisions.
- **Total rows:** 163.

`build_update.py` was patched to match (backup: `build_update_prefinal.bak`):
- The "Data points used" field in IB/POOLS, and the "Basis" field in LIVES, now holds the equation text from `final_inputs_map.csv`.
- Recommended values were updated to match the equations.
- The NEW_TOOLS axe/hatchet/SP2 constants, the S52 and Decisions text, and the SP2 and bandsaw-blade notes were updated.
- Pool_check needed no change: the chain, oil and battery totals are unchanged.

## 1. Final values that changed

| Target | Was | Now | Why |
|---|---|---|---|
| IB18 axes | 290M | **284M** | 0.44bn (true mean of 0.42 and 0.46) x 1142.1/1770.3 |
| IB19 hatchets | 160M | **156M** | 0.44bn x 628.2/1770.3 |
| POOL_blade_bandsaw | 13 | **12** | 4.03 / 0.33 = 12.2 |
| SP2 industrial bandsaws | 0.12 | **0.14** | The earlier "x ~2 -> 0.10-0.15, central 0.12" was not arithmetic. Flow-to-stock with f = 0.0755 and a life ratio of 2 gives 0.151 / 1.076 = 0.14. |
| R_Input_Tools preview (follow-on) | | | axe_splitting / axe_felling / axe_and_hatchet = 284M x 0.75 / 2 = 106.5M each; hatchet 156M; bandsaw_industrial = 7M x 0.14 |

## 2. Values recomputed but unchanged

| Target | Result |
|---|---|
| IB11 / IB12 | 32.5M each. The electric stock is 65M: EU 25 (DP379) + US 25 (DP381, the round-3 Census cohort, which supersedes DP057's 23M) + RoW 15. |
| Owner-held 2T oil | Recomputed on 155M saws: 109.3 -> **110M L** (DP397 replaces DP129). |
| IB20 | 0.13M (132.7k). The prose now carries the multipliers actually used: LPG x1; C = 74,460 and D = 37,928; D x6.1 FAO chip share; world 214.1k before the 40% grinder removal. |
| Life_chipper | Recomputed on the final IB20 weights (LPG x1, D x6.1, 40% of C and D removed): **25.1 -> 25 yr**, unchanged. |
| POOL_battery | Now written on the 2024 basis: 2,630M cells / 9 cells per pack x 0.75 x 0.4 = 87.7 -> **88**. The same factors on 2.10bn give 70 (DP392-DP396 replace DP091/DP121). |
| NEW_pro_share / IB09 / IB10 | Now use the re-converted rows DP382 (0.35) and DP383 (0.23). The mean is still 0.22 -> 0.25, so 10.35 yr and 155M stand. |
| IB15 / IB17 / POOL_chain / circular blade pools | Unchanged. They now use clean rows DP384, DP385/DP386, DP389/DP390 and DP391. |

## 3. Stale or mixed rows replaced (dropped from the set)

| Old row | Replaced by | Change |
|---|---|---|
| DP023 | DP379 (EU stock 25) + DP041 (production) | Mixed row split |
| DP036 | DP380 (US imports 2017-25, 29.95M) + DP381 (US stock 25) | Mixed row split |
| DP302, DP176 | DP384 | Miter saw imports, 2019-24 mean 1.80 |
| DP299, DP180 | DP385 (0.147) and DP386 (0.004) | |
| DP273, DP274 | DP387 (45.5) and DP388 (40.7) | National values replaced by the rural values actually used |
| DP077 | DP389 | Swiss-reported exports 13.35 kt; the mirror data remain only as corroboration |
| DP096 | DP390 (0.255 kg per loop, net) | DP096 is now used only as the gross kg/m input |
| DP303 | DP391 (12.06) | |
| DP263, DP264, DP206 | DP398, DP399 | LPG duplicate removed |
| DP307 | DP306 | Life_chipper now uses the x6.1 FAO chip share, not the x5.5 roundwood share |
| DP057, DP016 | none | Not in the arithmetic; dropped |
| DP129, DP091, DP121, DP300 | none | Superseded |

Rows DP032, DP033 and DP038 are kept only as raw inputs:
- DP032 supplies stock share f = 0.107.
- DP033 supplies 8.05M workers.
- DP038 supplies the 40% value share.

The converted numbers come from DP382, DP383 and DP319. Their stale value_model_unit entries are not used.

## 4. Remaining flags

- **DP022:** the EU-made 0.8M is judgement below the 1.09M upper bound. No change.
- **DP248:** the value is 0.66, but its derivation and the critic both give f = 0.65, which is what the equation uses.
- **DP250:** the `derived_from` field still lists DP273/DP274. The arithmetic uses the rural figures, now in DP387/DP388.
- **DP349:** the 2022 EU production of 2.16M has no locator for its 28241127 component.
- **DP290 (0.758):** treated as a leaf row. The .30/.40/.51 denominator suffixes have no rows.
- **POOL_chain_total:** there is no "fleet spares" term (G7 = 0). This is unconfirmed.
- **Life_chipper:** the equation text in LIVES replaced the caveat that calendar life would be 2-4x shorter at the paper's 500-2,500 h/yr.
- **build_update.py was not executed.** It would overwrite `Fleet_Size_Sources_Update.xlsx`. Only a syntax check (`ast.parse`) was run.

## 5. Inputs that remain NO SOURCE assumptions

**Round 1 (27 rows):**

| Row(s) | Assumption |
|---|---|
| DP341 | Pro-share rounding |
| DP342, DP343 | IB06 US domestic and other domestic sales |
| DP345 | IB07 rest-of-world sales |
| DP346, DP347 | IB08 price ratio and stock lag |
| DP348 | Rest-of-world electric stock 15M |
| DP353 | Industrial bandsaw life ratio x2 |
| DP354 | Blade US share 0.33 |
| DP356, DP357 | Chain retention 10 kt and 0.90 loop share |
| DP358, DP359 | Residential spares 0.1 and residential spare wear 0.9 |
| DP361-DP365 | 2T oil segments |
| DP366-DP368 | Axes per household, axe:hatchet ratio, axe life |
| DP370, DP371 | Residential chipper x3 and 40% grinder removal |
| DP372-DP374 | Splitter x1.2, x0.9, 12-yr life |
| DP376 | SP3 |

**New in round 2:**

| Row(s) | Assumption |
|---|---|
| DP377 | Electric survival 0.85 |
| DP378 | EU pre-2017 residual 3M |
| DP393-DP395 | 9 cells per pack, 0.75 platform share, 0.4 brand match |

**Targets with no sourced central value:**
- SP3, Life_axe and Life_splitter are entirely assumption.
- Life_mitre borrows the circular-saw life.
- IB08 is sourced only through the T5 value share.
