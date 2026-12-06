# ModelMatch — the app

Open `index.html` in any browser (works offline), or use the live version: **https://jfridzon.github.io/Capstone/**. On a phone, *Add to Home Screen* installs it like an app.

| Tab | What it answers |
|---|---|
| **Match** | Which AI model should we use for this kind of work and budget? Best match, runners-up, the value pick, and quality vs. price. CSV export. |
| **Compare** | Model A or model B? Win chance, cost ratio, and the traits where each one is stronger. |
| **Plan** | Our team's mix of tasks → which model answers each one, monthly spend, and the quality-vs-cost curve. |
| **Insights** | What people ask, who gets shown, who wins, the strengths map (all coefficients), trait correlations. |
| **Accuracy** | Out-of-sample tests: task AUC, calibration, confidence, folds, the 48 × 7 AUC table, robustness, confusion matrix. |
| **Model** | The 0/1 calculator (every step of the logistic formula) and how the pipeline is built. |

How it works: `data.js` is written by `code/07_export_app.R`. The page does no statistics of its own; it applies the fitted coefficients with the same formula R uses, `plogis(b0 + Σ b·x)`, and `plogis(η_A − η_B)` for a head-to-head.

Files: `index.html` (shell), `styles.css` (design system), `app.js` (views and charts, plain JavaScript, no libraries), `data.js` (generated), `icon.svg` (logo), `manifest.json` (installable web app).

Older versions kept for the record: `mvp/ArenaGuide.html` (November MVP) and `app.R` (Shiny prototype).
