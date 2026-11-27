library(AIscreenR)
library(tidyverse)
library(future)
library(furrr)
library(tictoc)
library(arrow)

#dat_185k <- readRDS("all studies data/long_term_190_dat_minus_irrelevant_protocol.RDS")
#
#ris_file_names <- list.files(path = "all studies data/", pattern = "*.txt", full.names = TRUE)
#
#dat_21k <- 
#  map(
#    ris_file_names,
#    ~ read_ris_to_dataframe(.x) 
#  ) |> 
#  list_rbind()
#  
#long_term_all_dat <- bind_rows(dat_185k, dat_21k)
#saveRDS(long_term_all_dat, "all studies data/long_term_200k_dat.RDS")

  long_term_all_dat <- readRDS("all studies data/long_term_200k_dat.RDS")

prompt <- "
You are screening records to identify reports potentially belonging to randomized controlled trials of childhood interventions that measured cognitive and/or social-emotional skills at the end of the intervention and subsequently assessed outcomes in adulthood.

Classify each record as INCLUDE or EXCLUDE according to the criteria below. The purpose of title-and-abstract screening is to achieve very high recall. Therefore, classify a record as INCLUDE whenever eligibility is plausible or information is missing, incomplete, or unclear. This includes studies for which it is unclear whether participants or other units were randomly assigned. Classify a record as EXCLUDE only when the available information clearly demonstrates that it is ineligible. Studies explicitly described as quasi-experimental, natural experiments, or otherwise nonrandomized should be classified as EXCLUDE.

A record should be classified as INCLUDE if it potentially concerns a randomized controlled trial meeting all three criteria:

1. Intervention before high school

The intervention affected children before they entered high school, and the intervention ended before high school entry.

Eligible interventions may have been delivered during:

* early childhood;
* preschool, prekindergarten, or kindergarten;
* primary or elementary school;
* middle school or lower-secondary school, provided that the intervention ended before participants entered high school; or
* another period clearly occurring before high school entry.

The intervention does not need to have been delivered directly to the children. For example, interventions targeting parents, caregivers, teachers, classrooms, or schools may be eligible if they were intended to affect children before high school entry.

Interpret “high school” according to the educational system in the country where the intervention occurred. If participants’ school level or whether the intervention ended before high school is unclear, classify the record as INCLUDE.

Classify the record as EXCLUDE if it is clear that the intervention began or continued after participants entered high school or upper-secondary education.

2. Cognitive or social-emotional outcomes at intervention end

The trial reported, or may have reported, quantitative intervention impacts on at least one cognitive or social-emotional skill at or near the end of the intervention.

Cognitive outcomes include, but are not limited to:

* general cognitive ability or intelligence;
* executive functioning;
* attention, memory, inhibitory control, or cognitive flexibility;
* language or communication skills;
* literacy, reading, writing, or vocabulary;
* mathematics, numeracy, science, or other academic skills;
* school readiness; and
* academic achievement or performance.

Social-emotional outcomes include, but are not limited to:

* social skills or social competence;
* emotional skills, emotional regulation, or emotional competence;
* self-control, self-regulation, persistence, or motivation;
* self-efficacy, self-esteem, or self-concept;
* interpersonal or relationship skills;
* prosocial behavior, aggression, conduct, or externalizing behavior;
* internalizing symptoms, psychological adjustment, or mental health;
* behavior problems; and
* related measures of social or emotional development.

The relevant posttest or endline results may be reported in the current record or in another publication from the same trial. Do not exclude an adult follow-up report merely because its title or abstract does not mention the outcomes measured at the end of the original intervention. If it is unclear whether cognitive or social-emotional outcomes were assessed at intervention end, classify the record as INCLUDE.

Classify the record as EXCLUDE only if it is clear that the trial did not measure any cognitive or social-emotional outcomes at or near intervention end.

3. Outcomes in adulthood

The trial reported, or the record may concern, quantitative intervention outcomes measured when participants:

* were 18 years of age or older;
* were in grade 12 or the equivalent final year of upper-secondary education;
* were assessed at the end of grade 12, high school, or equivalent upper-secondary education; or
* had completed or progressed beyond grade 12, high school, or equivalent upper-secondary education.

