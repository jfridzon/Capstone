# ModelMatch: pitch script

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

## Version A — rehearsal order

The deck follows Version A, the existing team draft. The team can confirm the order at rehearsal.

### Jaime

- [Speaker cues and questions](guion-jaime.md)

### Nessim

- [Speaker cues and questions](guion-nessim.md)

### Mark

- [Speaker cues and questions](guion-mark.md)

### Eli

- [Speaker cues and questions](guion-eli.md)

### Marco

- [Speaker cues and questions](guion-marco.md)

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
| 9 | What it saves: −73% (2025), 2026 estimate shown live | Marco |
| 10 | Today's AI models (2026 estimate): official scores, similar 2025 task patterns, not accuracy-tested | Marco |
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
| 8 | Today's models (2026 estimate) | Marco |
| 9 | What we cannot see | Marco |
| 10 | Recommendation | Jaime |

**Good:** the professor sees the product in the first two minutes. **Weak:** the problem comes after the demo, and 10 slides leave less room for each part. If the live app fails on Zoom, the opening fails.

## Team decision

- **Recommended:** Version A. It follows the speaking plan in `plan/README.md`, every person has a clear block, and the live demo comes early but after the idea, so the client knows what they are looking at.
- **Team confirmation:** pending rehearsal. The files follow Version A so each presenter has a clear handoff.

---

## Timed rehearsals

Run slides 1–12 twice with all five presenters. Eli starts the timer and records the total and handoff delays. Nessim runs Match and Plan live on both passes. Aim for 15–20 minutes, then practice jumping to appendix slides 13–17 separately. Use the first run to flag places to shorten and the second to check the fixes.

## Appendix jump guide

Use slides 13–17 during Q&A. If asked a question below, jump to its slide.

| Slide | If asked | Speaker |
|---|---|---|
| 13 | How did we validate the model? (65.2% July test vs 64.5% ranking) | Eli |
| 14 | Why AUC 0.69 vs 0.97? (one vote 0.689, one task 0.966; ceiling about 0.704) | Eli |
| 15 | Why 48 regressions instead of one? (0.689 vs 0.691) | Mark |
| 16 | What happens when we include ties? (0.6894 vs 0.6895) | Nessim |
| 17 | How do 2026 estimates work? (1445 anchor, 34 models; savings estimate only) | Marco |

**Editorial note (21 Dec):** Slides 10 and 13-17 now use shorter labels and visual cards. The main presentation remains 2025-measured; 2026 values are estimates and never enter the accuracy tests. The full-deck PDF still needs regeneration and visual QA after PPTX review.

## Where each number comes from

| Number | Source |
|---|---|
| 135,634 raw votes → 77,843 modeling sample | `code/output/01_data_steps.csv` |
| 48 models, 11 traits, win chances, 95% ranges | `code/output/02_coefficients.csv` → `app/data.js` |
| $0.21 and about $30.7 per 1,000 answers (147×) | `code/output/06_prices_cost.csv` (35 models with a public price; Mistral Small 3.1 and Claude Opus 4) |
| AUC 0.689 vs 0.684 per vote; accuracy 75% at 70%+ confidence on 30% of votes; ceiling ≈ 0.70 | `code/output/03_A_per_vote.csv`, `03_A_confidence.csv`, `03_A_confusion_and_ceiling.csv` |
| AUC 0.966 vs 0.956 per task; 90.7% of pairs | `code/output/03_C_per_task.csv` |
| July test 65.2% vs 64.5% | `code/output/05_robustness.csv` |
| Answer length AUC 0.705; longer answer wins about 62% | `code/output/05_robustness.csv`; `app/data.js` (insights) |
| Match and Plan examples (75% Gemini 2.5 Pro, Google AI Pro $20, Gemini Free 67%) | the app, 2025 · measured, default mix |
| Routing savings: $657 → $177 (−73%, 75% → 68%) | the app, Plan → Route by task, 100 people, "Every day", tolerance 10 points; recomputed in R by `code/09_check_app.R` |
| 2026 leaderboard inputs and estimates | `app/scenario2026.js` (generated by `code/10_export_scenario2026.R` from `data/2026/`), `code/08_arena_scale_2026.R` (estimates, never used in accuracy tests) |

## Likely questions (short answers are in `PROYECTO.md`, section 5)

- Why is one vote only 0.69? People disagree; even perfect probabilities reach about 0.70. Per task it is 0.97.
- Is 2026 measured? No. It is an estimate from today's real LMArena scores. The app says **est.** everywhere.
- Where does a number in the app come from? Click its **i** button: data, method, formula, R code and the script.

Prepared with assistance from Claude (Anthropic).

Prepared with assistance from Claude (Anthropic) and ChatGPT (OpenAI).
