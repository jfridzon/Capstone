# Errores y cosas raras de la app

Una línea por problema. Mark arregla y marca ✅.

Formato: `- [pestaña] qué hiciste → qué pasó → qué esperabas · (nombre)`

## Abiertos

- (ninguno por ahora)

## Arreglados

> En el PR de Mark (`mark/arreglos-clase-1`). Cada uno pasa a ✅ cuando Mark lo vea funcionando en la app.

- [Model] En Match, seleccioné 2026 y Company = Google. En Model elegí Gemini 4 Carbon y pulsé Reset to 0 → The math muestra 84.7% y la fila del mismo modelo, 63.1% → esperaba la misma probabilidad en ambos lugares, con la corrección que usa el ranking para el escenario 2026 · (Nessim) — arreglado: calculadora: ahora resta el ajuste de centrado 2026 (muestra una línea "2026 centering") y da lo mismo que el ranking (63.1% en el ejemplo)
- [Model] En Match, elegí 2026 y Company = Google y abrí Model → el selector muestra 21 modelos, el ranking tiene solo 5 filas y Model no muestra el filtro activo → esperaba ver la selección activa y que el selector y el ranking aplicaran el filtro de forma consistente · (Nessim) — arreglado: el selector ahora usa el mismo filtro Company que el ranking, el título cuenta los modelos del filtro y aparece "Company filter: … · Show all companies"
- [Accuracy] Abrí The 48 × 7 AUC table y pulsé Question only (first version), o volví a Scored per matchup → cambia la media, pero se cierra la tabla → esperaba que siguiera abierta al comparar métodos · (Nessim) — arreglado: los expanders se reconocen por su título, así que la tabla 48 × 7 sigue abierta al cambiar de método
- [Accuracy] Leí el texto “even perfect odds can’t pass ≈ 0.70” → parece un límite universal, aunque Why the ceiling? dice que la simulación parte de las probabilidades ajustadas por el equipo → esperaba que la descripción inicial dijera que es una referencia simulada bajo ese supuesto · (Nessim) — arreglado: el texto dice que es una simulación que usa nuestras probabilidades como si fueran exactas (≈ 0.70)
- [Accuracy] Abrí la ⓘ de More sure = more right → el ejemplo de R filtra después de `mean()`, cuando el resultado ya es un solo número → esperaba que el ejemplo filtrara primero los votos elegibles y después calculara su acierto medio · (Nessim) — arreglado: el ejemplo de R filtra primero y después promedia: `mean(((p > .5) == won)[pmax(p, 1 - p) >= t])`
- [Plan] En Match, Compare o Model elegí una Company sin plan de consumo (Mistral, Meta, Amazon, Alibaba, Moonshot AI, Tencent, Cohere, MiniMax en 2025; Alibaba y Moonshot AI en 2026) y abrí Plan → la pestaña se rompió (error de JavaScript, queda en blanco) → esperaba una recomendación de pago por uso o un aviso · (Mark) — arreglado: sin plan muestra pay per use con un aviso; sin nada que recomendar, un mensaje con el botón "Show all companies"; el filtro activo siempre se ve en los botones de Plan
- [Plan] En Every option, nombres como "Pay per use · …", "ChatGPT Busi…" o "DeepSeek (fre…" se cortaban con "…" → esperaba ver el nombre completo · (Mark) — arreglado: el nombre baja a otra línea
- [Plan] En 2026 · estimated, "How we calculate this" y la ⓘ decían que los planes eran de mediados de 2025 → esperaba que dijeran que en 2026 son los precios y límites aproximados de `app/scenario2026.js` · (Mark) — arreglado: el texto cambia según el modo
