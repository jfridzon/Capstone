# Tarea de Marco

## AHORA (desde el 30/11): LEE PRIMERO `docs/19-plan-final.md`

White paper, apéndice de preguntas técnicas, slide de dark data y revisar precios del dashboard (sección 7 de `docs/19`). No esperas a nadie: empieza ya. Sin fechas: lo antes posible, idealmente hoy.
Lo de abajo es historial: ya está hecho, no lo repitas.

## HOY miércoles 18/11: LEE PRIMERO `docs/18-tareas-miercoles-18-nov.md`

`R/21_matriz_confusion.R`: matriz de confusión, accuracy, precision y recall por voto de las 48 contra el ranking general con `folds_5.csv`; función `matriz_confusion()` para Nessim.
Siempre se muestran las 4 filas de la escalera juntas y se dice de dónde viene el aumento. No cambies nombres ni argumentos de funciones que otros cargan con `source()`.


## HOY lunes 16/11: LEE PRIMERO `docs/17-tareas-demo-16-nov.md`

(1) Confirmar que `top3_en_vivo()` de `R/17_top3_en_vivo.R` corre en sesión limpia con 3 preguntas, con y sin presupuesto, y avisar a Nessim; (2) salida que diga claro qué se muestra. La app no es para hoy.
No cambies los nombres ni los argumentos de las funciones que otros cargan con `source()`. Si tu tarea espera a otra persona, mira "Depende de" en `docs/17`.


## Fase 2b (desde el 9/11): LO QUE TOCA AHORA

Lee primero `docs/14-fase-2b.md` (decisiones y orden).

**Tarea D1 (cuando esté la tarea A de Nessim en `main`):** regenerar `R/resultados/top3_por_precio.csv` con los coeficientes `binomial`.

**Tarea D2 (cuando esté D1 en `main`):** esqueleto de la app Shiny: eliges las características de tu pregunta y tu presupuesto, y te da el top 3. Usa `top3()` de `R/02`.

**Hoy en clase:** explica tu parte (issue #22).

## Fase 2 (HECHA). No la repitas

**Fase 2, para el lunes 16/11. Rama:** `marco/precios-v3`. Lee antes `docs/12-decisiones-2-11.md` (decisiones 3 y 6).

### Qué hay que hacer

1. **PR #9:** está abierto esperando aprobación (Mark o Nessim). Si te piden cambios, hazlos ahí.
2. **Columna `razona` (sí/no):** si el modelo razona antes de responder (thinking, o3, o4-mini, deepseek-r1, qwq, magistral, grok-3-mini, Gemini 2.5, etc.), con la fuente en `notas`. Como en `data/` no se sobrescribe nada, va en un archivo nuevo: `data/derivados/precios_modelos_2026-11-XX_v3.csv` (con la fecha del día).
3. **Top 3 por tarea dentro de cada presupuesto:** con los coeficientes de Jaime (`R/resultados/coeficientes_por_modelo.csv`, o la función `top3(..., precio_max)` cuando esté) y tu tabla, una tabla `R/resultados/top3_por_precio.csv`: para código, math, escritura creativa y todas, el top 3 sin límite, debajo de $10, debajo de $2 y debajo de $0.50 por millón de tokens de salida. Esta tabla es el centro de la presentación (decisión 6).
4. Los 13 modelos sin precio quedan fuera de este top 3, y se dice en el reporte.

### No hagas

- No inventes ni estimes precios.
- No toques los scripts de los demás.

## Todos: primer update individual (lunes 9/11)

2 o 3 slides sobre **tu** tarea: qué hiciste, qué salió (con un número o un gráfico), qué sigue, y cómo ayuda al objetivo del grupo. Vale el 20% de la nota y se presenta en persona, así que tienes que poder explicar cada número sin leer.

---

## Fase 1 (YA HECHA el 28/10). No la repitas: es solo historia

**Para cuándo:** lunes 9/11. **Rama:** `marco/precios`. No depende de nadie y nadie depende de ella todavía: es para la pregunta de costo que el profesor va a plantear después.

### Qué hay que hacer

Un archivo `data/derivados/precios_modelos.csv` con 1 fila por cada uno de los 48 modelos (la lista con su compañía está en la segunda hoja de `entregas/2026-10-19 Updated Data Dictionary - LMArena.xlsx`; los 5 que no entran están en `docs/03-datos.md`), con estas columnas:

`modelo, compania, precio_entrada_usd_por_millon, precio_salida_usd_por_millon, disponible_gratis_en_app (si/no), fuente_url, fecha_consulta, notas`

- `modelo` tiene que estar escrito **exactamente** como en los datos (por ejemplo `claude-opus-4-20250514`), porque se va a unir por ese nombre.
- Los precios salen solo de las páginas oficiales de cada compañía (o de su API), con el link en `fuente_url`.
- Se puede armar en Excel y exportar a CSV.

### Cómo sabes que está bien

48 filas, sin nombres repetidos, y cada precio con su fuente.

### No hagas

- **No inventes ni estimes precios.** Si un modelo ya no existe o no tiene precio público, deja el precio vacío y explica en `notas`.
- No toques ningún otro archivo del repo.
