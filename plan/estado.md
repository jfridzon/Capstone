# Estado de las tareas (cada IA marca lo que termina)

> Formato al terminar: `- [x] tarea — hecho el DD/12 por Nombre: 1 línea de qué quedó`.
> Si algo bloquea, déjalo sin marcar y escribe la razón debajo.

## Avisos de Mark (07/12, tras el PR #85 y el #88) — lo que le toca a cada uno

> Lo de Mark de la clase 1 ya está en `main` y la app publicada trae los arreglos. Aquí solo va trabajo que falta hacer (no estudiar ni revisar). Cada IA: léelo antes de tomar tu primera tarea sin marcar.

- **Nessim:** (1) 2.2 del plan de clase 2: sección corta "2026 scenario" del white paper (método de `code/08_arena_scale_2026.R`). (2) Si el apéndice es tuyo (2.3), `reporte/apendice.md` ya existe de antes: actualízalo con los números de `code/output/`. Decidan con Marco quién lo hace (ver "Dudas para Jaime") para no hacerlo dos veces. (3) Cuando abras un PR, avisa a Mark: él aprueba los tuyos y tú los suyos.
- **Marco:** (1) Falta tu 2.3: sección "Where the 2026 data comes from" en `docs/guia-app.md` (5–8 líneas, en inglés: fuentes, fecha, qué es real y qué es supuesto). La guía ya tiene la sección "The 2026 · estimated switch", agrégala al lado. (2) Decide con Nessim quién escribe el apéndice (2.1 tuyo en el plan de clase 2 y 2.3 de Nessim). (3) Para tu slide de precio/ahorro y dark data (2.2): el pitch v1 ya tiene esos números en los slides 9–11 (ahorro 73% en 2025 y 61% en 2026 est., "What we cannot see"); parte de ahí y no repitas cuentas.
- **Eli:** el borrador v1 de `presentacion/guion.md` y `presentacion/ModelMatch_pitch.pptx` ya está en `main`. Falta tu trabajo de la clase 2: guion corto por persona (`presentacion/guion-nessim.md`, etc., 2.2) y pitch v2 con las capturas de `docs/screenshots/`. Si necesitas otra captura de la app, pídesela a Mark.
- **Mark:** hecho el 14/12 (PR de datos 2026 oficiales, pendiente de aprobación de Nessim): los 8 errores de Marco corregidos y `data/2026/*.csv` conectado a `app/scenario2026.js` con el ancla oficial 1445. Ya no hace falta decidir el ancla. Cambian los números 2026: ahorro −79% ($1,317 → $280 al mes, 100 personas) y win chance 68% → 62%. **Nessim:** actualiza el white paper (ancla 1445, pendiente 0.377, −79%). **Eli:** actualiza el slide 10 y el guion si usas números 2026 (ya están en `presentacion/guion.md`).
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
- [ ] Nessim 2.1 — White paper completo y renderizado a HTML
- [ ] Nessim 2.2 — Sección "How to replicate" apuntando a `code/`
- [ ] Mark 2.1 — Comentarios y `code/README.md` revisados (código = 25%)  <!-- 14/12: `code/README.md` ya tiene el paso 10 y el ancla 1445, y `00_run_all.R` incluye el paso 10. Falta releer los comentarios de `code/01`–`07` -->
- [ ] Mark 2.2 — Slides de la demo (parte 2) con capturas  <!-- ojo: el plan de clase 2 llama 2.2 también al verificador, ya hecho en 1.2 -->
- [x] Marco 2.1 — hecho el 14/12 por Marco con Claude: `reporte/apendice.md` final (8 preguntas del plan 2.3: qué predecimos, validación 5-fold + julio, 0.69 vs 0.97 y techo 0.70, 48 regresiones vs modelo grande, empates, dark data, escenario 2026 con ancla 1445, precios), cada número con su CSV de `code/output/`, y `reporte/apendice.pdf` (2 páginas). **Nessim:** ya no tienes que hacer el apéndice (tu 2.3); solo revísalo en tu 3.2.
- [x] Marco 2.2 — hecho el 14/12 por Marco con Claude: los slides 9 (ahorro 2025), 10 (2026) y 11 (dark data) del pitch v1 ya cubren la tarea; números revisados contra `code/output/` y `data/2026/` (ver Marco 3.1). No se hizo slide aparte para no repetir cuentas.
- [x] Marco 2.3 — hecho el 14/12 por Marco con Claude: sección "Where the 2026 data comes from" en `docs/guia-app.md` (fuentes, fechas, qué es real y qué es supuesto) y `data/2026/README.md` dice que ya está conectado (14/12, ancla 1445).
- [x] Eli 2.1 — Pitch revisado (14/12), con captura de Match 2025 y guiones por persona en `presentacion/`. Falta feedback del equipo.
- [ ] Todos 2.2 — Notas del orador de su parte (`presentacion/guion.md`)

