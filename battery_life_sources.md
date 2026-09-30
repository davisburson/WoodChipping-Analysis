# Cordless Tool Battery Service Life — Sources and Derivation

**Result:** `battery` `component_life_hrs` = **200 h is defensible and reproduces
almost exactly from published data — but only on an *in-cut hours* basis, and only
at the manufacturer's cycle-life claim.** Laboratory cycling data on cells run the
way a chainsaw runs them supports a considerably shorter life. Defensible range
**85–200 h**, with 200 h at the optimistic end. See §5.

Compiled 2026-09-15. Supports `Chipping V6 - R_Input_Tools.csv`
(`chainsaw_battery`, `battery`, 200.00 h).

---

## 1. The derivation in one line

    battery life (hours of tool operation) = (charge cycles to end of life)
                                             x (effective cutting time per charge)

Both factors are separately published. Neither has to be assumed.

---

## 2. THE CITABLE INPUT — effective cutting time per charge

**Pandur, Z., Bačić, M., Šušnjar, M., Landekić, M., Šporčić, M., Jambreković, B. &
Lepoglavec, K. (2023). "Energy Consumption and Cutting Performance of
Battery-Powered Chainsaws." *Forests* 14(7): 1329.** doi:10.3390/f14071329 — open
access.

Bench measurement of three Stihl battery chainsaws (MSA 200, MSA 220, MSA 300) on
two battery packs (AP 300 S, 281 Wh; AP 500 S), crosscutting 16 × 16 cm beams of
fresh beech and air-dried black locust, 40 cuts per combination. Energy per cut was
measured with a multimeter in the charger housing; cut duration from 60 fps video.

| Quantity | Measured range |
|---|---|
| Energy per cut, beech | **2.45 – 4.50 Wh** |
| Energy per cut, black locust | **3.10 – 5.00 Wh** |
| Cut duration, beech | **3.48 – 9.24 s** |
| Cuts per charge (derived by the authors) | **62 – 138** |
| **Effective cutting time per charge** | **5.74 – 19.05 min** |

The implied in-cut electrical power is **1.7 – 2.5 kW** (e.g. 4.50 Wh in 9.24 s =
1.75 kW), which is the right order for a 1–3 kW brushless saw motor and is a useful
sanity check on the measurements.

**Take ~10 min (0.167 h) of cutting per charge as the central value** — the midpoint
of the observed spread and close to the MSA 220 / AP 300 S combination, which is the
most representative of a general-purpose professional battery saw.

---

## 3. THE OTHER INPUT — cycles to end of life

Two sources disagree, and the disagreement is the main uncertainty in this parameter.

**(a) Manufacturer claim.** The STIHL AP 300 S is marketed as good for **"up to
1,200 charge cycles"** while retaining **up to 80%** of capacity. Its 281 Wh energy
capacity is confirmed on STIHL's own product page.

> ⚠ **Verify before publication.** The 281 Wh figure is confirmed on
> stihlusa.com's AP 300 S page. The 1,200-cycle claim appears in STIHL marketing
> copy but I could **not** confirm it on either the AP 300 S product page or STIHL's
> battery run-time/charging page. Find it on a STIHL technical page or in the
> instruction manual, or drop it.

**(b) Laboratory cycling data.** *Preger, Y. et al. (2020). "Degradation of
Commercial Lithium-Ion Cells as a Function of Chemistry and Cycling Conditions."
J. Electrochem. Soc. 167: 120532* (doi:10.1149/1945-7111/abae37, open access)
cycled commercial LFP, NCA and NMC 18650 cells across a matrix of discharge rates
(0.5C–3C), temperatures (15–35 °C) and SOC windows. NMC cells reached 80% capacity
anywhere between **200 and 2,500 equivalent full cycles** depending on conditions,
with high discharge rate and full 0–100% SOC swings at the low end.

A chainsaw pack is at the punishing end of that matrix: near-full depth of
discharge, discharge rates well above 3C, and self-heating (the paper's authors note
3C was already outside the manufacturer's current limit for the NCA cell they
tested; the Pandur study reports the AP 500 S needing to cool before it can be
recharged). Earlier work — *Ning, G., Haran, B. & Popov, B.N. (2003), J. Power
Sources 117: 160–169* — measured 9.5% / 13.2% / 16.9% capacity loss after 300 cycles
at 1C / 2C / 3C respectively, implying only ~350–500 cycles to 80% for that
chemistry at high rate.

Modern high-drain tool cells are better than 2003 LiCoO₂, and tool packs are
deliberately over-specified with BMS thermal limiting, so the truth sits between.
**Defensible bracket: 500 cycles (conservative) to 1,200 cycles (manufacturer).**

---

## 4. Derivation

    Central (manufacturer cycle life, mid-range cutting time per charge)
        1,200 cycles x 0.167 h/cycle       =  200 hours

    Energy cross-check (independent of the per-charge time figure)
        1,200 x 281 Wh                     =  337 kWh through the pack
        337 kWh / 1.75 kW in-cut           =  193 hours                  ✔

    Conservative (laboratory-rate cycle life)
        500 cycles x 0.167 h/cycle         =   83 hours

    Spread from cutting time per charge alone, at 1,200 cycles
        5.74 min  ->                          115 hours
        19.05 min ->                          381 hours

