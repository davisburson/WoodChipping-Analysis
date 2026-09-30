# Table Saw / Circular Saw Blade Service Life — Sources and Derivation

**Result:** `blade_tablesaw` `component_life_hrs` = **180 h is defensible, but it
sits at the optimistic end of the citable range (126–182 h)** and it depends on a
resharpening count that is currently supported only by trade sources. A central
estimate of **150 h** would be easier to defend; 180 h is sustainable if the
8–12 resharpening figure is properly sourced. See §6.

Compiled 2026-09-15. Supports `Chipping V6 - R_Input_Tools.csv`.
Companion to [bandsaw_blade_life_sources.md](bandsaw_blade_life_sources.md), which
covers `blade_bandsaw` and establishes the kerf-area method used here.

---

## 1. The transferable quantity

Same as for the bandsaw blade: tooth wear in wood cutting is dominated by abrasion
(Klamecki 1979) and scales with the distance the tooth slides through wood, i.e.
with **kerf area generated** — not with clock time and not with mass except through
kerf. Hours are not transferable between duty cycles; kerf area is.

The circular-saw literature reports wear against **sawn distance** (cumulative
length of cut line, in metres), which converts to kerf area by multiplying by the
workpiece thickness.

---

## 2. THE CITABLE INPUT

**Kminiak, R., Gašparík, M. & Kvietková, M. (2015). "The dependence of surface
quality on tool wear of circular saw blades during transversal sawing of beech
wood." *BioResources* 10(4): 7123–7135.** — open access.

This is the closest published duty match available: **carbide-tipped circular saw
blades crosscutting solid hardwood**, which is exactly what the tablesaw does in
P1a/P4 step 3.

Conditions: three sintered-carbide "PREMIUM" blades (EXTOL, CZ), D = 250 mm,
kerf b = 3.2 mm, 24 / 40 / 60 teeth, α = 15° / β = 60° / γ = 15°; European beech at
12% MC; samples 25 × 150 × 1000 mm; cutting speed vc = 62 m/s; constant 15 N feed
force.

Blade durability was defined physically, not economically — the point at which
"the saw blade started to burn the surface of the test samples and the pluck of wood
fibers … began to set in":

| Blade | Sawn distance to end of usable edge | Kerf area (× 0.025 m workpiece thickness) |
|---|---|---|
| 24 teeth | 750 m | 18.8 m² |
| **40 teeth** | **1,200 m** | **30.0 m²** |
| 60 teeth | 800 m | 20.0 m² |

Wear accumulated almost exactly linearly with sawn distance (measured as edge
recession SV, µm):

    24-tooth:  TW = 0.1472 L + 31.312    R² = 0.9746
    40-tooth:  TW = 0.0990 L + 22.655    R² = 0.9905
    60-tooth:  TW = 0.0880 L +  7.925    R² = 0.9456

with L in metres. Terminal wear was 147.3 µm on the 24-tooth blade; the 40-tooth
blade wore 32% less. **The 40-tooth blade is the right one to use** — it is the
configuration a 250 mm crosscut blade is normally sold in, and it both lasted
longest and wore slowest.

---

## 3. Derivation to `component_life_hrs`

Inputs: 30.0 m² kerf per sharp edge (§2); chunk geometry 0.05 m cube at 480 kg/m³
(`gasification_master.R:74-76`); throughput 51.52 kg/h (Pathways CSV, P1a step 3,
`tablesaw_industrial`).

    1. Kerf area per sharp edge (Kminiak et al. 2015, 40-tooth)
       1,200 m x 0.025 m                   =  30.0 m²

    2. Mass per chunk
       0.05³ m³ x 480 kg/m³                =  0.06 kg

    3. Kerf area per chunk (one crosscut; the splitter rives the side faces free)
       0.05 m x 0.05 m                     =  0.0025 m²

    4. Kerf area per kg
       0.0025 / 0.06                       =  0.0417 m²/kg

    5. Kerf area per hour
       51.52 x 0.0417                      =  2.15 m²/h

    6. Hours per sharp edge
       30.0 / 2.15                         =  14.0 hours

    7. Whole of life, with n resharpenings (n+1 edge-lives)
       8 resharpenings   ->  9 x 14.0      =  126 hours
       12 resharpenings  -> 13 x 14.0      =  182 hours

**Current value 180 h corresponds to ~12 resharpenings.**

