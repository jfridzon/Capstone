# PROYECTO.md — el proyecto completo, para que tu IA te lo explique

> Fuente única de verdad desde el **6/12/2026**. Si otro documento (`docs/`, `R/`, README viejo) dice algo distinto, **manda este**.
> Todos los números salen de `code/00_run_all.R` → `code/output/`. Se verificaron contra los del equipo y **coinciden**.

## 1. La idea en 30 segundos

- **Problema:** las empresas pagan por IA y casi siempre eligen **un solo modelo para todo**, por marca o por un ranking general. Pero cada modelo es mejor en cosas distintas y los precios cambian hasta **100 veces** entre modelos.
- **Producto: ModelMatch** (antes "Arena Guide"; nombre y logo nuevos desde el 6/12). Una app donde la empresa dice para qué usa la IA (código, matemática, escritura…) y cuánto quiere gastar, y le dice **qué modelo usar**, qué tan probable es que la gente prefiera sus respuestas, **cuánto cuesta cada 1,000 respuestas** y **cuánto se ahorra al mes** mandando cada tipo de pregunta al modelo que vale la pena.
- **Cómo explicar y presentar la app** (qué decir en cada pestaña, números, trampas de la demo): `plan/como-presentar-la-app.md`.
- **Las 6 pestañas de la app:** *Match* (el mejor modelo para una tarea y presupuesto + "Value pick"), *Compare* (A contra B), *Plan* ("Is it worth paying?": sliders con la mezcla de trabajo, frecuencia y nº de personas → free, $20, $100/$200, team o pago por uso; expander de ruteo por tarea para developers), *Insights* (qué pregunta la gente, quién gana, mapa de fortalezas), *Accuracy* (todas las pruebas de precisión) y *Model* (la calculadora 0/1 y cómo se construyó).
- **Datos:** 77,843 votos reales de LMArena (abril–julio 2025). En cada voto una persona ve 2 respuestas anónimas a la misma pregunta y elige la mejor. Los modelos se asignan al azar, como un experimento.
- **Modelo:** 48 regresiones logísticas, una por cada modelo de IA. Variable de respuesta: ¿ganó el voto? (1/0). Predictores: 11 características sí/no de la pregunta (código, math, escritura creativa, seguir instrucciones, compleja, creatividad, conocimiento de dominio, resolver problemas, mundo real, específica, precisión técnica).

## 2. Los números que hay que saberse (todos fuera de muestra, validación cruzada de 5 partes)

| Nivel | Pregunta | Nuestro modelo | Ranking general (lo que hay que superar) |
|---|---|---|---|
| **Por tarea** (lo que decide una empresa) | ¿Qué modelos ganan la mayoría en este tipo de pregunta? | **AUC 0.966** | 0.956 |
| Por tarea | % de pares de modelos bien ordenados | **90.7%** (58,248 pares) | 90.1% |
| Por tarea | Correlación entre % de victorias predicho y real | **0.95** | — |
| **Por modelo** (la tabla 48 × 7 del profe) | AUC promedio de los 48 | **0.638** (los 48 arriba de 0.60) | — |
| **Por voto** (1 voto suelto) | ¿Quién gana este voto? | **AUC 0.689** (techo posible ≈ 0.70) | 0.684 (diferencia significativa, p < 0.000000001) |
| Por voto | Aciertos cuando la app está ≥70% segura | **75%** (en el 30% de los votos) | — |
| **Futuro** (entrenar abril–junio, predecir julio) | Aciertos | **65.2%** | 64.5% |
| Modelo grande (Bradley-Terry, 564 coeficientes) | AUC por voto | 0.691 | — |

**Cómo explicar por qué un voto suelto da "solo" 0.69:** dos personas distintas muchas veces no se ponen de acuerdo sobre cuál respuesta es mejor; entre 2 modelos buenos es casi una moneda. Si nuestras probabilidades fueran perfectas, el máximo posible sería ≈ 0.70: **estamos casi en el techo**. Pero una empresa no elige un modelo por cada voto: elige uno para miles de preguntas, y ahí el ruido se promedia → **AUC 0.966**.

