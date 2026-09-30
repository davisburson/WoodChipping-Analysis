# Critique: owner spare chains and chain wear state (POOL_chain)

Reviewed: spares_evidence.md, spares_datapoints.csv, spares_recommendations.csv.
Cross-checked against: build_update.py (Pool_check, NEW_pro_share, IB09), chainsaw_evidence.md, nr005d.txt.
Primary PDFs re-downloaded and text-extracted to `critic_sp/`.

## 1. Citation verification

- **[OK] FAO/ILO (1980) *Chain Saws in Tropical Forests*, Training Series 2.** Verified in the fao.org PDF.
  - "A chain saw tool kit must always be readily available in the forest. It should contain … a spare chain (7)": s.3.1, printed p.6.
  - "Wear out two or three chains on the same sprocket by regularly changing the chains. Then continue with a new set of chains on a new sprocket": s.12.8 item 2, printed p.82 (PDF p.90).
  - The locators are correct. The rotation-set reading (1-2 spares per saw, part-worn) is fair.
- **[OK] USFS National Sawyer Training Module 2.1.** "Extra chain" appears under "Recommended extra equipment", not "Required equipment", on PDF p.16 at the bchw.org URL.
- **[OK] ILO Code of Practice (1998).** The URL resolves (HTTP 200). I did not re-read p.17.
- **[OK] / [ERROR] Martin (2022), AUF 48(4):233-241.** The figures verify:
  - p.235 Methods: 132 crews; "submit at least 20% of all of their chains or 10 chains (whichever was least)"; 883 chains; mean 6.689, median 9, SD 2.315; 243 rejected (27.52%).
  - p.235 Methods: 2 of 38 crews (5.26%) used spools. The model assumes "all chains in the inventory less one per the number of saws … sharpened at one time" and that new purchases do not exceed 10% of inventory.
  - p.235-237 Results: 640 reviewed; 77% (n = 493) fileable; mean 4.54 more filings, median 4, mode 4, SD 2.22.
  - **[ERROR] Author.** The citation says "Martin T." The author is **Alexander Martin**. The DOI is https://doi.org/10.48044/jauf.2022.017 (resolves).
  - **No per-saw inventory cap exists in the paper.** Saws per crew are not reported. The "≤6-10 spares per saw" figure is the researcher's inference and depends on an assumed 3-5 saws per crew. It is correctly labelled an upper bound. It also depends on crews following the protocol: a crew that submitted 10 chains gives no bound.
- **[OK] EPA NR-005d (EPA-420-R-10-016).** The URL resolves.
  - Table 4: residential median life 39.2 full-load h, 4.3 yr; commercial 191 h, 0.9 yr.
  - Table 6: 13 and 303 h/yr, load factor 0.70.
  - All figures match.
- **[OK] Blount 10-K FY1996.** Item 1 says replacement use "accounted for approximately three-quarters of the Company's saw chain sales in fiscal 1996."
- **[WEAK] Blount 10-K FY2004.** The 74/26 split is for the whole Outdoor Products *segment* (chain, bars, sprockets, concrete-cutting and lawnmower blades), not saw chain alone. The note says "segment", but it should not be read as a chain ratio. I did not check FY2009 (78/22).
- **[WEAK] The Blount ratio is company-specific and its direction is misread.**
  - STIHL makes and fits its own chain, so Blount's OEM share is not the world's.
  - The note says "OEM loops cheaper". If OEM loops are cheaper per loop, OEM's *unit* share is *higher* than its 22-26% value share. That would put OEM at ≥32-38M of 145M loops, not 25M.
  - So the 3:1 ratio does not support "~120M replacement loops". That figure rests on the ~25M saws/yr estimate, not on Blount.
- **[WEAK] URLs and field labels.**
  - Two data points have no URL: the bundled-spare row (T6, unused, acceptable) and the renewal-theory derivation.
  - The derivation row is marked `verified = read_primary`. That is wrong for an analytical result; use `n/a`, or cite a renewal-theory textbook (the inspection paradox; e.g. Cox 1962, *Renewal Theory*).

