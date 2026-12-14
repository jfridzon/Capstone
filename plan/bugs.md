# Errores y cosas raras de la app

Una línea por problema. Mark arregla y marca ✅.

Formato: `- [pestaña] qué hiciste → qué pasó → qué esperabas · (nombre)`

## Abiertos

Reproducido en Chrome de escritorio (1440 × 900) y en emulación táctil de iPhone 13 (390 × 664).

Ningún error abierto.

## Arreglados

> Arreglados en el PR #85 (ya en `main` y publicado). ✅ = verificado el 07/12 en la app publicada (Mark con Claude: el código publicado trae los arreglos y un barrido de todas las Company, años y modos de Plan dio 0 errores).


> Arreglados el 14/12 en el PR #91 (ya en `main` y publicado). ✅ = verificado el 14/12 en la app publicada (Mark con Claude): `scenario2026.js` publicado trae 34 modelos, ancla 1445 y Gemini 4 Carbon = 1527; `app.js` trae precios reales, el texto de Insights calculado y el aviso de 11 de 13 empresas; `styles.css` trae la columna fija. Las pruebas visuales (barrido de todas las Company, años y modos, y celular 375 px) se hicieron en local con el mismo código.

- ✅ [Insights] En celular (375 px) abrí Strengths map y moví la tabla hacia la derecha → la columna con el nombre del modelo se va y ya no sé de qué modelo es cada fila → esperaba que la primera columna se quedara fija (sticky) · (Marco) — arreglado: la primera columna (nombre del modelo) queda fija y con fondo sólido al mover la tabla
- ✅ [Insights] Leí la tarjeta "13 Companies, 48 models" y luego Who wins most → el gráfico muestra solo 11 empresas (la ⓘ dice que usa las de 3,000+ enfrentamientos) → esperaba que el gráfico o la tarjeta dijeran por qué faltan 2 · (Marco) — arreglado: el gráfico dice "Showing 11 of 13 companies: the others have fewer than 3,000 matchups"
- ✅ [Insights] Abrí "Why does one model win almost everything in 2025?" → el texto dice fijo que Claude Opus 5.5 gana "coding to a spec" y Gemini 4 Carbon lo demás → esperaba que saliera de los datos 2026, porque con los datos nuevos (`data/2026/`) puede cambiar · (Marco) — arreglado: el texto sale de los datos del modo activo (el mejor modelo por tarea se calcula, ya no está escrito a mano)
- ✅ [Match · 2026] Elegí 2026 y Company = xAI → solo aparece Grok 4.5 y dice "No other model fits" → esperaba ver Grok 4.6 y 4.7, que ya están en el board oficial (ver `data/2026/models_2026.csv`) · (Marco) — arreglado: los datos oficiales de Marco están conectados (Grok 4.5, 4.6 y 4.7)
- ✅ [Match · 2026] Elegí 2026 y Company = OpenAI → el mejor es GPT-5.5 → esperaba ver los GPT-6 (Astra, 6.1 Sol, 6.1 Terra, Luna, 6.2 Astra, 6.2 Sol), que ya existen y tienen puntaje · (Marco) — arreglado: ahora aparecen GPT-6 Astra, 6.1 Sol, 6.1 Terra, Luna, 6.2 y GPT-5.6 Sol
- ✅ [Match · 2026] Gemini 4 Carbon muestra "1539" como puntaje LMArena de hoy → en el board oficial (arena.ai, 22 nov) es 1527, y Gemini 2.5 Pro (el ancla) es 1445, no 1457.8 → esperaba los números del board oficial (ver `data/2026/README.md`) · (Marco) — arreglado: Gemini 4 Carbon = 1527 y el ancla Gemini 2.5 Pro = 1445 (board oficial del 22/11); la escala se recalcula en `code/08_arena_scale_2026.R`
- ✅ [Match · 2026] DeepSeek V4.1 Flash cuesta 0.07¢ por respuesta → DeepSeek subió precios: hoy $0.30/$1.20 por 1M en hora pico (la mitad fuera de pico) → esperaba el precio actual · (Marco) — arreglado: usa el precio real de entrada y salida de `data/2026/models_2026.csv`
- ✅ [Plan · 2026] Abrí Plan y sale "SuperGrok" (y `app/scenario2026.js` tiene "Claude Max 20×") → hoy son "Claude Ultra" ($200) y "The X Subscription" (Plus $8, Premium $30, Super $100, Ultra $200); Google AI Ultra empieza en $99.99 → esperaba los planes actuales (ver `data/2026/plans_2026.csv`) · (Marco) — arreglado: planes y precios salen de `data/2026/plans_2026.csv` (Claude Ultra, The X Subscription, Google AI Ultra)

