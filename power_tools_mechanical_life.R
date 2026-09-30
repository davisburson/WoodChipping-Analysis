library(tidyverse)

## Assumptions
risk_part_failure <- 0.3   # the chance that a given power-supply, switch, electronics, motor, drivetrain or housing failure will require replacement components
brush_life_hours  <- 150   # motor running hours before a set of carbon brushes wears out (used to convert calendar age to running hours)

## Settings
ora_release       <- "202507"  # Open Repair Alliance release folder (data to end of July 2025)
data_dir          <- "ora_data" # where the downloaded CSV is cached
min_brush_records <- 15        # tool types need at least this many brush-failure records to calibrate hours of use
max_plausible_age <- 60        # repair records with estimated ages above this are dropped
export_labels     <- FALSE     # TRUE writes every labeled power tool record to CSV for spot-checking


## Raw data from the Open Repair Alliance aggregate dataset, ORDS v0.3
## https://github.com/openrepair/data  (CC BY-SA 4.0)
ora_file <- file.path(data_dir, str_glue("OpenRepairData_v0.3_aggregate_{ora_release}.csv"))
ora_url  <- str_glue("https://raw.githubusercontent.com/openrepair/data/master/aggregated/",
                     "{ora_release}/OpenRepairData_v0.3_aggregate_{ora_release}.csv")
if (!file.exists(ora_file)) {
  dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)
  options(timeout = max(900, getOption("timeout")))  # file is ~60 MB
  download.file(ora_url, ora_file, mode = "wb")
}

missing_markers <- c("", "#N/A", "#N/A N/A", "#NA", "-1.#IND", "-1.#QNAN", "-NaN", "-nan", "1.#IND",
                     "1.#QNAN", "<NA>", "N/A", "NA", "NULL", "NaN", "None", "n/a", "nan", "null")
repairs <- read_csv(ora_file, na = missing_markers, show_col_types = FALSE,
                    col_types = cols(.default = col_character(), product_age = col_double()))


## Classification rules
## Multilingual (EN, NL, DE, FR, DA) regular expressions, applied to lower-cased text.
## Non-ASCII letters are written as ICU escapes (e.g. \x{00e4} = a-umlaut) so the script runs in any locale.
## Tool type: first matching rule wins, applied to the last segment of partner_product_category.
tool_rules <- tribble(
  ~tool_type, ~pattern,
  "Pressure washer",
  r"(pressure|blaster|jet ?wash|k[a\x{00e4}]rcher|hochdruck|h[\x{00f8}o]jtryk|haute pression|hogedruk|power washer)",
  "Steam/window/floor cleaner",
  r"(steam|dampf|vapeur|stoom|window|fenster|vitre|vindues|floor cleaner|mop|ramen)",
  "Pump/compressor",
  r"(pump|pompe|pomp\b|pumpe|compres|kompres)",
  "Garden shredder/tiller",
  r"(shredder|h[a\x{00e4}]cksler|broyeur|hakselaar|vertikut|rotavator|scarif|tiller|kompostkv)",
  "Heat/glue/soldering",
  r"(heat gun|hot air|heteluft|heissluft|d\x{00e9}capeur|glue|lijm|kleb|solder|soldeer|l[\x{00f6}o]tkolben|fer \x{00e0} souder|weed burner|br[\x{00e6}a]nder)",
  "Clipper/trimmer (unclear)",
  r"(^clipper / trimmer$)",
  "Chainsaw",
  r"(chain ?saw|kettens[\x{00e4}a]ge|k[\x{00e6}a]desav|motorsav|tron[\x{00e7}c]onneuse|kettingzaag)",
  "Hedge trimmer",
  r"(hedge|heg|haag|hecken|h[\x{00e6}a]kk?e?klip|h[\x{00e6}a]kk?e?saks|taille[ -]?haie|coupe[ -]?haie|heggeschaar)",
  "Grass trimmer/brushcutter",
  r"(strimmer|grass trim|weed|gr[\x{00e6}a]strim|rasentrim|coupe[ -]?bo?rd?ure|taille[ -]?bordure|d[\x{00e9}e]brou?ss?ailleuse|kantklip|kants?k[\x{00e6}a]rer|edge ?cutter|buskrydder|brush ?cutter|freischneider|graskant|trimmer)",
  "Leaf blower",
  r"(blow|bl[\x{00e4}a]s|bl[\x{00e6}a]s|souffleur|l[\x{00f8}o]vsuger|bladblazer|bladzuiger|laubsauger)",
  "Sander/grinder/multitool",
  r"(sand|lime [\x{00e9}e]lectrique|schuur|schleif|slib|pon[\x{00e7}c]euse|grind|meuleuse|disqueuse|vinkelsl|\bflex\b|polish|polijst|dremel|multi ?tool|rystepud|poleer|polier|haakse|slijp|disc cutter|cutting machine|doorslijp)",
  "Saw/planer/router",
  r"(saw|zaag|s[\x{00e4}a]ge|sav$|\bsav\b|stiksav|rundsav|scie|jigsaw|planer|schaaf|hobel|rabot|milling|fr[\x{00e4}a]se|frees|router|d[e\x{00e9}]fonceuse|decoupeer|decoupeuse)",
  "Drill/driver",
  r"(drill|perforat|boor|bohr|bore|foreuse|perceuse|visseuse|schraub|skrue|screw|akku.?schrauber|klopboor|percussion|boulonneuse|impact)",
  "Generic/unspecified power tool",
  r"(power tool|diy tool|werkzeug|v[\x{00e6}a]rkt[\x{00f8}o]j|outil|gereedschap|^motor$|^$|elektrowerkzeug)"
)

