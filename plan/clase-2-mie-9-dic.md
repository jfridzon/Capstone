# Clase 2 — miércoles 9 de diciembre

> **IA:** lee `AGENTS.md`, `PROYECTO.md`, `plan/estado.md` (feedback del profesor) y `plan/bugs.md`. Solo las tareas de tu persona. Nada de features nuevas salvo que salgan del **feedback del profesor** y Nessim lo pida. Al final: 3 líneas de tu persona en `plan/estado.md` + reporte `AGENTS.md` §2.

## Para los 4 (primera media hora): cambio de pestañas
Cada uno prueba las pestañas de **otro** (Nessim → Plan y Compare · Mark → Accuracy y Model · Marco → Match · Eli → Insights), igual que el lunes: todos los botones, todas las ⓘ, compu y celular, 2025 y 2026. Lo raro va a `plan/bugs.md`. Lee la parte de `docs/guia-app.md` de esas pestañas y corrige lo que no se entienda.
Luego **10 minutos juntos**: cada uno explica sus pestañas a los otros 3 sin leer.

## Nessim
**2.1** Revisa con Mark que todo lo del feedback del profesor esté hecho; muéstraselo al profesor en clase y anota su nueva respuesta en `plan/estado.md`.
**2.2 White paper:** sección corta "2026 scenario" (método de `code/08_arena_scale_2026.R`: Bradley-Terry, ancla Gemini 2.5 Pro = 1457.8, pendiente 0.443, por qué nuestros votos separan más: la gente prefiere respuestas largas) y limitaciones. Knit sin errores.
**2.3 Apéndice técnico v1** (`reporte/apendice.md`, inglés, 15% de la nota): las preguntas técnicas que el profe haría y el pitch no responde, cada una en ≤120 palabras con su número y de qué CSV sale: qué predecimos y con qué; cómo validamos (5-fold por sesión + julio); por qué 0.69 por voto pero 0.97 por tarea (techo ≈0.70); por qué 48 regresiones y no un modelo grande; empates; dark data; cómo se construye el escenario 2026. Que lo puedas explicar tú, no solo tu IA.
**2.4** Ensaya la demo en vivo (3 min) con Eli cronometrando.

## Mark
**2.1** Arregla todo `plan/bugs.md` nuevo y el feedback del profesor. Mismas reglas: tu IA explica, **tú lo miras** en la app antes de marcar ✅.
**2.2 Verificador** `code/09_check_app.R`: lee `app/data.js` con `jsonlite` y compara con `code/output/` (coeficientes, AUC 48×7, AUC por voto, por tarea, costo). Termina en `ALL CHECKS PASSED` o dice qué falla. Agrégalo al final de `code/00_run_all.R`.
**2.3 Conectar los datos de Marco:** cuando `data/2026/*.csv` estén listos, actualiza `app/scenario2026.js` con esos valores (puntaje, precios input/output reales, planes). Si cambia el ancla (puntaje de Gemini 2.5 Pro), actualízala en `code/08_arena_scale_2026.R` y córrelo. Verifica en la web que Match/Compare/Plan en 2026 tengan sentido.

## Marco
**2.1** Termina la investigación y los 3 archivos de `data/2026/`. Revisa con tu IA que **cada fila tenga fuente o diga `assumed`**.
**2.2** Pásale los archivos a Mark (2.3) y, una vez conectados, prueba el switch 2026 y el filtro Company en las 6 pestañas.
**2.3** Escribe en `docs/guia-app.md` una sección "Where the 2026 data comes from" (5–8 líneas, inglés): fuentes, fecha, qué es real, qué es supuesto.

## Eli
**2.1 Slides v2**: integra las capturas nuevas (pídele a Mark las que falten) y el feedback del equipo. Pídele a tu IA que critique cada slide como si fuera el profesor y como si fuera un cliente; aplica lo bueno. Mínimo 2 rondas.
**2.2 Guion por persona**: un archivo corto por cada uno (`presentacion/guion-nessim.md`, etc.) con lo que dice, en palabras simples, y 2 preguntas que le podrían hacer en su parte con la respuesta.
**2.3** Primer ensayo completo con los 4, cronometrado. Anota qué falló.
