# Revisión de precios del dashboard (Marco, docs/19, sección 7, punto 4)
#
# Qué hace:
#   Compara, modelo por modelo, los precios que muestra el dashboard de Nessim
#   (app/mvp/ArenaGuide.html) con la tabla de precios oficial del grupo
#   (data/derivados/precios_modelos_2026-11-02_v4.csv).
#   Revisa: precio de entrada, precio de salida, si tiene precio oficial, compañía,
#   fecha del precio y link de la fuente.
#   Falla (stop) si algún número no cuadra.
#
# Cómo correrlo, desde la raíz del repo:
#   Rscript R/22_verificar_precios_dashboard.R
#   Rscript R/22_verificar_precios_dashboard.R ruta/a/ArenaGuide.html   # otra versión del dashboard
#
# Salida: R/resultados/verificar_precios_dashboard/comparacion.csv (1 fila por modelo).
# Paquetes: jsonlite. No toca data/ ni el dashboard: solo los lee.
# Código preparado con asistencia de Claude (Anthropic).

library(jsonlite)

args <- commandArgs(trailingOnly = TRUE)
ruta_html <- if (length(args) >= 1) args[1] else "app/mvp/ArenaGuide.html"
ruta_tabla <- "data/derivados/precios_modelos_2026-11-02_v4.csv"
dir_salida <- "R/resultados/verificar_precios_dashboard"

if (!file.exists(ruta_html)) {
  stop("No encuentro ", ruta_html, ". El dashboard está en la rama nessim/finalizar-app (PR #72).")
}

# ---- 1. Leer los precios que trae el dashboard -----------------------------
# El HTML guarda un objeto JSON por modelo: {"id":..., "company":..., "input":..., "output":...,
# "date":..., "source":..., "official":..., "july":..., "beta":[...]}
html <- paste(readLines(ruta_html, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
trozos <- regmatches(html, gregexpr('\\{"id":"[^"]+","company":"[^"]*","input":[^{}]*?\\}', html, perl = TRUE))[[1]]
if (length(trozos) == 0) stop("No encontré la lista de modelos dentro del HTML.")

a_num <- function(x) if (is.null(x)) NA_real_ else as.numeric(x)
dash <- do.call(rbind, lapply(trozos, function(t) {
  o <- fromJSON(t)
  data.frame(
    modelo = o$id,
    dash_compania = o$company,
    dash_entrada = a_num(o$input),
    dash_salida = a_num(o$output),
    dash_oficial = isTRUE(o$official),
    dash_fecha = if (is.null(o$date)) "" else o$date,
    dash_fuente = if (is.null(o$source)) "" else o$source,
    stringsAsFactors = FALSE
  )
}))

# ---- 2. Leer la tabla oficial ----------------------------------------------
tabla <- read.csv(ruta_tabla, stringsAsFactors = FALSE, na.strings = c("", "NA"))
tabla <- data.frame(
  modelo = tabla$modelo,
  tab_compania = tabla$compania,
  tab_entrada = as.numeric(tabla$precio_entrada_usd_por_millon),
  tab_salida = as.numeric(tabla$precio_salida_usd_por_millon),
  tab_oficial = tabla$tiene_precio_oficial == "si",
  tab_fecha = ifelse(is.na(tabla$fecha_del_precio), "", tabla$fecha_del_precio),
  tab_fuente = ifelse(is.na(tabla$fuente_url), "", tabla$fuente_url),
  stringsAsFactors = FALSE
)

# ---- 3. Comparar ------------------------------------------------------------
comp <- merge(tabla, dash, by = "modelo", all = TRUE)
igual_num <- function(a, b) (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & abs(a - b) < 1e-9)

comp$ok_esta_en_los_dos <- !is.na(comp$tab_compania) & !is.na(comp$dash_compania)
comp$ok_entrada <- igual_num(comp$tab_entrada, comp$dash_entrada)
comp$ok_salida <- igual_num(comp$tab_salida, comp$dash_salida)
comp$ok_oficial <- comp$tab_oficial %in% TRUE == comp$dash_oficial %in% TRUE
comp$ok_compania <- comp$tab_compania %in% comp$dash_compania & comp$tab_compania == comp$dash_compania
# Fecha y fuente solo importan cuando hay precio oficial
comp$ok_fecha <- !comp$tab_oficial %in% TRUE | comp$tab_fecha == comp$dash_fecha
comp$ok_fuente <- !comp$tab_oficial %in% TRUE | comp$tab_fuente == comp$dash_fuente

cols_ok <- grep("^ok_", names(comp), value = TRUE)
comp$todo_ok <- apply(comp[, cols_ok], 1, all)

dir.create(dir_salida, recursive = TRUE, showWarnings = FALSE)
write.csv(comp, file.path(dir_salida, "comparacion.csv"), row.names = FALSE)

# ---- 4. Resumen -------------------------------------------------------------
cat("Dashboard:", ruta_html, "\n")
cat("Modelos en la tabla v4:", nrow(tabla), "| en el dashboard:", nrow(dash), "\n")
cat("Con precio oficial: tabla", sum(tabla$tab_oficial), "| dashboard", sum(dash$dash_oficial), "\n")
for (c in cols_ok) cat(sprintf("  %-22s %d de %d bien\n", c, sum(comp[[c]]), nrow(comp)))

malos <- comp[!comp$todo_ok, ]
if (nrow(malos) > 0) {
  print(malos[, c("modelo", "tab_entrada", "dash_entrada", "tab_salida", "dash_salida", "tab_oficial", "dash_oficial")])
  stop(nrow(malos), " modelos no cuadran entre el dashboard y la tabla v4.")
}
cat("OK: los", nrow(comp), "modelos tienen el mismo precio, fecha y fuente en el dashboard y en la tabla v4.\n")