fault_rules <- tribble(
  ~fault, ~pattern,
  "battery",
  r"(\baccu|akku|batter(y|ies|ie|ij|i)\b|batterie|\bbatteri|\bcells?\b|cellen|zellen|li-?ion|lithium|charger|chargeur|oplader|ladeger|\blader\b|laadt|opladen|charging|laadt niet|recharg|\bbms\b|ne charge|charge plus|charge pas|plus de charge|l[\x{00e4}a]dt nicht|nicad|nicd|nimh|nycad)",
  "cord",
  r"(snoer|kabel|c[a\x{00e2}]ble|(?<!cutting )(?<!trimmer )(?<!release )(?<!new cutting )\bcord\b(?! (feed|line))|power ?lead|mains lead|\blead (was|is|broken|damaged|cut|faulty|replaced|shortened)|plug\b|stekker|stecker|\bfiche\b|\bprise\b|\bwir(e|es|ing)\b|draadbreuk|kabelbr|wackelkontakt|loose (connection|contact)|slecht contact|bad connection|poor connection|connector|aansluiting|solder|soldeer|l[\x{00f6}o]tstelle|\bflex\b|extension|verlengsnoer|\bfil (arrach|coup|cass|d[\x{00e9}e]nud|d[\x{00e9}e]tach|dessoud)|fils? \x{00e9}lectrique|los draadje|losse draad|draadje los|draad (los|gebroken|afgebroken)|fils? (coup|arrach|cass|d[\x{00e9}e]nud|d[\x{00e9}e]tach|re ?sou?d|d[\x{00e9}e]ss?ou?d|sou?d)|\blead\b(?! to)|los(se)? contact|lose contact|contact (los|loose)|mauvais contact|faux contact|slechte? contact|kontaktproblem|knickschutz|zuleitung|netzkabel|aderbreuk|alimentation [\x{00e9}e]lectrique|cordon)",
  "switch",
  r"(schakelaar|\bswitch(es)?\b(?! ?(on|off))|interrupteur|schalter|g[\x{00e2}a]chette|trigger|trekker|afbryder|dead ?man|\bbouton\b|aan/uit|aan-uit|on/off|drukknop|tuimel|t[a\x{00e4}]ster|contacteur|commutateur|schakellip|dodemans|totmann|marche[ -/]arr[\x{00ea}e]t)",
  "electronics",
  r"(elektron|electron|[\x{00e9}e]lectroni|\bpcb\b|printplaat|\bprint(je)?\b|circuit ?board|control ?board|platine|carte [\x{00e9}e]lectr|\bcarte\b|condensat|capacitor|kondensat|\bfuse|zekering|sicherung|fusible|thermal (fuse|cut)|thermo ?zekering|thermische|resistor|widerstand|\bweerstand|transistor|triac|mosfet|\bdiode|thyristor|speed control|toerental ?regel|toerentalregelaar|drehzahl|variateur|regelaar|regel ?elektronica|soft ?start|anlaufstrom|controller|ontstor|entst[\x{00f6}o]r|suppress|varistor|relais|\brelay|\bmodule\b|\bchip\b|\belco\b|smd|(?<!short )(?<!short-)(?<!court-)(?<!court )(?<!kurz)(?<!open )\bcircuit\b(?! break)(?! in (the )?motor)|regelcircuit|steuerteil|steuerung|steuerplatine|r[\x{00e9}e]gulat|toerenregel|snelheidsregel|spanningsregel|soft ?starter)",
  "brushes",
  r"(koolborstel|\bkolen\b|\bkool\b|kohle|balais|charbons?\b|carbon brush|\bbrush(es)?\b(?! ?(bar|cutter|roll|head))|kulb[\x{00f8}o]rst|\bkul\b|commutator|collector|collecteur|kollektor|borstels?\b|kooltjes)",
  "motor",
  r"((motor|moteur|engine)\s*(is\s*|was\s*|has\s*|zit\s*|ist\s*|est\s*)?(defect|defekt|kapot|kaputt|broken|burn|doorgebrand|verbrand|br[\x{00fb}u]l|grill|hs\b|dead|seized|failed|fried|shorted|gone|mort|cass|d[\x{00e9}e]fectu|durchgebrannt|blockiert|stuk\b|fault|beschadigd|kortsluit|kurzschluss|en court)|(burnt|burned|burn(t|ed)[ -]?out|faulty|dead|defect(e|ive)?|kapotte|seized|broken|doorgebrande|verbrande|defekter?)\s+motor|motor ?(failure|fault|schade|schaden|problem)|motorschade|motorschaden|probl[\x{00e8}e]me (de |au )?moteur|motor (vervangen|replaced|getauscht|ersetzt)|nieuwe motor|new motor|remplacer (le )?moteur|panne moteur|kortsluiting (in )?(de )?motor|court-?circuit (du |dans le |au )?moteur|short(ed)? (in )?(the )?motor|motor short|kurzschluss (im )?motor|(motor|moteur).{0,25}(rook|smoke|fum|raucht|qualmt)|(rook|smoke|fum[\x{00e9}e]e).{0,20}(motor|moteur)|armature|\banker|motoranschluss|\brotor\b|\bstator\b|winding|wikkeling|wicklung|bobinage|\binduit\b|field coil|veldspoel|feldspule|inducteur|open circuit in (the )?motor)",
  "drivetrain",
  r"(\bgear|tandwiel|tandrad|zahnr[\x{00e4}a]d|getriebe|engrenage|pignon|tandhjul|gearkasse|bearing|kogellager|\blagers?\b|lagerschad|roulement|kugellager|chuck|boorkop|bohrfutter|mandrin|borepatron|boorhouder|clutch|koppeling|kupplung|embrayage|spindle|spindel|\bshaft|aandrijfas|welle\b|\baxe\b|\bbelt\b|\bsnaar|\briem|drijfriem|courroie|\briemen|pulley|poulie|slagmechanisme|hammer mechanism|percussion|excent|exzenter|\bfan\b|ventilat|l[\x{00fc}u]fter|\barbre\b|entra[\x{00ee}i]nement|drive mechanism|aandrijving|antrieb|crank|krukas|\bworm|\bcam\b|n[\x{00f8}o]ddek)",
  "working_parts",
  r"(\bblades?\b|\bmes\b|\bmessen\b|\blames?\b|messer|zaagblad|s[\x{00e4}a]geblatt|\bchain\b(?! ?saw)|\bketting\b|\bkette\b|cha[\x{00ee}i]ne|guide bar|chain bar|cutter bar|zwaard|schwert|\bspool|trimmer line|cutting line|line (not |won.?t |doesn.?t )?feed|replac\w* (the )?line|schuurvoet|schuurzool|klittenband|velcro|maaidraad|trimdraad|nylondraad|fil de coupe|fil nylon|bobine|sanding pad|schuurzool|\bzool\b|schleifteller|plateau|\bhose\b|\bslang\b|schlauch|tuyau|nozzle|lans|lance|\bpump|\bpomp|pompe|pumpe|\bseals?\b|o-?ring|dichting|dichtung|\bjoint\b|pakking|\bvalve|\bklep|ventil|clapet|impeller|knive|kniv|klinge)",
  "housing",
  r"(behuizing|housing|casing|geh[\x{00e4}a]use|bo[\x{00ee}i]tier|\bcarter\b|\bhandle\b|\bhandles\b|handvat|\blatch|handgreep|handgriff|\bgriff|poign[\x{00e9}e]e|\bcover\b|\bkap\b|beschermkap|deksel|\bguard|crack|gebarsten|gescheurd|\bgebroken plastic|plastic (is )?(broken|cracked|gebroken)|kunststof|plastique|\bclip\b|lipje|screw ?hole|schroefgat|schraubloch|fissur|f[\x{00ea}e]lure|\bkast\b|body (broken|cracked))",
  "maintenance",
  r"(schoongemaakt|schoonmaken|cleaned|cleaning|\bclean\b|nettoy|gereinig|reinig|\bvuil|vervuild|\bdirt|dirty|\bdust|verstop|clogg|coinc|oiling|\boiled\b|gefettet|blocked|bloqu|jammed|\bstuck\b|\bvast\b(?!gezet)|gripp|seized|gesmeerd|smeren|lubricat|greas|\bvet\b|graiss|ge[\x{00f6}o]lt|geschmiert|schmier|sharpen|geslepen|\bslijp|aiguis|aff\x{00fb}t|affut|kalk|ontkalk|d[\x{00e9}e]tartr|descal|\brust|roest|rouille|\brost\b|verharzt|\bgomm)",
  "no_fault",
  r"(nothing wrong|no fault|niets aan de hand|niks aan de hand|niets mis|geen (defect|probleem|fout)|kein fehler|rien trouv|pas de panne|works? fine|working fine|worked fine|werkt prima|funktioniert einwandfrei|user error|gebruikersfout|bedieningsfout|uitleg gegeven|explained how|flat battery|accu (was )?leeg|battery (was )?flat|needed charging|doet het gewoon\b|no defect|funktioniert wieder ohne|pas de d[\x{00e9}e]faut)"
)