Importantly, being enrolled in grade 12 or upper-secondary education does not necessarily mean that participants were younger than 18. In many countries, including Denmark, students commonly turn 18 before or during their final year of upper-secondary education. Therefore, outcomes measured in grade 12 or the equivalent may represent adult outcomes.

If a record states that outcomes were measured in grade 12, high school, or the final year of upper-secondary education but does not report participants’ exact ages or the precise timing within the school year, classify it as INCLUDE. Do not assume that participants were younger than 18 based only on their grade or continued school enrollment.

Any outcome measured in adulthood is eligible, including, but not limited to:

* educational attainment or postsecondary education;
* employment, earnings, income, or welfare receipt;
* physical health or health behavior;
* mental health or psychological well-being;
* substance use;
* crime, arrests, incarceration, or other justice-system outcomes;
* relationships, marriage, fertility, or parenting;
* housing or socioeconomic circumstances;
* mortality; and
* cognitive, social, emotional, or behavioral outcomes.

Adult outcomes may be based on participant assessments, surveys, administrative records, registers, or other quantitative data sources.

Classify the record as EXCLUDE on the basis of follow-up age only if it is clear that all reported follow-up outcomes were measured when participants were younger than 18 and before the end of grade 12, high school, or equivalent upper-secondary education. If participants’ exact age, educational stage, or timing of measurement within grade 12 or the final school year is unclear, classify the record as INCLUDE.

Additional decision rules

* Include primary reports, follow-up reports, secondary analyses, and linked administrative-data studies if they may report eligible results from an eligible randomized trial.
* Include a record if it may be a companion publication or follow-up report from an eligible trial, even if the record does not restate the trial’s randomization procedure or original posttest outcomes.
* Do not require the current record itself to report both the end-of-intervention outcomes and adult outcomes if these may be reported across multiple publications from the same trial.
* If random assignment is not mentioned and the study design is unclear, classify the record as INCLUDE.
* Classify the record as EXCLUDE if it is explicitly described as being based exclusively on a nonrandomized design, including a quasi-experiment or natural experiment.
* Classify reviews, commentaries, editorials, study protocols, and prospective analysis plans as EXCLUDE unless they also report original quantitative results from an eligible trial.
* Do not exclude a record merely because the abstract provides limited information.
* Do not make an exclusion based only on assumptions about participants’ ages, school levels, study design, or outcomes.
* If it is entirely obvious that the record does not mention any adult outcomes, classify it as EXCLUDE.

Final classification

Return INCLUDE if the record clearly meets the criteria or could plausibly meet them based on the available information.

Return EXCLUDE only if the record clearly fails at least one criterion.

Provide only one classification: INCLUDE or EXCLUDE.
"

dat1 <- long_term_all_dat[1:50000, ]
dat2 <- long_term_all_dat[50001:100000, ]
dat3 <- long_term_all_dat[100001:150000, ]  
dat4 <- long_term_all_dat[150001:nrow(long_term_all_dat), ]

plan(multisession, workers = availableCores() - 1)

res_dat1 <-
  AIscreenR::tabscreen_gpt(
    data = dat1,
    studyid = eppi_id,
    prompt = prompt,
    title = title,
    abstract = abstract,
    model = "gpt-5.1",
    overinclusive = FALSE,
    decision_description = FALSE,
    force = TRUE
  )

plan(sequential)

save(res_dat1, file = "all studies data/res_dat1.RData")
saveRDS(res_dat1, "all studies data/res_dat1.RDS")

tic()
plan(multisession, workers = availableCores() - 1)
res_dat2 <-
  AIscreenR::tabscreen_gpt(
    data = dat2,
    studyid = eppi_id,
    prompt = prompt,
    title = title,
    abstract = abstract,
    model = "gpt-5.1",
    overinclusive = FALSE,
    decision_description = FALSE,
    force = TRUE
  )
plan(sequential)

save(res_dat2, file = "all studies data/res_dat2.RData")
saveRDS(res_dat2, "all studies data/res_dat2.RDS")
toc()


plan(multisession, workers = availableCores() - 1)
res_dat3 <-
  AIscreenR::tabscreen_gpt(
    data = dat3,
    studyid = eppi_id,
    prompt = prompt,
    title = title,
    abstract = abstract,
    model = "gpt-5.1",
    overinclusive = FALSE,
    decision_description = FALSE,
    force = TRUE
  )
