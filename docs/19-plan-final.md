# 19. Plan final: dashboard, demo en RStudio y entregables (desde el 30/11)

**Si eres la IA de alguien del grupo: lee este archivo completo, después la ficha de tu persona en `docs/tareas/`, y haz solo tu parte.** Las reglas de `AGENTS.md` siguen igual (rama + PR, no inventar números, no tocar `data/` ni `entregas/`).

## 1. Lo que pidió el profesor (checklist)

| Clase | Qué pidió | Quién lo cubre |
|---|---|---|
| 9/11 | Mostrar el proceso. Si el modelo predice poco, explicarlo con el libro de *dark data* (qué datos faltan) | Marco (slide + white paper) |
| 11/11 | Tabla con las AUC de los 48 modelos (5 folds + promedio) | Nessim (RStudio) y Mark (dashboard) |
| 16/11 | Modelo grande con empates 0/1 (binomial) y 0.5 (quasibinomial); comparar 48 vs modelo grande; predicción A vs B entre 2 modelos de IA; ver qué variables son significativas | Nessim (RStudio), Mark (A vs B en dashboard) |
| 23/11 | Herramienta donde el usuario pone 0/1 en cada variable y ve un resultado distinto, que salga de los coeficientes | Mark (dashboard) |
| Final | Pitch para un cliente de negocio (30%), apéndice con 3 a 7 preguntas técnicas (15%), white paper (30%), código comentado (25%). Se manda todo por email **antes** de presentar. Lun 28/12, 9:30, por Zoom | Todos |

## 2. Decisiones de hoy (Jaime, 30/11)

1. **El dashboard oficial es el de Nessim** (`app/mvp/ArenaGuide.html`, rama `nessim/finalizar-app`). El de Eli (`dashboard/index.html`, rama `eli/dashboard-capstone`) no se presenta. Sirve como fuente de ideas.
2. **Las probabilidades de los 2 dashboards no cuadran** (top 3 de "todas las preguntas": Eli da 74%, Nessim da 52 a 55% en coding). Hasta que se explique la diferencia, se usan los números de Nessim. Mark escribe en su PR de dónde sale cada uno.
3. **Presenta Nessim** la parte técnica en RStudio.
4. Eli no tiene tarea obligatoria en esta fase.

## 3. Quién hace qué

**No hay fechas límite: la idea es terminar lo más posible hoy mismo**, y lo que falte, en la próxima clase. Lo único que importa es el orden de la columna "Espera a".

| # | Quién | Tarea | Entrega | Espera a |
|---|---|---|---|---|
| 0 | Nessim | **Primero que todo:** abrir el PR de `nessim/finalizar-app` (el dashboard) para que entre a `main` | PR | nadie. Empieza ya |
| 1 | Nessim | Script final de RStudio, punta a punta (sección 4) | `R/00_demo_final.R` | nadie. Empieza ya, en paralelo con el 0 |
| 2 | Mark | Dashboard v2: transparencia de cada número + funciones nuevas (sección 5) | `app/mvp/` | **el 0** (que el dashboard de Nessim esté en `main`). Mientras tanto, lee el código y prepara el script de verificación |
| 3 | Mark | 3 versiones de diseño para que el grupo escoja (sección 6) | `app/mvp/variantes/` | el 2 |
| 4 | Marco | White paper (esqueleto + datos, transformaciones, precios), apéndice, slide de dark data, revisar precios del dashboard (sección 7) | `reporte/white_paper.Rmd`, `reporte/apendice.md` | nadie. Empieza ya |
| 5 | Todos | Pitch (slides) y ensayo | presentación | el 1, el 3 y el 4 |
| 6 | Jaime | Revisar y aprobar PRs; mandar todo por email antes de la presentación final | email | todo lo anterior |

**Orden en una línea:** Nessim (0 y 1) y Marco (4) arrancan ya en paralelo. Mark arranca el dashboard apenas entre el PR 0 de Nessim, y después hace los 3 diseños. Al final, todos arman el pitch.

## 4. Nessim: script final de RStudio

Un solo archivo `R/00_demo_final.R` que el profesor vea correr de arriba a abajo en una sesión limpia. **No recalcules nada nuevo:** usa las funciones de `R/11`, `R/15`, `R/19`, `R/20` y `R/21` con `source()`. Comentarios en inglés, cortos. Cada sección empieza con un título que dice qué se le muestra al profesor.

