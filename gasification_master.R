### Master Wood gasification script
setwd("C:/Users/BursonTimothyD/Desktop/R/Woodchipping")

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

###--- Part 1b: Final demand over time for the scenario ladder (no simulation)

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
   plot_scenario_demand(ladder_demand, "chunks")
   plot_scenario_demand(ladder_demand, "total")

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
###    result compares with the old constant-fleet model and with the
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

## Wood chunks and sawdust volume
V_chunk <- 0.05^3 #m^3 /chunk
Density <- 480 #kg/m^3
M_chunk <- Density*V_chunk #kg/chunk

cum_Production <- sum(result_trim$kg_produced_chunks)
cum_chunks <- cum_Production/M_chunk
w_kerf <- seq(from=0.001, to=.015, by = 0.001)
V_sawdust <- cum_chunks*6*0.05^2*w_kerf/2
M_sawdust <- V_sawdust * Density

sawdustFrame<- data.frame(kerfWidth<- w_kerf,
                          sawdustMass<- M_sawdust)

sawdust_ratio <- M_sawdust / cum_Production

per_chunk_sawdust <- 6*0.05^2*w_kerf/2

sawdust_V_ratio <- per_chunk_sawdust / V_chunk

ggplot(data = sawdustFrame, aes(x = kerfWidth, y=sawdustMass))+geom_line()