**Otras pruebas (todas dan lo mismo, o sea, el resultado es sólido):**
- Empates contados como medio punto (0.5) en vez de sacarlos: AUC 0.6895 (igual).
- Agregar idioma, largo de la pregunta y chats de varios turnos: 0.6897 (no aporta).
- Las 11 características son **estadísticamente significativas** en 26 de 48 modelos (prueba de razón de verosimilitud, corrección de Holm); en conjunto χ² = 1,720 con 528 g.l.
- Calibración: cuando la app dice 60%, pasa ~60% de las veces (gráfico "Honest probabilities" en la pestaña *Accuracy*).
- **Dark data** (lo que pidió el profe el 9/11): el largo de la respuesta subiría el AUC a 0.705, pero solo se sabe **después** de que la IA responde, así que no sirve para elegir. La información que falta está en las respuestas y en quién vota, no en la pregunta.

## 3. Decisiones (cerradas el 6/12 por Jaime — no se reabren)

1. **Modelo principal = las 48 regresiones logísticas, 0/1 (sin empates), mismos 11 predictores en todas.** Es lo que pidió el profe (26/10 y 16/11) y es fácil de explicar.
2. **El modelo grande (Bradley-Terry con covariables, ridge) es el chequeo**, no el principal: da casi lo mismo (0.691 vs 0.689) y es más difícil de explicar.
3. **Validación oficial = 5-fold por sesión de votación** (los votos de una persona nunca quedan en entrenamiento y prueba a la vez). Julio = prueba extra de "futuro".
4. **La tabla 48 × 7 se presenta "por enfrentamiento"**: la fuerza del modelo en esa pregunta **menos** la del rival en la misma pregunta (así se decide un voto de verdad). Promedio 0.638. La versión vieja "solo la pregunta" (0.539) se muestra como el primer paso, para enseñar el proceso.
5. **El valor de negocio está en el precio:** el mejor modelo casi siempre es el mismo puñado (Gemini 2.5 Pro, o3, Grok 4), pero debajo del primero el orden cambia por tarea, y hay modelos **mucho más baratos casi igual de buenos**. La app marca el "Value pick", y la pestaña *Plan* lo convierte en dólares: con la mezcla por defecto (40% coding, 30% expert, 10% math, 10% writing, 10% chat), aceptar hasta 10 puntos menos de "win chance" por tarea baja el gasto de API ~73% en 2025 (de Gemini 2.5 Pro para todo a rutear por tarea) y ~79% en el escenario 2026 (de Gemini 4 Carbon para todo, $1,317 → $280 al mes para 100 personas; win chance 68% → 62%).
6. **Solo se recomiendan modelos activos** (100+ votos en julio 2025) y con precio público.
7. **El código final es `code/`** (8 scripts, ~2 minutos). `R/` queda como historial del proceso.
8. **La app nueva (`app/`, ModelMatch) reemplaza a ArenaGuide.html y a la app Shiny.** Esas quedan como historial.
9. **Escenario 2026 (estimado, no medido):** switch "2025 · measured / 2026 · estimated" en Match, Compare y Plan. 34 modelos actuales (Gemini 4, Claude Opus 5.5 / Fable, GPT-6 / 5.6, Grok 4.5–4.7, DeepSeek V4, Kimi K3.1…) con su **puntaje real de LMArena** (tabla oficial 22/11/2026), sus **precios reales de API** y los planes actuales con precio real (datos de Marco en `data/2026/`, convertidos por `code/10_export_scenario2026.R`). Cada modelo nuevo = regresión de su modelo 2025 más cercano, movida a su puntaje real con la escala de `code/08_arena_scale_2026.R` (Bradley-Terry sobre nuestros votos, ancla Gemini 2.5 Pro = 1445 (tabla oficial), pendiente 0.377 ajustada con 2 modelos y verificada con otros 2: se equivoca ~13–15 puntos). Filtro **Company** para quien ya usa OpenAI/Anthropic/Google. Todo está en `app/scenario2026.js`, marcado "est.", y **nunca** entra en las pruebas de precisión. Si el profesor pregunta: es un escenario para que la herramienta sea útil hoy; el pipeline re-corre con datos nuevos de LMArena en 2 minutos.
10. **Botones ⓘ:** cada gráfico y número principal abre una tarjeta con datos, método, fórmula, código R y script de origen.
11. **Apéndice (15/12, Jaime):** son **5 preguntas, una por slide, al final del pitch** (slides 13–17; Canvas pide de 3 a 7 dentro de la presentación). `reporte/apendice.md` queda con las mismas 5 y el mismo texto. Las 5 están en `plan/entrega-final.md` §3.
12. **Código en el email (15/12, Jaime):** zip de `code/` + link del repo público. Los datos (33 MB) van solo por link; su fuente está en `data/README.md`.
13. **Demo en vivo (15/12, Jaime):** se hace en **2025 · measured** (Match, Compare y Plan con Route by task). El 2026 se muestra solo en Match y en el slide 10. Guion clic por clic y quién responde cada pestaña: `plan/como-presentar-la-app.md`.

