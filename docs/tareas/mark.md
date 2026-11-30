# Tarea de Mark

## AHORA (desde el 30/11): LEE PRIMERO `docs/19-plan-final.md`

Dashboard v2 sobre el de Nessim (secciones 5 y 6 de `docs/19`): que se entienda de dónde sale cada número, "See the math", tabla de 48 AUC, A vs B, y 3 versiones de diseño. **Espera a que el PR de `nessim/finalizar-app` esté en `main`**; mientras, prepara `R/verificar_dashboard.R`. Sin fechas: lo antes posible, idealmente hoy.
Lo de abajo es historial: ya está hecho, no lo repitas.

**Estado (30/11, rama `mark/dashboard-v2`):** las secciones 5 y 6 de `docs/19` están preparadas para revisión del grupo. Se quedan los 2 puntajes: el buscador (promedio de preguntas reales) y una calculadora 0/1 (perfil exacto). El diseño principal es el B (elegido por Mark, abierto a comentarios del grupo). Falta: revisar la sección compartida "Results" de `reporte/white_paper.Rmd` (la escribió Nessim, PR #79), su línea de uso de IA, limitaciones (grupo) y el pitch. Qué puede usar cada persona: `docs/20-dashboard-v2-equipo.md`.

## HOY miércoles 18/11: LEE PRIMERO `docs/18-tareas-miercoles-18-nov.md`

Regresión grande (Bradley-Terry, `R/07`) con 5-fold en 0/1 y 0.5, AUC por voto A contra B, y si es comparable con las 48. Archivo `R/20_regresion_grande_cv.R`. El stepwise no se usa hoy.
Siempre se muestran las 4 filas de la escalera juntas y se dice de dónde viene el aumento. No cambies nombres ni argumentos de funciones que otros cargan con `source()`.


## HOY lunes 16/11: LEE PRIMERO `docs/17-tareas-demo-16-nov.md`

(1) Confirmar que las funciones de `R/15_roc_por_fold.R` corren en sesión limpia y avisar a Nessim; (2) verificar de forma independiente la tabla 48 x 7 de Nessim cuando la suba; (3) si queda tiempo, empezar `R/18_stepwise.R` (no bloquea la demo).
No cambies los nombres ni los argumentos de las funciones que otros cargan con `source()`. Si tu tarea espera a otra persona, mira "Depende de" en `docs/17`.


## App Shiny, adelantada (11/11, rama `mark/app-diseno`): LEER ANTES DE TOCAR `app/app.R`

La fase de la app es del 18/11 al 30/11 (`docs/07`), pero Mark la adelantó sobre el esqueleto de Marco. Estado:

- **Hecho:** 6 botones "Quick examples" (rellenan casillas y presupuesto) y un gráfico de barras del top 3 (color según si el modelo razona), en `app/app.R`. Los 6 ejemplos dan los mismos modelos y probabilidades que `R/resultados/top3_por_precio.csv`.
- **Decidido:** NO se guardan los ajustes. Reajustar las 48 regresiones al abrir tarda unos 4 segundos, y el objeto completo pesa 51 MB (más del límite de `docs/08`). Si algún día se publica la app, se vuelve a decidir.
- **No se sube ninguna app a un servidor** (decisión de Mark, 11/11). La app se abre en local con `shiny::runApp("app")`.
- **Sin issue oficial todavía:** el PR va en borrador y sin `Closes #N` a propósito, para que no entre por fusión automática y lo revise el grupo (el archivo es de Marco).
- **Pendiente (sin hacer):** gráfico de precio contra probabilidad, explicaciones más simples en inglés, y lo que decida el grupo el 18/11. No hay números nuevos en la app: todo sale de `top3()` de `R/02`.

---

## Fase 2b (desde el 9/11): LO QUE TOCA AHORA

Lee primero `docs/14-fase-2b.md` (decisiones y orden).

**Tarea B (puede empezar ya, en paralelo con Nessim):** `R/11_auc_proc.R`. Con `glm(..., family = binomial)`, votos decisivos y la misma fórmula de 11 predictores (no necesitas esperar a Nessim):
1. **AUC por modelo:** el AUC de cada regresión con sus propias filas (48 filas).
2. **AUC por voto:** P(gana A) = `plogis(score_A - score_B)` contra si A ganó.
3. Los 2 en **3 escenarios**: todos los datos (abril a julio), train/test (abril a junio / julio) y 5-fold CV por sesión (AUC de cada fold + promedio). Con la línea base (ranking general) en los 3.
4. Todo con `pROC::roc()` y `pROC::auc()`.
5. Salida en `R/resultados/auc/` (`por_modelo.csv`, `por_voto.csv`, `folds.csv`) y 1 curva ROC de julio (48 regresiones vs línea base). Actualizar `docs/05`.

**Hoy en clase:** explica tu parte (issue #22).

**Estado (11/11):** la tarea B (PR #39) y el issue #45, `R/15_roc_por_fold.R` (PR #51), están HECHOS y en `main`. Los 3 escenarios de arriba quedaron en 2 (todos los datos y 5-fold CV): ver `docs/05` y `docs/14`.

## Fase 2 (HECHA). No la repitas

**Fase 2. Rama:** `mark/evaluacion-48`. Lee antes `docs/12-decisiones-2-11.md`. **Esta es la tarea que más falta: hoy nadie ha evaluado las 48 regresiones en R.**

### Parte A, para el lunes 9/11: evaluar las 48 en julio

En `R/03_evaluacion.R`:

1. Cargar las funciones de Jaime sin correr su script: `options(correr_02 = FALSE); source("R/02_regresiones_por_modelo.R")`.
2. `ajustar_modelos()` **solo con train**, con `politica_empates = "medio_punto"` y también con `"excluir"` (sensibilidad).
3. Para cada voto decisivo de julio: probabilidad de model_a y de model_b con las características de esa pregunta (`probabilidad()`). Predice que gana el de mayor probabilidad.
4. Medir sobre los mismos 20,416 votos que la línea base:
   - **Aciertos** (% y IC 95%).
   - **Log-loss** de P(gana model_a) = `plogis(qlogis(p_a) - qlogis(p_b))`. Para la línea base, lo mismo con el % de victorias. Más bajo es mejor.
5. Agregar las filas a `R/resultados/evaluacion.csv` (columnas nuevas: `logloss`) y los números a `docs/05`.

Referencia para saber si está bien (`R/08_chequeo_decisiones.R`): medio punto 65.16% y log-loss 0.6321, línea base 64.51% y 0.6378. Excluir: 65.15% y 0.6298. Si tu número no cuadra con esos, explica por qué en el PR.

### Parte B, para el lunes 16/11

1. **Ridge:** elegir λ con validación cruzada **dentro de train** (por ejemplo 5 grupos por sesión, valores 0, 10, 30, 100, 300, el que dé menor log-loss). Con ese λ, evaluar una sola vez en julio.
2. **Partición aleatoria por sesión** (decisión 4): 80/20 con 5 semillas, con los 48 modelos. Aciertos y log-loss, sin ridge y con el λ elegido.
3. Dejar una función `evaluar(ajustes_o_predicciones, test)` que Nessim pueda usar para la regresión combinada, así todo se mide igual.

### No hagas

- No uses julio para elegir nada.
- No partas una sesión entre train y test.

## Todos: primer update individual (lunes 9/11)

2 o 3 slides sobre **tu** tarea: qué hiciste, qué salió (con un número o un gráfico), qué sigue, y cómo ayuda al objetivo del grupo. Vale el 20% de la nota y se presenta en persona, así que tienes que poder explicar cada número sin leer.

---

## Fase 1 (YA HECHA el 28/10). No la repitas: es solo historia

**Para cuándo:** lunes 16/11. **Rama:** `mark/evaluacion`. Usa la base larga de Nessim (`data/derivados/base_regresiones_2026-10-28_v2.csv.gz`, ver `docs/10`) y la función `ajustar_modelos()` de Jaime.

### Qué hay que hacer

Un script `R/03_evaluacion.R` que:

1. **Parta los datos:** train = votos antes del 1/7/2025, test = votos de julio. Fuera del test quedan los votos con algún modelo que no aparece en train (por ejemplo grok-4, kimi-k2, mistral-small-2506 y grok-3-mini-high, que solo aparecen en julio).
2. **Arme la línea base (ranking general):** el % de victorias de cada modelo en train, en todos los tipos de pregunta juntos. Para cada voto de test, predice que gana el modelo con mayor % general.
3. **Evalúe nuestro método:** con `ajustar_modelos(train)`, para cada voto de test calcula la probabilidad de ganar de model_a y de model_b con las características de esa pregunta, y predice que gana el de mayor probabilidad.
4. **Compare:** % de aciertos de la línea base contra el de nuestro método, solo en votos con ganador. Guarda la tabla en `R/resultados/evaluacion.csv` y agrega los números a `docs/05-resultados.md`.

Referencia: con las 10 cajas (ya descartadas), la línea base dio 64.5% y las cajas 64.7%.

### Segunda parte (después de lo anterior)

La regresión combinada (Bradley-Terry con covariables, ver `docs/04-metodo.md`) como comparación, con `glm` sin intercepto o con el paquete `BradleyTerry2`. Se evalúa igual, sobre julio.

### No hagas

- No uses julio para entrenar nada.
- No partas una sesión (`evaluation_session_id`) entre train y test.
