# =============================================================================
# 00_run_all.R  --  Reproduce every number of the project, start to finish
# =============================================================================
# Open Capstone.Rproj in RStudio (or setwd() to the repository root) and run:
#   source("code/00_run_all.R")
# Packages: pROC, Matrix, glmnet, jsonlite   (install.packages(c("pROC","glmnet","jsonlite")))
# Time: about 2 minutes on a laptop. Results go to code/output/ and app/data.js.
# =============================================================================
t0 <- Sys.time()
source("code/01_prepare_data.R")      # raw votes -> 77,843 votes x 2 rows
source("code/02_fit_48_regressions.R")# 48 logistic regressions + significance tests
source("code/03_validate.R")          # 5-fold CV: per vote, per AI model (48x7), per task
source("code/04_big_model.R")         # one big Bradley-Terry model (0/1 and 0.5)
source("code/05_robustness.R")        # ties, July test, extra predictors, dark data
source("code/06_prices_value.R")      # cost per 1,000 answers
source("code/07_export_app.R")        # numbers for the app
source("code/08_arena_scale_2026.R")   # 2026 scenario scale (anchor = official LMArena board)
source("code/10_export_scenario2026.R")# writes app/scenario2026.js from data/2026/ + the scale
source("code/09_check_app.R")         # checks every number in the app against code/output/ (stops if one differs)
cat("Done in", round(difftime(Sys.time(), t0, units = "mins"), 1), "minutes\n")