petrol_pattern       <- r"(petrol|benzin|benzine|\bessence\b|\bfuel|carbu|spark ?plug|bougie|z[\x{00fc}u]ndkerze|t[\x{00e6}a]ndr[\x{00f8}o]r|2[- ]?stroke|two[- ]stroke|tweetakt|zweitakt|2[- ]?temps|\bchoke|primer|starter (rope|cord)|pull ?cord|startseil|trekkoord|seilzug|lanceur|thermique|verbrennungsmotor|\bmengsmering|m[\x{00e9}e]lange)"
motor_strong_pattern <- r"((motor|moteur|engine)\s*(is\s*|was\s*|has\s*|zit\s*|ist\s*|est\s*)?(defect|defekt|kapot|kaputt|broken|burn|doorgebrand|verbrand|br[\x{00fb}u]l|grill|hs\b|dead|seized|failed|fried|shorted|gone|mort|cass|d[\x{00e9}e]fectu|durchgebrannt|blockiert|stuk\b|fault|beschadigd|kortsluit|kurzschluss|en court)|(burnt|burned|burn(t|ed)[ -]?out|faulty|dead|defect(e|ive)?|kapotte|seized|broken|doorgebrande|verbrande|defekter?)\s+motor|motor ?(failure|fault|schade|schaden)|motorschade|motorschaden|motor (vervangen|replaced|getauscht|ersetzt)|nieuwe motor|new motor|remplacer (le )?moteur)"
charger_pattern      <- r"(trafo|transformer|transformateur|ladeschale|charger|chargeur|oplader|ladeger)"
battery_as_type_pattern  <- r"(battery[ /-]?(powered|operated)|is battery|battery/cordless|cordless so)"
battery_fault_nearby     <- r"((battery|batter[iy]|accu|akku).{0,25}(dead|flat|defect|defekt|kapot|hs|won.?t|not|niet|nicht|replac|vervang|charg|laad|l\x{00e4}dt|lade))"

