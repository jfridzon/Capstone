<!--
Nota interna (español): borrador v1 de Eli 1.1 y 1.2, preparado por la IA de Mark para que Eli arranque.
Eli: léelo completo, cámbialo con tus palabras y elige la versión con el equipo (abajo, "Team decision").
Todo número sale de code/output/ o de la app; la tabla "Where each number comes from" dice de dónde.
-->

# ModelMatch: pitch script (v1)

**Final presentation:** Mon Dec 28, 9:30 AM, on Zoom. **Length:** 17 minutes plus questions.
**Audience:** a business client who has to choose and pay for AI tools. Simple words. The technical answers go to the appendix.
**Product:** ModelMatch, https://jfridzon.github.io/Capstone/

## Who speaks

| Part | Speaker | Slides | Minutes |
|---|---|---|---|
| 1. The problem and the idea | Jaime | 1–3 | 3 |
| 2. Live demo | Nessim | 4–5 | 4 |
| 3. The data and the model | Mark | 6–7 | 3 |
| 4. How accurate is it? (3 levels) | Eli | 8 | 3 |
| 5. Price, savings and limits | Marco | 9–11 | 3 |
| 6. Close and recommendation | Jaime | 12 | 1 |
| Questions go to the appendix | everyone | | |

---

## Version A (recommended): "Same quality, a fraction of the bill"

The order follows the speaking plan in `plan/README.md`: problem and idea, demo, data and model, accuracy, money and limits, recommendation. Every speaker has a clear block.

### Slide 1 · Title (Jaime, 15 sec)
**On the slide:** ModelMatch. Which AI should your company pay for? Team names, IDS 3000, Prof. Avi Giloni.
**Jaime says:** "Good morning. We are going to answer one question a lot of companies ask today: which AI should we pay for?"

### Slide 2 · The problem (Jaime, 1 min)
**On the slide:** big number **147×**. "Price gap between the cheapest and the most expensive AI model, per answer." Underneath: *Most companies pick one AI for everything, by brand or by a general ranking.*
**Jaime says:**
- "Most companies pick one AI model for everything. They choose by brand, or by the general leaderboard."
- "But models are good at different things, and prices are very different. For a typical answer, the cheapest model we priced costs $0.21 per 1,000 answers and the most expensive costs about $30.7. That is more than 100 times."
- "So the question is not 'which model is best?'. It is 'which model is best for what we do, at a price that makes sense?'"

### Slide 3 · The idea (Jaime, 1.5 min)
**On the slide:** three steps with icons. 1. Tell us what you use AI for. 2. Tell us your budget. 3. Get the model, the cost, and the monthly saving. Name and logo of ModelMatch.
**Jaime says:**
- "ModelMatch is a web app. You say what you use AI for: coding, math, writing, everyday advice."
- "It tells you which model people prefer for that kind of work, how much each answer costs, and whether a paid plan is worth it."
- "It is built on 77,843 real votes, not on opinions. Nessim will show it live."

### Slide 4 · Live demo 1: Match (Nessim, 2 min)
**On the slide:** screenshot `docs/screenshots/desktop-match.jpg`. Callouts: "Win chance", "Price per answer", "Value pick".
**Nessim does and says:**
- Open **Match**, task = Coding. "For coding, ModelMatch ranks every model by its **win chance**: how often people prefer its answer over a typical rival's. 50% is average."
- Measured data (2025 · measured): "Gemini 2.5 Pro wins 75% on coding, at 1.5 cents an answer. The next one, o3, wins 68% at 0.77 cents."
- Switch to **2026 · estimated**: "For today's models we use their real LMArena score. These are estimates, and the app marks them **est.** Gemini 4 Carbon is first at 67%. But the **Value pick** says Claude Opus 5.5 is within 2 points for 0.80 cents instead of 3.0 cents."
- Open one **i** button: "Every number has a card with its data, method, formula and R code."

### Slide 5 · Live demo 2: Plan, "Is it worth paying?" (Nessim, 2 min)
**On the slide:** screenshot `docs/screenshots/desktop-plan.jpg`.
**Nessim does and says:**
- Open **Plan**. "Here you say how your team works: for example 40% coding, 30% expert analysis."
- "It compares free plans, $20, $100 and pay-per-use. With this mix, the measured data says: pay $20 a month for Google AI Pro. The best free option, Gemini Free, wins 67% of the time."
- Open **Route by task**. "If you build on the API, you send each kind of question to its own model. You choose how much quality you accept to lose. The app shows the monthly bill."