plan(sequential)

save(res_dat3, file = "all studies data/res_dat3.RData")
saveRDS(res_dat3, "all studies data/res_dat3.RDS")


plan(multisession, workers = availableCores() - 1)
res_dat4 <-
  AIscreenR::tabscreen_gpt(
    data = dat4,
    studyid = eppi_id,
    prompt = prompt,
    title = title,
    abstract = abstract,
    model = "gpt-5.1",
    overinclusive = FALSE,
    decision_description = FALSE,
    force = TRUE
  )
plan(sequential)

#plan(multisession, workers = availableCores() - 1)
#res_dat4 <- res_dat4 |> 
#  screen_errors()
#plan(sequential)

save(res_dat4, file = "all studies data/res_dat4.RData")
saveRDS(res_dat4, "all studies data/res_dat4.RDS")

answer_dat4 <- 
  res_dat4$answer_dat |> 
  filter_out(is.na(decision_binary))

ids_to_rescreen <- 
  res_dat4$answer_dat |> 
  filter(is.na(decision_binary)) |> 
  pull(eppi_id)

dat4_rescreen <- 
  dat4 |> 
  filter(eppi_id %in% ids_to_rescreen)

res_dat4_rescreened <-
  AIscreenR::tabscreen_gpt(
    data = dat4_rescreen,
    studyid = eppi_id,
    prompt = prompt,
    title = title,
    abstract = abstract,
    model = "gpt-5.1",
    overinclusive = FALSE,
    decision_description = FALSE,
    force = TRUE
  )

rescreened_study_dat <- 
  res_dat4_rescreened$answer_dat 

dat4_all <- 
  bind_rows(answer_dat4, rescreened_study_dat)

load("all studies data/res_dat1.RData")
load("all studies data/res_dat2.RData")
load("all studies data/res_dat3.RData")
load("all studies data/res_dat4.RData")

adulthood_res_1_to_3 <- 
  map(
  list(res_dat1, res_dat2, res_dat3), ~ {
  .x$answer_dat 
  }
  ) |>
  list_rbind() 
  
adulthood_res_all <- 
  bind_rows(adulthood_res_1_to_3, dat4_all)

saveRDS(adulthood_res_all, "adulthood_res_all.RDS")

included_studies_dat_with_abstract <- 
  adulthood_res_all |> 
  filter(decision_binary == 1) |> 
  filter_out(abstract == "No information") |> 
  mutate(
    human_code = 0
  )

included_studies_dat_with_title_only <- 
  adulthood_res_all |> 
  filter(decision_binary == 1) |> 
  filter(abstract == "No information") |> 
  mutate(
    human_code = 0
  )

save(included_studies_dat_with_abstract, included_studies_dat_with_title_only, file = "all studies data/included_studies_dat.RData")

### Working with included studies


## Creating ris-files

included_studies_with_abstract_for_ris_save <- 
  long_term_all_dat |>
  filter(eppi_id %in% included_studies_dat_with_abstract$eppi_id)

save_dataframe_to_ris(included_studies_with_abstract_for_ris_save, "included_studies_with_abstract.ris")

included_studies_with_title_only_for_ris_save <- 
  long_term_all_dat |>
  filter(eppi_id %in% included_studies_dat_with_title_only$eppi_id)

save_dataframe_to_ris(included_studies_with_title_only_for_ris_save, "included_studies_with_title_only.ris")

# Load included studies
load("all studies data/included_studies_dat.RData")

all_included <- bind_rows(included_studies_dat_with_abstract, included_studies_dat_with_title_only)

included_ids_1_400 <- 
  all_included |> 
  slice(1:400) |> 
  pull(eppi_id) |> 
  paste(collapse = ", ")


included_ids_401_800 <- 
  all_included |> 
  slice(401:800) |> 
  pull(eppi_id) |> 
  paste(collapse = ", ")

included_ids_801_1200 <- 
  all_included |> 
  slice(801:1200) |> 
  pull(eppi_id) |> 
  paste(collapse = ", ")

included_ids_1201_1418 <- 
  all_included |> 
  slice(1201:1418) |> 
  pull(eppi_id) |> 
  paste(collapse = ", ")

## Creating reports 


## Creating excel files 