## Clase 3 — lun 14 dic
- [ ] Todos 3.1 — Ensayo cronometrado (15–20 min) y lista de arreglos
- [ ] Todos 3.2 — Práctica de preguntas del profe con su IA
- [x] Eli 3.3 — PowerPoint y PDF de 12 slides preparados el 14/12 en `presentacion/` para revisión.
  - La slide 10 explica el escenario 2026. Para la demo, leer las cifras de la app publicada después de revisar el PR #91.
  - Pendiente: dos ensayos cronometrados con el equipo y el cruce final de Marco.
- [x] Marco 3.1 — hecho el 14/12 por Marco con Claude: crucé los 12 slides del pitch (versión del PR #91) con `code/output/` y `data/2026/`. Todo coincide (embudo de votos, AUC 0.689/0.684, 0.966/0.956, 90.7%, 65.2%/64.5%, 75 de 100 en 30% de votos, 147×, −73% y −79%, 68% → 62%, 0.705, los 6 puntajes 2026). Para **Eli** (3 detalles, no son errores de números):
  - Slide 10: lista el mejor modelo de cada empresa, pero falta **Meta: Muse Wonder (1512)**, que es la 2.ª empresa más alta. O se agrega, o el slide dice "selected companies".
  - Slide 11: "the longer answer wins 62%" sale de `app/data.js` (0.624); `docs/05-resultados.md` y `reporte/slide_dark_data.md` dicen 61.8%. Las dos redondean a 62%: dejarlo así, pero en preguntas decir "about 62%".
  - Slide 9 y 10: los dólares ($657 → $177, $1,317 → $280) no están en un CSV; salen de la app y `code/09_check_app.R` recalcula el % (73.1% y 78.7%). Bien así, pero si el profe pregunta, la fuente es la pestaña Plan.
  - (Mark, 14/12) Este cruce fue sobre la versión del PR #91. Eli metió después su pitch final (PR #93), que reemplaza ese archivo: Marco, repite el cruce sobre el pitch final.
- [ ] Marco 3.4 — Paquete `entrega-final/` + borrador del email para Jaime
  - Sin marcar: falta que entren el pitch final (Eli 3.3) y el white paper/apéndice finales (Nessim 3.5). El borrador del email no va al repo (es público).
- [ ] Nessim 3.5 — White paper final (HTML + PDF)
- [ ] Mark 3.6 — App final publicada y verificada

## Dudas para Jaime (no bloquean; seguir trabajando)
- ✅ (Marco, 07/12) ¿El apéndice lo hace Nessim (2.3) o Marco? Resuelto el 14/12: lo terminó Marco (ver Marco 2.1); Nessim lo revisa.
- ✅ (Marco, 07/12) El ancla del escenario 2026 (1457.8 de pydantic.dev vs 1445 del board oficial de arena.ai): decidido el 14/12 por Mark, se usa **1445** (board oficial, 22/11).
- `plan/clase-1` pide `code/08_check_app.R`, pero `08` ya existe; se usó `09_check_app.R` (y el plan de clase 2 ya lo llamaba así).
- Al probar Plan: los precios de los planes 2026 ya son reales (`data/2026/plans_2026.csv`). Los mensajes por día de cada plan son **supuestos** nuestros, porque las empresas ya no publican el número; la app lo dice. Tres planes gratis (Gemini Free, DeepSeek app, Meta AI) se arrastran de la estimación anterior y no están en el archivo de Marco.
