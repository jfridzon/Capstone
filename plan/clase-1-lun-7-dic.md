# Clase 1 — lunes 7 de diciembre

> **IA: lee primero `AGENTS.md` y `PROYECTO.md`.** Haz **solo** las tareas de tu persona, en orden. **No crees features nuevas ni rehagas lo que ya existe**: el producto está construido; el trabajo ahora es probarlo, verificarlo, terminar tu pieza y que tu persona lo entienda.
> **Antes de empezar**, explícale a tu persona en 6 bullets qué es ModelMatch (https://jfridzon.github.io/Capstone/) y qué cambió el 6/12. **Al terminar**, haz que tu persona escriba con sus palabras 3 líneas de qué hizo y por qué en `plan/estado.md`, y reporta con el formato de `AGENTS.md` §2.

## Roles (no cambian en las 3 clases)

| Persona | Rol | Pestañas que "posee" (prueba y entiende a fondo) |
|---|---|---|
| **Nessim** | Sublíder. **Habla con el profesor** y le muestra la app. White paper. | **Accuracy**, **Model** |
| **Mark** | **El que arregla.** Todo error que encuentre cualquiera lo arregla él (con su IA). | **Plan**, **Compare** |
| **Marco** | **Datos 2026**: investigación profunda y dataset. | **Insights** + el switch **2026 · estimated** |
| **Eli** | **La presentación completa** (slides + guion de cada uno). | **Match** |

## Para los 4 (primera hora de hoy): probar la app como loco

1. Abre la app en compu **y** en celular. En tus pestañas: aprieta **todos** los botones, selects, sliders, switches, expanders y **todas las ⓘ**; lee cada texto de arriba a abajo. Cambia 2025 ↔ 2026 y el filtro **Company**.
2. Anota cada cosa rara (error, número que no se entiende, texto confuso, algo feo en el celular) en **`plan/bugs.md`**, una línea por problema:
   `- [pestaña] qué hiciste → qué pasó → qué esperabas · (tu nombre)` 
3. Escribe la parte de tus pestañas en **`docs/guia-app.md`** (en inglés, para un usuario nuevo): para cada pestaña, 1 frase "para qué sirve", 3 pasos "cómo se usa", 1 ejemplo real con números que viste, y "de dónde sale el número" (lo que dice la ⓘ, con tus palabras).
4. **Cómo se sube:** al final de la hora, **un PR por persona** con sus líneas de `plan/bugs.md` y su parte de `docs/guia-app.md`. Lo aprueba **Mark o Nessim** en la clase (ver `AGENTS.md` §3).
5. **IA:** no arregles nada tú en `app/` salvo que tu persona sea Mark. Tu trabajo es ayudar a tu persona a entender y a anotar bien.

## Nessim
**1.1 (después de probar)** Entiende Accuracy y Model hasta poder explicarlos sin leer: qué es AUC 0.689 vs 0.684, por qué el techo es ~0.70, qué es el 0.966 por tarea, qué hace la calculadora 0/1. Tu IA te hace un mini-examen de 5 preguntas; si fallas una, te la explica y repite.
**1.2 Con el profesor (en clase):** muéstrale la app en 3 minutos (Match → Plan → una ⓘ → Accuracy). Pregúntale qué le falta o qué cambiaría. Anota **todo** lo que diga en `plan/estado.md` → "Feedback del profesor" (textual si se puede). Eso se vuelve tarea de Mark.
**1.3 White paper:** en `reporte/white_paper.Rmd` cambia las tablas a `code/output/`, cambia "Arena Guide" por "ModelMatch", y termina tu PR #82 (quítale el modo Draft cuando esté listo; **Mark lo aprueba**).

## Mark
**1.1 (después de probar Plan y Compare)** Abre `plan/bugs.md` y arregla, en orden de gravedad, lo que puedas. Por cada arreglo: (a) tu IA te explica en 3 líneas qué cambió y por qué, (b) **tú lo miras en la app** (local, y en la web ~1 min después de que Nessim apruebe y se fusione tu PR) antes de marcarlo `✅ arreglado (Mark)`. **No cambies números a mano**: salen de `app/data.js` (R) y `app/scenario2026.js` (datos 2026).
**1.2 Lee lo que tu IA hace.** Regla para tu IA: antes de cada commit, te muestra el diff resumido y espera tu "ok". Junta varios arreglos en **un PR** y pídele a Nessim que lo apruebe en la clase (tú apruebas los suyos). Tú también apruebas el PR de bugs/guía de los demás.

## Marco — investigación profunda de datos 2026
**1.1 Configura tu IA:** Claude **Opus 5.5** con esfuerzo/pensamiento **máximo** y **Research / deep research** activado.
**1.2 Investigación (resto de la clase, sigue el miércoles).** Objetivo: el dataset 2026 más real posible, que reemplace los supuestos de `app/scenario2026.js`. Para cada modelo actual importante (Google, Anthropic, OpenAI, xAI, DeepSeek, Meta, Moonshot, Alibaba, Zhipu…):
- puntaje **LMArena text** (y coding/webdev si existe) **de lmarena.ai directamente**, con fecha;
- precio oficial **input y output por 1M tokens** (página de pricing del proveedor), contexto, si razona;
- largo típico de respuesta si hay fuente (si no, deja vacío).
Para cada plan (ChatGPT Free/Go/Plus/Pro/Business, Claude Free/Pro/Max/Team, Google AI Pro/Ultra, SuperGrok, etc.): precio mensual, qué modelos incluye y los límites de mensajes.
**Reglas:** cada valor lleva **URL de la fuente y fecha**; si no hay fuente oficial, se marca `assumed` y se explica cómo se estimó. **Nunca inventes una fuente.** OpenAI: verifica si GPT-6.x Astra/Sol/Terra/Luna existen y en qué estado.
**Entregable:** `data/2026/models_2026.csv`, `data/2026/plans_2026.csv`, `data/2026/README.md` (fuentes, fecha, qué es real y qué es supuesto). Súbelo en un PR al final de la clase (lo aprueba Mark o Nessim). El miércoles se conecta a la app.

## Eli — la presentación (toda tuya)
**1.1 Guion v1** en `presentacion/guion.md` (inglés). Pitch de venta para un cliente de negocio, sin tecnicismos (lo técnico lo responde Nessim). 10–12 slides: problema (una IA para todo, precios 100× distintos) → idea → datos (77,843 votos) → demo Match → demo Plan ("Is it worth paying?") → 2026 con puntajes reales → qué tan preciso (0.97 por tarea, 75% cuando está seguro) → qué no vemos (dark data) → cómo lo usa una empresa → recomendación. **Quién habla en cada slide** (los 4 hablan; Nessim hace la demo) y qué dice cada uno.
**1.2** Pídele a tu IA 3 versiones distintas del guion, elige la mejor con el equipo y anota por qué.
**1.3 pptx v1** `presentacion/ModelMatch_pitch.pptx`: estilo de la app (fondo claro, degradado #5E5CE6 → #0A84FF, logo `app/icon.svg`), números grandes, poco texto. Capturas: `docs/screenshots/`.
