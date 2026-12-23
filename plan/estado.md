# Estado de las tareas (cada IA marca lo que termina)

> Formato al terminar: `- [x] tarea — hecho el DD/12 por Nombre: 1 línea de qué quedó`.
> Si algo bloquea, déjalo sin marcar y escribe la razón debajo.

## Aviso del 15/12 (Jaime): mira solo la sección "Entrega final" (abajo)

> Ahí está lo que le falta a cada uno, en orden. Las secciones de las clases 1 a 3 son historial.

## Aviso del 14/12 (noche): entrega final según Canvas

> El profe pidió: presentación tipo pitch con un apéndice de 3 a 7 preguntas **dentro** de la presentación, white paper y código bien comentado, todo por email antes del lun 28/12 a las 9:30 AM. Lo que falta de cada uno está en la sección "Entrega final" más abajo y en **`plan/entrega-final.md`**. Se trabaja la próxima clase.

## Avisos de Mark (07/12, tras el PR #85 y el #88) — lo que le toca a cada uno

> Lo de Mark de la clase 1 ya está en `main` y la app publicada trae los arreglos. Aquí solo va trabajo que falta hacer (no estudiar ni revisar). Cada IA: léelo antes de tomar tu primera tarea sin marcar.

- **Nessim:** (1) 2.2 del plan de clase 2: sección corta "2026 scenario" del white paper (método de `code/08_arena_scale_2026.R`). (2) Si el apéndice es tuyo (2.3), `reporte/apendice.md` ya existe de antes: actualízalo con los números de `code/output/`. Decidan con Marco quién lo hace (ver "Dudas para Jaime") para no hacerlo dos veces. (3) Cuando abras un PR, avisa a Mark: él aprueba los tuyos y tú los suyos.
- **Marco:** (1) Falta tu 2.3: sección "Where the 2026 data comes from" en `docs/guia-app.md` (5–8 líneas, en inglés: fuentes, fecha, qué es real y qué es supuesto). La guía ya tiene la sección "The 2026 · estimated switch", agrégala al lado. (2) Decide con Nessim quién escribe el apéndice (2.1 tuyo en el plan de clase 2 y 2.3 de Nessim). (3) Para tu slide de precio/ahorro y dark data (2.2): el pitch v1 ya tiene esos números en los slides 9–11 (ahorro 73% en 2025 y 61% en 2026 est., "What we cannot see"); parte de ahí y no repitas cuentas.
- **Eli:** el borrador v1 de `presentacion/guion.md` y `presentacion/ModelMatch_pitch.pptx` ya está en `main`. Falta tu trabajo de la clase 2: guion corto por persona (`presentacion/guion-nessim.md`, etc., 2.2) y pitch v2 con las capturas de `docs/screenshots/`. Si necesitas otra captura de la app, pídesela a Mark.
- **Mark:** hecho el 14/12 (PR #91, ya en `main` y publicado): los 8 errores de Marco corregidos y verificados (✅ en `plan/bugs.md`) y `data/2026/*.csv` conectado a `app/scenario2026.js` con el ancla oficial 1445. Números 2026 nuevos: ahorro −79% ($1,317 → $280 al mes, 100 personas) y win chance 68% → 62%. **Nessim:** el white paper debe decir ancla 1445, pendiente 0.377 y −79% (revisa tu PR #90). **Eli:** tu pitch final no trae cifras 2026 fijas; para la demo lee las de la app publicada. **App congelada: nadie cambia `app/` sin avisar a Mark.**
- **Todos:** si tocan `app/`, `code/` o `code/output/`, corran `source("code/09_check_app.R")` antes de abrir el PR: debe terminar en `ALL CHECKS PASSED`.

## Clase 1 — lun 7 dic
- [x] Nessim 1.1 — hecho el 07/12 por Nessim con Codex: el pipeline corrió en una sesión limpia de R (Rscript --vanilla) y reprodujo los CSV y los datos numéricos de la app.
- [x] Nessim 1.2 — hecho el 07/12 por Nessim con Codex: Métodos y Resultados actualizados con `code/output/` y HTML verificado en el [PR #82](https://github.com/jfridzon/Capstone/pull/82). Falta la revisión de Mark.
- [x] Mark 1.1 — hecho el 07/12 por Mark con Claude: probó Plan y Compare (compu, celular, todas las Company y modos), arregló los 5 errores de Nessim y 3 más de Plan (una Company sin plan rompía la pestaña) en el PR `mark/arreglos-clase-1`; detalle en `plan/bugs.md` (pasan a ✅ cuando Mark los vea en la web).
- [x] Mark 1.2 — hecho el 07/12 por Mark con Claude: `code/09_check_app.R` (el nombre 08 ya lo usa la escala 2026) compara `app/data.js` y `app/scenario2026.js` con `code/output/` en 51 chequeos, recalcula el ahorro de Plan (73% y 61%) y termina en `ALL CHECKS PASSED`; ya corre al final de `00_run_all.R`. Cubre también Mark 2.2.
- [x] Mark 1.3 — hecho el 07/12 por Mark con Claude: nuevas en `docs/screenshots/`: `desktop-model.jpg`, `desktop-match-2025.jpg`, `desktop-plan-routing-2025.jpg` y `-2026.jpg` (equipo de 100 personas). Las otras 11 ya coinciden con la app.
- [ ] Marco 1.1 — Apéndice técnico v1 (6 preguntas)
  - Sin marcar: en `plan/clase-1-lun-7-dic.md` la 1.1 de Marco es "configurar la IA" (hecho: Claude Opus 5.5) y el apéndice aparece como tarea 2.3 de Nessim en `plan/clase-2-mie-9-dic.md`. Ver "Dudas para Jaime".
- [x] Marco 1.2 — hecho el 07/12 por Marco con Claude: `data/2026/` con 34 modelos (puntaje LMArena oficial del 22/11, coding, precio oficial input/output) y 20 planes, cada fila con URL y fecha; README explica qué es real y qué no.
- [x] Marco (los 4) — hecho el 07/12 por Marco con Claude: probé Insights y el switch 2026 en compu y celular; 8 líneas en `plan/bugs.md` y secciones Insights y 2026 en `docs/guia-app.md`.
  - **Marco, con sus palabras:**
    - I pulled real 2026 scores for 34 models from LMArena and real prices from each company, because the project was using 2025 votes and guessed numbers.
    - I checked the ChatGPT, Claude, Google and Grok plans so the Plan tab recommends the right price tier, since old plans give wrong advice.
    - I tested the Insights tab and the 2026 switch on computer and phone and wrote down 8 issues for Mark to fix, since that data is my role.
- [ ] Eli 1.1 — Guion de la presentación v1 (`presentacion/guion.md`)
  - Borrador v1 listo (preparado por la IA de Mark para que Eli arranque): versiones A, B y C, quién habla en cada slide y de dónde sale cada número. Falta: Eli lo lee, lo cambia con sus palabras y elige la versión con el equipo.
- [x] Eli 1.2 — Esqueleto del pitch revisado (14/12, 12 slides con notas)
  - Pitch revisado con la estructura A del borrador. La elección del equipo se confirma en el ensayo.

- [x] Nessim — hecho el 07/12 con Codex: pruebas de Accuracy y Model en escritorio y emulación de teléfono, guía y hallazgos registrados.

## Feedback del profesor

- Pendiente de la demostración de Nessim.

## Clase 2 — mié 9 dic
- [ ] Nessim 2.1 — White paper completo y renderizado a HTML → **pasó a Nessim EF.1** (sección "Entrega final")
  - 14/12: qué falta exactamente, en `plan/entrega-final.md` (sección Nessim). Lo principal: ponerte al día con `main`, ancla 1445 / pendiente 0.377 / −79% y quitar "Anchor pending".
- [ ] Nessim 2.2 — Sección "How to replicate" apuntando a `code/` → **pasó a Nessim EF.1** (sección "Entrega final")
  - 14/12: ya existe y apunta a `code/00_run_all.R`; falta decir que son unos 2 minutos, que incluye el paso 10 y que termina en ALL CHECKS PASSED. Agrega también "How to adapt it" (ver `plan/entrega-final.md`).
- [x] Mark 2.1 — hecho el 14/12 por Mark con Claude: comentarios de `code/01`–`10` y `code/README.md` leídos (el README ya tenía el paso 10 y el ancla 1445). Se corrigieron dos comentarios: en `01_prepare_data.R` son 20 votos marcados, no 28, y en `08_arena_scale_2026.R` ahora se explica la fórmula del escenario 2026. Solo comentarios: ningún resultado cambió y `09_check_app.R` sigue en 54 de 54. Desde un clon limpio de `main`, `00_run_all.R` tarda 1.6 min y termina en ALL CHECKS PASSED.
- [x] Mark 2.2 — cubierta con los slides 4–5 del pitch final de Eli (confirmado por Jaime el 15/12).
- [x] Marco 2.1 — hecho el 14/12 por Marco con Claude: `reporte/apendice.md` final (8 preguntas del plan 2.3: qué predecimos, validación 5-fold + julio, 0.69 vs 0.97 y techo 0.70, 48 regresiones vs modelo grande, empates, dark data, escenario 2026 con ancla 1445, precios), cada número con su CSV de `code/output/`, y `reporte/apendice.pdf` (2 páginas). **Nessim:** ya no tienes que hacer el apéndice (tu 2.3); solo revísalo en tu 3.2.
- [x] Marco 2.2 — hecho el 14/12 por Marco con Claude: los slides 9 (ahorro 2025), 10 (2026) y 11 (dark data) del pitch v1 ya cubren la tarea; números revisados contra `code/output/` y `data/2026/` (ver Marco 3.1). No se hizo slide aparte para no repetir cuentas.
- [x] Marco 2.3 — hecho el 14/12 por Marco con Claude: sección "Where the 2026 data comes from" en `docs/guia-app.md` (fuentes, fechas, qué es real y qué es supuesto) y `data/2026/README.md` dice que ya está conectado (14/12, ancla 1445).
- [x] Eli 2.1 — Pitch revisado (14/12), con captura de Match 2025 y guiones por persona en `presentacion/`. Falta feedback del equipo.
- [ ] Todos 2.2 — Notas del orador de su parte (`presentacion/guion.md`) → **pasó a Todos EF.2** (sección "Entrega final")

## Clase 3 — lun 14 dic
- [ ] Todos 3.1 — Ensayo cronometrado (15–20 min) y lista de arreglos → **pasó a Eli EF.3** (sección "Entrega final")
- [ ] Todos 3.2 — Práctica de preguntas del profe con su IA → **pasó a Todos EF.2** (sección "Entrega final")
- [x] Eli 3.3 — PowerPoint y PDF de 12 slides preparados el 14/12 en `presentacion/` para revisión.
  - La slide 10 explica el escenario 2026. Para la demo, leer las cifras de la app publicada después de revisar el PR #91.
  - Pendiente: dos ensayos cronometrados con el equipo y el cruce final de Marco.
- [x] Marco 3.1 — hecho el 14/12 por Marco con Claude, **segunda vuelta sobre el pitch final de Eli (PR #93, pptx y PDF)**: todos los números coinciden con `code/output/` (embudo 135,634 → 77,843; AUC 0.689/0.684 y 0.966/0.956; 90.7%; julio 65.2%/64.5%; 75 de 100 en 30% de votos; 147×, $0.21 y $30.7; −73%, $657 → $177, 75% → 68%; 0.705 y 62%). El slide 10 ya no muestra puntajes ni el −79%, así que la nota anterior sobre Meta ya no aplica. Dos detalles menores para **Eli**:
  - `presentacion/guion.md` (líneas de orden de slides) todavía llama al slide 10 "Today's models with real scores (2026)"; el slide final se titula "Today's models (2026 estimate)" y no muestra puntajes.
  - Slide 11: el 62% sale de `app/data.js` (0.624, `code/07_export_app.R`), no de un CSV de `code/output/`. Está bien; si preguntan, decir "about 62%".
- [ ] Marco 3.4 — Paquete `entrega-final/` + borrador del email para Jaime → **pasó a Marco EF.4** (sección "Entrega final")
  - Sin marcar: falta que entren el pitch final con apéndice (Eli EF.1) y el white paper/apéndice finales (Nessim 3.5). El borrador del email no va al repo (es público). Qué lleva el paquete: `plan/entrega-final.md`.
- [ ] Nessim 3.5 — White paper final (HTML + PDF) → **pasó a Nessim EF.1** (sección "Entrega final")
  - Lista de pendientes del white paper: `plan/entrega-final.md` (sección Nessim).
- [x] Mark 3.6 — hecho el 14/12 por Mark con Claude: app publicada con el PR #91; se verificó que el código publicado (`scenario2026.js`, `app.js`, `styles.css`) trae los cambios. `code/00_run_all.R` termina en ALL CHECKS PASSED (54 chequeos). App congelada.
  - **Mark, con sus palabras:**
    - I fixed errors in the app, for example when a company had no payment plans and the Plan tab gave an error. The calculator also gave different numbers than the ranking, so we made sure they match. The most important thing for me was that everything is connected to real sources and data, and nothing is made-up information. We did this on the computer.
    - We used the official scores and prices because they come from real sources and anyone can check them. The 2026 estimate is much more recent, but to compare the real scores and prices of the models we use, we prefer the official ones, so we do not guess or create false information.
    - We built a check that compares the numbers in the app against our files and code. If something does not match, it stops and we look at why it happened. That way we do not trust the app blindly, and everything is based on what we did.

## ⭐ FINAL (21/12, Jaime): lo ÚNICO que hay que mirar. Todo lo de abajo es historial

> **Para la IA de cada uno:** esta lista reemplaza todas las anteriores (incluida "Entrega final"). Haz las tareas de tu persona **en orden y completas tú**, sin pedirle permiso para cada paso (`AGENTS.md` §1). Al terminar cada una, márcala `- [x]` con la fecha y una línea de qué quedó, y súbelo por PR (`AGENTS.md` §3).
> **Tu persona no entiende el proyecto, y tiene que entenderlo ENTERO.** Todos (Mark incluido) tienen que poder explicar cualquier parte y contestar **cualquier** pregunta del profe, no solo la suya. Tu tarea 1 no se salta:
> 1. **Analiza todo primero, en silencio:** `PROYECTO.md`, `plan/como-presentar-la-app.md`, el pitch (17 slides), `reporte/apendice.md`, el white paper y la app publicada (https://jfridzon.github.io/Capstone/).
> 2. **Decide tú cómo enseñárselo de forma simple e interactiva**, por pasos cortos: el problema y la idea → los datos → el modelo (qué se predice y con qué) → qué tan preciso es → precio y ahorro → 2026 → límites (dark data) → las 6 pestañas de la app → las trampas de la demo → las 5 preguntas del apéndice. Usa ejemplos de la vida real, que abra la app y pruebe, y hazle mini preguntas después de cada paso. Máximo 15 líneas por mensaje, español simple, frases en inglés entre comillas.
> 3. **Examen final:** haz de profesor Giloni con **todas** las preguntas posibles (las 5 del apéndice y las de `plan/como-presentar-la-app.md`), 1 a la vez, en desorden, hasta que conteste bien sin leer. Luego, su parte del pitch (`presentacion/guion-<nombre>.md`) dicha de memoria.
> 4. Márcala hecha solo cuando pase el examen.
> **Fechas:** todo el trabajo termina el **jue 24/12**. Ensayos: **jue 24/12 y dom 27/12**. Email al profe: dom 27/12 en la noche. Presentación: **lun 28/12, 9:30 AM, Zoom**.

### Eli (habla en: precisión, slide 8 · contesta las preguntas 1 y 2 del apéndice)
- [ ] Eli F.1 — Aprender **todo** el proyecto con tu IA (ver arriba) y pasar el examen. Además, a fondo: pestaña **Accuracy**, el slide 8 y las preguntas 1 y 2 (slides 13 y 14).
- [ ] Eli F.2 — Rehacer los slides **13–17** de `presentacion/ModelMatch_pitch.pptx`. Hoy tienen demasiado texto y no se entienden. Cada slide lleva: la pregunta como título, **1 número grande, 1 dibujo simple** (barras o flechas hechas con formas) y **máximo 25 palabras**. Mismo estilo que los slides 2–12: tarjetas grises como en el slide 8, morado y verde del tema, y el pie "ModelMatch · IDS 3000…" (quita el fondo propio y `showMasterSp=0` de esos slides). Mismos números de hoy; no agregues ninguno.
  - 13 Validación: línea de tiempo Abr–Jun "Train" → Jul "Test: 20,416 votes it never saw". Número: **65.2%** (ranking 64.5%).
  - 14 0.69 vs 0.97: 2 tarjetas, "One vote 0.689" (escala de 0.5 a 1 con el techo en 0.704) y "One task 0.966" (90.7% de pares en orden).
  - 15 48 vs 1 modelo: 2 barras casi iguales, **0.689 vs 0.691**. Texto: "Same accuracy, easier to explain."
  - 16 Empates: 106,630 → 77,843 votos con ganador; **0.6894 → 0.6895** si el empate vale medio punto. Texto: "No change."
  - 17 2026: 3 tarjetas con flechas (modelos 2025 → escala de hoy, ancla 1445 → 34 modelos actuales). Número: **−79% est.** ($1,317 → $280). Línea: "Estimate only. Never in the accuracy tests." Deja la línea de uso de IA.
- [ ] Eli F.3 — Slide 10: quita la tabla de 2 columnas (Leaderboard/Score, Question traits/2025 fit…). Pon 3 bullets: "Uses today's official leaderboard scores" / "Borrows task strengths from similar 2025 models" / "Not used in our accuracy tests".
- [ ] Eli F.4 — Regenerar el PDF, revisar cada slide como imagen (nada cortado ni encima del pie) y actualizar los títulos en `presentacion/guion.md`. PR → lo aprueba Mark o Nessim. **Para el mié 23/12.**
- [ ] Eli F.5 — Coordinar los 2 ensayos cronometrados (jue 24 y dom 27) con los 5, con la demo de Nessim en vivo. Anota aquí el tiempo de cada ensayo y qué hay que arreglar.

### Nessim (habla en: demo en vivo, slides 4–5 · contesta la pregunta 4)
- [ ] Nessim F.1 — Aprender **todo** el proyecto con tu IA (ver arriba) y pasar el examen. Además, a fondo: pestañas **Match** y **Compare**, la pregunta 4 (slide 16) y ensayar la demo **clic por clic** (`plan/como-presentar-la-app.md` §5 y `presentacion/guion-nessim.md`).
- [x] Nessim F.2 — hecho el 21/12 por Nessim con Codex: white paper oficial revisado según la lista de Jaime; resumen ejecutivo de una página, variable respuesta y 11 predictores, transformaciones, justificación de los modelos y cálculos inline preservados. Es el 30% de la nota. El orden que pidió el profe: problema de negocio → datos → transformaciones → modelos y cómo se desarrollaron → resultados → límites → cómo replicar → cómo adaptar.
  - Resumen ejecutivo de **1 página** que un gerente entienda en 1 minuto, con el ahorro de −73%.
  - Desde el principio y explícito: "Response variable: won the vote (1) or lost (0)" y los **11 predictores por nombre**.
  - Tabla de transformaciones: 135,634 → 108,315 → 106,630 → 77,863 → 77,843, con el porqué de cada paso.
  - El modelo contado en pasos: por qué 1 logística por modelo, por qué folds por sesión, por qué comparar contra el ranking general, por qué el modelo grande es solo un chequeo y por qué el largo de la respuesta no es predictor.
  - Cada sección abre con 1 frase simple que dice qué muestra. Quita lo repetido.
  - Mismos números: no toques `code/` ni los CSV y deja los cálculos inline del Rmd. No toques "Use of AI tools" salvo tu línea.
- [x] Nessim F.3 — hecho el 21/12 por Nessim con Codex: HTML y PDF regenerados y revisados visualmente; página del ancla y tabla de precios corregidas. Pendiente aprobación de Mark.

### Mark (habla en: datos y modelo, slides 6–7 · contesta la pregunta 3) — hoy también cubre a Marco
- [ ] Mark F.1 — Aprender **todo** el proyecto con tu IA (ver arriba) y pasar el examen. Además, a fondo: pestaña **Model** (calculadora 0/1), slides 6–7 y la pregunta 3 (slide 15).
- [x] Mark F.2 — hecho el 23/12 por Mark con Claude: aprobó y mezcló los PR #112, #114 (white paper de Nessim), #115 y #116 (slides de Eli).
- [x] Mark F.3 — hecho el 23/12 por Mark con Claude: cruce final de los 17 slides (texto y notas), `reporte/apendice.md` y el white paper HTML contra `code/output/`, `app/data.js` y `data/2026/`. Todo cuadra; lo que no estaba en un CSV tiene explicación: 155,686 = 2 × 77,843 (filas por modelo), 48,563 / 49,785 / 21,532 / 15,754 salen de `data/lmarena_votes.csv` (suman 135,634), $1,317 → $280 sale de la pestaña Plan 2026 (ahorro 0.787, chequeo 54/54) y el "62%" de respuesta más larga (slide 11) da 62.4% al recalcularlo desde los votos con ganador y largos distintos (muestra cercana a la de modelado); `reporte/slide_dark_data.md` dice 61.8%; los dos son "about 62%". Sin errores que avisar al dueño.
  - Hallazgo corregido: el slide 10 seguía con las formas fuera de la diapositiva (hecho para 13.33 × 7.5 in en un lienzo de 10 × 5.625 in), cortado en el pptx y el PDF; Mark lo escaló a 0.75 igual que Eli con los 13–17 (mismo texto y notas, solo posición y tamaño).
- [x] Mark F.4 — hecho el 23/12 por Mark con Claude: `entrega-final/` con `ModelMatch_pitch.pptx` y `.pdf`, `ModelMatch_white_paper.html` y `.pdf`, `ModelMatch_appendix.pdf` (el apéndice en PDF, 2 páginas; nombre en inglés como los demás), `ModelMatch_code.zip` (`code/` completa con `output/`, 33 archivos) y `README.md` actualizado con "How to run the code" (el zip necesita el repo para `data/` y `app/`). Total 3.3 MB; datos solo con el link al repo (decisión C).
- [x] Mark F.5 — hecho el 23/12 por Mark con Claude: clon limpio de `main` (0a67fa1) → `Rscript --vanilla code/00_run_all.R` en 2.2 min, **54 de 54 PASS, ALL CHECKS PASSED**. Los CSV regenerados salen iguales salvo ruido de decimales (diferencia relativa menor a 3e-10), con una excepción ya anotada en "Dudas para Jaime": pares bien ordenados por tarea 58,244 (0.90718) en vez de 58,248 (0.90716); el 90.7% no cambia. Se abrió cada archivo de `entrega-final/`: pptx 17 slides, PDFs de 17, 14 y 2 páginas, zip sin errores, HTML sin recursos externos (abre sin internet).
- [x] Mark EF.3 — hecho el 16/12: aprobó el white paper (PR #105).

### Marco (no está hoy · habla en: precio y ahorro, slides 9 y 11 · contesta la pregunta 5)
- [ ] Marco F.1 — Cuando vuelva: aprender **todo** el proyecto con su IA (ver arriba) y pasar el examen. Además, a fondo: pestañas **Plan**, **Route by task**, **Insights** y el switch 2026, slides 9 y 11 y la pregunta 5 (slide 17). Su EF.3 y EF.4 pasaron a Mark (F.3 y F.4).

### Jaime (habla en: apertura y cierre, slides 1–3 y 12)
- [ ] Jaime F.1 — Preguntarle al profe: duración, correo, hora límite, si acepta link para los datos y si puede mostrar la vista 2026 (`plan/entrega-final.md` §5). Anotar las respuestas en "Feedback del profesor".
- [ ] Jaime F.2 — Aprender **todo** el proyecto con su IA (ver arriba), pasar el examen y practicar su parte y "¿para qué sirve esto?".
- [ ] Jaime F.3 — Mandar el email final el dom 27/12 en la noche con lo de `entrega-final/`.

## (Historial) Entrega final: lo que falta, por persona y en orden (actualizado el 15/12 por Jaime)

> **Historial: ahora manda la sección ⭐ FINAL de arriba.** Detalle de cada tarea: `plan/entrega-final.md` §4. Quién espera a quién: §0 de ese mismo archivo. Cómo explicar la app: `plan/como-presentar-la-app.md`.
> Las tareas viejas sin marcar de las clases 2 y 3 (Nessim 2.1, 2.2 y 3.5; Marco 3.4; Todos 2.2, 3.1 y 3.2) ya están dentro de estas.

### Nessim
- [x] Nessim EF.1 — hecho el 16/12 por Nessim con Codex: white paper final en Rmd, HTML autocontenido y PDF. Incluye el ahorro de 2025 y el escenario estimado de 2026, reproducción y adaptación del análisis. Pasaron los 54 chequeos de la app. Revisión de Mark en el PR #105.
- [ ] Nessim EF.2 — Aprender la app con su IA y ensayar la demo clic por clic (`plan/como-presentar-la-app.md` §5). Responde Match, Compare y la pregunta 4 del apéndice.
- [x] Nessim EF.3 — hecho el 16/12 por Nessim con Codex: revisadas las cinco preguntas del PR #103, el PDF y sus cifras contra los CSV de `code/output/` y Plan 2026.
  - Para Marco y Eli, pregunta 2: presentar 0.704 como el AUC obtenido al simular votos a partir de nuestras probabilidades. Es una referencia bajo ese supuesto. Sugerencia: "When we simulated votes using our fitted probabilities, the AUC was 0.704." Aplicar el mismo texto en el apéndice y el slide 14.

### Marco
- [x] Marco EF.1 — hecho el 16/12 por Marco con Claude: `reporte/apendice.md` y `reporte/apendice.pdf` con las 5 preguntas de `plan/entrega-final.md` §3, en formato de slide (título = pregunta, 1 número grande, 2–3 bullets, fuente). Es el mismo texto para los slides 13–17 de **Eli**: copiarlo tal cual. Números iguales a la versión de 8 preguntas (verificados contra `code/output/`).
- [ ] Marco EF.2 — Aprender la app con su IA. Responde Plan, Route by task, Insights, el switch 2026 y la pregunta 5 del apéndice.
- [ ] Marco EF.3 — Cruce final de números en pitch con apéndice, apéndice y white paper. Espera a Eli EF.1 y Nessim EF.1.
  - Avance 16/12 (Marco con Claude): **white paper final del PR #105 cruzado**: HTML y PDF (10 páginas) contra `code/output/` y `data/2026/`. Todos los números cuadran (embudo 135,634 → 77,863 → 77,843; AUC 0.6894/0.6843 y 0.966/0.956; 0.907 de pares; techo 0.704; 0.539 → 0.638; 0.705; 35 de 48 con precio; ancla 1445 y pendiente 0.377; errores 13 y 15; −73% $657 → $177, 75% → 68%; −79% $1,317 → $280, 68% → 62%; 54 chequeos).
  - Para **Nessim** (solo forma, no números): en el **PDF**, página 8, el párrafo "The anchor" sale cortado en 3 renglones raros ("dated / November 22, / 2026."); en el HTML se ve bien. Y en la tabla de precios de la página 7–8 el nombre sale partido ("gem- / ini-2.5-pro"). Re-renderizar el PDF lo arregla.
  - Falta: los slides 13–17 del pitch (Eli EF.1). Cuando entren, se cruza el pitch y se marca esta tarea.
  - **Actualización 21/12 (Mark y Claude):** Eli EF.1 y Nessim EF.1 (con la prueba de julio del PR #109) ya están en `main`, así que ya se puede cruzar el pitch de 17 slides. Antes de cruzar, dos arreglos de forma que siguen sin hacerse: (1) la sugerencia de Nessim sobre 0.704 (ver Nessim EF.3) todavía no está: `reporte/apendice.md`, `apendice.pdf` y el slide 14 siguen diciendo "Even exact win chances only reach about 0.70" (Marco el apéndice y su PDF, Eli el slide 14 y el PDF del pitch). (2) El PDF del white paper sigue con el nombre partido "gem- / ini-2.5-pro" en la tabla de precios y con "dated / November 22, / 2026." cortado en "The anchor" (Nessim re-renderiza el PDF).
- [ ] Marco EF.4 — Carpeta `entrega-final/` y borrador del email para Jaime (el borrador no va al repo). Espera a Marco EF.3.
  - Avance 16/12 (Marco con Claude): `entrega-final/README.md` listo (qué es cada archivo, link a la app y al repo, nota de los datos). Faltan los archivos finales: pitch con apéndice, white paper HTML+PDF y `ModelMatch_code.zip` (se arma al final para que tenga los últimos comentarios de Mark).

### Eli
- [x] Eli EF.1 — hecho el 16/12 por Eli con ChatGPT: slides 13–17 en el pitch y PDF, con preguntas, fuentes y responsables en el guion.
- [ ] Eli EF.2 — Aprender la app con su IA. Responde Accuracy y las preguntas 1 y 2 del apéndice.
- [ ] Eli EF.3 — Organizar 2 ensayos cronometrados con los 5, con la demo de Nessim en vivo. Espera a Eli EF.1.

### Mark
- [x] Mark EF.1 — hecho el 16/12 por Mark con Claude: el PR #100 ("la app abre en 2025 · measured") ya está en `main` (lo aprobó Nessim). Se verificó en la app publicada que abre en 2025 · measured y que `09_check_app.R` sigue en 54 de 54. App congelada.
- [ ] Mark EF.2 — Aprender la app con su IA. Responde Model (calculadora 0/1) y la pregunta 3 del apéndice.
- [x] Mark EF.3 — hecho el 21/12 por Mark con Claude: Mark aprobó el PR #105 (white paper final) el 16/12 y se revisó Resultados con el HTML y el PDF de `main` (incluye la prueba de julio del PR #109) contra los CSV de `code/output/`. Cuadran: AUC por voto 0.6894 / 0.6843, por tarea 0.966 / 0.956, techo 0.704, largo de respuesta 0.705, promedio 48×7 0.638 (solo pregunta 0.539), julio 65.2% / 64.5%, −73% ($657 → $177) y −79% ($1,317 → $280). Un detalle de reproducción: ver "Dudas para Jaime".
- [ ] Mark EF.4 — Clon limpio: `Rscript code/00_run_all.R` debe terminar en ALL CHECKS PASSED, y revisar `entrega-final/`. Espera a Marco EF.4.
  - Avance 21/12 (Mark con Claude): clon limpio de `main` (commit 3f50c43): `Rscript code/00_run_all.R` terminó en **54 de 54, ALL CHECKS PASSED**, en 2.5 minutos. Falta lo segundo: revisar `entrega-final/` cuando Marco meta los archivos (hoy solo tiene el README).

### Jaime
- [x] Jaime EF.1 — hecho el 15/12 por Jaime con Claude: decisiones A, B y C confirmadas, dueño de cada pregunta del apéndice, ahorro por tarea en el resumen del white paper, Mark 2.2 cubierta, guía para explicar la app y este orden de tareas.
- [ ] Jaime EF.2 — Hacer las 3 preguntas al profe (`plan/entrega-final.md` §5) y anotar sus respuestas en "Feedback del profesor".
- [ ] Jaime EF.3 — Revisión final y mandar el email antes del lun 28/12, 9:30 AM. Espera a Mark EF.4.

### Todos (cada uno marca su nombre)
- [ ] Todos EF.1 — 15 min con su IA: *"explícame la app"* y *"ponme a practicar"*. Cada uno se sabe su pestaña y puede hacer la demo si a Nessim se le cae la conexión. Hecho: Jaime ☐ · Nessim ☐ · Mark ☐ · Marco ☐ · Eli ☐
- [ ] Todos EF.2 — Practicar con su IA la pregunta del apéndice que le toca y decir su parte del pitch sin leer. Hecho: Jaime ☐ · Nessim ☐ · Mark ☐ · Marco ☐ · Eli ☐
- [ ] Todos EF.3 — Confirmar su línea de uso de IA en el white paper y el pitch. Hecho: Jaime ☐ · Nessim ☐ · Mark ☐ · Marco ☑ · Eli ☐ (Marco, 16/12: su línea en `reporte/white_paper.Rmd` actualizada; el pitch dice Claude y ChatGPT, bien.)

## Dudas para Jaime (no bloquean; seguir trabajando)

- (Marco, 16/12) Decisión C, los datos de 33 MB: propongo **no adjuntarlos** y mandar solo el link al repo (ya está en `entrega-final/README.md`, con la fuente en `data/README.md`). Así el email pesa poco y el código corre igual desde un clon. Si el profe pide adjunto (tu pregunta 2), se agrega un zip.
- ✅ (Mark y Claude, 14/12) Resuelto el 15/12 por Jaime: sí a A, B y C (ver `plan/entrega-final.md` §3). ¿Aprueban las decisiones A, B y C de `plan/entrega-final.md`? A: apéndice de 5 preguntas, una por slide, dentro del pitch. B: `apendice.md` con esas mismas 5. C: código en zip más link del repo, porque los datos pesan 33 MB.
- ✅ (Mark y Claude, 14/12) Pasó a la tarea Jaime EF.2. Preguntas para el profe: duración y tiempo de preguntas, correo y hora límite de entrega, y si se puede mostrar la vista 2026 siempre marcada como estimación.
- ✅ (Marco, 07/12) ¿El apéndice lo hace Nessim (2.3) o Marco? Resuelto el 14/12: lo terminó Marco (ver Marco 2.1); Nessim lo revisa.
- ✅ (Marco, 07/12) El ancla del escenario 2026 (1457.8 de pydantic.dev vs 1445 del board oficial de arena.ai): decidido el 14/12 por Mark, se usa **1445** (board oficial, 22/11).
- ✅ (Jaime con Claude, 16/12) Resuelto: la causa era que GitHub bloquea `pull_request_target` por defecto en repos públicos (lo dice el error del run #75). Se cambió el bot a `pull_request` en `jaime/arregla-bot-recordatorio`; no hace falta tocar la configuración de Actions. (Mark y Claude, 16/12) **Jaime:** el bot "Recordatorio de aprobación" (`.github/workflows/auto-merge.yml`) sale con ❌ en cada PR: GitHub lo marca `startup_failure` ("workflow file issue") en las 18 veces que corrió desde el 7/12, y nunca llega a publicar su comentario. El archivo es YAML válido y los otros workflows (`pages.yml`, `check-shiny-app.yml`) funcionan; desde esta sesión no se puede ver la configuración de Actions. Revisa en GitHub → Settings → Actions → General (acciones permitidas y permisos del workflow). No bloquea nada: los PR se aprueban igual por CODEOWNERS.
- (Mark y Claude, 21/12) **Jaime / Marco:** al correr `00_run_all.R` desde un clon limpio, `code/output/03_C_per_task.csv` da **58,244** pares de modelos bien ordenados dentro de una tarea (0.90718), no **58,248** (0.90716) como está publicado en el white paper y en la pestaña Accuracy de la app. Los dos se redondean a 0.907 (90.7%) y los 54 chequeos pasan, pero quien replique verá 58,244. La causa no está confirmada (probablemente cómo `pair_acc` en `code/03_validate.R` compara decimales). Opciones: (a) dejarlo y decir "about 58,000 pairs" donde se cite el conteo, o (b) corregir el código y regenerar `code/output/`, la app y el white paper (toca la app congelada). No bloquea; decide Jaime.
- `plan/clase-1` pide `code/08_check_app.R`, pero `08` ya existe; se usó `09_check_app.R` (y el plan de clase 2 ya lo llamaba así).
- Al probar Plan: los precios de los planes 2026 ya son reales (`data/2026/plans_2026.csv`). Los mensajes por día de cada plan son **supuestos** nuestros, porque las empresas ya no publican el número; la app lo dice. Tres planes gratis (Gemini Free, DeepSeek app, Meta AI) se arrastran de la estimación anterior y no están en el archivo de Marco.