## 2. Method

### (a) Commercial share: [ERROR], 0.13 is a petrol-only share applied to all saws

- Round 3 (build_update.py, NEW_pro_share / IB09) set a **25% professional share of petrol sales**. The stock share follows from CARB Table C2 lives: 0.25 × 5.7 / 10.35 = **0.138 of petrol saws in use**.
- The "~13%" is therefore a share of the **155M petrol** stock. It does not cover the 65M electric saws, which are overwhelmingly residential.
- Per saw across all 220M: 0.138 × 155 / 220 = **0.097 → 0.10**. This is 21.3M professional saws, not 28.6M.
- **Hours cross-check** (EPA 303/13 h/yr, 58.16 h per chain) against the 145M loops/yr supply:
  - At 0.13, demand is 149 + 42.8 = **192M loop-lives/yr, +32% over supply**.
  - At 0.10, demand is 111 + 44 = **155M, +7%**. This is consistent.
- The researcher's "unit fix" (per saw, not per owner) is conceptually right. It is **arithmetically moot**: the ToolCapacity/Pool_check formula already multiplies by installed *saws* (`installed*(0.1*2+0.9*0.1)`). Only the label changes.
- **Verdict: keep 0.10** (range 0.07-0.14). The current 0.10 was right for the wrong reason.

### (b) Residential spare "supply arithmetic": [ERROR] in the premise, [WEAK] in the bound

- **The premise contradicts the project's own lifespan.** The evidence says a residential saw's whole life (~56 h, EPA 4.3 yr) is shorter than one chain life. But chainsaw_evidence.md explicitly marks EPA's 4.3 yr as superseded for this purpose. The project uses CARB Table C2: 11.9 yr of residential stock per unit shipped. That gives 13 h × 11.9 = **~155 h per residential saw, about 2.7 chain lives**. Residential owners do buy replacement chains, which makes holding a spare *more* plausible.
- **Recomputed with 21.3M professional saws.** Replacement demand from professionals is 21.3 × 303/58.16 − OEM ≈ **107M** of the 120M replacement loops. The residual is ~13M, or **0.064 loops per residential saw per year**. At 150 h/yr for professionals, the residual is 69M, or **0.35/yr**.
- Multiplying by the share bought ahead (0.5, unsourced) and holding time (1-3 yr) gives **0.02-0.5**.
- **The bound does not bind.** It is the difference of two large, similar numbers. It is also conceptually loose: an unused spare can outlive its saw, so the stock is not capped by flow × holding time.
- 0.1 remains a plausible central value, grade D. The range should be widened to 0.03-0.5.

### (c) Wear-weighting: [OK] in principle, [WEAK] in execution

- **Consistency with ToolCapacity.** ToolCapacity counts installed saws × wear, which is new-chain equivalents. Supply-chain stock (2/12 × production) is new, so it is ×1.0. Counting part-worn professional rotation spares whole mixes units. Wear-weighting spares (professional 0.5, residential 0.9) is the **internally consistent** convention, and I agree with it.
- **Missing "fleet spares" term.** The brief defines Total = supply-chain stock + **fleet spares** + owner spares + installed × wear. Neither the researcher's totals nor build_update.py's Pool_check include a "fleet spares" term. The workbook (Chipping_V6R.xlsx) is not in the scratch directory, so I could not check it. Either that cell is 0, or the totals omit it. If it is dealer or service-shop stock, it may double-count the 2-month supply-chain stock. **Confirm before adopting.**
- **Arithmetic.** I recomputed every figure and all of the researcher's figures reproduce: 76.3 / 45.8 / 210.5 / 180.0.
  - The low/high ranges only reproduce with **undisclosed** wear values: 0.4/0.4/0.8 at the low end and 0.6/0.6/1.0 at the high end.
  - The ranges stack every extreme at once, so they are outer envelopes, not uncertainty intervals.

