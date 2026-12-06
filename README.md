<p align="center"><img src="docs/screenshots/icon-180.png" width="96" alt="ModelMatch icon"></p>

<h1 align="center">ModelMatch</h1>

<p align="center"><b>Pick the AI model worth paying for.</b><br>Which model should your team use for each kind of work, and what will it cost? Answered with 77,843 real human votes and 48 logistic regressions in R.</p>

<p align="center">
  <a href="https://jfridzon.github.io/Capstone/"><b>Open the app</b></a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#how-accurate-is-it">Accuracy</a> ·
  <a href="code/">Code</a> ·
  <a href="#run-it-yourself">Run it</a>
</p>

<p align="center">
  <img src="docs/screenshots/phone-match.jpg" width="23%" alt="Match: the best model for a task and budget">
  <img src="docs/screenshots/phone-plan.jpg" width="23%" alt="Plan: route each task and see monthly spend">
  <img src="docs/screenshots/phone-compare.jpg" width="23%" alt="Compare: model A against model B">
  <img src="docs/screenshots/phone-insights.jpg" width="23%" alt="Insights: what people ask and who wins">
</p>

## Why

Most companies pick one AI model and use it for everything, chosen by brand or by a general leaderboard. But models are better at different things, and their prices differ by more than 100×. ModelMatch tells you which model people actually prefer **for the kind of questions your team asks**, and how much you save by sending each kind of question to the model that is worth it.

## What you can do

- **Match:** choose a task (coding, math, creative writing, expert analysis…) and a budget. Get the best model, the runners-up, a **value pick** that costs less for almost the same quality, and a quality-vs-price chart.
- **Compare:** put two models head to head. See who wins how often, the price ratio, and the traits where each one is stronger.
- **Plan:** set your team's mix of work and monthly volume. ModelMatch routes each kind of question to a model and shows the monthly bill. With a typical mix, accepting up to 10 points less win chance per task cuts the bill by about **74%** compared with one top model for everything.
- **Insights:** what people ask, who gets shown versus who wins, the full strengths map of regression coefficients, and the "longer answer wins" bias.
- **Accuracy:** every out-of-sample test, from the professor's 48 × 7 AUC table to calibration and a simulated noise ceiling.
- **Model:** a 0/1 calculator that shows every step of the logistic formula, and how the pipeline is built.

It runs in any browser, works offline, installs to a phone's Home Screen, and exports any ranking as CSV.

<p align="center"><img src="docs/screenshots/desktop-match.jpg" width="100%" alt="ModelMatch on desktop"></p>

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

**Cost.** Cost per 1,000 answers = median prompt tokens × input price + that model's median answer tokens × output price, with the source and date of every price.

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
- Votes end in July 2025, so newer models are missing. The pipeline re-runs on a newer LMArena release in two minutes.
- The data has 11 labels per question, not the question text or the answers.
- Prices change often; each one carries its source and date.

## The team

Business Intelligence Capstone (IDS 3000), Sy Syms School of Business, Yeshiva University, Fall 2026, with Prof. Avi Giloni.
Jaime Fridzon (lead), Nessim Betesh, Mark Benzaquen, Marco Fnounou and Eli Wulfsohn.

Data: LMArena, *arena-human-preference-140k* (CC-BY-4.0). Prepared with assistance from Claude (Anthropic) and ChatGPT (OpenAI).

---

**Para el equipo / for teammates' AI assistants:** read [AGENTS.md](AGENTS.md) first. It says who does what in each class and how to report back.
