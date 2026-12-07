# Errores y cosas raras de la app

Una línea por problema. Mark arregla y marca ✅.

Formato: `- [pestaña] qué hiciste → qué pasó → qué esperabas · (nombre)`

## Abiertos

Reproducido en Chrome de escritorio (1440 × 900) y en emulación táctil de iPhone 13 (390 × 664).

- [Model] En Match, seleccioné 2026 y Company = Google. En Model elegí Gemini 4 Carbon y pulsé Reset to 0 → The math muestra 84.7% y la fila del mismo modelo, 63.1% → esperaba la misma probabilidad en ambos lugares, con la corrección que usa el ranking para el escenario 2026 · (Nessim)
- [Model] En Match, elegí 2026 y Company = Google y abrí Model → el selector muestra 21 modelos, el ranking tiene solo 5 filas y Model no muestra el filtro activo → esperaba ver la selección activa y que el selector y el ranking aplicaran el filtro de forma consistente · (Nessim)
- [Accuracy] Abrí The 48 × 7 AUC table y pulsé Question only (first version), o volví a Scored per matchup → cambia la media, pero se cierra la tabla → esperaba que siguiera abierta al comparar métodos · (Nessim)
- [Accuracy] Leí el texto “even perfect odds can’t pass ≈ 0.70” → parece un límite universal, aunque Why the ceiling? dice que la simulación parte de las probabilidades ajustadas por el equipo → esperaba que la descripción inicial dijera que es una referencia simulada bajo ese supuesto · (Nessim)
- [Accuracy] Abrí la ⓘ de More sure = more right → el ejemplo de R filtra después de `mean()`, cuando el resultado ya es un solo número → esperaba que el ejemplo filtrara primero los votos elegibles y después calculara su acierto medio · (Nessim)
- [Insights] En celular (375 px) abrí Strengths map y moví la tabla hacia la derecha → la columna con el nombre del modelo se va y ya no sé de qué modelo es cada fila → esperaba que la primera columna se quedara fija (sticky) · (Marco)
- [Insights] Leí la tarjeta "13 Companies, 48 models" y luego Who wins most → el gráfico muestra solo 11 empresas (la ⓘ dice que usa las de 3,000+ enfrentamientos) → esperaba que el gráfico o la tarjeta dijeran por qué faltan 2 · (Marco)
- [Insights] Abrí "Why does one model win almost everything in 2025?" → el texto dice fijo que Claude Opus 5.5 gana "coding to a spec" y Gemini 4 Carbon lo demás → esperaba que saliera de los datos 2026, porque con los datos nuevos (`data/2026/`) puede cambiar · (Marco)
- [Match · 2026] Elegí 2026 y Company = xAI → solo aparece Grok 4.5 y dice "No other model fits" → esperaba ver Grok 4.6 y 4.7, que ya están en el board oficial (ver `data/2026/models_2026.csv`) · (Marco)
- [Match · 2026] Elegí 2026 y Company = OpenAI → el mejor es GPT-5.5 → esperaba ver los GPT-6 (Astra, 6.1 Sol, 6.1 Terra, Luna, 6.2 Astra, 6.2 Sol), que ya existen y tienen puntaje · (Marco)
- [Match · 2026] Gemini 4 Carbon muestra "1539" como puntaje LMArena de hoy → en el board oficial (arena.ai, 22 nov) es 1527, y Gemini 2.5 Pro (el ancla) es 1445, no 1457.8 → esperaba los números del board oficial (ver `data/2026/README.md`) · (Marco)
- [Match · 2026] DeepSeek V4.1 Flash cuesta 0.07¢ por respuesta → DeepSeek subió precios: hoy $0.30/$1.20 por 1M en hora pico (la mitad fuera de pico) → esperaba el precio actual · (Marco)
- [Plan · 2026] Abrí Plan y sale "SuperGrok" (y `app/scenario2026.js` tiene "Claude Max 20×") → hoy son "Claude Ultra" ($200) y "The X Subscription" (Plus $8, Premium $30, Super $100, Ultra $200); Google AI Ultra empieza en $99.99 → esperaba los planes actuales (ver `data/2026/plans_2026.csv`) · (Marco)

## Arreglados
