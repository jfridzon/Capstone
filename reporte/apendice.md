# ModelMatch: technical appendix

Five technical questions the pitch does not answer. These are the same five as slides 13–17 of the pitch, with the same text. Every number comes from the official results in `code/output/` (made by `Rscript code/00_run_all.R`, which ends in `ALL CHECKS PASSED`). AUC = how well a score separates winners from losers: 0.5 is a coin flip, 1 is perfect.

---

### 1. How did you validate it?

**Big number: 65.2% right on July votes it never saw** (general ranking: 64.5%)

- We used 5-fold cross-validation by voting session, so a session is never split between training and testing. Every method is tested on the same held-out votes.
- To test the future, we trained on April–June and predicted 20,416 July votes.
- `code/09_check_app.R` checks that every number in the app matches the results (54 checks).

*Source: `03_A_per_vote.csv`, `05_robustness.csv`*

### 2. Why is AUC 0.69 per vote but 0.97 per task?

**Big number: 0.966 AUC per task** (general ranking: 0.956)

- One vote is noisy because people disagree. Even exact win chances only reach about 0.70: we simulated votes from our own odds and got 0.704. Our 0.689 is close to that limit.
- A company picks one model for thousands of questions, so the noise averages out. Per task, 90.7% of model pairs come out in the right order.

*Source: `03_A_confusion_and_ceiling.csv`, `03_A_per_vote.csv`, `03_C_per_task.csv`*

### 3. Why 48 regressions and not one big model?

**Big number: 0.689 vs 0.691 AUC per vote** (48 regressions vs one big model)

- There is one logistic regression per AI model, with 11 yes/no question traits. Each one is easy to read and explain to a client.
- As a check, we fit one big Bradley-Terry model that controls exactly for the opponent. It scores almost the same, so the simple version loses very little.

*Source: `03_A_per_vote.csv`, `04_big_model.csv`*

### 4. How do you treat ties and "both bad"?

**Big number: AUC 0.6894 → 0.6895** (counting a tie as half a win)

- A tie does not say which model is better, so the main version uses only the 77,843 votes with a winner.
- As a check, we counted a tie as half a win. The result does not change, so we report the simple win/lose (0/1) version.

*Source: `01_data_steps.csv`, `05_robustness.csv`*

### 5. How is the 2026 scenario built?

**Big number: −79% monthly cost, est.** (100 people: $1,317 → $280; win chance 68% → 62%)

- Our votes end in July 2025, so 2026 is an estimate and never enters the accuracy tests. We put the 2025 models on today's official LMArena scale, anchored at Gemini 2.5 Pro = 1445 (board of Nov 22, 2026), with a slope of 0.377. On 2 test models, the error was −13 and +15 points.
- Each of the 34 current models (real scores and prices) keeps the traits of its closest 2025 model.

*Source: `08_scale_check.csv`, `08_scale_slope.csv`, `09_check_app.csv` (dollar amounts: app, Plan tab, 2026 · estimated), `data/2026/`*

---

*Prepared with assistance from Claude (Anthropic).*
