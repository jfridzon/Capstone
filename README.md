<p align="center"><img src="docs/screenshots/icon-180.png" width="96" alt="ModelMatch icon"></p>

<h1 align="center">ModelMatch</h1>

<p align="center"><b>Pick the AI model worth paying for.</b><br>Free tier, $20, $100 or pay per use? Which model for each kind of work? Answered with 77,843 real human votes and 48 logistic regressions in R, plus a clearly labeled 2026 scenario with today's models and plans.</p>

<p align="center">
  <a href="https://jfridzon.github.io/Capstone/"><b>Open the app</b></a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#how-accurate-is-it">Accuracy</a> ·
  <a href="code/">Code</a> ·
  <a href="#run-it-yourself">Run it</a>
</p>

<p align="center">
  <img src="docs/screenshots/phone-match.jpg" width="23%" alt="Match: the best model for a task and budget">
  <img src="docs/screenshots/phone-plan.jpg" width="23%" alt="Plan: set your mix of work and see which plan is worth paying for">
  <img src="docs/screenshots/phone-compare.jpg" width="23%" alt="Compare: model A against model B">
  <img src="docs/screenshots/phone-insights.jpg" width="23%" alt="Insights: what people ask and who wins">
</p>

## Why

Most companies pick one AI model and use it for everything, chosen by brand or by a general leaderboard. But models are better at different things, and their prices differ by more than 100×. ModelMatch tells you which model people actually prefer **for the kind of questions your team asks**, and how much you save by sending each kind of question to the model that is worth it.

## What you can do

- **Match:** choose a task (coding, math, creative writing, expert analysis…) and a budget. Get the best model, the runners-up, a **value pick** that costs less for almost the same quality, and a quality-vs-price chart.
- **Compare:** put two models head to head. See who wins how often, the price ratio, and the traits where each one is stronger.
- **Plan — is it worth paying?** Drag sliders to set your mix of work (say 40% coding, 30% expert analysis, 10% math…), how often you use AI and for how many people. ModelMatch compares every free tier, $8–$30 plan, $100–$250 plan, team seat and pay-per-use option, and answers in one line: *"Pay $20 a month for Google AI Pro"*, with the best free option and what the next tier up would add. For developers, an expander routes each kind of question to its own API model and shows the monthly bill and the quality-vs-cost curve.
- **Insights:** what people ask, who gets shown versus who wins, the full strengths map of regression coefficients, and the "longer answer wins" bias.
- **Accuracy:** every out-of-sample test, from the professor's 48 × 7 AUC table to calibration and a simulated noise ceiling.
- **Model:** a 0/1 calculator that shows every step of the logistic formula, and how the pipeline is built.

