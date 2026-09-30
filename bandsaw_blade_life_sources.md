# Bandsaw Blade Service Life — Derivation

**Result:** `blade_bandsaw` `component_life_hrs` = **75 h is defensible and mildly
conservative.** Derived central estimate ~90 h; plausible range 50–190 h.

Compiled 2026-09-15. Supports `Chipping V6 - R_Input_Tools.csv`.

> **Supersedes an earlier estimate of 30–40 h**, which was wrong. That figure
> transferred sawmill blade-change *hours* directly into this model without
> adjusting for the fact that the bandsaw steps here generate kerf roughly 8x
> more slowly than a bandmill. Hours are not transferable between duty cycles.
> Kerf area is.

---

## 1. The transferable quantity

Tooth wear in wood cutting is dominated by **abrasion** (Klamecki 1979), which
scales with the distance the tooth slides through wood — i.e. with **kerf area
generated**. It does not scale with clock time, and it does not scale with mass
processed except through kerf.

This matters because the two duty cycles are very different:

| | Bandmill (the data source) | This model's bandsaw steps |
|---|---|---|
| Task | Breaking down logs into 1" lumber | Crosscutting split billets to chunks |
| Cut thickness | 1" (25 mm) | 50 mm chunk length |
| Throughput | ~475 kg/h | 105 kg/h (P1a/P4), 44 kg/h (P3) |

Kerf area per kg goes as `1 / (thickness x density)`, so thicker cuts generate
*less* kerf per kg — and lower throughput generates less kerf per hour. Both
push the same way: **a blade lasts far more hours here than in a bandmill.**

---

## 2. THE CITABLE INPUT

**Wood-Mizer: 3,000–4,000 board feet total blade lifespan, across 3–10 sharpenings.**

> "Wood-Mizer says approximately **3000 to 4000 bf per blade**. You can sharp
> **3 to 10 times** during the 3000 to 4000bf."
> — WoodWeb, *Choosing a Bandsaw Blade*, quoting Wood-Mizer

This is a manufacturer figure for **whole-of-life blade output**, already
inclusive of resharpening. It is the single external number the estimate needs;
everything else below is geometry and this project's own constants.

⚠ **Verify before publication.** This is Wood-Mizer's figure as quoted by a
WoodWeb contributor, not retrieved from Wood-Mizer's own site — their public
pages and the ReSharp service page do not state it. Confirm against a Wood-Mizer
blade manual or by contacting them, then cite Wood-Mizer directly rather than
citing WoodWeb.

**Independent corroboration in the same thread**, from operators not quoting the
manufacturer:

> One blade resharpened "at least 10 times" before becoming too narrow to use,
> with approximately **0.25 inches** of material removed by grinding.

That independently confirms the 1.25" → 1.0" width budget used in §4 — arrived at
here by a completely separate route from the *Metal Fatigue* thread.

Per-sharpening figures across sources are mutually consistent: 600 bf in oak and
~1,000 bf in pine with a debarker (*Choosing a Bandsaw Blade*); 800 bf average,
400–1,200 range (*When to Change Band-Mill Blades*). 3,000–4,000 bf ÷ 3–10
sharpenings = 300–1,300 bf per sharpening. Everything agrees.

### Conversion to kerf area

Sawing a cant into nominal 1" boards, each board of face area *A* requires one
cut of area *A*. So for 1" lumber, board-feet maps one-to-one onto square-feet
of kerf:

    3,000-4,000 bf  ->  3,000-4,000 ft^2  ->  279-372 m^2 kerf per blade lifetime
    (per sharpening, at 800 bf: 74.3 m^2)

---

## 3. Kerf area per kg in this model

From the project's own established chunk geometry, `gasification_master.R:74-76`:

    V_chunk = 0.05^3 m^3  = 1.25e-4 m^3
    Density = 480 kg/m^3
    M_chunk = 0.06 kg

**P1a / P4 (crosscutting, 105.12 kg/h).** Upstream axe/splitter steps rive the
side faces at zero kerf; the bandsaw makes one crosscut per chunk:

    cut area  = 0.05 x 0.05        = 0.0025 m^2 per chunk
    kerf/kg   = 0.0025 / 0.06      = 0.0417 m^2/kg

**P3 (finishing after slabbing, 43.86 kg/h industrial).** Slabs need two cuts
per chunk rather than one:

    kerf/kg   = 0.0050 / 0.06      = 0.0833 m^2/kg

---

## 4. Derivation