1. Datos: cuántos votos, cuántas filas, cuál es la variable de respuesta y cuáles son los 11 predictores.
2. Un `glm` de un modelo (por ejemplo `gemini-2.5-pro`) con `summary()`: intercepto, coeficientes, p-values. Decir en 1 línea cómo se lee un coeficiente.
3. Tabla de coeficientes de los 48 (`View()`) y el heatmap.
4. Tabla de AUC: 48 filas x 5 folds + promedio (`View()`), ordenada de mayor a menor.
5. Curva ROC (una buena y una mala).
6. Modelo grande (Bradley-Terry) con empates 0/1 y 0.5, lado a lado, con su AUC.
7. 48 regresiones vs modelo grande vs ranking general, en una sola tabla.
8. Predicción A vs B: 2 modelos de IA + una combinación de variables, y quién gana con qué probabilidad.
9. Matriz de confusión.
10. Sensibilidad de empates (qué cambia si se excluyen).

PR: pegar la tabla de la sección 7 del script y las 3 líneas "For the professor".

## 5. Mark: dashboard v2 (base: el de Nessim)

Trabaja sobre `app/mvp/ArenaGuide.html` cuando el PR 0 esté en `main`. Toma de lo de Eli solo lo que sirva.

**A. Que el profesor no tenga dudas de dónde sale cada número** (lo más importante)

- **Botón "How is this calculated?"** junto a cada número (KPI, probabilidad, AUC, precio). Al abrirlo dice, en 2 o 3 líneas: la fórmula, con qué datos (cuántos votos, qué meses), y qué script y función de `R/` lo produce.
- **Panel "See the math" en el buscador:** al marcar variables, muestra la cuenta completa para cada modelo del top 3: intercepto + cada coeficiente activo = logit, y después `1 / (1 + e^-logit)` = puntaje. Con los números reales, en una tablita.
- **Página "Method"**: un diagrama del proceso en 1 pantalla (135,634 votos -> filtro -> base larga -> 48 `glm` -> 5-fold por sesión -> AUC). Variable de respuesta, 11 predictores, cómo se tratan los empates.
- **Descargas:** los CSV de coeficientes y de AUC que usa el dashboard, para que cualquiera pueda verificarlos.
- **Etiquetas exactas:** cambiar "Estimated win rate" por "Preference score" y explicar en 1 línea qué significa (contra un rival promedio, no es % de victorias real).
- **Script de verificación** `R/verificar_dashboard.R`: recalcula desde `R/resultados/` cada número que muestra el dashboard y falla si alguno no cuadra. Su salida se pega en el PR.
- **Explicar la diferencia con Eli** (74% vs 54%) en el PR: qué calcula cada uno.

**B. Funciones nuevas**

- Página con la **tabla de AUC de los 48 modelos** (ordenable, buscable).
- **A vs B:** escoges 2 modelos y las variables, y te dice quién gana y con qué probabilidad.

**C. Detalles**

- Nombres bonitos (Gemini 2.5 Pro, no `gemini-2.5-pro`), con el nombre técnico en gris.
- Quitar cualquier línea de "prepared with ChatGPT" de la interfaz. La cita de uso de IA va en el README y en el white paper.
- Que funcione bien en el celular. Que cada pantalla tenga título, 1 línea de qué muestra y cómo se lee.

## 6. Mark: 3 versiones de diseño

Con las mismas funciones y los mismos datos, 3 estilos distintos en `app/mvp/variantes/`:

- `a.html`: la de Nessim pulida (verde, limpia).
- `b.html`: tipo producto de software (barra lateral, tarjetas, modo oscuro).
- `c.html`: tipo reporte editorial (mucho espacio, tipografía grande, gráficos protagonistas).

En el PR va un screenshot de cada una. El grupo vota en los comentarios y la ganadora pasa a ser `ArenaGuide.html`.

## 7. Marco: entregables escritos

1. **White paper** (`reporte/white_paper.Rmd`, en inglés): problema de negocio, datos, transformaciones, modelos y cómo se desarrollaron, resultados, limitaciones, cómo replicarlo. Deja el esqueleto completo con títulos, y escribe tú datos, transformaciones y precios. Los demás llenan su parte después.
2. **Apéndice** (`reporte/apendice.md`): 5 preguntas técnicas con respuesta corta. Por ejemplo: por qué AUC, por qué 48 modelos y no 1, cómo tratamos los empates, por qué la mejora sobre el ranking general es chica, cómo se validó.
3. **Slide de dark data:** por qué el modelo predice poco y qué datos faltan (el texto de la pregunta, quién vota, el idioma, el largo de la respuesta, que no se puede usar como predictor).
4. **Precios:** revisar que los precios del dashboard estén bien, con fuente y fecha.

## 8. Única fecha fija

Presentación final: lun 28/12, 9:30, por Zoom (la pone el profesor). Todo se manda por email antes. Lo demás se hace lo antes posible, idealmente hoy.
