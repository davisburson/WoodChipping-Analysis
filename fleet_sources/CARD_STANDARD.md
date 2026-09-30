# Calculation card standard (user-approved 2026-09-29)

The user must be able to recompute every figure from its card alone, in about ten minutes, using only the links on the card. Checkability beats sophistication.

## Rules
1. One card per figure: result (central + range), one-sentence method, one equation, at most FIVE inputs.
2. Each input is quoted exactly as printed in the source, with year, a working link, and an exact locator (table / row / page / query filter). If a small table of yearly values is needed (e.g. a cohort sum), it goes on the card in full.
3. Any data cleaning is ONE stated rule applied uniformly to all records, with its effect shown (how many records changed, the largest changes). No hand-fixes to individual countries.
4. Nothing unsourced enters the central value. Unsourced additions or deductions go into the range or a "Not in the number" line, with a rough size.
5. All inputs use the same years. Default window: 2022-2023 mean, unless a source only offers one year (then say so).
6. Cross-checks: one line each under "Cross-checks", never blended into the number.
7. Prefer the simpler method. Averaging several heterogeneous proxies is not allowed; pick the best one or two sources of equal standing and say why.
8. Derived inputs from another card are cited by card ID (e.g. "IB06 card"), not re-derived.
9. Weak point: one line naming the input a reviewer would attack first.
10. Links (user feedback 2026-09-29): write URLs out plainly. Point to the human query PORTAL (UN Comtrade+ TradeFlow, Eurostat Data Browser, USA Trade Online, Census Business & Industry time series), never to raw API output; under each card give a 'How to look up each input' list: portal URL on its own line, the exact settings to choose, and which column/row to read. Raw API URLs go only in a final appendix for scripts (Census ones need '&key=' appended; never write a key).
11. Prefer raw, unfiltered totals (e.g. world imports) over rule-based subsets when the difference is small; if a filter is used, it must be justified in one line and must not drop known producers.
12. Separate 'carried/in use' from 'owned' when counting spares, and state which one the source measures.
13. Cards must be reproduced by a separate critic from the card and its links alone before they go to the user.

## Template

**<ID>: <what it is> = <central> (range <low-high>)**

*Method:* one sentence.

| # | Input | Value as printed | Year | Source and locator (link) |
|---|---|---|---|---|

**Equation:** A + B ... = result (show the arithmetic with the actual numbers).

**Cleaning rule:** (if any) rule, records affected, largest effects.

**Not in the number:** unsourced terms and their rough size.

**Cross-checks:** one line each.

**Weak point:** one line.

## Worked example (approved format)

**IB06: Petrol chainsaws sold worldwide per year = 14M (range 11-17M)**

*Method:* saws crossing a border (counted at the importer) plus saws sold in the country that made them, for the two producers that publish figures; 2022-23 mean.

| # | Input | 2022 | 2023 | Source (locator) |
|---|---|---|---|---|
| A | Imports, all non-EU countries (after rule) | 7.84M | 6.67M | UN Comtrade HS 846781, flow M, partner World |
| B | EU imports from outside the EU | 2.99M | 2.51M | Eurostat Comext CN 84678100, EU27, partner extra-EU |
| C | China domestic sales | 3.26M | 3.26M* | Zhiyan (chyxx.com) 2023 overview, "demand 3.264M" |
| D | EU production minus extra-EU exports | 1.08M | 0.55M | Eurostat PRODCOM 28241260 |
| | Total | 15.2M | 13.0M | Mean 14.1M |

Cleaning rule (A): where a country's reported kg/unit is outside 3-10 kg, units = net weight / 5.8 kg (China's 2023 export mean, 62,170 t / 10.69M). Adjusts 60-68 countries/yr; India dominates (2.7M reported "units" at 0.4 kg -> 0.18M saws); Indonesia and Thailand (25-37 kg/unit) convert upward.
