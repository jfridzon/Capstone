# Estado de las tareas (cada IA marca lo que termina)

> Formato al terminar: `- [x] tarea — hecho el DD/12 por Nombre: 1 línea de qué quedó`.
> Si algo bloquea, déjalo sin marcar y escribe la razón debajo.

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
- [ ] Eli 1.2 — Esqueleto del pitch (pptx, 12 slides)
  - Borrador v1 listo: `presentacion/ModelMatch_pitch.pptx` (12 slides, versión A, notas del orador en cada slide). Falta: Eli lo revisa y lo hace suyo.

- [x] Nessim — hecho el 07/12 con Codex: pruebas de Accuracy y Model en escritorio y emulación de teléfono, guía y hallazgos registrados.

## Feedback del profesor

- Pendiente de la demostración de Nessim.

## Clase 2 — mié 9 dic
- [ ] Nessim 2.1 — White paper completo y renderizado a HTML
- [ ] Nessim 2.2 — Sección "How to replicate" apuntando a `code/`
- [ ] Mark 2.1 — Comentarios y `code/README.md` revisados (código = 25%)
- [ ] Mark 2.2 — Slides de la demo (parte 2) con capturas  <!-- ojo: el plan de clase 2 llama 2.2 también al verificador, ya hecho en 1.2 -->
- [ ] Marco 2.1 — Apéndice final + PDF
- [ ] Marco 2.2 — Slide de precio/ahorro y slide de dark data
- [ ] Eli 2.1 — Pitch v2 completo con diseño consistente
- [ ] Todos 2.2 — Notas del orador de su parte (`presentacion/guion.md`)

## Clase 3 — lun 14 dic
- [ ] Todos 3.1 — Ensayo cronometrado (15–20 min) y lista de arreglos
- [ ] Todos 3.2 — Práctica de preguntas del profe con su IA
- [ ] Eli 3.3 — Pitch final (pptx + PDF)
- [ ] Marco 3.4 — Paquete `entrega-final/` + borrador del email para Jaime
- [ ] Nessim 3.5 — White paper final (HTML + PDF)
- [ ] Mark 3.6 — App final publicada y verificada

## Dudas para Jaime (no bloquean; seguir trabajando)
- (Marco, 07/12) `estado.md` y `clase-1-lun-7-dic.md` no coinciden en las tareas de Marco (apéndice vs. datos 2026). Seguí el plan de la clase 1 (datos 2026). ¿El apéndice lo hace Nessim (2.3) o Marco?
- (Marco, 07/12) El ancla del escenario 2026 (Gemini 2.5 Pro = 1457.8, de pydantic.dev) no coincide con el board oficial de arena.ai del 22/11 (1445). Decidir cuál fuente usar antes de que Mark conecte los datos.
- `plan/clase-1` pide `code/08_check_app.R`, pero `08` ya existe; se usó `09_check_app.R` (y el plan de clase 2 ya lo llamaba así).
- Al probar Plan: los planes 2026 de `app/scenario2026.js` y sus límites son aproximados; Marco los revisa (1.2).