## Hand-held DIY & garden electric tools kept for analysis; everything else in the "Power tool" category is dropped
core_tools <- c("Drill/driver", "Saw/planer/router", "Sander/grinder/multitool", "Chainsaw",
                "Hedge trimmer", "Grass trimmer/brushcutter", "Leaf blower", "Generic/unspecified power tool")
part_dependent <- c("cord", "battery", "switch", "electronics", "brushes", "motor", "drivetrain", "housing")

classify_tool <- function(category) {
  cat_clean <- category %>% replace_na("") %>% str_replace("^.*~", "") %>% str_trim() %>% str_to_lower()
  tool <- rep(NA_character_, length(cat_clean))
  for (i in seq_len(nrow(tool_rules))) {
    hit <- is.na(tool) & str_detect(cat_clean, tool_rules$pattern[i])
    tool[hit] <- tool_rules$tool_type[i]
  }
  replace_na(tool, "Other")
}

classify_fault <- function(problem) {
  txt <- str_to_lower(replace_na(problem, ""))
  has_text <- str_trim(txt) != ""
  flags <- map(set_names(fault_rules$pattern, fault_rules$fault), ~ has_text & str_detect(txt, .x))
  motor_strong <- str_detect(txt, motor_strong_pattern)
  # winding/transformer mentions in a charger context belong to the charger, not the tool motor
  flags$motor <- flags$motor & !(flags$battery & str_detect(txt, charger_pattern) & !motor_strong)
  # "battery-powered" describing the tool is not a battery fault unless a battery problem is also stated
  flags$battery <- flags$battery & !(str_detect(txt, battery_as_type_pattern) & !str_detect(txt, battery_fault_nearby))
  # primary fault: deeper or more specific diagnoses win over peripheral mentions and maintenance words
  case_when(
    !has_text                   ~ "No description",
    flags$no_fault              ~ "no_fault",
    flags$motor & motor_strong  ~ "motor",
    flags$electronics           ~ "electronics",
    flags$brushes               ~ "brushes",
    flags$switch                ~ "switch",
    flags$battery               ~ "battery",
    flags$motor                 ~ "motor",
    flags$cord                  ~ "cord",
    flags$drivetrain            ~ "drivetrain",
    flags$working_parts         ~ "working_parts",
    flags$housing               ~ "housing",
    flags$maintenance           ~ "maintenance",
    TRUE                        ~ "Unspecified"
  )
}