### Slide 6 · The data (Mark, 1.5 min)
**On the slide:** funnel **135,634 → 77,843**, and a picture of two anonymous answers with a vote. "LMArena, April to July 2025."
**Mark says:**
- "Our data is public. On LMArena, a person asks a question, sees two anonymous AI answers, and picks the better one."
- "The models are assigned at random, so it works like an experiment."
- "We started with 135,634 votes. We kept the first vote of each session, only models with 1,000 or more appearances, and only votes with a winner. That leaves **77,843 votes**."

### Slide 7 · The model (Mark, 1.5 min)
**On the slide:** the formula `win chance = 1 / (1 + e^-(b0 + b1·code + … + b11·technical))`, and the 11 yes/no traits as small tags (code, math, creative writing, instructions, complex, creativity, domain knowledge, problem solving, real-world, specific, technical accuracy).
**Mark says:**
- "We built **48 logistic regressions**, one for each AI model. The result is 1 if the model won the vote and 0 if it lost."
- "The predictors are 11 yes/no traits of the question, like 'is it code?' or 'is it math?'. We only use things we know **before** the AI answers."
- "The model turns those traits into a win chance between 0 and 100%. In the app, the **0/1 calculator** shows every step."

### Slide 8 · How accurate is it? Three levels (Eli, 3 min)
**On the slide:** three big numbers in three columns.
1. **One vote.** AUC **0.689** (general leaderboard 0.684). "Right 75 times out of 100 when it is at least 70% sure (that is 30% of votes)."
2. **One task.** AUC **0.966** (leaderboard 0.956). "90.7% of model pairs in the right order."
3. **The future.** Train on April–June, predict July: **65.2%** right (leaderboard 64.5%).
Small footer: "All tested on votes the model never saw: 5-fold cross-validation by voting session."
**Eli says:**
- "We only test on votes the model has never seen."
- "Level 1, one single vote. Two people often disagree about which answer is better. Even if our probabilities were exactly right, a simulation reaches only about 0.70. We get 0.689, so we are close to the maximum. AUC is 0.5 for a coin flip and 1 for perfect."
- "When ModelMatch is at least 70% sure, it is right 75 times out of 100."
- "Level 2, one task. A company does not choose per vote. It picks a model for thousands of questions, and the noise averages out. Here AUC is 0.966, and the general leaderboard gets 0.956."
- "Level 3, the future. We trained on April to June and predicted July: 65.2% right, against 64.5% for the leaderboard."

### Slide 9 · Where the money is (Marco, 1 min)
**On the slide:** two big numbers for a team of 100 people, 20 messages a day each (44,000 answers a month): **$657 → $177 a month (−73%)**, and "win chance 75% → 68%". Label: "Measured data, 2025". Screenshot `docs/screenshots/desktop-plan-routing-2025.jpg`.
**Marco says:**
- "The best model is almost always the same few. But below the first one, the order changes by task, and there are much cheaper models that are almost as good."
- "If a company accepts a model up to 10 points worse on a task, and routes each task to its own model, the bill for 100 people goes from $657 to $177 a month. That is 73% less, for 7 points of win chance."

### Slide 10 · Today's models, 2026 (Marco, 1 min)
**On the slide:** "2026 · estimated" badge. 34 current models. Same savings box for 2026: **$1,317 → $280 (−79%)**, win chance 68% → 62%.
**Marco says:**
- "Our votes end in July 2025. To make the tool useful today, we added 34 current models with their **real LMArena score (official board, November 22, 2026)** and their real prices."
- "Each one keeps the strengths of its closest 2025 model, moved to its real score. It is an estimate, and the app always says so. It never enters the accuracy tests."
- "With the 2026 estimate, routing by task saves about 79%, for 6 points of win chance. Message limits per plan are our assumptions, because companies do not publish them anymore."

### Slide 11 · What we cannot see (Marco, 1 min)
**On the slide:** "Dark data and limits" with four short lines.
**Marco says:**
- "We see 11 labels about each question, not the question itself and not the answers."
- "Answer length would raise AUC to 0.705. But you only know the length after the AI answers, so it cannot help you choose. It also shows a bias: the longer answer wins 62% of the time."
- "Voters are the public, not a company's employees. And our measured votes stop in July 2025. That is why the pipeline reruns on new votes in two minutes."

### Slide 12 · Recommendation (Jaime, 1 min)
**On the slide:** three lines. "Stop choosing one AI by brand." "Pick a model for each kind of work." "Re-check every quarter with new votes."
**Jaime says:**
- "Our recommendation: do not pick one AI for everything. Pick a model for each kind of work, and check the price."
- "A company can use ModelMatch in three steps: describe the work, choose the plan or the routing, and rerun it with new votes."
- "Everything is in the app and in our code. Thank you. We are ready for your questions."

