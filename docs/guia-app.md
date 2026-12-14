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

## Insights

**Insights** shows what people asked in the 2025 votes, which companies won, and what each model is strong or weak at.

1. Open **Insights**. Read the four top cards: how many questions had a winner, how many ended in a tie, how often the longer answer won, and how many models we study.
2. Look at **What people ask** and **Who wins most**. Open **Why does one model win almost everything in 2025?** and **What it means** for the short explanation.
3. Scroll to **Strengths map**. Switch between **Top 14 active** and **All 48**. Blue means the model wins more on that kind of question; faded cells are not significant. On a phone, scroll the table sideways.

**Example.** 81% of questions need domain knowledge, but only 8% are math. Google and DeepSeek win 60% of their decisive votes, while Anthropic wins 40%, even though Anthropic is one of the most-shown companies every month (attention is not preference). The longer answer won 62% of the time.

**Where the numbers come from.** All 77,843 decisive votes (106,602 first votes for "Who gets shown" and "How people vote"). Shares are simple averages; win rate = wins / matchups for companies with 3,000+ matchups. The Strengths map shows each model's regression coefficients (b) from the 48 logistic regressions. See [`07_export_app.R`](../code/07_export_app.R) and [`02_fit_48_regressions.R`](../code/02_fit_48_regressions.R).

## The 2026 · estimated switch

The switch at the top of **Match**, **Compare** and **Plan** changes the measured 2025 models into today's models.

1. Press **2026 · estimated**. Models now show **est.** next to their name.
2. Pick a **Company** (for example, OpenAI if you already pay for ChatGPT) to see only its models.
3. Press **2025 · measured** to go back to the numbers tested on real votes.

**Example.** In 2026 · estimated, for coding, the best match is **Gemini 4 Carbon** with a **67%** win chance at **3.0¢** an answer. The value pick is **Claude Opus 5.5** at **65%** for **0.80¢**, about 73% cheaper.

**Where the number comes from.** Our votes end in July 2025, so 2026 is an estimate, not a measurement. Each new model keeps the strengths pattern of its closest 2025 model and is moved up or down to match its real LMArena score today. Scores, API prices and plan prices are real; plan message limits are our assumptions. These estimates never enter the accuracy tests. The real 2026 scores and prices are in [`data/2026/`](../data/2026/README.md) (LMArena board of Nov 22, 2026; official price pages read Dec 7, 2026).

### Where the 2026 data comes from

- **Scores (real):** 34 current models from 10 companies, copied from the official LMArena board (arena.ai, Text Arena, Overall), dated **Nov 22, 2026**. On that same board Gemini 2.5 Pro = **1445**, the anchor that links our 2025 votes to today's scores.
- **API prices (real):** input and output price per 1M tokens from each company's own pricing page, read on **Dec 7, 2026**. Three are not fully official: GLM-5.3 and GLM-5.3 Flash (sites that copy Z.ai's page) and Qwen3.8 Max (official in yuan, USD from trackers). Each row in [`models_2026.csv`](../data/2026/models_2026.csv) has its link and source type.
- **Plans (real prices):** 20 plans with their monthly price from the official pages, same date, in [`plans_2026.csv`](../data/2026/plans_2026.csv). Three free plans (Gemini Free, DeepSeek app, Meta AI) are kept from the earlier estimate.
- **Assumed:** messages per day of each plan (companies no longer publish a number), and each new model's strengths by task, which copy its closest 2025 model. For GLM and MiMo, which had no 2025 version, an open model is used as a stand-in.
- **Not used for accuracy:** these 2026 numbers only feed the 2026 view. All accuracy results come from the 2025 votes.

*Prepared with assistance from OpenAI Codex. Insights and 2026 sections prepared with assistance from Claude (Anthropic).*