power_tools <- repairs %>%
  filter(product_category == "Power tool") %>%
  mutate(
    tool_type = classify_tool(partner_product_category),
    petrol    = str_detect(str_to_lower(str_c(replace_na(partner_product_category, ""), " ",
                                              replace_na(problem, ""))), petrol_pattern),
    primary_fault = classify_fault(problem),
    in_analysis = tool_type %in% core_tools & !petrol,
    diagnosed   = !primary_fault %in% c("Unspecified", "No description"),
    age_ok      = !is.na(product_age) & between(product_age, 0, max_plausible_age)
  )

if (export_labels) {
  power_tools %>%
    select(id, data_provider, country, event_date, partner_product_category, tool_type, petrol, in_analysis,
           product_age, repair_status, repair_barrier_if_end_of_life, primary_fault, problem) %>%
    write_csv(file.path(data_dir, str_glue("power_tool_repairs_labeled_{ora_release}.csv")))
}

analysis <- power_tools %>% filter(in_analysis)


## Table 1 equivalent: repair ages by tool type
brush_ages <- analysis %>%
  filter(diagnosed, primary_fault == "brushes", age_ok) %>%
  group_by(tool_type) %>%
  summarise(n_brush_failures = n(), median_age_brush_failure_yrs = median(product_age))

