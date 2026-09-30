library(tidyverse)

##Assumptions
risk_part_failure <- 0.3 #the chance that a given engine, electrical, starter, carbuerator, or crankcase failute will require replacement components


##Raw data from https://www.researchgate.net/publication/288453722_Long_Term_Repair_and_Maintenance_Cost_of_some_Professional_Chainsaws/link/59ec3a1b4585151983cb7ee7/download?_tp=eyJjb250ZXh0Ijp7ImZpcnN0UGFnZSI6InB1YmxpY2F0aW9uIiwicGFnZSI6InB1YmxpY2F0aW9uIn19
## Table 1
chainsaw_results <- as_tibble(data.frame(
  models = c("MS660", "MS440", "272XP", "262XP", "266XP", "MS200", "335XPT"),
  n_machines = c(8,7,7,7,7,4,4),
  power_kW = c(5.2,4.0,3.6,3.4,3.2,1.8,1.8),
  lifetime_hours = c(2850, 3600, 3400, 4200, 4700, 1000, 400),
  n_interventions = c(315,190, 441, 130, 196, 103, 13)
))

## Fig 1
p <- .18+.27+.03+.04+.12  #the chance that a service is of the type that would need a spare part, conceivably

## Determining expected number of hours without needing a part
chainsaw_results <- chainsaw_results %>%
  mutate(avg_interventions = n_interventions / n_machines) %>%
  mutate(intervention_spacing_hours = lifetime_hours / avg_interventions)

service_interval_hours <- weighted.mean(chainsaw_results$intervention_spacing_hours,chainsaw_results$n_machines)

expected_intervals <- 1/(p*risk_part_failure)
GCIL_lifetime_hours <- service_interval_hours * expected_intervals
GCIL_lifetime_hours