## 4. Lo que el profesor quiere (de las grabaciones de clase)

- **Califica el PROCESO**, no que el modelo sea perfecto (9/11): *"You will not be penalized for [low predictive power]. You will be penalized if you don't show the process."*
- **Odia el "Claude lo hizo":** cada persona tiene que poder explicar qué se hizo y por qué, con sus palabras.
- Quiere ver predictores claros, el modelo simple primero (48) y luego el grande, la tabla 48 × 7, matriz de confusión, sensibilidad de empates, y una herramienta 0/1 donde cambias las variables y cambia el resultado. **Todo eso ya está.**
- Explicaciones **cortas y concretas**. Las largas no le llegan.

## 5. Preguntas probables del profe y cómo responder (inglés simple)

| Pregunta | Respuesta corta |
|---|---|
| What are you predicting, and with what? | "Whether an AI model wins a vote, 1 or 0. Predictors: 11 yes/no traits of the question, all known before the model answers." |
| Why is the AUC of one vote only 0.69? | "Two people often disagree on which answer is better. Even perfect probabilities would only reach about 0.70. A company picks a model for thousands of questions, and at that level our AUC is 0.97." |
| How did you validate it? | "5-fold cross-validation by voting session, plus a July test: train on April to June, predict July." |
| Why 48 regressions and not one? | "You asked us to start simple. We also fit the one big Bradley-Terry model: it gives the same AUC, 0.691 versus 0.689, so we kept the simple one." |
| What about ties? | "We left them out, as you suggested. Counting them as half a win gives the same AUC, 0.6895." |
| Are the variables significant? | "Yes, for 26 of the 48 models after correcting for multiple tests. Jointly, chi-square 1,720 on 528 degrees of freedom." |
| What data is missing? (dark data) | "The answers themselves and who votes. Answer length would help, but you only know it after the model answers." |
| Where does a number in the app come from? | "Each model's regression: 1 / (1 + e^-(b0 + sum of b times x)). The 0/1 calculator shows every step." |

## 6. Mini glosario (para explicarle a la persona)

- **Regresión logística:** fórmula que convierte las características de la pregunta en una probabilidad entre 0 y 1.
- **Coeficiente:** cuánto sube o baja la probabilidad de ganar cuando la pregunta tiene esa característica.
- **AUC:** de 0.5 (moneda) a 1 (perfecto). Qué tan bien separa ganadores de perdedores.
- **Validación cruzada (5-fold):** se parte la data en 5; se entrena con 4 y se prueba con la que sobra, 5 veces. Así se mide con datos que el modelo nunca vio.
- **Calibración:** si dice 70%, que pase 70% de las veces.
- **Bradley-Terry:** el modelo estándar para "A contra B" (lo usa LMArena para su ranking).
