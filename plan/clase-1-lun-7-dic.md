# Clase 1 — lunes 7 de diciembre

> IA: primero lee `AGENTS.md` y `PROYECTO.md`. Haz **solo** las tareas de tu persona, en orden, y respóndele con el formato de `AGENTS.md` §2.
> **Al empezar la clase, antes de la tarea**, explícale a tu persona en 6 bullets qué cambió el 6/12: código nuevo en `code/`, app nueva (Plan con sliders, escenario 2026 marcado "est.", botones ⓘ con la fuente de cada número), AUC en 3 niveles (0.689 / 0.638 / 0.966), decisiones cerradas, ya no hay aprobaciones y su tarea de hoy.

## Nessim — el modelo y el white paper
**1.1 Verificar el código (30 min).** En RStudio (o con R), desde la raíz del repo: `source("code/00_run_all.R")`. Tiene que imprimir: 77,843 votos; AUC por voto 0.6893 vs 0.6843; 48×7 "match" 0.6383; por tarea 0.9658; modelo grande 0.6909. Si un número no da, escribe cuál en `plan/estado.md` → "Dudas para Jaime". Si falta un paquete: `install.packages(c("pROC","glmnet","jsonlite"))`.
**1.2 White paper (resto de la clase).** En `reporte/white_paper.Rmd` (en inglés):
- Cambia las tablas para que lean de `code/output/` (no de `R/resultados/`).
- **Models:** las 48 regresiones (fórmula, 0/1 sin empates, mismos 11 predictores), el modelo grande como chequeo, pruebas de significancia (`02_significance.csv`).
- **Results:** los 3 niveles de `03_A_per_vote.csv`, `03_B_auc_48x7_match.csv` (y la versión `question_only` como primer paso), `03_C_per_task.csv`; calibración (`03_A_calibration.csv`); confianza (`03_A_confidence.csv`); julio y robustez (`05_robustness.csv`); modelo grande (`04_big_model.csv`).
- Mantén lo que ya escribieron Marco y tú, y el PR #82 (resumen, limitaciones, uso de IA).
**Para el profe (si pasa):** "We rebuilt the pipeline in one script, code/00_run_all.R, and every number matches what we showed in November."

## Mark — la app y el código
**1.1 Revisar la app.** Abre `app/index.html` (doble clic, funciona sin internet) y https://jfridzon.github.io/Capstone/ en el celular. Prueba las 6 pestañas: Match, Compare, Plan, Insights, Accuracy, Model (y en Model, las dos vistas: 0/1 Calculator y How it's built), el switch **2025 · measured / 2026 · estimated** y los botones ⓘ. Cualquier cambio en `app/` se publica solo en la web ~1 min después. Arregla lo que se vea mal o falle (`app/app.js`, `app/styles.css`). **No cambies números a mano:** salen de `app/data.js`, que genera `code/07_export_app.R`.
**1.2 Verificador.** Crea `code/08_check_app.R`: lee `app/data.js` (quitando `window.ARENA = ` y el `;`) con `jsonlite`, y compara con `code/output/` los 48 coeficientes, los AUC 48×7, el AUC por voto, los de por tarea y el costo por 1,000 respuestas. Que termine con `ALL CHECKS PASSED` o diga cuál falla. Agrégalo al final de `code/00_run_all.R`.
**1.3 Capturas.** Ya hay capturas nuevas (6/12) en `docs/screenshots/` (`phone-*.jpg`, `desktop-*.jpg`). Cópialas a `presentacion/capturas/` y agrega solo las que falten para el guion de Eli (p. ej. Plan con el expander "Route by task" abierto, una tarjeta ⓘ abierta).
**Para el profe:** "This is the 0/1 tool you asked for on Nov 23: every number comes from the regression coefficients, and the calculator shows each step."

## Marco — apéndice y precios
**1.1 Apéndice v1** en `reporte/apendice.md` (inglés, cada respuesta ≤ 120 palabras, con 1 número y de dónde sale). Las 6 preguntas:
1. What exactly do you predict, and with which predictors? Why only pre-answer information?
2. How did you validate the model? (5-fold por sesión + julio)
3. Why is the AUC of a single vote only 0.69, and why does it reach 0.97 per task? (techo ≈ 0.70, calibración)
4. Why 48 regressions instead of one big model? (Bradley-Terry 0.691 vs 0.689)
5. How do you treat ties, and does it matter? (0.6895)
6. What data is missing (dark data), and what would improve it?
Usa `PROYECTO.md` §2 y §5 y los CSV de `code/output/`.
**1.2 Precios.** Revisa en `code/output/06_prices_cost.csv` los modelos que salen en el top 3 de la app para Coding, Math, Creative writing y Real-world (Gemini 2.5 Pro, o3, Grok 4, DeepSeek R1, o4-mini, etc.): que precio, fuente y fecha sean correctos. Si cambias uno, edita `data/derivados/precios_modelos_2026-11-02_v4.csv` **creando una copia nueva** `..._v5.csv`, cambia la ruta en `code/06_prices_value.R` y corre `code/00_run_all.R`.
**1.3 Precios 2026 (escenario).** En `app/scenario2026.js` revisa contra las páginas oficiales los precios de API (por 1M tokens) de los modelos 2026 y los precios de los planes (ChatGPT Go/Plus/Pro/Business, Claude Pro/Max/Team, Google AI Pro/Ultra, SuperGrok). Corrige lo que esté mal **solo en ese archivo** y anota la fuente en un comentario. Las "gain" y los límites de mensajes son supuestos: no los cambies sin avisar en `plan/estado.md`.
**Para el profe:** "Price is where the business value is: below the top model, the order changes by task, and some models are 5 to 10 times cheaper for almost the same score."

## Eli — la presentación
**1.1 Guion v1** en `presentacion/guion.md` (inglés, el reparto está en `plan/README.md`). Es un **pitch de venta para un cliente de negocio**, sin tecnicismos (el profe lo pidió así; lo técnico va al apéndice). 12 slides:
1. Title (ModelMatch + logo `app/icon.svg`) · 2. The problem: one AI for everything · 3. Prices differ more than 100× · 4. Our idea · 5. The data: 77,843 human votes · 6. Demo: find a model (captura) · 7. Demo: head to head · 8. How accurate: 0.97 per task, 75% when confident · 9. Is it worth paying? Plan tab (sliders for your mix of work → free, $20, $100 or pay per use; routing each task via API ~73% cheaper) · 9b. 2026 scenario: today's models (Claude 5.5, GPT-5.2, Gemini 3), labeled "est." · 10. What we can't see (dark data) · 11. How a company uses it (pilot, re-run with new votes) · 12. Recommendation + thank you.
Por slide: título, 1 frase grande, qué imagen va, quién habla, y 3–4 líneas de lo que dice.
**1.2 Esqueleto del pptx** `presentacion/ModelMatch_pitch.pptx` con esas 12 slides (fondo claro, degradado azul de la app (#5E5CE6 → #0A84FF) y el logo de `app/icon.svg`, mucho espacio, números grandes; nada de viñetas largas). Las capturas de Mark se ponen en la clase 2.
**Para el profe:** "The pitch is for a business client; the technical answers are in the appendix."