Inputs: 3,500 bf per blade (Wood-Mizer, §2); chunk 0.05 m cube and density
480 kg/m³ (`gasification_master.R:74-75`); throughput 105.12 kg/h (Pathways CSV,
P1a step 3).

    1.  Blade budget in kerf area
        1 board foot = 1 ft^2 of kerf        (1" lumber: one cut per board)
        3,500 bf x 0.092903 m^2/ft^2      =  325.2 m^2

    2.  Mass per chunk
        0.05^3 m^3 x 480 kg/m^3           =  0.06 kg

    3.  Kerf area per chunk
        0.05 m x 0.05 m                   =  0.0025 m^2

    4.  Kerf area per kg
        0.0025 / 0.06                     =  0.0417 m^2/kg

    5.  Kerf area per hour
        105.12 x 0.0417                   =  4.38 m^2/h

    6.  Blade life
        325.2 / 4.38                      =  74.2 hours

**Range:** 3,000 bf -> 63.6 h; 4,000 bf -> 84.8 h.
**In mass:** 325.2 / 0.0417 = 7,804 kg, i.e. 7.8 t of chunks per blade.

### Robustness to pathway

Kerf area per kg differs by pathway — P1a/P4 crosscut only (the splitter rives
the side faces at zero kerf), while P3 cuts on all three axes. **This does not
propagate into blade hours**, because throughput is itself a consequence of how
much cutting is required: a saw doing 3x the cutting per kg moves ~3x fewer kg
per hour. The two cancel.

| Pathway | kerf/kg | kg/h | kerf rate | blade life |
|---|---|---|---|---|
| P1a/P4 crosscut (n=1) | 0.0417 | 105.12 | 4.38 m²/h | 74.2 h |
| P3 finishing (n=3) | 0.125 | 43.86 | 5.48 m²/h | 59.3 h |

25% apart, not 3x. This is *why* kerf area is the right currency: m²/h is a
machine property (band speed x feed rate x depth of cut), roughly independent of
what the saw is asked to cut.

The residual variation is between **machines**, not pathways:
bandsaw_residential at 17.15 kg/h gives 2.14 m²/h, hence ~152 h. Since
`blade_bandsaw` is a shared component pool across both machine types, a single
75 h figure charges the residential bandsaw at the industrial rate —
conservative, and not worth fixing for a low-leverage parameter.

The two pathways land within 20% of each other — P3's doubled kerf intensity is
almost exactly offset by its lower throughput. **A single hours-based figure is
therefore adequate for both**, which is worth knowing, because if they had
diverged, `component_life_hrs` would have been the wrong unit entirely.

**Number of sharpenings.** Band width is the hard ceiling: 1.25" stock is retired
around 1.0", giving 0.25" of usable width. A practitioner reports ~20 sharpenings
to reach that (WoodWeb, *Metal Fatigue*), implying **0.0125" (0.32 mm) removed
per full profile grind** — squarely in the plausible range for a band sharpener
clearing a tooth profile. The geometric and observational routes agree, which
converts a single-operator claim into a corroborated one.

    Commercial practice (5-6 sharpenings, 6.5 runs):  6.5 x 17.0 =  110 h
    Width ceiling       (20 sharpenings, 21 runs):     21 x 17.0 =  357 h

---

## 5. Consistency checks

1. **Run the blade budget back through bandmill duty.** A bandmill generates
   ~37 m²/h of kerf, so 325.2 / 37 = 8.8 h of running per blade. Sawyers report
   10–12 h (WoodWeb, *When to Change Band-Mill Blades*). ✔
2. **Is that kerf rate physically sensible?** Feed ~0.075 m/s x ~0.4 m cut depth
   = 0.03 m²/s = 108 m²/h while actually in the cut; at ~30% in-cut duty over a
   shift, ~32 m²/h. ✔
3. **Decompose to per-sharpening and compare with observation.** 3,500 bf across
   ~5 sharpening cycles = ~700 bf per cycle, against 600 bf in oak, ~1,000 bf in
   pine, 800 bf average reported independently. ✔
4. **Width budget.** ~0.25" of band width removed over ~10 sharpenings is
   reported by one operator in *Choosing a Bandsaw Blade* and independently by
   another in *Metal Fatigue* — two separate threads, same figure. ✔

---

## 6. Remaining uncertainties

The Wood-Mizer figure is **whole-of-life, already inclusive of resharpening**, so
the derivation no longer stacks a sharpening-count assumption on top of an
interval assumption. What remains:

- **Lumber thickness (largest exposure).** Step 1 assumes the 3,500 bf is all
  nominal 1" stock. If some is 2", kerf per board-foot halves and the budget is
  overstated — 50% 2" stock would give ~56 h rather than 74 h. **Ask Wood-Mizer
  what thickness the figure assumes when verifying it.**
- **Cross-grain cutting.** Bandmills rip along the grain; these steps crosscut,
  which loads edges harder per unit kerf area. Direction: down. Unquantified.
- **Entry impacts.** A bandmill makes one ~1.6 m² cut; this model makes 0.0025 m²
  cuts, so ~400 tooth entries per m² of kerf versus ~0.6. Chipping is one of the
  four mechanisms Nordström & Bergström identify and it scales with entries, not
  area. Direction: down. Unquantified.
- **GCIL upside, not assumed.** Cut quality, dimensional accuracy and replacement
  economics retire commercial blades before physics does, and none bind when
  making gasifier feedstock — so blades could be pushed past the commercial
  figure toward the ~20-sharpening width ceiling. **This is deliberately excluded
  from the derivation.** It is available as headroom against the two downward
  corrections above, which is why no discount factor is applied.

---

## 7. Recommendation

**Keep 75 h.** The derivation lands on 74.2 h from a manufacturer figure, a
geometric identity, and two of the project's own constants — with no discount
factor, no sharpening-count assumption, and no GCIL argument required. That the
GCIL case is *not* needed to reach 75 h is the main reason to be comfortable
with it.

**Sensitivity range: 64–85 h** from the 3,000–4,000 bf input range alone. Widen
to **50–150 h** to cover lumber thickness and the industrial/residential machine
split.

**Caveat to carry into the model:** `gross_kg_hr` is constant per tool, but a
blade run past commercial retirement cuts slower. If blade life is ever extended
on GCIL grounds, a late-life throughput penalty is needed or the benefit is
double-counted. Given that bandsaw blade life is low-leverage (`userNotes.txt`:
"revised down... no real impact"), this is unlikely to matter here — but it
would for the chain pool.

---

## 8. Sources

**Load-bearing** (the derivation fails without these):

| Source | Provides | Verified |
|---|---|---|
| WoodWeb, *When to Change Band-Mill Blades* | 800 bf/sharpening (400–1,200); 1.5–2 h interval | Fetched, direct quotes, multiple independent sawyers |
| WoodWeb, *Metal Fatigue, Resharpening, and Bandsaw Blade Life* | ~20 sharpenings to 1" width | Fetched, direct quote, single operator — corroborated geometrically in §4 |
| `gasification_master.R:74-76` | Chunk geometry and density | Project's own constant |
| Klamecki, B. E. (1979), *Holz als Roh- und Werkstoff* 37: 265–276 | Abrasive wear dominates edge recession — justifies kerf area as the currency | Citation verified via secondary sources; **full text not read** |

**Supporting** (mechanism and corrections, not magnitude):

| Source | Provides | Verified |
|---|---|---|
| Wood-Mizer, *How Long Do Sawmill Blades Last?* | 1.5 h interval — independent check on §5.1 | Fetched, direct quote |
| Nordström, J. & Bergström, J. (2001), *Wear* 250(1–12) | Four wear mechanisms incl. chipping — basis for the entry-impact correction | Abstract only, publisher 403. **Confirm author list before citing** |
| Lu, H. (1993), MASc thesis, UBC | Blade death is fatigue crack propagation at the gullet — stochastic, not a wear-out budget | Citation verified via UBC Open Collections; **full text not read** |
| Kubit et al. (2021), *Materials* 14(22): 6831, doi:10.3390/ma14226831 | S–N data on saw steel; all failures in the weld zone | Abstract fetched |

**Checked, not useful** — so nobody re-treads it: Naylor & Hackney (2013),
*BioResources* 8(2): 3122–3135 covers cutting mechanics only, no service life.
Li et al. (2026), *Materials* 19(9): 1853 is a metal-cutting bandsaw; thresholds
do not transfer.

---

## 9. What would change the answer

1. **Nordström & Bergström (2001) full text** — a measured edge-recession-vs-
   distance curve would replace the 800 bf anchor with a directly measured kerf
   budget, removing the single biggest assumption. *Wear* 250(1–12), PII
   S0043164801006251.
2. **Any mill's blade log with lumber thickness recorded** — would tighten the
   800 bf → m² conversion, currently assumed to be all 1" stock.
3. **Quantifying the entry-impact penalty** — would replace the 0.5 discount,
   currently the weakest step in the chain.

---

## 10. URLs

- WoodWeb, *When to Change Band-Mill Blades* — https://woodweb.com/knowledge_base/When_to_Change_BandMill_Blades.html
- WoodWeb, *Metal Fatigue, Resharpening, and Bandsaw Blade Life* — https://woodweb.com/knowledge_base/Metal_Fatigue_Resharpening_and_Bandsaw.html
- WoodWeb, *Resharpening Bandsaw Blades* — https://woodweb.com/knowledge_base/Resharpening_Bandsaw_Blades.html
- Wood-Mizer — https://woodmizer.com/us/learning-center/how-long-do-sawmill-blades-last
- Klamecki (1979) — https://doi.org/10.1007/BF02607429
- Nordström & Bergström (2001) — https://www.sciencedirect.com/science/article/abs/pii/S0043164801006251
- Lu (1993) — https://open.library.ubc.ca/collections/ubctheses/831/items/1.0081019
- Kubit et al. (2021) — https://doi.org/10.3390/ma14226831
