# Wood Chipper Knife Service Life — Sources and Derivation

**Result:** the current `knives_woodchipper` `component_life_hrs` = **117.19 h is
defensible only if the P5 chipper is a small portable machine.** If it is the
industrial class implied by the fleet-sizing note in `userNotes.txt` ("12k monster
units"), the literature supports something between **1,000 and 3,000 h** and the
current figure is wrong by more than an order of magnitude. **This has to be
settled before the number can be cited.** See §5.

Compiled 2026-09-15. Supports `Chipping V6 - R_Input_Tools.csv`.

---

## 1. The transferable quantity

Chipper knife wear is reported in the forest-engineering literature as **mass or
loose volume of chips processed per set of knives**, never in hours — because hours
depend on the machine's productivity, which varies by an order of magnitude across
the chipper fleet. Every study below uses tonnes or m³ loose chips.

Converting to hours therefore requires the model's own throughput figure, and the
conversion is only valid if the literature machine and the model machine are the
same class (see §5).

---

## 2. THE CITABLE INPUT (whole-of-life)

**Spinelli, R. & Magagnotti, N. (2014). "Determining long-term chipper usage,
productivity and fuel consumption." *Biomass and Bioenergy* 66: 442–449.**
doi:10.1016/j.biombioe.2014.04.016

Twelve-month logbook study of six industrial chipping contractors (Italy, 2013),
recording chipped volume, fuel use and **number of replaced knife sets** daily.
This is the only published source found that reports whole-of-life knife
consumption rather than a single sharpening interval.

From the paper's Table 5 (knife management cost), for **re-usable full-length
knives**:

| Quantity | Value |
|---|---|
| Work volume per sharp edge | **290 m³ loose chips** |
| Sharpenings per knife set | **17** |
| Total work volume, whole of life | **5,220 m³ loose chips** (= 290 × 18 edge-lives) |
| Knife set price | €500 |

The narrative gives the observed spread directly:

> "Tractor-powered chippers produced between **215 and 350 m³** loose chips before
> they needed to replace their knives, whereas independent-engine chippers could
> produce between **1,100 and 1,500 m³** loose chips with the same set."

The two groups differ in knife type, not just machine type: tractor-powered units
ran closed drums with **two full-length re-usable knives**, sharpened and "reused up
to 20 times"; independent-engine units ran open drums with **ten short disposable
knives**, whole-of-life 1,313 m³ per set.

**Whole-of-life, re-usable knives: 5,220 m³ loose chips per set.** That is the
figure to cite — already inclusive of resharpening, exactly as the Wood-Mizer
board-foot figure is in [bandsaw_blade_life_sources.md](bandsaw_blade_life_sources.md).

---

## 3. Independent corroboration of the sharpening interval

**Mihelič, M., Vusić, D., Ursić, B., Zadro, A. & Spinelli, R. (2024). "The Effect of
Knife Wear and Sharpening Mode on Chipper Productivity and Delays." *Forests* 15(7):
1101.** doi:10.3390/f15071101 — open access.

Ten workdays, 136 truckloads, 3,560 green tonnes, Albach Diamant 2000 (seventh-
generation open drum, six staggered 200 mm knives, 1.2360 steel at 56–59 HRC, 38 mm
cut length):

- Median mass per knife set before it needed sharpening: **104.5 gt** (wet-sharpened)
  and **105.4 gt** (dry-sharpened); difference not significant (p = 0.71).
- Average 4 truckloads per knife set; maximum 6 (wet) / 5 (dry).
- Productivity **59.0 gt per productive chipping hour** → the sharpening interval is
  **≈1.8 productive hours** on this machine.
- Wet sharpening removes **2 mm** of knife edge per grind on normally damaged knives.
- Productivity fell 15–28% after 100–115 gt.

Converting Spinelli & Magagnotti's 290 m³ loose per sharp edge at a green-hardwood
chip bulk density of ~0.30 t/m³ gives **≈90 gt per edge** — against Mihelič's
104.5 gt measured on a different machine, in a different country, with a different
drum design. **Two independent routes agree to within 15%.**

Further corroboration, quoted in Mihelič et al. §4:

- **Nati, C., Spinelli, R. & Fabbri, P.G. (2010).** *Biomass and Bioenergy* 34:
  583–587 — 15% productivity decrease after 115–280 gt.
- **Spinelli, R. & Magagnotti, N. (2012).** *Forest Products Journal* 62: 584–589 —
  32% decrease after 120 gt.

All of these are >300 kW industrial drum chippers working hardwood at landings.

---

## 4. Derivation to `component_life_hrs`

    1. Whole-of-life budget per knife set (Spinelli & Magagnotti 2014)
       5,220 m³ loose chips

    2. To green mass, at ~0.30 t/m³ loose bulk density, fresh hardwood chips
       5,220 x 0.30                        =  1,566 green tonnes

    3. To a dry-ish mass basis (~35% water mass fraction, as in Mihelič et al.)
       1,566 x 0.65                        =  ~1,020 tonnes

    4. Hours, at the model's P5 throughput of 363.53 kg/h
       1,020,000 / 363.53                  =  ~2,800 hours per knife set

The current value is 117.19 h. **The gap is a factor of ~24.**

### The scaling correction that closes most of the gap

Knife wear is edge recession, so what a knife set can process scales with **total
cutting-edge length** (and with the grind allowance in the knife blank). The
Spinelli machines carried 2 × 1,000 mm full-length knives — ~2 m of edge. A small
portable chipper carries two knives of ~100–130 mm — ~0.2–0.26 m, about a tenth.
Chip length matters too: cut area per tonne goes as 1/chip length, and small
chippers typically cut shorter chips than the 38 mm used industrially.

    2,800 h  x  (0.2 / 2.0 edge length)  x  (20 / 38 chip length)  =  ~150 h

**So ~150 h is defensible for a small portable chipper, and ~2,800 h for an
industrial one.** The model has to pick one.

---

## 5. The machine-class problem (blocking issue)

The P5 row in the Pathways CSV is labelled "Wood Chipper (portable segment)" at
**363.53 kg/h**. An industrial drum chipper of the class every source above studied
does **59,000 kg/h** — 160x more. But `userNotes.txt` records the fleet being sized
by dividing market value by an average unit cost, yielding "12k monster units",
which is an industrial-class count, not a portable-class one.

These two cannot both be right:

- If P5 is a **portable** chipper: 363.53 kg/h is plausible, ~150 h knife life is
  plausible, but a **12,060-unit global fleet is far too small** — portable chippers
  number in the millions.
- If P5 is an **industrial** chipper: 12,060 units is plausible, but the throughput
  is ~100x too low and the knife life ~24x too low.

This is the "review the woodchipper math with claude" item in `userNotes.txt`, and it
is upstream of the knife question. **Resolve the machine class first; the knife
figure then follows mechanically from §4.**

No provenance for the current 117.19 h exists anywhere in the repo or git history.
It corresponds to 42.6 t at the current throughput, which matches no figure in any
source found here.

---

## 6. Recommendation

1. **Settle the machine class** (§5). Nothing else can be defended until it is.
2. **Cite Spinelli & Magagnotti (2014) for the whole-of-life budget** (5,220 m³ loose
   per re-usable knife set, 17 sharpenings) and **Mihelič et al. (2024) for the
   sharpening interval** (104.5 gt at 59.0 gt/PMH). Both are peer-reviewed, both
   report the quantity that actually transfers, and they agree to 15%.
3. **State the conversion explicitly in the paper** — loose bulk density, moisture
   basis, edge-length ratio, chip length — because the hours figure is entirely a
   consequence of those four numbers, not of the literature.
4. Sensitivity: the literature's own spread (215–350 m³ per edge for tractor-powered
   machines) is ±25% before any scaling. Carry **±50%** on whatever central value is
   chosen.