- ✅ [Model] En Match, seleccioné 2026 y Company = Google. En Model elegí Gemini 4 Carbon y pulsé Reset to 0 → The math muestra 84.7% y la fila del mismo modelo, 63.1% → esperaba la misma probabilidad en ambos lugares, con la corrección que usa el ranking para el escenario 2026 · (Nessim) — arreglado: calculadora: ahora resta el ajuste de centrado 2026 (muestra una línea "2026 centering") y da lo mismo que el ranking (63.1% en el ejemplo)
- ✅ [Model] En Match, elegí 2026 y Company = Google y abrí Model → el selector muestra 21 modelos, el ranking tiene solo 5 filas y Model no muestra el filtro activo → esperaba ver la selección activa y que el selector y el ranking aplicaran el filtro de forma consistente · (Nessim) — arreglado: el selector ahora usa el mismo filtro Company que el ranking, el título cuenta los modelos del filtro y aparece "Company filter: … · Show all companies"
- ✅ [Accuracy] Abrí The 48 × 7 AUC table y pulsé Question only (first version), o volví a Scored per matchup → cambia la media, pero se cierra la tabla → esperaba que siguiera abierta al comparar métodos · (Nessim) — arreglado: los expanders se reconocen por su título, así que la tabla 48 × 7 sigue abierta al cambiar de método
- ✅ [Accuracy] Leí el texto “even perfect odds can’t pass ≈ 0.70” → parece un límite universal, aunque Why the ceiling? dice que la simulación parte de las probabilidades ajustadas por el equipo → esperaba que la descripción inicial dijera que es una referencia simulada bajo ese supuesto · (Nessim) — arreglado: el texto dice que es una simulación que usa nuestras probabilidades como si fueran exactas (≈ 0.70)
- ✅ [Accuracy] Abrí la ⓘ de More sure = more right → el ejemplo de R filtra después de `mean()`, cuando el resultado ya es un solo número → esperaba que el ejemplo filtrara primero los votos elegibles y después calculara su acierto medio · (Nessim) — arreglado: el ejemplo de R filtra primero y después promedia: `mean(((p > .5) == won)[pmax(p, 1 - p) >= t])`
- ✅ [Plan] En Match, Compare o Model elegí una Company sin plan de consumo (Mistral, Meta, Amazon, Alibaba, Moonshot AI, Tencent, Cohere, MiniMax en 2025; Alibaba y Moonshot AI en 2026) y abrí Plan → la pestaña se rompió (error de JavaScript, queda en blanco) → esperaba una recomendación de pago por uso o un aviso · (Mark) — arreglado: sin plan muestra pay per use con un aviso; sin nada que recomendar, un mensaje con el botón "Show all companies"; el filtro activo siempre se ve en los botones de Plan
- ✅ [Plan] En Every option, nombres como "Pay per use · …", "ChatGPT Busi…" o "DeepSeek (fre…" se cortaban con "…" → esperaba ver el nombre completo · (Mark) — arreglado: el nombre baja a otra línea
- ✅ [Plan] En 2026 · estimated, "How we calculate this" y la ⓘ decían que los planes eran de mediados de 2025 → esperaba que dijeran que en 2026 son los precios y límites aproximados de `app/scenario2026.js` · (Mark) — arreglado: el texto cambia según el modo