The current CSV value of 200.00 h lands on the central figure to within 4%. That
is a good sign — but it is the *optimistic* branch of §3.

---

## 5. Two caveats that decide whether 200 h is right

**(a) The hours must be in-cut hours.** Everything above counts time with the chain
in the wood. If `gross_kg_hr` for `chainsaw_battery` (2,001.70 kg/h in P1a) is a
productive-hour figure that already includes handling, positioning and rest, then
the model's "hour" contains far less cutting than an hour of Pandur's bench test,
and battery life in *model hours* would be several times longer than 200 h.
**Check what duty basis the chainsaw throughputs were derived on.** This is the
single largest lever on this parameter — larger than the cycle-life disagreement.

A related flag: at 2,001.70 kg/h and ~1.75 kW the implied electrical consumption is
0.87 Wh/kg of wood. Pandur's full-cross-section bucking of a 16 × 16 cm beech beam
consumes ~4.5 Wh for roughly 0.9 kg of 50 mm disc, i.e. ~5 Wh/kg. The model's
bucking step is therefore assuming it is about six times more energy-efficient per
kg than measured full-section bucking. "Ring mode" cutting genuinely does cut far
less kerf per kg, so this is not necessarily wrong — but it should be stated and
justified, because a referee comparing against Pandur will see the gap.

**(b) Calendar aging is not modelled at all.** The model's horizon is 120 months.
Lithium-ion packs lose capacity in storage regardless of use: *Keil, P., Schuster,
S.F., Wilhelm, J., Travi, J., Hauser, A., Karl, R.C. & Jossen, A. (2016), "Calendar
Aging of Lithium-Ion Batteries. I. Impact of the Graphite Anode on Capacity Fade,"
J. Electrochem. Soc. 163(9): A1872–A1880* (open access) measured three 18650
chemistries across 16 storage SOCs at 25/40/50 °C, and shows fade driven by anode
potential — worst at high SOC, and strongly temperature-accelerated. Over ten years,
in uncontrolled post-catastrophe storage conditions, calendar fade is material on
its own.

In this model it probably does not bind, because the ramp depletes the battery pool
long before ten years elapse. But it is worth one sentence in the paper, because it
is the obvious objection to any "stock of batteries lasts N years" claim, and the
honest answer is that hours-based depletion is the *optimistic* treatment.

---

## 6. Recommendation

- **Cite Pandur et al. (2023)** for effective cutting time and energy per cut. It is
  peer-reviewed, open access, and measures precisely the quantity the derivation
  needs on precisely the tool class the model uses.
- **Cite Preger et al. (2020)** for cycle life, and present the manufacturer's
  1,200-cycle claim as the upper bound rather than the central estimate — after
  verifying it (§3a). This turns the most attackable number in the parameter into a
  disclosed bracket.
- **Keep 200 h** if the model's hours are in-cut hours and the manufacturer claim
  verifies. Otherwise use **150 h** and report the 85–200 h range.
- Sensitivity to carry: **85–200 h** on cycle life, widening to **115–380 h** if the
  per-charge cutting time is varied across the full published spread.

---

## 7. Sources

**Load-bearing:**

| Source | Provides | Verified |
|---|---|---|
| Pandur et al. (2023), *Forests* 14(7): 1329 | Wh per cut, cut duration, cuts per charge, 5.74–19.05 min effective cutting time per charge | Full text read, open access |
| Preger et al. (2020), *J. Electrochem. Soc.* 167: 120532 | 200–2,500 EFC to 80% capacity for NMC 18650s across rate/temperature/SOC matrix | Full text read, open access |
| STIHL AP 300 S product page | 281 Wh pack energy | Fetched and confirmed |
| STIHL marketing copy | "up to 1,200 charge cycles", ~80% retention | **NOT confirmed on a STIHL page — verify or drop** |

**Supporting:**

| Source | Provides | Verified |
|---|---|---|
| Keil et al. (2016), *J. Electrochem. Soc.* 163(9): A1872–A1880 | Calendar aging vs SOC and temperature for three 18650 chemistries | Full text read, open access |
| Ning, Haran & Popov (2003), *J. Power Sources* 117: 160–169 | Capacity fade at 1C/2C/3C: 9.5% / 13.2% / 16.9% after 300 cycles | Abstract and secondary quotation only — **read before citing** |

## 8. URLs

- Pandur et al. (2023) — https://doi.org/10.3390/f14071329
- Preger et al. (2020) — https://doi.org/10.1149/1945-7111/abae37
- Keil et al. (2016) — https://doi.org/10.1149/2.0411609jes
- Ning, Haran & Popov (2003) — https://doi.org/10.1016/S0378-7753(03)00029-6
- STIHL AP 300 S — https://www.stihlusa.com/en/ap/ap-300-s-lithium-ion-battery-1027493