tool_results <- analysis %>%
  filter(age_ok) %>%
  group_by(tool_type) %>%
  summarise(n_records_with_age = n(), median_age_at_repair_yrs = median(product_age)) %>%
  inner_join(brush_ages, by = "tool_type") %>%
  filter(n_brush_failures >= min_brush_records)

## Fig 1 equivalent: diagnosed repairs by primary fault, same tool types
fault_counts <- analysis %>%
  filter(diagnosed, tool_type %in% tool_results$tool_type) %>%
  count(primary_fault, name = "n")

p <- sum(fault_counts$n[fault_counts$primary_fault %in% part_dependent]) / sum(fault_counts$n)  #the chance that a repair is of the type that would need a spare part, conceivably


## Determining expected number of hours without needing a part
tool_results <- tool_results %>%
  mutate(usage_hours_per_year = brush_life_hours / median_age_brush_failure_yrs) %>%
  mutate(intervention_spacing_hours = median_age_at_repair_yrs * usage_hours_per_year)

service_interval_hours <- weighted.mean(tool_results$intervention_spacing_hours, tool_results$n_records_with_age)

expected_intervals <- 1/(p*risk_part_failure)
GCIL_lifetime_hours <- service_interval_hours * expected_intervals
GCIL_lifetime_hours


## ---- Optional: inspect inputs and sensitivity to the two assumptions ----
print(tool_results, width = Inf)
print(fault_counts %>% mutate(share = n / sum(n), part_dependent = primary_fault %in% part_dependent) %>% arrange(desc(n)))

sensitivity <- expand_grid(brush_life = c(50, 100, 150, 200), risk = c(0.2, 0.3, 0.34, 0.5)) %>%
  mutate(lifetime_hours = map2_dbl(brush_life, risk, function(L, r) {
    spacing <- tool_results$median_age_at_repair_yrs * (L / tool_results$median_age_brush_failure_yrs)
    weighted.mean(spacing, tool_results$n_records_with_age) / (p * r)
  })) %>%
  pivot_wider(names_from = risk, values_from = lifetime_hours, names_prefix = "risk_")
print(sensitivity)

