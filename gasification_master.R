### Master Wood gasification script
# Run from the folder that holds this script

scenario_sectors = c(trucks       = "food_transport",
                     farm_gate    = "farm_gate",
                     electricity  = "electricity_5",
                     water        = "water",
                     heat         = "heat")

scenario_strategy = "chain_preserving_labour_first"

###--- Part 1: Load the main model, sim the main scenario


source("wood_gasification_model_0721.R")
   dat <- load_data()
   result <- simulate(
     sectors  = scenario_sectors,
     strategy = scenario_strategy,
     data     = dat
    )

   plot_results(result)

###--- Part 1b: Final demand over time for the scenario ladder, dashed once
###    the tool stock can no longer meet it

   food_sectors <- c(trucks = "food_transport", farm_gate = "farm_gate")
   demand_ladder <- list(
     "S01 Food production & transport" = food_sectors,
     "S02 S01 + heating"               = c(food_sectors, heat = "heat"),
     "S03 S02 + water treatment"       = c(food_sectors, water = "water", heat = "heat"),
     "S04 S03 + 5% electricity"        = c(food_sectors, electricity = "electricity_5",
                                           water = "water", heat = "heat"),
     "S05 S03 + 10% electricity"       = c(food_sectors, electricity = "electricity_10",
                                           water = "water", heat = "heat"))
   ladder_demand <- scenario_demand_over_time(demand_ladder, dat)
   ladder_shortfall <- vapply(demand_ladder, function(s) {
     r <- simulate(s, scenario_strategy, dat)
     if (any(!r$production_sufficient)) min(r$month[!r$production_sufficient]) else NA_real_
   }, numeric(1))
   print(ladder_shortfall)
   plot_scenario_demand(ladder_demand, "chunks", first_shortfall = ladder_shortfall)
   plot_scenario_demand(ladder_demand, "total",  first_shortfall = ladder_shortfall)

###--- Part 2: Determine Labour costs
   
   source("labour_hours_model.R")
      # Points 1 & 2 — static per-combo and pathway-level ranges
      combo_hrs  <- compute_combo_hours(dat)
      pathway_hr <- summarise_pathway_hours(combo_hrs)
      print(pathway_hr)
      write.csv(combo_hrs,  "combo_hours.csv",   row.names = FALSE)
      write.csv(pathway_hr, "pathway_hours.csv", row.names = FALSE)
   
      # Point 3 — effective hr/t over time (requires a simulate() result)
      eff_hrs <- compute_effective_hours_over_time(result, dat)
      plot_hours_over_time(eff_hrs)

###--- Part 2b: Determine energy costs (EROI)

   source("eroi_model.R")
      combo_eroi   <- compute_combo_eroi(dat)
      pathway_eroi <- summarise_pathway_eroi(combo_eroi)
      print(pathway_eroi)
      write.csv(combo_eroi,   "combo_eroi.csv",   row.names = FALSE)
      write.csv(pathway_eroi, "pathway_eroi.csv", row.names = FALSE)

      # Wood the tools themselves burn (self-consumption), by pathway and month
      fuel_df <- compute_tool_fuel_over_time(result, dat)
      plot_tool_fuel(fuel_df)
      write.csv(fuel_df, "tool_fuel_monthly.csv", row.names = FALSE)

###--- Part 3: Compute tool wearing     
      source("wear_sensitivity_model.R")
         wear_df <- compute_component_wear_over_time(result, dat)
         plot_component_wear(wear_df)
      
         survival_df <- summarise_combo_survival(result, dat)
         plot_combo_survival(survival_df)
      
         sweep_df <- run_life_sensitivity_sweep(
           data     = dat,
           sectors  = scenario_sectors,
           strategy = scenario_strategy
         )
         plot_life_sensitivity_sweep(sweep_df)
         write.csv(sweep_df, "life_sensitivity_sweep.csv", row.names = FALSE)

###--- Part 3b: Fleet attrition (who leaves the fleet when) and how the
###    result compares with constant fleets and with the
###    strict rule (no stripping parts off idle tools of another type)
         plot_fleet_attrition(result, dat)

         run_comparison <- compare_runs(list(
           attrition      = result,
           constant_fleet = simulate(scenario_sectors, scenario_strategy, dat, attrition = FALSE),
           no_stripping   = simulate(scenario_sectors, scenario_strategy, dat, cannibalize = FALSE)
         ), dat)
         print(run_comparison)
         write.csv(run_comparison, "run_comparison.csv", row.names = FALSE)

         
