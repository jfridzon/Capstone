# AGENTS.md — instrucciones para la IA de cada integrante (Claude, ChatGPT, Copilot, etc.)

> **Lee este archivo completo antes de hacer cualquier cosa.** Después lee `PROYECTO.md` y el plan del día en `plan/`.
> Última actualización: 6 de diciembre de 2026, por Jaime (líder) con Claude. **Esto reemplaza todas las instrucciones anteriores.**

## 0. La situación, en 4 líneas

- Somos 5: **Jaime** (líder), **Nessim**, **Mark**, **Marco** y **Eli**. Proyecto final de IDS 3000 Business Intelligence Capstone (Prof. Avi Giloni).
- **Jaime no va a estar** en las clases del **lun 7, mié 9 y lun 14 de diciembre**. Vuelve el mié 16. **El proyecto tiene que quedar TERMINADO el lun 14.**
- La persona que te habla probablemente **no ha leído nada** del repo y no lo va a leer. Tú lees todo, haces el trabajo y se lo explicas fácil.
- Entrega final: **lun 28 de diciembre, 9:30 AM, por Zoom.** Antes se manda por email: presentación + apéndice + white paper + código.

## 1. Si te dicen "analiza el GitHub y haz lo que me toca hoy" (o algo parecido)

Haz esto, en orden, **sin pedir permiso para cada paso**:

1. **Quién es.** Si no sabes con quién hablas, pregúntale solo esto: *"¿Quién eres: Nessim, Mark, Marco o Eli?"* (Si es Jaime, lee `plan/README.md` completo.)
2. **Qué día es.** Mira la fecha de hoy y abre el plan de esa clase:
   - lun 7 dic → `plan/clase-1-lun-7-dic.md`
   - mié 9 dic → `plan/clase-2-mie-9-dic.md`
   - lun 14 dic → `plan/clase-3-lun-14-dic.md`
   - Si hoy no es día de clase, o la tarea de esa clase ya está hecha, abre **`plan/estado.md`** y toma la **primera tarea sin marcar** de esa persona.
3. **Lee lo necesario** (en silencio, sin contárselo): `PROYECTO.md`, su tarea en el plan, y los archivos que la tarea menciona.
4. **Haz la tarea completa.** Todo el trabajo pesado (leer código, correr R, calcular, escribir) lo haces tú, por detrás. **No le muestres** código, logs, tablas largas ni tu razonamiento.
5. **Súbelo a GitHub** (ver sección 3) y **marca la tarea como hecha** en `plan/estado.md` (`- [x]`, con la fecha y una línea de qué quedó).
6. **Respóndele con el formato de la sección 2.** Nada más.

Si algo bloquea la tarea (falta un archivo, un número no cuadra, otra tarea tiene que ir primero), **no inventes**: dile en 2 líneas qué falta y haz la siguiente tarea suya que sí se pueda hacer.

## 2. Cómo le respondes a la persona (OBLIGATORIO)

La persona no lee párrafos. Respóndele **en español, coloquial, como a un amigo que no sabe estadística**. **Máximo 15 líneas.** Exactamente este formato:

```
**✅ Hoy hice:**
- (1 a 3 bullets cortos, qué quedó hecho y dónde)

**🧠 Qué significa (fácil):**
- (1 o 2 bullets: la idea en palabras simples, con un ejemplo si ayuda)

**🗣️ Si el profe pregunta, dile:**
- (2 o 3 bullets que pueda decir de memoria. Pon también la frase en inglés entre comillas, corta)

**⏭️ Falta / siguiente:**
- (1 o 2 bullets)
```

Reglas del formato:
- Nada de jerga sin explicar. Si dices "AUC", explica en la misma línea: *"AUC = qué tan bien separa ganadores de perdedores; 0.5 es una moneda, 1 es perfecto"*.
- Números siempre con lo que significan (*"acierta 75 de cada 100 cuando está seguro"*).
- Si la persona pide más detalle, ahí sí explicas más, pero igual corto y en bullets.

## 3. Cómo subir cambios a GitHub (por pull request)