## =============================================================================
## Topology-adjusted life per modelled tool
## =============================================================================
## The pooled GCIL figure above answers "how long until a hand-held DIY power tool
## needs a part that cannot be obtained", using one fault mix for every tool type
## and mixing brushed with brushless and corded with cordless machines. Three of
## the fault classes can only occur on particular topologies:
##
##   brushes  - brushed (universal) motors only
##   battery  - battery tools only
##   cord     - corded tools only
##
## Everything else (switch, electronics, motor, drivetrain, housing) occurs on any
## topology and accounts for ~51% of diagnosed faults. That is why the gap between
## stationary and hand-held machines is much narrower than motor-rating arguments
## suggest: cords and switches alone are a third of all faults and are
## topology-blind.
##
## Reformulating in terms of absolute fault RATES rather than shares removes the
## question of how to renormalise p after deleting inapplicable classes:
##
##   hours to first unobtainable part = 1 / (risk * sum of part-dependent rates)
##   rate_c = share_c / intervention_spacing_hours
##
## which reduces exactly to spacing/(p * risk) when the modelled fleet has the same
## composition as the ORA cohort. To retarget it, un-mix the three
## topology-exclusive classes by the ORA cohort composition and re-mix at the
## modelled fleet composition.
##
## Caveats, in descending order of importance:
##  1. The "cord" regex also catches internal wiring, connectors and solder joints,
##     which exist on cordless tools too. Treating the whole class as corded-only
##     therefore overstates the benefit of going cordless.
##  2. ora_cordless is inferred, not observed - see ORA_TOPOLOGY below.
##  3. intervention_spacing_hours is calibrated from brush-failure ages, which only
##     exist for brushed tools. Borrowing it for brushless fleets assumes the usage
##     RATE (hours per year) is a property of how people use saws rather than of
##     the motor inside, which seems safe.
##  4. Tools carrying an explicit battery component elsewhere in the model must
##     exclude the battery class here or it is counted twice - see exclude_battery.

## Composition of the ORA cohort, needed to un-mix the observed rates. Brushless
## was still rare in the DIY tools of this cohort (median age at repair 9-10 years,
## so mostly sold 2013-2016), hence ora_brushed ~ 0.95.
## ora_cordless is inferred two independent ways for Saw/planer/router:
##   text hints  : 28 cordless vs 104 corded among the 132 records that hint -> 0.21
##   battery-rate: battery is 3.0% of saw faults; at the battery-fault rate implied
##                 by drills (0.259/0.761 = 0.34) that implies                -> 0.09
## The two bracket 0.09-0.21, so 0.15 is used as the midpoint. Only 9% of records
## hint at all, and a record is likelier to mention a cord when the cord is the
## fault, so treat these as indicative.
ORA_TOPOLOGY <- tribble(
  ~tool_type,                  ~ora_brushed, ~ora_cordless,
  "Saw/planer/router",                 0.95,          0.15,
  "Drill/driver",                      0.95,          0.70,
  "Sander/grinder/multitool",          0.95,          0.16,
  "Hedge trimmer",                     0.95,          0.25,
  "Grass trimmer/brushcutter",         0.95,          0.50,
  "Leaf blower",                       0.95,          0.32
)

## The modelled fleet. fleet_brushed / fleet_cordless are fractions of the
## installed stock of each tool_id and are judgement calls - starting points,
## not findings:
##   bandsaws and cabinet/contractor table saws are belt-driven single-phase
##     induction machines: brushed 0, cordless 0
##   tablesaw_residential straddles two classes - jobsite saws are direct-drive
##     universal (brushed), contractor saws are induction - so 0.5 is a placeholder
##     that needs the fleet definition settled
##   skillsaw and dropsaw are overwhelmingly brushed, and the cordless share of
##     installed STOCK lags the cordless share of current sales
FLEET_TOPOLOGY <- tribble(
  ~tool_id,               ~tool_type,          ~fleet_brushed, ~fleet_cordless, ~exclude_battery,
  "bandsaw_industrial",   "Saw/planer/router",           0.00,            0.00,            FALSE,
  "bandsaw_residential",  "Saw/planer/router",           0.00,            0.00,            FALSE,
  "tablesaw_industrial",  "Saw/planer/router",           0.00,            0.00,            FALSE,
  "tablesaw_residential", "Saw/planer/router",           0.50,            0.00,            FALSE,
  "skillsaw",             "Saw/planer/router",           0.85,            0.35,            FALSE,
  "dropsaw",              "Saw/planer/router",           0.90,            0.20,            FALSE
)

