# Slide: Dark data (para el pitch final)

Pedido del profesor el 9/11: si el modelo predice poco, explicarlo con el libro de *dark data*. Contenido de 1 slide para copiar al deck del grupo. Los números salen de `docs/05-resultados.md` (`R/19_fuerza_rival.R`, `R/11_auc_proc.R`). Preparado por Marco con asistencia de Claude (Anthropic).

---

## Texto del slide (inglés)

**Title:** Why the question alone predicts so little: the data nobody recorded

**Left side: what we found** (gráfico de barras simple, AUC por modelo de IA, 5-fold)

| What the regression model knows | AUC |
|---|---:|
| Nothing (coin flip) | 0.50 |
| Only the 11 question labels | 0.54 |
| Only who the opponent is | 0.63 |
| Labels + opponent | 0.63 |

**Right side: the dark data** (lo que falta)

- **The real question text.** We only have 11 yes/no labels, made by another AI.
- **Who votes.** Anonymous public, not our client's employees.
- **Why they voted.** One click mixes correctness, tone and speed.
- **The answer itself.** Longer answers win 61.8% of the time, but we only know the length *after* the model answers, so it can never be a predictor.
- **Language and context.** Partly missing.

**Bottom line (1 frase grande):** The type of question does not decide the winner. A few top models win almost everywhere, so the real choice is **price**.

---

## Qué decir (30 a 40 segundos, inglés simple)

"Our regression models using only the question labels are close to a coin flip: AUC 0.54. Knowing who the opponent is lifts it to 0.63. So the question type adds very little. This is not a coding problem; it is dark data. The things that would predict better were never recorded: the real text of the question, who is voting and why. And the answer length, which predicts a lot, is something we can't use, because you only know it after the model answers. For a business, the message is simple: a few models win almost everywhere, so the smart decision is which top model fits your budget."

## Preguntas que pueden salir

- **¿Por qué no usar el largo de la respuesta?** Porque se conoce después de que el modelo responde. Un predictor tiene que conocerse antes de decidir (regla del profesor, Phase 1, 3a).
- **¿El 0.63 es nuestro modelo?** Es el AUC por modelo de IA cuando se agrega la fuerza del rival (calculada solo con los folds de entrenamiento). Labels + rival da 0.634; solo rival da 0.629.
- **Fuente del concepto:** Hand, D. J. (2020). *Dark Data: Why What You Don't Know Matters*. Princeton University Press.