In mass: 30.0 / 0.0417 = 719 kg of chunks per sharp edge, 6.5–9.4 t whole-of-life.

### Consistency with the bandsaw derivation

The bandsaw doc lands on ~325 m² of kerf whole-of-life for a steel bandmill blade
including 3–10 sharpenings. The carbide circular blade here lands on 270–390 m²
whole-of-life. Same order of magnitude, carbide slightly ahead — which is the
expected ordering, though a larger carbide advantage would not have been surprising.
The gap is narrowed by the two duty cycles: the bandmill figure comes from ripping
softwood along the grain (easy on edges), while Kminiak's endpoint is beech
crosscutting judged on surface burning (harsh). The agreement between two
independently sourced blades is a useful check that neither is wildly wrong.

---

## 4. The resharpening count — the weak link

Step 7 is the only place where a non-peer-reviewed number enters. Trade and
sharpening-service sources consistently report **8–15 resharpenings** for
industrial brazed-carbide blades and 3–4 for thin consumer-grade blades, the limit
being carbide tip height rather than steel fatigue. This is the same class of
source Balázs objected to.

Two ways to fix it, in order of preference:

1. **Geometric route, as was done for the bandsaw width budget.** Carbide tip
   height and the material removed per grind are both published by blade
   manufacturers in technical catalogues (e.g. Leitz, Freud, Leuco tooling
   handbooks). Tip height ÷ removal per grind gives the resharpening count from
   geometry, and can then be *corroborated* by the trade figure rather than
   depending on it.
2. **EN 847-1** (*Tools for woodworking — Safety requirements*) specifies minimum
   residual carbide dimensions for re-sharpenable tooling. A minimum-dimension
   requirement is exactly a resharpening-budget ceiling, and it is a standard, not
   a blog. **Not yet checked — this is the highest-value next step for this
   parameter.**

---

## 5. Two model-side inconsistencies this derivation exposed

**(a) The P3 tablesaw throughput looks wrong.** In P1a step 3 the tablesaw
crosscuts at 51.52 kg/h making one cut per chunk. In P3 step 2 it finishes slabs at
51.48 kg/h — but finishing a slab needs cutting on more than one axis (the bandsaw
doc assumes three cuts per chunk for P3, and the bandsaw's own throughput falls from
105.12 to 43.86 kg/h between the two pathways, consistent with that). The tablesaw
throughput does not fall at all between the same two pathways. Either P3's tablesaw
figure is a copy of P1a's, or one of the two pathway descriptions is wrong. It
matters: at three cuts per chunk the blade life in P3 is **three times shorter**
(4.7 h per edge, 42–61 h whole-of-life).

**(b) `blade_skillsaw` and `blade_dropsaw` at 240 h look too generous.** Same
carbide physics, same source applies. The skillsaw finishes in P3 at 98.10 kg/h; at
three cuts per chunk that is 12.3 m²/h, i.e. 2.4 h per sharp edge and 22–32 h whole
of life — an order of magnitude below the 240 h in the CSV. Even at one cut per
chunk it is 73–105 h. These were not in scope here but fall straight out of the same
arithmetic and should be revisited.

---

## 6. Recommendation

- **Cite Kminiak et al. (2015)** as the load-bearing source for `blade_tablesaw`.
  It is peer-reviewed, open access, and matches the duty (carbide, solid hardwood,
  crosscutting) better than any particleboard study.
- **Keep 180 h only with the 12-resharpening assumption stated explicitly**, and
  source the resharpening count properly (§4). Otherwise use **150 h**, the middle
  of the 126–182 h band.
- **Sensitivity: 125–185 h** from the resharpening count alone. Widen to **60–185 h**
  if the P3 cut-count question (§5a) resolves against the model.
- The same source covers `blade_skillsaw` and `blade_dropsaw`; those values should
  be rederived from it rather than left as-is.

### Corrections not applied
- **Blade grade.** Kminiak's blades were consumer "PREMIUM" tooling under light
  (15 N) feed. Industrial blades with better carbide would last longer; industrial
  feed rates would wear them faster. Direction: unclear, plausibly a wash.
- **Endpoint criterion.** "Burning and fibre pluck" is a surface-quality endpoint.
  Gasifier feedstock has no surface-quality requirement, so blades could be run
  past it — but with rising cutting force and falling throughput, which the model
  does not represent. Deliberately excluded, as in the bandsaw derivation.

---

