# code/ — the final pipeline

One command rebuilds every number in the project, the white paper tables and the app:

```r
# from the repository root (open Capstone.Rproj in RStudio)
install.packages(c("pROC", "glmnet", "jsonlite"))   # once
source("code/00_run_all.R")                         # about 2 minutes
```

| Script | What it does | Writes |
|---|---|---|
| `01_prepare_data.R` | 135,634 raw votes → first vote per session → both models with 1,000+ appearances → decisive votes → 77,843-vote modeling sample. Long format: 2 rows per vote, one per model. | `output/01_data_steps.csv` |
| `02_fit_48_regressions.R` | One logistic regression per AI model, `glm(won ~ 11 traits, family = binomial)`, same predictors in all 48. Likelihood-ratio test of the 11 traits per model, Holm-corrected. | `output/02_coefficients.csv`, `output/02_significance.csv` |
| `03_validate.R` | 5-fold cross-validation by voting session. Per vote: AUC (pROC), DeLong test vs. the general leaderboard, accuracy, log-loss, Brier, calibration, selective accuracy, confusion matrix, simulated noise ceiling. Per model: the 48 × 7 AUC table (question-only and per-matchup). Per task: AUC, pairs ordered, correlation. | `output/03_*.csv` |
| `04_big_model.R` | One Bradley–Terry model with model × trait interactions (564 coefficients), ridge via glmnet, 0/1 and 0.5 versions. | `output/04_big_model.csv` |
| `05_robustness.R` | Ties as 0.5, July as the future, extra pre-answer predictors, and answer length as "dark data" (known only after answering). | `output/05_robustness.csv` |
| `06_prices_value.R` | Cost per 1,000 answers = median prompt tokens × input price + model's median answer tokens × output price. | `output/06_prices_cost.csv` |
| `07_export_app.R` | Everything the app shows, plus descriptive insights, into `app/data.js`. | `app/data.js` |
| `08_arena_scale_2026.R` | Puts the 2025 models on today's LMArena points scale (Bradley–Terry on our votes, anchored at Gemini 2.5 Pro = 1445, the official LMArena board of Nov 22, 2026). Used only by the 2026 scenario in `app/scenario2026.js`, never by the accuracy tests. | `output/08_arena_scale.csv`, `output/08_scale_check.csv`, `output/08_scale_slope.csv` |
| `10_export_scenario2026.R` | Turns Marco's real 2026 data (`data/2026/`: model scores, API prices, plans) and the scale from step 8 into `app/scenario2026.js`. Real: scores, prices, plan names. Estimated and marked "est.": each 2026 model's regression (its closest 2025 model, moved to its real score) and the messages-per-day limits. | `app/scenario2026.js` |
| `09_check_app.R` | Checks that every number in the app comes from `output/`: coefficients, the 48 × 7 table, prices, the headline numbers, the 2026 scale, and the Plan-tab savings (recomputed). Prints PASS or FAIL for each check, stops if one fails and ends with `ALL CHECKS PASSED`. `00_run_all.R` runs it last. | `output/09_check_app.csv` |
| `display_names.R` | Readable model names. | — |

Inputs: `data/lmarena_votes.csv` (LMArena arena-human-preference-140k, CC-BY-4.0), `data/derivados/precios_modelos_2026-11-02_v4.csv` (prices with sources and dates) and `R/resultados/auc/folds_5.csv` (fixed fold per session, seed 2026).

Key results (all out of sample): per-task AUC 0.966 (general leaderboard 0.956); per-vote AUC 0.689 vs. 0.684 (DeLong p ≈ 8e-10) with a noise ceiling of ≈ 0.704; mean per-model AUC 0.638 with all 48 above 0.60; July holdout accuracy 65.2% vs. 64.5%; 75% accuracy on the 30% of votes where the model is at least 70% confident.

The scripts in `R/` are the project's history (October–November) and are kept for the record.

Prepared with assistance from Claude (Anthropic) and OpenAI Codex.
