# Privacy concerns and sharing with AI chatbots

STAT 588 (Structural Equation Modeling) project, University of Illinois Urbana-Champaign, December 2026.
Pratyasha Saha, School of Information Sciences.

The question: among people who use chatbot services, how are concern about companies collecting data, concern about a chatbot getting particular personal information, and self-reported sharing related once you account for how often people use chatbots?

This is a secondary analysis of the public survey by Zufferey et al. (2025). I fit a CFA on all 422 respondents and an SEM (WLSMV, ordered responses) on the 260 chatbot-service users.

## Main results

Standardized estimates with 95% bootstrap intervals (972 clean draws out of 1,000):

| | Path | Estimate |
|---|---|---|
| H1 | company concern → chatbot concern (a) | +.43 [.28, .55] |
| H2 | chatbot concern → sharing (b) | −.31 [−.45, −.16] |
| H3 | total, c + a × b | −.08 [−.22, .07] |
| H4 | indirect, a × b | −.13 [−.22, −.06] |

The negative H2 path holds across the sensitivity models. The measurement model still fits poorly: robust CFI is .842 for the 422-person CFA, and .753 (concern) and .854 (sharing) when each part is fitted on the 260 users. So read the paths as a pattern worth following up, not as a validated explanation.

## What's here

```
data/      survey answers (answers.csv), the questionnaire (Survey.pdf) and a text copy (Survey.txt)
R/         every script, numbered in run order
output/    result tables, logs and small .rds files the scripts write
slides/    the presentation (.pptx and .pdf)
NOTES.md   working notes: decisions, results and the reasons behind each change
```

## How to reproduce

Run from the top folder of the repository, in this order:

```r
source("R/01_clean.R")        # data cleaning -> output/clean.rds
source("R/02_cfa.R")          # CFA on all 422 respondents
source("R/03_sem.R")          # first-version SEM and bootstrap
source("R/04_domain.R")       # first-version topic-level paths
source("R/05_checks.R")       # first-version sensitivity models
source("R/06_boot_check.R")   # first-version bootstrap admissibility check
source("R/07_fixes.R")        # revised main model and all checks (the numbers on the slides)
source("R/08_boot.R")         # revised bootstrap, 1,000 draws, saved in chunks of 50
source("R/08b_boot_retry.R")  # refits draws where the first optimizer stopped early
```

`R/collapse.R` and `R/models.R` are helpers that the other scripts source. Scripts 02 to 06 reproduce the first version of the analysis. Scripts 07 to 08b give the revised results shown in the slides; `NOTES.md` (Part 14) explains each change.

`08_boot.R` takes one to two hours on two cores. If it stops, run it again and it picks up from the last saved chunk. The large fitted-model files (`cfa_fits.rds`, `sem_fit.rds`) are left out of the repository because the scripts rebuild them.

Software: R 4.3.3 with lavaan 0.7-2 (first version) and 0.7-3 (revised analysis). Both versions give the same estimates for the first-version model.

## Data and citation

The survey data and questionnaire come from:

Zufferey, et al. (2025). "AI is from the devil." Behaviors and concerns toward personal data sharing with LLM-based conversational agents. *Proceedings on Privacy Enhancing Technologies*, 2025(3), 5–28. https://doi.org/10.56553/popets-2025-0086

Public data: https://osf.io/mqwjr, released under CC BY 4.0. The files in `data/` are unchanged copies.