---

## Version B: "Three questions a client asks"

Same facts, built around the client's three questions. Each part ends with a one-line answer.

| Slide | Content | Speaker |
|---|---|---|
| 1 | Title | Jaime |
| 2 | "Which AI should we pay for?" The 147× price gap | Jaime |
| 3 | The answer in one line: ModelMatch | Jaime |
| 4 | **Question 1: Which model fits our work?** Demo: Match | Nessim |
| 5 | **Question 2: Is it worth paying?** Demo: Plan | Nessim |
| 6 | **Question 3: Can we trust it?** The data: 77,843 votes | Mark |
| 7 | The model: 48 regressions, 11 traits | Mark |
| 8 | Accuracy in 3 levels | Eli |
| 9 | What it saves: −73% (2025), −79% (2026 est.) | Marco |
| 10 | Today's models with real scores (2026) | Marco |
| 11 | What we cannot see | Marco |
| 12 | Recommendation | Jaime |

**Good:** the client hears their own questions, so it feels like a sales pitch. **Weak:** the demo comes early and the proof comes late, so the "why trust it" part feels far from the first claim.

## Version C: "Demo first"

Open with the live app for 90 seconds, then explain how it works.

| Slide | Content | Speaker |
|---|---|---|
| 1 | Title and the question | Jaime |
| 2 | Live demo: type your work, get a model and a plan (Match, then Plan) | Nessim |
| 3 | "Why should you believe it?" The data: 77,843 votes | Mark |
| 4 | The model: 48 regressions, 11 traits | Mark |
| 5 | Accuracy in 3 levels | Eli |
| 6 | The problem it solves: one AI for everything, the 147× price gap | Jaime |
| 7 | What it saves: −73% (2025) | Marco |
| 8 | Today's models with real scores (2026) | Marco |
| 9 | What we cannot see | Marco |
| 10 | Recommendation | Jaime |

**Good:** the professor sees the product in the first two minutes. **Weak:** the problem comes after the demo, and 10 slides leave less room for each part. If the live app fails on Zoom, the opening fails.

## Team decision

- **Recommended:** Version A. It follows the speaking plan in `plan/README.md`, every person has a clear block, and the live demo comes early but after the idea, so the client knows what they are looking at.
- **Team pick:** _(Eli writes it here after the team votes, with the reason in one line.)_

---

## Where each number comes from

| Number | Source |
|---|---|
| 135,634 raw votes → 77,843 modeling sample | `code/output/01_data_steps.csv` |
| 48 models, 11 traits, win chances, 95% ranges | `code/output/02_coefficients.csv` → `app/data.js` |
| $0.21 and about $30.7 per 1,000 answers (147×) | `code/output/06_prices_cost.csv` (35 models with a public price; Mistral Small 3.1 and Claude Opus 4) |
| AUC 0.689 vs 0.684 per vote; accuracy 75% at 70%+ confidence on 30% of votes; ceiling ≈ 0.70 | `code/output/03_A_per_vote.csv`, `03_A_confidence.csv`, `03_A_confusion_and_ceiling.csv` |
| AUC 0.966 vs 0.956 per task; 90.7% of pairs | `code/output/03_C_per_task.csv` |
| July test 65.2% vs 64.5% | `code/output/05_robustness.csv` |
| Answer length AUC 0.705; longer answer wins 62% | `code/output/05_robustness.csv`; `app/data.js` (insights) |
| Match and Plan examples (75% Gemini 2.5 Pro, Google AI Pro $20, Gemini Free 67%) | the app, 2025 · measured, default mix |
| Routing savings: $657 → $177 (−73%, 75% → 68%) and $1,317 → $280 (−79%, 68% → 62%) | the app, Plan → Route by task, 100 people, "Every day", tolerance 10 points; recomputed in R by `code/09_check_app.R` |
| 2026 scores (official LMArena board, Nov 22, 2026), real prices and estimates | `app/scenario2026.js` (generated by `code/10_export_scenario2026.R` from `data/2026/`), `code/08_arena_scale_2026.R` (estimates, never used in accuracy tests) |

## Likely questions (short answers are in `PROYECTO.md`, section 5)

- Why is one vote only 0.69? People disagree; even perfect probabilities reach about 0.70. Per task it is 0.97.
- Is 2026 measured? No. It is an estimate from today's real LMArena scores. The app says **est.** everywhere.
- Where does a number in the app come from? Click its **i** button: data, method, formula, R code and the script.

Prepared with assistance from Claude (Anthropic).
