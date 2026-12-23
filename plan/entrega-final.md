# Entrega final: lo que pidió el profe y qué le toca a cada uno

> Escrito el 14/12 por Mark con Claude. Fuente: la página de Canvas "Final Project Monday Dec 28 9:30AM" (leída solo lectura) y lo que Mark explicó con sus palabras.
> **Actualizado el 15/12 por Jaime con Claude:** decisiones A, B y C confirmadas (§3), quién contesta cada pregunta del apéndice, el resumen de quién hace qué y en qué orden (§0), y que cada uno aprenda la app (§4).
> Cada IA: léelo junto con `AGENTS.md` y toma tu parte de `plan/estado.md`, sección "Entrega final". Para explicar la app, `plan/como-presentar-la-app.md`.

## 0. Quién hace qué, en orden (resumen)

| Orden | Quién | Qué | Espera a |
|---|---|---|---|
| 1 | **Nessim** | White paper final (§4): ponerse al día con `main`, sección 2026, ahorro en el resumen, HTML + PDF | — |
| 1 | **Marco** | `reporte/apendice.md` + PDF con las 5 preguntas de §3 | — |
| 1 | **Jaime** | Preguntas al profe (§5) | — |
| 1 | **Los 5** | Aprender la app y su pestaña con su IA (`plan/como-presentar-la-app.md`) | — |
| 2 | **Eli** | 5 slides de apéndice al final del pitch (13–17) + PDF + `guion.md` | Marco (texto de las 5) |
| 2 | **Mark** | Aprobar el white paper de Nessim y revisar Resultados | Nessim |
| 3 | **Marco** | Cruce final de números en pitch, apéndice y white paper | Eli y Nessim |
| 3 | **Los 5** | 2 ensayos cronometrados, con la demo de Nessim en vivo | Eli |
| 4 | **Marco** | Carpeta `entrega-final/` + borrador del email (fuera del repo) | Cruce final |
| 4 | **Mark** | Clon limpio: `00_run_all.R` → ALL CHECKS PASSED; revisar `entrega-final/` | Marco |
| 5 | **Jaime** | Revisión final y **manda el email antes del lun 28/12, 9:30 AM** | Todo lo anterior |

## 1. Qué pidió el profe

| Entregable | Qué tiene que tener | Peso |
|---|---|---|
| **Presentación** (Zoom, lun 28/12, 9:30 AM) | Profesional, tipo pitch de ventas para una persona de negocios del cliente, **sin muchos detalles técnicos**. Todos presentan o están en la audiencia. | 30% |
| **Apéndice** (va dentro de la presentación) | Los detalles técnicos importantes, por si alguien del cliente pregunta: **de 3 a 7 preguntas** que pensemos nosotros, cada una con su respuesta. Mark lo resumió como 3 a 5 slides al final. | 15% |
| **White paper** | Qué problema de negocio resuelve el producto, qué datos se usaron, qué transformaciones se hicieron a los datos, qué tipos de modelos estadísticos y cómo se desarrollaron las técnicas. Sirve para que un equipo técnico lo **replique y lo adapte**. | 30% |
| **Código** | Se puede mandar aparte o dentro del white paper. Tiene que estar escrito con cuidado y **comentado** para que un técnico lo siga y lo adapte. | 25% |

**Envío:** por email y **antes** de presentar: la presentación con el apéndice incluido, el white paper y el código.

**Lo que Canvas no dice** (hay que preguntárselo al profe, ver sección 5): cuánto debe durar la presentación, a qué correo va, hasta qué hora antes del 9:30.

## 2. Dónde estamos frente a lo que pide

| Pide | Ya tenemos (en `main`) | Falta |
|---|---|---|
| Presentación | `presentacion/ModelMatch_pitch.pptx` + PDF, 12 slides, tono de pitch, guion por persona (`guion-*.md`) | Ensayo cronometrado. El deck **no trae apéndice**. |
| Apéndice 3–7 preguntas dentro de la presentación | `reporte/apendice.md` + PDF con **8** preguntas, números verificados por Marco | Hoy está aparte y tiene 8. Hay que dejarlo en 3–7 y ponerlo como slides al final del pitch. |
| White paper | `reporte/white_paper.Rmd` con todas las secciones que pide el profe (problema, datos, transformaciones, modelos, resultados, precios, límites, cómo replicar, uso de IA) | El PR #90 de Nessim (sección 2026) quedó sin conflictos y con el ancla 1445 el 16/12 (Mark con Claude). Falta el ahorro 2026, el resumen con el ahorro por tarea, "How to adapt it", quitar "(draft)" y el HTML + PDF final. |
| Código | `code/` 00–10 + `code/README.md`. Comentarios revisados el 14/12 (Mark 2.1). Desde un clon limpio de `main`, `Rscript code/00_run_all.R` tarda 1.6 min y termina en 54 de 54 chequeos, ALL CHECKS PASSED. | Decidir cómo se manda (sección 3, punto C). |
| Envío por email | Nada armado todavía | Carpeta `entrega-final/` y el email (Marco 3.4; lo manda Jaime). |

