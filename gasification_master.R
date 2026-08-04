### Master Wood gasification script

scenario_sectors = c(transport    = "food_transport",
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