## 7. Saw mechanicals (`mechanicals_bandsaw_*` 180 h, `mechanicals_tablesaw_*` 270 h)

These have no derivation recorded anywhere in the repo. The method that should
produce them already exists: `power_tools_mechanical_life.R` applies the GCIL
service-interval logic to the **Open Repair Alliance** aggregate repair dataset
(ORDS v0.3, CC BY-SA 4.0, github.com/openrepair/data), classifying ~repair records
by tool type and primary fault. That dataset is citable, versioned and open, and it
is a far better answer to a referee than any consumer source.

The weak link in that script is not the data but the calibration constant:

    brush_life_hours <- 150   # converts calendar age at repair into running hours

Everything downstream is proportional to it, and 150 h is currently an assumption.
Trade sources put power-tool carbon brush life anywhere from 50 to 200+ hours — a
4x spread that propagates directly into `component_life_hrs`.

Better routes, in order of preference:

1. **Replace the conversion, don't source it.** What the script actually needs is
   *annual usage hours per tool type*, to turn ORA's calendar ages into hours.
   Brush life is only a proxy for that. A direct source of annual usage hours would
   remove the assumption entirely. Candidate: the European Commission's Ecodesign
   preparatory study on power tools, which estimates annual use hours by tool
   category. **Not yet verified — check before relying on it.**
2. **EPA NONROAD annual activity values** (report NR-005d, EPA-420-R-10-016) give
   annual activity hours by equipment type, but only for engine-driven equipment —
   it covers chain saws, wood splitters and chippers, not mains-electric bandsaws
   and table saws. Useful for the petrol tools (see
   [woodsplitter_life_sources.md](woodsplitter_life_sources.md)), not for these.
3. **Source brush life properly** from motor or tool manufacturer service
   documentation, with the ORA sensitivity table already in the script
   (`brush_life` 50–200 h) reported alongside the central value.

The existing sensitivity block at the end of `power_tools_mechanical_life.R` already
spans `brush_life` 50–200 h and `risk` 0.2–0.5; **report that grid in the paper**
rather than a single number, and the assumption becomes a stated uncertainty
instead of an unsourced constant.

---

## 8. Sources

**Load-bearing:**

| Source | Provides | Verified |
|---|---|---|
| Kminiak, Gašparík & Kvietková (2015), *BioResources* 10(4): 7123–7135 | Sawn distance to end of edge life (750/1200/800 m) and linear wear laws for 24/40/60-tooth carbide blades crosscutting beech | Full text read, open access |
| `gasification_master.R:74-76` | Chunk geometry and density | Project's own constant |
| `Chipping V6 - R_Input_Pathways.csv` | Throughputs | Project's own constant (but see §5a) |
| Klamecki (1979), *Holz als Roh- und Werkstoff* 37: 265–276 | Abrasive wear dominates edge recession — justifies kerf area as the currency | Citation verified via secondary sources; full text not read |

**Supporting:**

| Source | Provides | Verified |
|---|---|---|
| Sugihara et al. (1979), *Wood Science and Technology* 13: 283–299 | Carbide grain size vs saw working life in particleboard; coarse-grained tips last longest | Abstract read; paywalled |
| Porankiewicz (2008), *BioResources* 3(4): 1103–1117 | Theoretical model of edge recession from mineral contamination + high-temperature tribochemical reactions | Full text read |
| Open Repair Alliance, ORDS v0.3 aggregate dataset | Repair-record basis for the mechanicals estimate (§7) | Already in use in `power_tools_mechanical_life.R` |

**Checked, not useful:** particleboard and MDF wear studies dominate this
literature (Sheikh-Ahmad, Darmawan, and the U-FAST milling work). They measure a
much more abrasive workpiece than clean solid wood and transfer poorly — cite them
for *mechanism*, never for magnitude.

## 9. URLs

- Kminiak et al. (2015) — https://bioresources.cnr.ncsu.edu/wp-content/uploads/2016/06/BioRes_10_4_7123_Kminiak_GK_Surface-Quality_Tool-Wears_Circular_Saw_Blades_7793.pdf
- Sugihara et al. (1979) — https://doi.org/10.1007/BF00356970
- Porankiewicz (2008) — https://bioresources.cnr.ncsu.edu/BioRes_03/BioRes_03_4_1103_Porankiewicz_Theor_Pred_Cutting_Edge_Recession.pdf
- Open Repair Alliance data — https://github.com/openrepair/data