**2025 measured · 2026 estimated.** A switch at the top of Match, Compare and Plan. *2025* is the tested data. *2026* switches to 34 of today's models (Gemini 4 Carbon / Argon / Neon, Claude Opus 5.5 and Fable, Sonnet 5.5, GPT-6 and GPT-5.6, Grok 4.5 to 4.7, DeepSeek V4, Kimi K3 / K3.1, Qwen3.8 Max, GLM-5.3, MiMo, Muse…) placed with their **real LMArena score** (official board, Nov 22, 2026) and **real API prices**, and today's plans (ChatGPT Go / Plus / Pro / Business, Claude Pro / Max / Ultra / Team, Google AI Plus / Pro / Ultra, X Subscription) with their real monthly prices. A **Company** filter shows the best option if you already use OpenAI, Anthropic or Google. Every 2026 number carries an **est.** badge: see [Limits](#limits-worth-knowing).

**Where does this number come from?** Every chart and headline number has an ⓘ button. It opens a short card with the data, the method, the formula, the R code and the script that produced it — so a reviewer can audit any number in two taps.

It runs in any browser, works offline, installs to a phone's Home Screen, and exports any ranking as CSV.

<p align="center"><img src="docs/screenshots/desktop-plan.jpg" width="100%" alt="Plan: is it worth paying?"></p>
<p align="center"><img src="docs/screenshots/desktop-match.jpg" width="49%" alt="Match"> <img src="docs/screenshots/desktop-compare.jpg" width="49%" alt="Compare"></p>

## How it works

**Data.** [LMArena](https://huggingface.co/datasets/lmarena-ai/arena-human-preference-140k) shows a person two anonymous answers to the same question and asks which is better. Models are paired at random and named only after the vote, much like a randomized experiment. From 135,634 votes (April–July 2025) we keep the first vote of each session, the 48 models with 1,000+ appearances, and the votes with a winner: **77,843 votes**.

**Predictors.** 11 yes/no traits of the question, all known *before* any model answers: code, math, creative writing, instruction following, complexity, creativity, domain knowledge, problem solving, real-world, specificity, technical accuracy.

**Model.** One logistic regression per AI model, with the same predictors in all 48:

```r
glm(won ~ is_code + math + creative_writing + instruction_following + complexity + creativity +
          domain_knowledge + problem_solving + real_world + specificity + technical_accuracy,
    family = binomial, data = votes_of_this_model)
```

Win chance = `plogis(b0 + Σ b·x)`. Head to head, P(A beats B) = `plogis(η_A − η_B)`. A single Bradley–Terry model with model × trait interactions (564 coefficients, ridge with glmnet) gives the same accuracy, so the simpler model is the one in the product.

**Cost.** Price per answer = (median prompt tokens × input price + that model's median answer tokens × output price) / 1,000,000, with the source and date of every price. A subscription is a flat monthly price; the app fills each plan's best models first, up to their daily message limits, and scores the plan on your mix.

**2026 scenario.** [code/08_arena_scale_2026.R](code/08_arena_scale_2026.R) fits a Bradley–Terry model on our votes and puts every 2025 model on today's LMArena scale (anchor: Gemini 2.5 Pro = 1445, from the official board). Our raw votes spread models about 2.3× wider than today's style-controlled board (people favor longer answers), so the scale is calibrated on the 2025 models still listed. A 2026 model keeps its closest 2025 model's 11-trait pattern and is moved to its real score: `shift = (1445 + (score − 1445) / 0.377 − proxy_score) × ln(10) / 400`. Win chance is then against a typical 2026 model. Scores, API prices and plan prices are real (collected in `data/2026/`, built into the app by [code/10_export_scenario2026.R](code/10_export_scenario2026.R)). Plan message limits are our assumptions, because companies no longer publish a number. Everything is in [app/scenario2026.js](app/scenario2026.js); none of it enters the accuracy tests.

## How accurate is it?

Every number is out of sample: 5-fold cross-validation by voting session, so the votes being predicted were never used to fit the model.

| What we predict | ModelMatch | General leaderboard |
|---|---|---|
| Which models win most matchups on a task (AUC) | **0.966** | 0.956 |
| Pairs of models put in the right order for a task | **90.7%** of 58,248 | 90.1% |
| Winner of a single vote (AUC) | **0.689** | 0.684 (DeLong p ≈ 8e-10) |
| Accuracy when the model is ≥ 70% confident | **75%** (on 30% of votes) | — |
| Train April–June, predict July | **65.2%** | 64.5% |
| Mean AUC of the 48 per-model regressions (48 × 7 table) | **0.638**, all 48 above 0.60 | — |

A single vote is noisy because two people often disagree. Simulating votes from our own probabilities puts the maximum possible AUC at about **0.704**, so the model is 93% of the way there. A company does not choose per vote: it chooses one model for thousands of questions, and at that level the AUC is **0.97**.

Robustness: counting ties as half a win (0.6895), adding language, prompt length and multi-turn (0.6897), and the July holdout all give the same answer. Answer length would raise AUC to 0.705, but it is only known after you have paid for the answer, so it is reported as dark data and never used as a predictor.

<p align="center"><img src="docs/screenshots/desktop-accuracy.jpg" width="100%" alt="Accuracy tab"></p>

## Run it yourself

```r
# Open Capstone.Rproj in RStudio, then:
install.packages(c("pROC", "glmnet", "jsonlite"))
source("code/00_run_all.R")   # about 2 minutes: every table in code/output/ and the app's data
```

Then open `app/index.html`. [code/README.md](code/README.md) maps each script to its outputs.

```text
code/        the final pipeline, 01 → 07, with one runner (00_run_all.R)
code/output/ every official number, as CSV
app/         ModelMatch: plain HTML, CSS and JavaScript, no libraries, no build step
reporte/     white paper and technical appendix
data/        LMArena votes and the price table
R/, docs/    the project's history, October to November
```

## Limits worth knowing

- Voters are the public, not a company's employees.
- Votes end in July 2025. Newer models appear only in the **2026 scenario**, which is an estimate (proxy model + assumed gain), not a measurement. The scale slope was fit on two models and checked on two others: it predicts their board score within about 15 points. GLM and MiMo have no 2025 version, so they borrow an open-weight model as proxy. The pipeline re-runs on a newer LMArena release in two minutes, which would replace the estimates with measured numbers.
- Plan message limits change often and are approximate (marked ≈).
- The data has 11 labels per question, not the question text or the answers.
- Prices change often; each one carries its source and date.

## The team

Business Intelligence Capstone (IDS 3000), Sy Syms School of Business, Yeshiva University, Fall 2026, with Prof. Avi Giloni.
Jaime Fridzon (lead), Nessim Betesh, Mark Benzaquen, Marco Fnounou and Eli Wulfsohn.

Data: LMArena, *arena-human-preference-140k* (CC-BY-4.0). Prepared with assistance from Claude (Anthropic) and ChatGPT (OpenAI).

---

**Para el equipo / for teammates' AI assistants:** read [AGENTS.md](AGENTS.md) first. It says who does what in each class and how to report back.