### Downward corrections not yet applied
- **Contamination.** Every study above chipped roadside material contaminated with
  dirt; Mihelič attributes 30% of delay time to contamination-driven knife
  management. Post-catastrophe feedstock will be no cleaner. Direction: neutral to down.
- **Dry wood.** All sources chipped fresh or air-dried material. Drier wood is harder
  on edges. Direction: down.

### Upside not assumed
- Knives were retired on **chip-quality** criteria (operator judgement on particle
  size), not on physical inability to cut. Gasifier feedstock has no comparable
  quality ceiling, so knives could be run past commercial retirement — at the cost of
  throughput, which the model would then have to derate. Deliberately excluded, as
  headroom against the corrections above.

---

## 7. Sources

**Load-bearing:**

| Source | Provides | Verified |
|---|---|---|
| Spinelli & Magagnotti (2014), *Biomass & Bioenergy* 66: 442–449 | 5,220 m³ loose whole-of-life per knife set; 290 m³ per sharp edge; 17 sharpenings; 215–350 / 1,100–1,500 m³ per set by machine type | Full text read (PDF supplied by user) |
| Mihelič et al. (2024), *Forests* 15(7): 1101 | 104.5 gt median per set between sharpenings; 59.0 gt/PMH; 2 mm removed per wet grind; knife steel 1.2360, 56–59 HRC | Full text read, open access |
| `Chipping V6 - R_Input_Pathways.csv`, P5 | 363.53 kg/h throughput | Project's own constant — **and the disputed one** |

**Supporting (magnitude corroboration, quoted via Mihelič et al. 2024 §4):**

| Source | Provides | Verified |
|---|---|---|
| Nati, Spinelli & Fabbri (2010), *Biomass & Bioenergy* 34: 583–587 | 15% productivity loss after 115–280 gt | **Quoted secondarily — read before citing** |
| Spinelli & Magagnotti (2012), *Forest Products Journal* 62: 584–589 | 32% productivity loss after 120 gt | **Quoted secondarily — read before citing** |
| Spinelli & Magagnotti (2014b), *Fuel Processing Technology* 126: 415–419 | Disposable vs re-usable knife economics; 30% knife-cost saving | Abstract only |

## 8. URLs

- Spinelli & Magagnotti (2014) — https://doi.org/10.1016/j.biombioe.2014.04.016
- Mihelič et al. (2024) — https://doi.org/10.3390/f15071101
- Nati et al. (2010) — https://doi.org/10.1016/j.biombioe.2009.12.011
- Spinelli & Magagnotti (2014b) — https://doi.org/10.1016/j.fuproc.2014.05.028
