# ModelMatch app guide

[Open ModelMatch](https://jfridzon.github.io/Capstone/).

## Accuracy

**Accuracy** shows how well ModelMatch ranked models and predicted human preferences on held-out 2025 LMArena votes.

1. Open **Accuracy**. The top cards summarize task-level ranking, accuracy when the model is confident, and the July test. AUC measures how well a score ranks outcomes. An AUC of 0.50 means chance ranking.
2. Open **Why the ceiling?** and the ⓘ cards for the simulation, calibration, confidence thresholds and fold-by-fold comparisons.
3. Expand **The 48 × 7 AUC table**. Switch between **Scored per matchup** and **Question only (first version)**. If the table closes when you switch, reopen it. On a phone, scroll the table sideways to see all columns.

**Example.** The task card displays **0.97** (0.966 before display rounding). The task score ranks groups where a model wins most votes above groups where it wins half or fewer. AUC for a single vote was **0.689** versus **0.684** for the general leaderboard. The matchup table’s mean was **0.638**, compared with **0.539** using the question-only score.

**Where the numbers come from.** The analysis trains on four groups of voting sessions and evaluates on the held-out group, five times. The task score groups those held-out votes by model, task and fold. The matchup table scores each model against its opponent on the same question. In the ceiling simulation, votes were drawn from the fitted probabilities 200 times, yielding a mean AUC of about **0.704** under those assumptions. See [`03_validate.R`](../code/03_validate.R), [the per-vote results](../code/output/03_A_per_vote.csv), [the task results](../code/output/03_C_per_task.csv) and [the matchup table](../code/output/03_B_auc_48x7_match.csv).

## Model

**Model** shows how the 11 question traits change a model’s win score and how the team built the analysis.

1. For the measured calculator example, go to **Match**, select **2025 · measured**, set **Company** to **Any company**, then open **Model → 0/1 Calculator**. The calculator inherits the scenario and company filter from Match.
2. Click **Reset to 0**, pick a model in **The math**, and turn on the traits that describe your question. The calculation and ranking update as you switch traits. Tap ⓘ for the formula and script.
3. Switch to **How it’s built** to see how the votes were filtered, why the team made its modeling choices, and which source files produce the numbers.

**Example.** In the measured view, select **Gemini 2.5 Pro**. Its score is **65.8%** with all traits off and **61.1%** with only **Code** on. The ranking below uses that same question profile.

**Where the number comes from.** Each model starts with its own intercept. A trait set to 1 adds its fitted coefficient. A trait set to 0 contributes zero. The calculator then converts the sum into a probability using the logistic formula. See [`02_fit_48_regressions.R`](../code/02_fit_48_regressions.R) and [the fitted coefficients](../code/output/02_coefficients.csv).

*Prepared with assistance from OpenAI Codex.*
