# Shared brief for fleet-size research agents

## Project
Feasibility model of how long the world's EXISTING stock of wood-processing tools could supply wood fuel
after a global catastrophe (no new manufacturing). Journal submission (MDPI/Elsevier). A reviewer already
rejected consumer-web citations. Goal: MAXIMALLY DEFENSIBLE global installed-base (fleet) figures for each
tool and annual production/sales for critical consumable components — with sensible effort, not a new
research project.

## Current method (weak) in the workbook
Installed base (Method A) = market revenue ($/yr, from SEO market-report sites) / assumed unit price x assumed
stock lifespan (yr). Method B (some saws) = 231.9M "global households owning 10+ power tools" (a US 23% survey
figure extrapolated globally, unsourced) x ownership rate. Prices, lifespans, splits are team assumptions.

## Source quality tiers (use these labels)
T1 Official statistics / regulatory (UN Comtrade, EU PRODCOM/Eurostat, US Census (CIR MA333D, ACS, AHS),
   METI, EPA NONROAD/MOVES, CARB SORE/OFFROAD surveys, national household surveys)
T2 Peer-reviewed literature
T3 Company filings / annual reports (10-K, Husqvarna Group, STIHL, Fiskars, Makita, TTI, Stanley B&D, Blount/Oregon)
T4 Industry association / trade press with named data (OPEI, EGMF, trade magazines quoting shipments)
T5 Commercial market report (Grand View, Fortune BI, etc.) — only as a last resort or triangulation point
T6 Consumer web / blogs / forums — avoid; record only if nothing else exists, flagged.

## Preferred approaches (in rough order)
1. Direct population counts (e.g. EPA NONROAD equipment populations by SCC; CARB SORE survey populations),
   scaled to global with an explicit, sourced scaling factor.
2. Unit-based flows that bypass price assumptions: units produced/traded (Comtrade quantity, PRODCOM units,
   CIR MA333D units, company units sold) x a sourced stock lifespan (e.g. EPA NONROAD median life hours /
   annual use hours -> years; scrappage curves).
3. Ownership rates from surveys x household counts.
4. Revenue / price x lifespan (current method) — but with sourced revenue (company filings) and sourced price.
Several independent methods for the same quantity are valuable: triangulation is the defensibility argument.
Workbook convention: one value per quantity; average data points of EQUAL standing; if one source is clearly
better, use it alone and note the superseded figure. Say which you recommend and why.

## Deliverables (write to your assigned directory; exact filenames given in your task)
1. <domain>_datapoints.csv, columns exactly:
   target_id,quantity,value,unit,geography,year,tier,source_type,citation,url,locator,verified,derivation_to_model_unit,value_model_unit,model_unit,notes
   - target_id: workbook ID (IB01..IB21, SP1..SP3, IB13, or pool_id e.g. POOL_chain) or NEW_xxx for new inputs
   - locator: page / table / row where the number sits
   - verified: read_primary | read_secondary | abstract_only | not_accessed
   - value_model_unit: the data point converted to the model's unit (installed base -> million units;
     pools -> million units/yr) with arithmetic shown in derivation_to_model_unit
2. <domain>_recommendations.csv, columns exactly:
   target_id,quantity,current_value,recommended_value,unit,method,data_points_used,key_citations,confidence,change_vs_current_pct,notes
3. <domain>_evidence.md: short narrative per quantity — methods tried, arithmetic, why recommendation, what
   remains uncertain, what was NOT accessible (paywalls). Quote exact figures with locators. Be honest:
   never invent a number or citation; if you could not open a document, say so (verified=not_accessed).

## Rules
- Use WebSearch/WebFetch. Try to open primary documents (PDFs, statistical tables), not summaries.
- Budget: roughly 40-80 tool calls. Stop when marginal sources stop improving defensibility.
- Keep CSV fields quoted where they contain commas.
- Do not edit any files outside your assigned scratch directory.