### Spares per professional saw (2): [WEAK]

- The sourced points are:
  - FAO kit: 1
  - FAO rotation: 1.5
  - USFS: 1 (recommended only)
  - **new:** the NFES Chain Saw Kit carries **0** spare chains (see section 3)
  - Martin: only a loose upper bound, but it shows crews hold more than one chain per saw
- The mean of the three normative points is 1.17. Nothing sourced gives 2.
- Keeping 2 relies on reading the unquantified Martin evidence as skewing upward. **Correct to 1.5** (the FAO rotation midpoint; range 1-3).

### Wear state 0.5 on saws: [OK]

- The renewal-theory mean of ≥0.5 is sound, and Martin's early retirement does not lower it.
- The residential justification should rest on renewal theory. It should not rest on "retires with the OEM chain", which fails under the 11.9-yr life.

## 3. Missed evidence

- **[NEW-DATA] NFES 2014 Catalog, Incident Kit Section, pp.203-204.**
  - The Chain Saw Kit NFES 000340 contains a saw, the tool roll 000342, oils, wedges and PPE. It has **no spare chain**.
  - The tool roll 000342 has files, a file guide, a spark plug, a combination tool and a torque wrench. It also has **no chain**.
  - This counts against "≥1 spare per professional saw" as a normative floor for US federal fire use.
- **[NEW-DATA] NWCG PMS 212 (Jan 2026), PDF p.14.** "Additional Equipment" lists "Spare parts — parts for the chain, bar…". It gives no chain count.
- **[NEW-DATA] NWCG IBC "Chainsaw Consumables for Incident Replacement" (Apr 2026).** "Chains (all sizes and brands)" are resupplied through the incident supply chain. Crews rely on resupply rather than carried stock.
- **[NEW-DATA] UK FISA 301 and HSE INDG317.** Neither lists a spare chain. Web-search summaries claiming an AFAG list with "saw chain" as a spare part could not be traced to a primary document.
- **Not found.** No T1-T5 figure exists for the share of consumer saws sold as "combo packs" with an extra chain. I found no owner survey of chains held. A WorkSafeBC/BC Faller Training Standard kit list was not reached in budget.

## 4. Final table

| Quantity | Researcher | Critic | Grade | Verdict |
|---|---|---|---|---|
| Commercial share, per saw (all 220M) | 0.13 | **0.10** (0.07-0.14) | C | ACCEPT-WITH-CORRECTION (0.10) |
| Spares per professional saw | 2 | **1.5** (1-3) | C- | ACCEPT-WITH-CORRECTION (1.5) |
| Spares per residential saw | 0.1 (0.05-0.3) | **0.1** (0.03-0.5) | D | ACCEPT (fix reasoning; widen range) |
| Wear state, on-saw | 0.5 | **0.5** (0.4-0.6) | C | ACCEPT |
| Wear on spares | professional 0.5 / residential 0.9 | **0.5 / 0.9** | C/D | ACCEPT |
| Owner spares, whole | 76.3M | **52.8M** (22.0×1.5 = 33.0 + 198×0.1 = 19.8) | D | ACCEPT-WITH-CORRECTION (52.8M) |
| Owner spares, wear-weighted | 45.8M | **34.3M** (16.5 + 17.8) | D | ACCEPT-WITH-CORRECTION (34M) |
| POOL_chain, spares counted whole | 210M | **187M** | C/D | superseded by the wear-weighted figure |
| **POOL_chain, new-chain equivalents** | 180M | **168M** (24.2 + 34.3 + 110; outer envelope 123-306) | C/D | **ACCEPT-WITH-CORRECTION (168M, −15% vs current 198M)**; FLAG the "fleet spares" term |

Sensitivity: keeping 2 spares per professional saw at a 0.10 share gives a wear-weighted pool of 174M. Every combination sits in 168-180M, so the pool is only moderately sensitive to these disputes. It is dominated by on-saw chains (110M) and by the 0.5 wear state.
