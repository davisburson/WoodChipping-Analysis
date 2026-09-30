# Owner spare chains and chain wear state: evidence

Scope: the owner-spares and wear-state terms of POOL_chain. Base: ~220M saws in use, supply-chain stock 24M. No owner survey anywhere reports how many chains owners hold. The recommendations therefore rest on normative professional guidance (T1), one peer-reviewed field study (T2), EPA activity data (T1), and flow arithmetic.

## 1. Commercial share: recommend 0.13 per SAW (range 0.10-0.20), grade C
- I found nothing better than the round-3 hours balance (~13%). Blount's 10-Ks say about three-quarters of saw chain sales go to replacement. Sources: FY1996 10-K Item 1 ("approximately three-quarters"); FY2004 74/26; FY2009 78/22. A 3:1 replacement:OEM ratio fits a small group of heavy users driving chain demand.
- **Unit fix:** the workbook applies this share to "owners", but owners = saws (220M). Professionals own several saws each, so the share and the spares should both be defined **per saw**.

## 2. Spares per professional saw: keep 2 (range 1-4), grade C
- **FAO/ILO (1980) *Chain Saws in Tropical Forests*, Training Series No. 2**, read in full:
  - The tool kit that "must always be readily available in the forest" includes "a spare chain" (s.3.1, printed p.6, item 7).
  - "Wear out two or three chains on the same sprocket by regularly changing the chains" (s.12.8, printed p.82). That is a rotation set of 2-3 chains per saw, i.e. 1-2 spares.
- **USFS National Sawyer Training, Module 2.1** lists "Extra chain" under *recommended* extra equipment (PDF p.16).
- **ILO Code of Practice, *Safety and health in forestry work* (1998)** only requires "a sufficient supply of tools, spare parts" (printed p.17). It gives no chain count.
- **Martin (2022), AUF 48(4):233-241**, read in full:
  - Protocol: 132 crews were each told to submit at least 20% of their chains, or 10 chains, whichever was less. Crews submitted a mean of 6.689 chains (median 9) (p.235).
  - If the 20% rule was the binding limit, crew inventory is at most ~33 chains. Saws per crew is not reported; at an assumed 3-5 saws per crew, that is at most ~6-10 spares per saw. This is an upper bound only.
  - The paper's economic model assumes crews hold more than one chain per saw (p.236).
- **Conclusion:** guidance supports 1-2 spares per saw and arborist inventories suggest more, so 2 is a fair central value with the range skewed upward. These chains are a **rotation set**, so they are part-worn at about 0.5, not new.

## 3. Spares per residential saw: keep 0.1 (range 0.05-0.3), grade D
- **EPA NR-005d:**
  - Residential saws run 13 h/yr (Table 6) and have a median life of 4.3 yr (Table 4). That is ~56 operating hours per saw life, which is *less than one sharpened chain life* (58.16 h).
  - Commercial saws run 303 h/yr, which is about 5.2 chain lives per year.
- **Flow bound:**
  - Replacement supply is ~120M loops/yr (145M total minus ~25M OEM-fitted).
  - Professional saws (28.6M) at 150-300 h/yr use 74-148M of that.
  - This leaves roughly 0.0-0.2 loops per residential saw per year.
  - Multiplying by the share bought ahead (~0.5) and the holding time (1-3 yr) gives 0.05-0.3 spares per residential saw.
- **Not found:**
  - The CARB SORE2020 survey and tech doc have no questions about chains.
  - No T1-T5 source gives the share of consumer saws sold with a spare chain in the box. Retail listings only show that 2- and 3-packs exist (T6, not used).
- **Wear:** residential spares are mostly **new** (bundled, or bought ahead and never fitted), so their wear state is ~0.9-1.0.

## 4. Wear state: 0.5 for chains on saws and professional spares (range 0.4-0.6); ~0.9 for residential spares; grade C
- **Renewal theory.** When a chain is replaced on wear-out, the chain on a randomly observed saw has a mean remaining life of 0.5 of its full life. This is 0.5 or more if chain life varies.
- **Residential saws.** They retire at ~56 h (EPA) with the original chain about half used, so ~0.5 also holds.
- **Martin 2022** (p.236-237, Fig.1): 77% of 640 retired chains could still be filed, with a mean of 4.54 more sharpenings left (SD 2.22).
  - This means discarded chains still held usable life. That is an upside the model does not count.
  - It does not lower the wear state of chains in use.

## 5. Resulting totals (220M saws)

| | Central | Low | High |
|---|---|---|---|
| Owner spares (whole chains) | **76.3M** (57.2 pro + 19.1 res) | 32M | 229M |
| Owner spares, wear-weighted | **45.8M** (57.2x0.5 + 19.1x0.9) | 17M | 158M |
| Chains on saws (x0.5) | 110M | 88M | 132M |
| POOL_chain, workbook convention (spares whole) | **210M** (vs 198M, +6%) | 144M | 385M |
| POOL_chain, new-chain equivalents | **180M** (-9%) | 129M | 314M |

I recommend the wear-weighted **180M**, because the current 198M mixes whole spares with worn on-saw chains.

## Not accessed / gaps
- The PCTA and BCHA copies of the USFS Saw Operations Guide returned 403 errors or had no text. The FAO openknowledge link returned 403; I used the fao.org copy instead.
- No Skogforsk or Scandinavian chain-consumption study was found in the time budget.
