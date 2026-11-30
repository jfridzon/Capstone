# Build an independent reference for standard and combined feature selections.
# Launch Chrome against the same HTML file a user opens. No web server is required.
source("R/generar_mvp.R")
ref <- read.csv("R/resultados/top3_por_precio.csv")
tasks <- list(todas = character(), codigo = "is_code", math = "math",
              escritura_creativa = "creative_writing", combined = c("math", "is_code"),
              all_features = predictores)
limits <- c(hasta_0.50 = 0.5, hasta_2 = 2, hasta_10 = 10, sin_limite = Inf)
cases <- list()
for (task in names(tasks)) for (budget in names(limits)) {
  features <- tasks[[task]]
  n <- sum(if (length(features)) Reduce(`&`, q[features]) else rep(TRUE, nrow(q)))
  limit <- limits[[budget]]
  result <- if (n) top3(features, fits, precio_max = min(limit, .Machine$double.xmax),
              archivo_precios = "data/derivados/precios_modelos_2026-11-02_v4.csv") else data.frame()
  published <- subset(ref, tarea == task & presupuesto == budget)
  if (nrow(published)) stopifnot(identical(result$modelo, published$modelo),
    n == published$preguntas_reales[1], all(round(result$prob_ganar, 3) == published$prob_ganar))
  cases[[length(cases)+1L]] <- list(features = I(features), limit = as.character(limit),
    count = n, ids = I(as.character(result$modelo)), scores = I(as.numeric(result$prob_ganar)))
}
fixture <- jsonlite::toJSON(cases, auto_unbox = TRUE, digits = 15)
writeLines(fixture, file.path(tempdir(), "cases.json"))
# Dashboard v2: exact 0/1 profiles and A vs B, computed here with predict().
profile <- function(on) as.data.frame(setNames(as.list(predictores %in% on), predictores))
priced <- prices[match(names(fits), prices$modelo), ]
ok <- priced$tiene_precio_oficial == "si" & is.finite(priced$precio_salida_usd_por_millon) &
  july$mes_7[match(names(fits), july$modelo)] >= 100
exact <- list()
for (task in names(tasks)) for (limit in c(2, Inf)) {
  on <- tasks[[task]]
  use <- names(fits)[ok & priced$precio_salida_usd_por_millon <= limit & !is.na(priced$precio_salida_usd_por_millon)]
  score <- vapply(use, function(m) unname(predict(fits[[m]], profile(on), type = "response")), numeric(1))
  top <- head(score[order(-score, use)], 3)
  exact[[length(exact) + 1L]] <- list(features = I(on), limit = if (is.finite(limit)) as.character(limit) else "Infinity",
    count = sum(apply(as.matrix(q[predictores]), 1, function(x) all(x == (predictores %in% on)))),
    ids = I(names(top)), scores = I(unname(top)))
}
pairs <- list(c("gemini-2.5-pro", "o3-2025-04-16"), c("grok-4-0709", "gemma-3n-e4b-it"),
              c("qwq-32b", "claude-opus-4-20250514"))
versus <- list()
# The first list also has the example of R/00_demo_final.R, section 8.
for (pair in pairs) for (on in c(tasks, list(demo = c("is_code", "problem_solving")))) {
  link <- vapply(pair, function(m) unname(predict(fits[[m]], profile(on), type = "link")), numeric(1))
  versus[[length(versus) + 1L]] <- list(a = pair[1], b = pair[2], features = I(on), p = plogis(link[[1]] - link[[2]]))
}
extra <- jsonlite::toJSON(list(exact = exact, versus = versus), auto_unbox = TRUE, digits = 15)
html <- paste(readLines("app/mvp/ArenaGuide.html"), collapse = "\n")
test <- paste(readLines("app/mvp/tests/browser.js"), collapse = "\n")
html <- sub("</html>", paste0("<script>const cases=", fixture, ",extra=", extra, ";\n", test, "</script></html>"), html, fixed=TRUE)
probe <- tempfile(fileext = ".html")
writeLines(html, probe)
chrome <- Sys.getenv("CHROME_BIN", Sys.which("google-chrome"))
stopifnot(nzchar(chrome))
dom <- system2(chrome, c("--headless", "--no-sandbox", "--disable-gpu",
  paste0("--user-data-dir=", tempfile()), "--dump-dom", paste0("file://", probe)),
  stdout = TRUE, stderr = tempfile())
stopifnot(any(grepl('data-test="passed"', dom, fixed = TRUE)))
cat("PASS: finder (24 combinations: IDs, scores, counts, see-the-math totals), six dashboard views,",
    length(exact), "exact 0/1 profiles,", length(versus), "A vs B cases, AUC table, navigation, downloads.\n")
