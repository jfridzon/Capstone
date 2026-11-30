# Technical appendix: questions we expect

Short answers for the technical part of the final presentation. Every number comes from `docs/05-resultados.md` and the R script named next to it. Draft by Marco, prepared with help from Claude (Anthropic); the group reviews it.

---

### 1. Why do you measure with AUC and not only with accuracy?

Accuracy needs a cut-off (we use 0.5: "predict A wins if P(A) > 0.5"). Two methods can pick the same winner in almost every vote and still give very different probabilities. AUC looks at the whole ranking of probabilities: it is the chance that, if we take one vote that was won and one that was lost, the won one has the higher score. 0.5 is a coin flip, 1 is perfect.

Our case shows why it matters: per vote, the 48 regressions and the general ranking have almost the same accuracy (0.6398 vs 0.6397, `R/21_matriz_confusion.R`), but the AUC shows a small, consistent gain (0.6894 vs 0.6843, `R/11_auc_proc.R`).

### 2. Why 48 regressions (one per AI model) and not one big model?

The professor asked for this order on 10/26: first the 48 regressions, because each one is easy to read (one model, response = won or lost, 11 yes/no predictors, one `glm`). Then the big model (Bradley-Terry with the question labels as covariates) as a comparison, because it controls exactly for the opponent.

Both give almost the same result: per-vote AUC in 5-fold cross-validation is 0.6894 for the 48 regressions and 0.6908 for the big model (0/1 version), against 0.6843 for the general ranking (`R/11`, `R/20_regresion_grande_cv.R`). So the simple version loses very little.

### 3. How do you treat ties and "both bad"?

A tie does not say which model is better, so the main version uses only votes with a winner (0/1, `family = binomial`). As a check, we also counted a tie as half a win (0.5, `quasibinomial`). In 5-fold cross-validation the two versions give the same AUC to 3 decimals (0.6908 vs 0.6909) and the difference per fold is 0.0003 or less (`R/20`). Following the professor's rule ("if they are similar, use binomial"), we report 0/1.

### 4. Why is the gain over the general ranking so small?

Because a few top models win on almost every type of question. `gemini-2.5-pro` is 1st in all 4 tasks we rank (all questions, code, math, creative writing), so knowing the task changes the order only a little. With only the 11 question labels, each model's regression is close to a coin flip (average AUC 0.539 per model in 5-fold). Adding **who the opponent is** lifts it to 0.629, and labels plus opponent reach 0.634 (`R/19_fuerza_rival.R`). The opponent matters much more than the question.

The data that would predict better is not in the dataset: the real text of the question, who is voting, and why they voted. The answer length also helps (people pick the longer answer 61.8% of the time), but it is known only after the model answers, so we never use it as a predictor. That is our "dark data" slide.

For the client, this means the useful output is not "the best model per task" alone, but the **top 3 within a budget**: for example, on all questions `deepseek-r1-0528` costs $2.19 per million output tokens, about 3.7 times less than `o3` ($8), and its score is only 1.4 points lower (`R/12_top3_por_precio.R`).

### 5. How did you validate the results?

- **5-fold cross-validation by voting session.** Votes are split into 5 random groups of sessions (fixed seed, `R/resultados/auc/folds_5.csv`). A session is never split, so the test fold never sees what the fit saw. Every member uses the same folds.
- **Same test votes for every method**, so the 48 regressions, the big model and the general ranking are compared on exactly the same 77,843 votes with a winner.
- **Always against a baseline**: a coin (AUC 0.5) and the general ranking (one win rate per model, computed only with the training folds).
- **Paired test (DeLong)**: the 48 regressions beat the general ranking in each of the 5 folds (p < 0.02 in each fold), but the gain is small (+0.005 AUC on average).
- **Checks in code**: each `pROC` AUC is checked against the rank formula (Mann-Whitney); the long table checks that each vote has 2 rows and exactly one winner; a second run reads the saved folds and gives identical results.
- **Known limits**: each vote is used twice in the 48 regressions (once per model), so p-values are nominal; the voters are the general public; the data ends in July 2025.

---

### Extra questions, if there is time

- **Where do the prices come from?** Official list prices of July 2025, from the public LiteLLM price file at a fixed version (July 24, 2025), checked by hand against Anthropic's page. 35 of 48 models have an official price; the other 13 are left out of the budget ranking and nothing is estimated (`R/05_precios_modelos.R`, `docs/11`).
- **Do the dashboard prices match the table?** Yes: all 48 models have the same input price, output price, date and source in the dashboard and in the price table (`R/22_verificar_precios_dashboard.R`).
