# 20. Dashboard v2: qué puede hacer ahora cada persona

**Para el grupo y para la IA de cada uno.** Resume lo que quedó hecho en el PR de Mark (30/11) y cómo usarlo. No cambia las tareas de `docs/19`: cada uno hace su parte.

## Cómo abrirlo

Descargar `app/mvp/ArenaGuide.html` y abrirlo en el navegador. Funciona sin internet, sin R y sin instalar nada (solo los enlaces a las fuentes de precios necesitan internet).

| Pantalla | Qué muestra | Cuándo sirve |
|---|---|---|
| Model finder | Top 3 por "Preference score" según la tarea y el precio máximo | Mostrar el producto al cliente |
| 0/1 calculator | Las 11 variables en 0 o 1 y la cuenta completa (lo pedido el 23/11) | "¿De dónde sale ese número?" |
| A vs B | Probabilidad de que un modelo de IA le gane a otro (lo pedido el 16/11) | Demo y preguntas |
| Dashboard | AUC por voto (48 regresiones, ranking general, Bradley-Terry) y escalera de 4 filas | Validación |
| 48 AUCs | Tabla ordenable y con buscador (lo pedido el 11/11) | Preguntas sobre un modelo de IA en particular |
| Method | Proceso de datos, variables, fórmulas, límites y descargas CSV | Apéndice y preguntas técnicas |

## Qué puede hacer cada persona

| Quién | Qué tiene disponible | Qué le toca según `docs/19` y el white paper |
|---|---|---|
| Jaime | Revisar el PR. Usar el Model finder como ejemplo del problema de negocio (qué modelo de IA usar según tarea y presupuesto) | Aprobar PRs; "TO DO (Jaime)" del white paper (resumen y problema de negocio); email final |
| Nessim | A vs B da lo mismo que la sección 8 de `R/00_demo_final.R` (53.5% contra 46.5%). El Dashboard muestra los mismos números de la sección 7. La columna de solo etiquetas de "48 AUCs" coincide con `R/resultados/auc/por_modelo.csv` de la sección 4 (solo cambia el redondeo). Puede usar el dashboard como apoyo visual | Presentar en RStudio. Sus secciones del white paper (modelos, resultados y replicación) ya entraron a `main` con el PR #79 |
| Marco | `R/22_verificar_precios_dashboard.R` sigue pasando con el dashboard nuevo (48 de 48). "How is this calculated?" y "Method" sirven para el apéndice; la escalera de 4 filas para el slide de dark data | White paper, apéndice y slide de dark data |
| Eli | En el PR está explicado por qué su dashboard daba otros números. El perfil exacto 0/1 está en la calculadora | Sin tarea obligatoria en esta fase |
| Mark | Capturas de los diseños en `app/mvp/variantes/capturas/` | Revisar la sección compartida "Results" del white paper (PR #79); agregar su línea de uso de IA; su parte del pitch |
| Todos | Las pantallas pueden ir como capturas en las slides; "Limits" en "Method" puede servir de base para limitaciones | Pitch y ensayo; "TO DO (group)" de limitaciones; "TO DO (all)": cada uno anota sus herramientas de IA |

Para la línea de uso de IA: el dashboard v2, su script de verificación y estos textos se prepararon con asistencia de Claude (Anthropic).

## Cómo explicar los 2 puntajes

- **Model finder:** promedia las preguntas reales que tienen lo marcado; lo no marcado puede ser cualquier cosa.
- **Calculadora 0/1:** 1 perfil exacto; lo no marcado es 0.
- Ejemplo con `gemini-2.5-pro` en código: 72.2% contra 61.1%. Solo el 2.1% de las preguntas de código son "solo código".

## Si alguien cambia datos, coeficientes o precios

Desde la raíz del repo:

```sh
Rscript R/generar_mvp.R                       # reconstruye ArenaGuide.html y los 3 diseños
Rscript --vanilla R/verificar_dashboard.R     # compara los números con R/resultados/ y data/
Rscript --vanilla app/mvp/tests/check.R       # prueba las pantallas (necesita Chrome)
```

No editar `ArenaGuide.html` a mano: se genera desde `app/mvp/template.html`.

## Diseño

El principal es el **B** (oscuro, con barra lateral), elegido por Mark. A y C siguen en `app/mvp/variantes/`. Si el grupo prefiere otro, se cambia la letra en la última línea de `R/generar_mvp.R` y se reconstruye.