## Per-tool-type fault mix, replacing the single pooled p used above.
tool_fault_mix <- analysis %>%
  filter(diagnosed, tool_type %in% tool_results$tool_type) %>%
  count(tool_type, primary_fault) %>%
  group_by(tool_type) %>%
  mutate(share = n / sum(n), n_diagnosed = sum(n)) %>%
  ungroup()

## Rate-based life for one (tool_type, composition) combination.
topology_life <- function(type, fleet_brushed, fleet_cordless, exclude_battery = FALSE,
                          risk = risk_part_failure, brush_life = brush_life_hours,
                          ora_cordless = NULL) {
  mix <- filter(tool_fault_mix, tool_type == type)
  ora <- filter(ORA_TOPOLOGY, tool_type == type)
  tr  <- filter(tool_results, tool_type == type)
  k_ora <- if (is.null(ora_cordless)) ora$ora_cordless else ora_cordless
  spacing <- tr$median_age_at_repair_yrs * (brush_life / tr$median_age_brush_failure_yrs)

  share <- set_names(mix$share, mix$primary_fault)
  get <- function(cls) if (cls %in% names(share)) share[[cls]] else 0

  ## un-mix by the ORA cohort composition, re-mix at the fleet composition
  rate <- c(
    brushes     = get("brushes") / ora$ora_brushed * fleet_brushed,
    battery     = if (exclude_battery) 0 else get("battery") / k_ora * fleet_cordless,
    cord        = get("cord") / (1 - k_ora) * (1 - fleet_cordless),
    switch      = get("switch"),
    electronics = get("electronics"),
    motor       = get("motor"),
    drivetrain  = get("drivetrain"),
    housing     = get("housing")
  )
  tibble(spacing_hours = spacing,
         sum_part_dependent_rate = sum(rate),
         life_hours = spacing / (sum(rate) * risk))
}

fleet_life <- FLEET_TOPOLOGY %>%
  mutate(est = pmap(list(tool_type, fleet_brushed, fleet_cordless, exclude_battery),
                    topology_life)) %>%
  unnest(est) %>%
  select(tool_id, fleet_brushed, fleet_cordless, spacing_hours,
         sum_part_dependent_rate, life_hours) %>%
  mutate(across(where(is.numeric), ~round(.x, 3)))

cat("\n=== topology-adjusted life per modelled tool ===\n")
print(fleet_life, width = Inf)

## Reference points: the same calculation at the ORA cohort composition (which
## reproduces the script logic with a per-type rather than pooled fault mix), and
## at the three pure topologies.
reference <- bind_rows(
  topology_life("Saw/planer/router", 0.95, 0.15) %>% mutate(case = "ORA cohort composition"),
  topology_life("Saw/planer/router", 1.00, 0.00) %>% mutate(case = "all brushed, all corded"),
  topology_life("Saw/planer/router", 0.00, 0.00) %>% mutate(case = "all brushless, all corded"),
  topology_life("Saw/planer/router", 0.00, 1.00) %>% mutate(case = "all brushless, all cordless")
) %>% select(case, sum_part_dependent_rate, life_hours) %>%
  mutate(across(where(is.numeric), ~round(.x, 3)))
cat("\n=== reference compositions, Saw/planer/router ===\n")
print(reference, width = Inf)

## The stationary-machine answer is sensitive to ora_cordless, the weakest input:
## it sets how much of the observed cord-fault rate is attributed to the corded
## part of the cohort, and hence how much is charged to an all-corded fleet.
cat("\n=== stationary machine (brushed 0, cordless 0) vs ora_cordless ===\n")
ora_sens <- map_dfr(c(0.05, 0.09, 0.15, 0.21, 0.30), function(k) {
  topology_life("Saw/planer/router", 0, 0, ora_cordless = k) %>% mutate(ora_cordless = k)
}) %>% select(ora_cordless, life_hours) %>% mutate(life_hours = round(life_hours))
print(ora_sens)