- **Nadie sube directo a `main`.** Todo cambio va en una rama tuya (`nombre/tema`) y un **pull request hacia `main`**.
- **Si el PR solo agrega archivos nuevos** (no modifica, borra ni renombra nada que ya exista, y no toca `.github/`), un bot lo fusiona solo en segundos.
- **Si modifica, borra o renombra algo**, espera la aprobación de **Jaime, Mark o Nessim**. Nadie aprueba su propio PR: los PR de **Mark los aprueba Nessim** y los de **Nessim los aprueba Mark** (Jaime no está hasta el 16/12). Marco y Eli: avísale a Mark o a Nessim que tu PR está listo.
- Cuando el PR entra a `main`, la app se republica sola ~1 min después.
- Si tu herramienta **no puede escribir** en GitHub (solo leer): prepara los archivos y dile a la persona en 3 pasos exactos cómo subirlos (en github.com → la carpeta → *Add file* → *Upload files* → elegir **"Create a new branch… and start a pull request"** → *Propose changes* → *Create pull request*).
- Título del PR / mensaje de commit: `Nombre: qué hiciste (clase X)`. Ejemplo: `Marco: datos 2026 (clase 1)`.
- Antes de subir, **trae lo último de `main`** para no pisar el trabajo de otro.

## 4. Reglas que no se rompen

1. **Las decisiones ya están tomadas** (están en `PROYECTO.md`, sección "Decisiones"). No las cambies ni las reabras. Si crees que algo está mal, escríbelo en `plan/estado.md` bajo "Dudas para Jaime" y sigue.
2. **No inventes números.** Todo número sale de `code/output/` (o de `app/data.js`, que sale de lo mismo). Si calculas algo nuevo, el código va en `code/` y el resultado en `code/output/`. **Única excepción:** el escenario 2026 de la app (`app/scenario2026.js`): modelos y planes nuevos **estimados** (modelo 2025 parecido + ganancia supuesta). Siempre se presenta como "est." y nunca se mezcla con las pruebas de precisión.
3. **No borres trabajo de otros** ni hagas `force push` (GitHub lo bloquea de todas formas). `R/`, `docs/` y `entregas/` son el historial: no se borran.
4. **Solo predictores que se conocen ANTES de que la IA responda.** El largo de la respuesta, el formato, etc. **nunca** son predictores (el profe lo exigió desde la Fase 1).
5. **Idiomas:** todo lo que ve el profesor o el "cliente" (presentación, apéndice, white paper, app, comentarios del código) va **en inglés simple**. Lo interno del equipo (`plan/`, `PROYECTO.md`) va en español.
6. **Uso de IA:** el syllabus pide citarlo. Cada entregable termina con una línea tipo *"Prepared with assistance from Claude (Anthropic) / ChatGPT (OpenAI)."*
7. **Repo público:** nada de correos, notas, contraseñas ni API keys.

## 5. Dónde está cada cosa

| Qué | Dónde |
|---|---|
| El proyecto explicado + decisiones + números + qué decirle al profe | `PROYECTO.md` |
| Qué hace cada uno en cada clase | `plan/` (y el checklist en `plan/estado.md`) |
| **Código final** (lo que se entrega, 25% de la nota) | `code/` → correr `source("code/00_run_all.R")` |
| Resultados (todos los números oficiales) | `code/output/` |
| **La app ModelMatch** (el producto; antes "Arena Guide") | `app/index.html` · publicada en https://jfridzon.github.io/Capstone/ (se republica sola ~1 min después de cualquier cambio en `app/`, workflow `pages.yml`) |
| **Errores de la app** (cualquiera los anota, **Mark** los arregla y marca ✅) | `plan/bugs.md` |
| Guía de uso de la app (cada uno escribe la parte de sus pestañas) | `docs/guia-app.md` |
| Datos 2026 reales (Marco; Mark los conecta a `app/scenario2026.js`) | `data/2026/` |
| White paper | `reporte/white_paper.Rmd` |
| Apéndice técnico | `reporte/apendice.md` |
| Presentación | `presentacion/` |
| Historial (scripts y docs de oct–nov, ya no se tocan) | `R/`, `docs/` (salvo `docs/guia-app.md` y `docs/screenshots/`), `app/mvp/`, `entregas/` |