### --- Sanity Checks
report <- summarise_tool_hours_monthly(result, dat) %>%
  filter(hours_used_this_pathway !=0)
print(report %>% filter(over_cap))   # should return zero rows
write.csv(report, "tool_hours_monthly.csv", row.names = FALSE)

## Inspection Helper
result_trim<- filter(result, production_sufficient == TRUE)

## Wood chunks and sawdust
# Chunks over the months demand is met, and the sawdust they imply for the
# tool combos with the least and most sawdust in the methods and for this
# run's own combo mix (effective_kerf_model.R; Table 9 of the paper). Sawdust comes
# from every chunk cut, so it is charged on gross chunks: net production plus
# the chunks the chunk tools burn as their own fuel. The chipper (P5) makes
# no sawn faces and is left out.
source("effective_kerf_model.R")
kerf_csv    <- if (file.exists(KERF_INPUT_CSV)) KERF_INPUT_CSV else "kerf_input_template.csv"
kerf_combos <- compute_effective_kerf(load_kerf_inputs(kerf_csv))

V_chunk <- 0.05^3 #m^3 /chunk
Density <- 518    #kg/m^3 at 20% moisture, workbook Parameters C14
M_chunk <- Density*V_chunk #kg/chunk

cum_Production   <- sum(result_trim$kg_produced_chunks)                     # net
cum_Gross        <- cum_Production + sum(result_trim$kg_tool_fuel_chunks)
cum_chunks       <- cum_Production/M_chunk
cum_chunks_gross <- cum_Gross/M_chunk

chunk_combos <- build_combos(dat$pathways) %>% filter(output_form == "chunks")
# Every sawn chunk combo must have a kerf row and vice versa; only P5 (the
# chipper) has none. Otherwise the join below would drop a combo silently.
no_kerf  <- anti_join(chunk_combos, kerf_combos, by = c("pathway_id", "tool_ids"))
no_combo <- anti_join(kerf_combos, chunk_combos, by = c("pathway_id", "tool_ids"))
if (any(no_kerf$pathway_id != "P5") || nrow(no_combo) > 0)
  stop("Kerf rows and chunk combos don't match: ",
       paste(c(no_kerf$tool_ids[no_kerf$pathway_id != "P5"], no_combo$tool_ids), collapse = ", "))
sawn <- chunk_combos %>%
  transmute(pathway_id, tool_ids,
            gross_kg = colSums(result_trim[paste0("kg_", global_combo_id)]) / net_factor) %>%
  inner_join(kerf_combos, by = c("pathway_id", "tool_ids"), relationship = "one-to-one")
sawn_kg <- sum(sawn$gross_kg)
i_min   <- which.min(kerf_combos$dust_pct)
i_max   <- which.max(kerf_combos$dust_pct)
pick    <- function(col) c(kerf_combos[[col]][i_min], weighted.mean(sawn[[col]], sawn$gross_kg),
                           kerf_combos[[col]][i_max])

# dust_pct counts the faces, edges and corners of each chunk's share of the
# slots; dust_faces_pct is the face term alone (the first-order formula)
sawdust_summary <- tibble(
  case           = c("least sawdust", "run mix", "most sawdust"),
  tools          = c(kerf_combos$tool_ids[i_min], "gross-kg weighted", kerf_combos$tool_ids[i_max]),
  w_eff_mm       = pick("w_eff_mm"),
  dust_pct       = pick("dust_pct"),
  dust_faces_pct = pick("dust_faces_pct")) %>%
  mutate(sawn_chunks_Mt    = sawn_kg / 1e9,
         sawdust_Mt        = sawn_kg * dust_pct / 100 / 1e9,
         sawdust_faces_Mt  = sawn_kg * dust_faces_pct / 100 / 1e9,
         sawdust_solid_km3 = sawdust_Mt * 1e9 / Density / 1e9)

cat(sprintf("Months 1-%d: net chunks %.1f Mt (%.3g chunks); gross %.1f Mt (%.3g chunks), of which sawn %.1f Mt\n",
            max(result_trim$month), cum_Production / 1e9, cum_chunks, cum_Gross / 1e9,
            cum_chunks_gross, sawn_kg / 1e9))
print(as.data.frame(sawdust_summary %>% mutate(across(where(is.double), ~ round(.x, 3)))), row.names = FALSE)
write.csv(sawdust_summary, "sawdust_summary.csv", row.names = FALSE)