## 3. Decisiones (confirmadas por Jaime el 15/12; también en `PROYECTO.md`, decisiones 11–13)

**A. El apéndice son 5 preguntas, una por slide, al final del pitch.** Cumple las dos cosas: el profe pide 3 a 7 preguntas y Mark pidió 3 a 5 slides. Son las que el pitch no contesta y que más probablemente pregunten. Cada una tiene un dueño que la contesta en vivo:

1. How did you validate it? (5 pliegues por sesión + holdout de julio) → **Eli**
2. Why is AUC 0.69 per vote but 0.97 per task? (techo de ruido ≈ 0.70) → **Eli**
3. Why 48 regressions and not one big model? → **Mark**
4. How do you treat ties and "both bad"? → **Nessim**
5. How is the 2026 scenario built? (ancla 1445, pendiente 0.377, siempre "est.") → **Marco**

Las otras tres del apéndice actual (qué predecimos, dark data, de dónde salen los precios) ya están cubiertas por los slides 6–7, 11 y 9 del pitch y por secciones del white paper, así que no hace falta repetirlas.

**B. `reporte/apendice.md` queda con esas mismas 5**, con el mismo texto que los slides, para que el email lleve un solo apéndice y no dos versiones distintas.

**C. El código se manda como zip de `code/` (unos 500 KB) más el link del repo público.** Los datos (`data/lmarena_votes.csv`, 33 MB, unos 10 MB comprimido) pesan demasiado para un adjunto cómodo; Marco y Jaime deciden si va un segundo zip comprimido o solo el link. La fuente de los datos ya está documentada en `data/README.md`.

## 4. Qué le toca a cada uno

