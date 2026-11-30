# Model recommender

Download [ArenaGuide.html](mvp/ArenaGuide.html) and open the downloaded file in a browser. It runs offline. It has six screens:

| Screen | What it shows |
|---|---|
| Model finder | Top 3 by preference score within a price limit. A selected feature means "the question must have it"; the score is an average over those historical questions. |
| 0/1 calculator | One exact profile: each of the 11 variables is 1 or 0. Shows intercept + coefficients = logit and the resulting score. |
| A vs B | Probability that AI model A beats AI model B, `plogis(logit A - logit B)`, as in `R/11` and section 8 of `R/00_demo_final.R`. |
| Dashboard | Per-vote and per-model AUC on the same held-out folds (general ranking, 48 regressions, Bradley–Terry; the four-row ladder developed by Eli and validated by Mark). |
| 48 AUCs | Sortable and searchable table of the AUC of each regression. |
| Method | Data pipeline, response, predictors, formulas, limits and CSV downloads. |

Every number has a "How is this calculated?" note with the formula, the data and the script.

The finder and the calculator answer different questions, so the same checkbox can give different numbers. For `gemini-2.5-pro`, "coding" averaged over all coding questions is 72.2%, while the exact profile "only code = 1" is 61.1% (only 2.1% of coding questions look like that). `R/verificar_dashboard.R` prints the full comparison.

To rebuild the portable file from project inputs, run `Rscript R/generar_mvp.R` with the jsonlite package installed. It exports the fitted coefficients, exact frequencies of observed question profiles, recorded prices and published validation results. The browser weights each observed profile by its real frequency.

Two checks, both from the repository root:

```sh
Rscript --vanilla R/verificar_dashboard.R     # every number in the page against R/resultados/ and data/
Rscript --vanilla app/mvp/tests/check.R       # the rendered screens against R, needs Chrome
```

What each teammate can do with this version: [docs/20](../docs/20-dashboard-v2-equipo.md).

### Design versions

`mvp/variantes/a.html` (clean green), `b.html` (software product, sidebar, dark) and `c.html` (editorial report) have the same data and the same script; only the stylesheet in `mvp/temas/` changes. `ArenaGuide.html` uses version B (chosen by Mark on 30/11, open to comments from the group). To switch, change the letter in the last line of `R/generar_mvp.R` and rebuild.

### Shiny version

Open `Capstone.Rproj` from a complete checkout. In the RStudio console, install Shiny once with `install.packages("shiny")`, then run:

```r
shiny::runApp("app")
```

Select one or more question features and an output price ceiling, or pick a quick example. Clear all features to average across all eligible historical questions. With multiple features selected, the app uses questions that have all of them. Other features may also be present.

The score averages each model’s fitted probability of winning over the selected questions from decisive LMArena votes in April–July 2025. The 48 binomial regressions use the same eleven question features. The app ranks eligible models by this score. It requires at least 100 July appearances and a recorded official output price, including for “No limit.” The budget is USD per million output tokens. The input rate and date of each price appear alongside it. Actual invoice amounts depend on usage.

From the repository root, run `Rscript --vanilla R/verificar_app_final.R` to check the Shiny server, chart, and table against the published rankings for four task profiles and four budgets. For model calculations alone, add `--model-only`.

OpenAI Codex assisted with the app revision, checks and documentation. Dashboard v2 (new screens, design versions, verification script and this description of them) was prepared with Claude (Anthropic) assistance.
