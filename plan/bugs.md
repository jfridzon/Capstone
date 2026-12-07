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

## Arreglados
