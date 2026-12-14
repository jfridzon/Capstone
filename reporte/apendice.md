# ModelMatch: technical appendix

Short answers to the technical questions the pitch does not cover. Every number comes from the official results in `code/output/` (made by `Rscript code/00_run_all.R`, which ends in `ALL CHECKS PASSED`). The file is named next to each number. AUC = how well a score separates winners from losers: 0.5 is a coin flip, 1 is perfect.

---

### 1. What do we predict, and with what?

For each of 48 AI models, we predict if it wins a vote on LMArena (won = 1, lost = 0). The data is 77,843 votes with a winner, April to July 2025 (`01_data_steps.csv`). There is one logistic regression per model (48 in total). Each one has 11 yes/no traits of the question as predictors: code, math, creative writing, instructions, complex, creativity, domain knowledge, problem solving, real-world, specific, technical accuracy. All 11 are known **before** the AI answers. The traits matter: the joint test gives chi-square 1,720 on 528 degrees of freedom, and 26 of the 48 models are significant after the Holm correction (`02_significance.csv`).

### 2. How did you validate it?

- **5-fold cross-validation by voting session.** A session is never split, so the test fold never sees the votes used to fit (`03_A_per_vote.csv`).
- **Same test votes for every method**, always against two baselines: a coin flip (0.5) and the general ranking (one win rate per model).
- **The future.** We trained on April–June and predicted July. On 20,416 July votes, the 48 regressions were right 65.2% of the time, against 64.5% for the general ranking (`05_robustness.csv`).
- **Checks in code.** `code/09_check_app.R` compares every number in the app with `code/output/` (54 checks).

### 3. Why is AUC 0.69 per vote but 0.97 per task?

- **One vote is noisy.** People disagree, so even perfect odds can't pass about 0.70. We simulated votes from our own probabilities, as if they were exact, and got AUC 0.704 (`03_A_confusion_and_ceiling.csv`). Our 0.689, against 0.684 for the general ranking (`03_A_per_vote.csv`), is close to that limit. When the model is at least 70% sure (30% of votes), it is right 75 times out of 100 (`03_A_confidence.csv`).
- **A company decides per task, not per vote.** Over thousands of questions the noise averages out. "Will this model win most matchups on this task?" gets AUC 0.966, against 0.956 for the general ranking. 90.7% of model pairs come out in the right order (`03_C_per_task.csv`).

### 4. Why 48 regressions and not one big model?

The professor asked for this order. First come the 48 regressions, because each one is easy to read: one model, one `glm`, 11 yes/no predictors. Then a big Bradley-Terry model as a check, because it controls exactly for the opponent. Both give almost the same AUC per vote: 0.691 for the big model and 0.689 for the 48 regressions (`04_big_model.csv`). The simple version loses very little and is easier to explain to a client.

### 5. How do you treat ties and "both bad"?

A tie does not say which model is better, so the main version uses only votes with a winner. As a check, we also counted a tie as half a win (0.5, `quasibinomial`). AUC goes from 0.6894 to 0.6895: the result does not change (`05_robustness.csv`). Following the professor's rule ("if they are similar, use binomial"), we report the 0/1 version.

### 6. Why does the question alone predict so little? (dark data)

With only the 11 traits, each model's regression is close to a coin flip: average AUC 0.539 (`03_B_auc_48x7_question_only.csv`). Adding who the opponent is lifts it to 0.638 (`03_B_auc_48x7_match.csv`). Adding language, prompt length and multi-turn changes almost nothing (0.6897, `05_robustness.csv`). The information that would help was never recorded: the real question text, who votes and why. Answer length would lift AUC to 0.705 (`05_robustness.csv`), and the longer answer wins 62% of votes (`app/data.js`, from `code/07_export_app.R`). But length is only known **after** the AI answers, so it is never a predictor.

### 7. How is the 2026 scenario built?

Our votes end in July 2025, so 2026 is an **estimate**. It never enters the accuracy tests.
1. Bradley-Terry puts every 2025 model on a points scale, anchored at Gemini 2.5 Pro = **1445** (official LMArena board, Nov 22, 2026).
2. Our votes spread models more than today's board. The link slope is **0.377**, fitted on 2 models and tested on 2 others (o3, Grok 4): error −13 and +15 points (`08_scale_check.csv`, `08_scale_slope.csv`).
3. Each of the 34 current models (real scores and prices, `data/2026/`) keeps the traits of its closest 2025 model, moved to match its real score.

Result (est.): routing by task cuts the bill for 100 people from $1,317 to $280 a month (−79%). Win chance goes from 68% to 62% (`09_check_app.csv`).

### 8. Where do the prices come from?

- **2025:** official list prices of July 24, 2025, one source per model (`06_prices_cost.csv`). Of the 48 models, 35 have an official price. The other 13 are left out of the cost results, and nothing is estimated for them.
- **2026:** each company's own pricing page, read on Dec 7, 2026 (`data/2026/README.md`).
- **Cost per answer:** price × median tokens of each model's questions and answers in our votes.

---

*Prepared with assistance from Claude (Anthropic).*