### Nessim: white paper final (reúne tus 2.1, 2.2 y 3.5)
1. ✅ **Ponerse al día con `main`:** hecho el 16/12 por Mark con Claude (merge de `main` en tu rama del PR #90). Antes de seguir, haz `git pull` de `nessim/white-paper-escenario-2026`.
2. Sección "2026 scenario": ✅ el ancla **1445** (board oficial de arena.ai, 22/11) y la pendiente **0.377** ya están (16/12). Falta el ahorro **−79%** ($1,317 → $280 al mes, 100 personas) y win chance 68% → 62%. Siempre como estimación.
3. Quita "(draft)" de la fecha y el comentario "Review before submission".
3b. **Resumen ejecutivo y "The business problem" (decisión de Jaime, 15/12):** hoy solo dicen que la app arma una lista corta de modelos. Agrega en 2 o 3 líneas el valor de negocio del pitch: la pestaña Plan ("is it worth paying?") y el ahorro de rutear por tarea, **−73%** para 100 personas ($657 → $177 al mes, win chance 75% → 68%, datos 2025 medidos). La cifra está verificada en `code/output/09_check_app.csv` (fila "Plan tab, 2025"). Es la decisión 5 de `PROYECTO.md`.
4. "How to replicate": dice que corre en unos 2 minutos, que incluye el paso 10 y que termina en ALL CHECKS PASSED (54 chequeos).
5. Agrega una parte corta "How to adapt it" (inglés simple): qué cambiaría un equipo técnico para usar otros datos o modelos. Solo lo que el código de `code/` ya permite, sin inventar.
6. Revisa que cada número del texto salga de `code/output/`. Marco hace el cruce final.
7. Cada integrante confirma su línea de uso de IA.
8. Entrega HTML autocontenido + PDF. Mark aprueba tu PR.
9. Revisa el apéndice de 5 preguntas (tu 3.2).
10. **La app:** tú haces la demo en vivo (slides 4–5) y respondes Match, Compare y la pregunta 4 del apéndice. Practica el guion clic por clic de `plan/como-presentar-la-app.md` §5 (también está en inglés en `presentacion/guion-nessim.md`).

### Marco: apéndice, cruce final y paquete
1. Con las 5 preguntas confirmadas, deja `reporte/apendice.md` y su PDF con esas 5 (las respuestas ya están verificadas; no cambian los números). Pásale a Eli el texto corto de cada una.
2. Cruce final de números en los **tres** documentos: pitch con apéndice, apéndice y white paper final, contra `code/output/` y `data/2026/`. Lo del slide 11 (62%) sale de `app/data.js`, no de un CSV.
3. Tu 3.4: carpeta `entrega-final/` con pitch (pptx y PDF, con apéndice), white paper (HTML y PDF), código (punto C) y un README corto que diga qué es cada archivo. El borrador del email **no va al repo** (es público): se lo das a Jaime aparte.
4. **La app:** respondes Plan, Route by task, Insights y el switch 2026, y la pregunta 5 del apéndice (`plan/como-presentar-la-app.md` §4 y §6).

### Eli: apéndice dentro del pitch
1. Agrega **5 slides al final** de `presentacion/ModelMatch_pitch.pptx` (después del slide 12), una por pregunta: la pregunta como título, respuesta en 2 o 3 líneas de inglés simple, 1 número grande y de dónde sale. Mismo estilo del deck. Total 17 slides; los 12 del pitch siguen siendo la presentación y los 5 nuevos no cuentan en el tiempo.
2. Actualiza el PDF y `presentacion/guion.md`: quién contesta cada pregunta y una tabla "si preguntan X, saltar al slide N".
3. Arregla los dos detalles que dejó Marco en su 3.1 (título del slide 10 en `guion.md` y orden de slides).
4. Mantén el tono de venta: nada de jerga en los 12 slides del pitch; lo técnico va solo en el apéndice.
5. **La app:** respondes la pestaña Accuracy y las preguntas 1 y 2 del apéndice (`plan/como-presentar-la-app.md` §4 y §6).

### Mark
1. 2.1 (comentarios y `code/README.md`): **hecha** (PR #98, incluido en este PR).
2. 2.2 (slides de la demo con capturas): ✅ cubierta con los slides 4–5 del pitch final de Eli (confirmado por Jaime el 15/12).
3. Aprueba los PR de Nessim (white paper) y revisa la sección de Resultados compartida.
4. Si Eli necesita una captura de la app para el apéndice, la hace Mark en `docs/screenshots/`. La app sigue congelada: nadie cambia `app/` sin avisarle.
5. Al final, cuando todo esté en `main`: clon limpio, `Rscript code/00_run_all.R`, debe terminar en ALL CHECKS PASSED. Lo mismo con la carpeta `entrega-final/`.
6. **La app:** respondes la pestaña Model (calculadora 0/1) y la pregunta 3 del apéndice. Revisa y aprueba el PR #100 ("la app abre en 2025 · measured") (1 línea en `app/app.js`; la app está congelada y tú decides).

### Jaime
1. ✅ (15/12) Decisiones A, B y C confirmadas y dueño de cada pregunta del apéndice (§3).
2. ✅ (15/12) Marco de negocio del white paper: el resumen tiene que incluir el ahorro por tarea (ver Nessim 3b).
3. Hace las preguntas al profe (sección 5).
4. Revisión final del paquete y **manda el email antes de presentar**.
5. **La app:** respondes "¿para qué sirve esto?" (abre y cierra el pitch).

### Todos
- **Aprender la app con su IA (15 min):** decirle *"explícame la app"* y después *"ponme a practicar"*. Cada uno se sabe a fondo **su** pestaña y puede hacer la demo de Nessim si a él se le cae la conexión (`plan/como-presentar-la-app.md`).
- Dos ensayos cronometrados del pitch (Eli ya dejó esto pendiente en su 3.3).
- Cada quien practica con su IA la pregunta del apéndice que le toca (§3).
- Cada quien confirma su línea de uso de IA.

## 5. Preguntas para el profe (las hace Jaime)

1. ¿Cuánto debe durar la presentación y cuánto tiempo hay para preguntas? (Canvas no lo dice; nosotros planeamos 17 minutos.)
2. ¿A qué correo, con qué asunto y hasta qué hora antes de las 9:30 AM? ¿Aceptan un link para los datos de 33 MB o prefieren adjunto?
3. Nuestro producto tiene una vista "2026 · estimated" (estimación, no medida). ¿Está bien mostrarla siempre marcada como estimación? (Sigue pendiente el "Feedback del profesor" de la demo de Nessim.)

## 6. Fechas

- **Lun 14/12:** este plan.
- **Mar 15/12:** Jaime confirmó A–C y el orden de §0. Cada quien puede empezar su parte.
- **Mié 16/12:** vuelve Jaime a clase; preguntas al profe.
- **Propuesta (Jaime decide):** paquete `entrega-final/` listo el lun 21/12 para dejar una semana de ensayo.
- **Antes del lun 28/12, 9:30 AM:** email con presentación + apéndice, white paper y código.
- **Lun 28/12, 9:30 AM:** presentación por Zoom.

## 7. Lista final antes de mandar el email

- [x] El pptx abre, tiene 12 slides de pitch + 5 de apéndice, y el PDF coincide. (23/12, Mark: 17 slides en los dos, ninguna forma fuera de la diapositiva)
- [x] Cada número sale de `code/output/` o de `app/data.js`; lo de 2026 siempre dice "est.". (23/12, Mark: cruce F.3)
- [x] El white paper en HTML abre sin internet y hay PDF. (23/12, Mark: sin recursos externos; PDF de 14 páginas)
- [x] Desde un clon limpio, `Rscript code/00_run_all.R` termina en ALL CHECKS PASSED. (23/12, Mark: 54 de 54 en `main` 0a67fa1)
- [x] Cada entregable termina con la línea de uso de IA. (23/12, Mark: white paper, apéndice, README y código la traen; en el pitch está en los slides 12 y 17)
- [x] Todo lo que ve el profe está en inglés simple. (23/12, Mark: pitch, apéndice, white paper, README y código sin texto en español)
- [x] Nada de correos, notas ni claves en el repo (es público). (23/12, Mark: búsqueda en `.md`, `.R`, `.Rmd`, `.js` y `.html`; solo salió un correo de ejemplo dentro de una librería de JavaScript del HTML renderizado)

*Prepared with assistance from Claude (Anthropic).*
