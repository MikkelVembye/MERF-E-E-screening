# MERF E–E screening

This repository contains the R scripts, reference data, and saved results for AI-assisted title and abstract screening of the MERF-E-E project. It includes both the experiments used to refine the screening prompt (see the [Test screening script.R](Test%20screening%20script.R)  and the [Screening script.R](Screening%20script.R)) and the workflow used to screen roughly 200,000 references.

The final prompt used can be found in [Screening script for all 200k refs.R](Screening%20script%20for%20all%20200k%20refs.R)

## What's in the repository

| File or folder | What it contains |
| --- | --- |
| [Screening script.R](Screening%20script.R) | Compares a broad causal-design prompt with two randomized-trial prompts and generates comparison reports. |
| [Test screening script.R](Test%20screening%20script.R) | Additional prompt-testing code, including a check of how the prompt handles grade-12 follow-up. |
| [Screening script for all 200k refs.R](Screening%20script%20for%20all%20200k%20refs.R) | Full screening workflow. It reads the combined dataset, screens four batches with `gpt-5.1`, retries missing decisions from the fourth batch, and exports records flagged for inclusion. |
| [long_term_intervention_references.ris](long_term_intervention_references.ris) | Edge-case test set drawn from the MERF-E-E manuscript supplement (see below). |
| [all studies data/](all%20studies%20data) | Source reference exports (`ExportedRis_file_*_of_6.txt`), the earlier and combined input datasets (`long_term_*.RDS`), saved batch results (`res_dat1` through `res_dat4`), and `included_studies_dat.RData`. |
| [adulthood_res_all.RDS](adulthood_res_all.RDS) | Combined screening decisions from the four batches. |
| [included_studies_with_abstract.ris](included_studies_with_abstract.ris) and [included_studies_with_title_only.ris](included_studies_with_title_only.ris) | References flagged for inclusion, split by whether an abstract was available for screening. |
| [test_report.qmd](test_report.qmd) and other `test_report*` files | Quarto report sources and rendered Word or PDF reports from prompt testing. Some comparisons use placeholder codes or another prompt's decisions rather than human labels; they should not be read as validation against a human reference standard. Tge test_report_third represent the AI description accompanying the test test with the final prompt used |

## Edge-case test set

The test set was assembled from all relevant studies identified in the [MERF-E-E manuscript supplement](https://edworkingpapers.com/sites/default/files/merfe_manuscript_supp_080326.pdf). It contains adult follow-up reports as well as posttest-only reports from the same underlying intervention studies. The test asked whether the AI could flag the follow-up reports for inclusion while excluding reports that only presented outcomes measured at or near the end of the intervention and did not report adult outcomes.

This was a deliberately challenging test: reports from the same study can describe the same intervention and participants but differ in when outcomes were measured. The set was used to refine the screening prompt, not to estimate its performance across the full reference collection. 

**Test result.** In this edge-case test, the AI included every study that human reviewers included. It was slightly overinclusive: it also included one study that the reviewers judged irrelevant.

## Working with the project

**To inspect existing results**, clone the repository with [Git LFS](https://git-lfs.com/) installed. The `.RDS` and `.RData` files are stored in LFS. If the checkout contains pointer files instead of data, run `git lfs pull` from the repository root. You can open the saved screening results in R without making any API calls:

```r
screening_results <- readRDS("adulthood_res_all.RDS")
```

**To rerun screening**, open R at the repository root and run the relevant script in sections. The scripts use [`AIscreenR`](https://mikkelvembye.github.io/AIscreenR/), `tidyverse`, `future`, and `furrr`; the full screening script also loads `tictoc` and `arrow`. The full script reads `all studies data/long_term_200k_dat.RDS` directly and contains commented code for rebuilding it from the earlier dataset and the six reference exports. Quarto is needed to regenerate reports.

Start with a small test batch before running the full screening. Screening sends titles and abstracts to an external model, requires API access, and can incur charges. Rerunning the scripts can overwrite saved results and reports.
