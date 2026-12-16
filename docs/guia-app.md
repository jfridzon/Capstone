# ModelMatch app guide

[Open ModelMatch](https://jfridzon.github.io/Capstone/).

Check the switch at the top of **Match**, **Compare** and **Plan**: **2025 · measured** is the data we tested; **2026 · estimated** is explained at the end of this guide. The examples below use 2025 · measured and the default settings.

## Match

**Match** shows the best model for one kind of work and budget.

1. Pick a task in **What is it for?** The 8 tasks are real, frequent combinations of question traits in the votes. Pick a **Price limit** if you pay per use.
2. Read the top card: the best model, its **win chance**, its price per answer and how many votes back it. Next to it are #2, #3 and the **Value pick** (a cheaper model within 3 points of #1, when there is one).
3. Open **Fine-tune** to switch any of the 11 traits on or off and watch the ranking change. **Best from each company** shows the top model of each company, for teams that already pay one. The full ranking downloads as CSV.

**Example.** For coding, Gemini 2.5 Pro has a **75%** win chance at **1.5¢** an answer, followed by o3 (68%, 0.77¢) and Grok 4 (67%, 2.2¢). In 2025, #1 is already the best deal for the main tasks, so the Value pick card says so. Set the price limit to **Under 0.3¢** and DeepSeek R1 takes first place: **66%** at **0.24¢**, about 6 times cheaper.

**Where the number comes from.** Win chance = 1 / (1 + e^−(b0 + Σ b·x)) from that model's own logistic regression, with x = the task's 11 traits. It means: out of 100 matchups against a typical rival on this kind of question, how many people picked this model. 50% is average. See [`02_fit_48_regressions.R`](../code/02_fit_48_regressions.R) and [the prices](../code/output/06_prices_cost.csv).

## Compare

**Compare** puts two models head to head on one kind of question.

1. Pick **Model A**, **Model B** and the **Kind of question** (it is the same task as in Match).
2. Read the bar: out of 100 matchups, how many each model wins. Below it: the price of each one and how many times cheaper the other is.
3. **Where each one is stronger** shows the difference in coefficients, trait by trait. **See the math** shows the subtraction and the formula.

**Example.** In 2025 the tab starts with Gemini 2.5 Pro against DeepSeek R1. On coding, Gemini 2.5 Pro wins **60 of 100** matchups but costs **6.2×** more per answer. Match said 75% for Gemini 2.5 Pro because Match is against a typical rival; Compare is against one strong rival.

**Where the number comes from.** P(A beats B) = 1 / (1 + e^−(η_A − η_B)), where η is each model's regression score on the same question. Out of sample this head-to-head probability has a per-vote AUC of 0.689. See [`03_validate.R`](../code/03_validate.R).

## Plan

**Plan** answers "is it worth paying?" for the work a team actually does.

1. Drag the sliders to set the **mix of work**, then pick **how often** and **for whom** (1 to 100 people). Optionally pick the company you already use.
2. Read the answer in one line: which plan to pay for, its win chance on your mix, the best free option and what pay per use would cost.
3. Open **Building an app? Route by task**: each kind of question goes to its own model through the API. The slider sets how many points of win chance you accept to lose for a cheaper model; the chart shows the full quality-versus-cost curve.

**Example.** With the default mix (40% coding, 30% expert analysis, 10% math, 10% creative writing, 10% simple chat), 1 person, every day: **"Pay $20 a month for Google AI Pro"**, 75% win chance. Best free option: Gemini Free, 67%. With **100 people** and Route by task at **10 points**: **$657 a month** with Gemini 2.5 Pro for everything becomes **$177** (−73%), and win chance goes from 75% to 68%.

**Where the number comes from.** Each plan fills the day's messages with its best model first, up to its message limit, and is scored on your mix. Plan prices are public; message limits are estimates (marked ≈). Monthly API cost = answers a month (messages a day × 22 workdays × people) × price per answer. The 73% saving is recomputed in R by [`09_check_app.R`](../code/09_check_app.R) ([result](../code/output/09_check_app.csv)).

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

*Prepared with assistance from OpenAI Codex. Match, Compare, Plan, Insights and 2026 sections prepared with assistance from Claude (Anthropic).*
