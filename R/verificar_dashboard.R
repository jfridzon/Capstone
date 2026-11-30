# Check every number the dashboard shows against R/resultados/ and data/ (Mark, docs/19 section 5).
# Run from the repo root: Rscript --vanilla R/verificar_dashboard.R     (needs jsonlite)
# It does NOT rebuild the page: it reads app/mvp/ArenaGuide.html as it is, and it fails (stop)
# if any number does not match. What the screen renders is tested by app/mvp/tests/check.R.
# Prepared with Claude assistance.
options(correr_02 = FALSE, width = 120)
source("R/02_regresiones_por_modelo.R")

done <- 0L
check <- function(label, ok) {
  if (!isTRUE(ok)) stop("FAIL: ", label, call. = FALSE)
  done <<- done + 1L
  cat("  ok  ", label, "\n", sep = "")
}
page_data <- function(path) {
  page <- readLines(path, warn = FALSE, encoding = "UTF-8")
  line <- grep('<script type="application/json" id="dataset">', page, fixed = TRUE, value = TRUE)
  stopifnot(length(line) == 1)
  list(page = page, json = sub("</script>$", "", sub('^<script type="application/json" id="dataset">', "", line)))
}
official <- page_data("app/mvp/ArenaGuide.html")
d <- jsonlite::fromJSON(official$json, simplifyVector = TRUE, simplifyDataFrame = FALSE, simplifyMatrix = FALSE)
res <- function(path) read.csv(file.path("R/resultados", path), check.names = FALSE, stringsAsFactors = FALSE)
ids <- vapply(d$models, `[[`, "", "id")
get <- function(field) lapply(d$models, `[[`, field)
num <- function(field) vapply(d$models, function(m) if (is.null(m[[field]])) NA_real_ else as.numeric(m[[field]]), 0)
same <- function(a, b, tol = 1e-9) length(a) == length(b) && all(is.na(a) == is.na(b)) &&
  all(abs(a - b)[!is.na(a)] < tol)
features <- unlist(d$features)

cat("1. Models and coefficients\n")
check("48 AI models, no duplicates", length(ids) == 48 && !anyDuplicated(ids))
check("the 11 predictors, in the order of R/02", identical(features, predictores))
co <- res("coeficientes_por_modelo.csv")
beta <- t(vapply(d$models, function(m) unlist(m$beta), numeric(12)))
terms <- c("(Intercept)", paste0(predictores, "TRUE"))
saved <- t(vapply(ids, function(m) co$estimado[match(paste(m, terms), paste(co$modelo, co$termino))], numeric(12)))
check("576 coefficients = R/resultados/coeficientes_por_modelo.csv", !anyNA(saved) && max(abs(beta - saved)) < 1e-8)

cat("2. Question mix and counts (recomputed from the base)\n")
base <- cargar_base()
used <- preparar_respuesta(base)
q <- used[!duplicated(used$id), predictores]
mask <- drop(as.matrix(q) %*% 2^(0:10))
tab <- table(mask)
pm <- vapply(d$profiles, function(p) as.integer(p$mask), 0L)
pc <- vapply(d$profiles, function(p) as.integer(p$count), 0L)
check(paste(length(tab), "question profiles with their exact counts"),
      length(pm) == length(tab) && identical(pc[match(as.integer(names(tab)), pm)], as.integer(tab)))
check("votes used = 77,843", sum(pc) == nrow(q) && nrow(q) == 77843)
rows <- table(used$model); wins <- tapply(used$y, used$model, sum)
check("training votes and wins per model", same(num("rows"), as.numeric(rows[ids])) && same(num("wins"), as.numeric(wins[ids])))
votes <- read.csv("data/lmarena_votes.csv", stringsAsFactors = FALSE)
first <- votes[votes$evaluation_order == 1, ]
n_model <- table(c(votes$model_a, votes$model_b))
big <- base$model[!duplicated(base$model)]
eligible <- first[first$model_a %in% big & first$model_b %in% big, ]
P <- d$pipeline
check("Method page: 135,634 votes", P$original == nrow(votes))
check("Method page: 108,315 first votes", P$firstVote == nrow(first))
check("Method page: 106,630 votes between the 48 models", P$eligible == nrow(eligible))
check("Method page: 77,863 votes with a winner", P$decisive == sum(eligible$winner %in% c("model_a", "model_b")))
check("Method page: used votes, 155,686 rows, 48 regressions", P$used == nrow(q) && P$longRows == nrow(used) && P$models == 48)
dates <- as.Date(substr(votes$timestamp, 1, 10))
check("dates written on the page: April 17 to July 24, 2025", identical(range(dates), as.Date(c("2025-04-17", "2025-07-24"))))

cat("3. Preference scores of the Model finder\n")
price <- read.csv("data/derivados/precios_modelos_2026-11-02_v4.csv", stringsAsFactors = FALSE)
july <- res("decisiones_2026-11-02/votos_por_mes.csv")
i <- match(ids, price$modelo)
check("input and output prices = price table v4", same(num("input"), price$precio_entrada_usd_por_millon[i]) &&
      same(num("output"), price$precio_salida_usd_por_millon[i]))
check("price date, source and 'official' flag", identical(unlist(get("date")), price$fecha_del_precio[i]) &&
      identical(unlist(get("source")), price$fuente_url[i]) &&
      identical(unlist(get("official")), price$tiene_precio_oficial[i] == "si"))
check("July votes per model", same(num("july"), july$mes_7[match(ids, july$modelo)]))
score_all <- plogis(cbind(1, as.matrix(expand.grid(rep(list(0:1), 11)))) %*% t(beta))  # 2048 x 48
finder <- function(on, limit) {
  keep <- rep(TRUE, length(pm))
  for (k in match(on, predictores)) keep <- keep & bitwAnd(pm, as.integer(2^(k - 1))) > 0
  s <- colSums(score_all[pm[keep] + 1L, , drop = FALSE] * pc[keep]) / sum(pc[keep])
  ok <- unlist(get("official")) & !is.na(num("output")) & num("july") >= 100 & num("output") <= limit
  ok[is.na(ok)] <- FALSE
  o <- order(-s[ok], ids[ok])
  head(data.frame(model = ids[ok][o], score = s[ok][o]), 3)
}
ref <- res("top3_por_precio.csv")
tasks <- list(todas = character(), codigo = "is_code", math = "math", escritura_creativa = "creative_writing")
limits <- c(sin_limite = Inf, hasta_10 = 10, hasta_2 = 2, hasta_0.50 = 0.5)
n <- 0L
for (t in names(tasks)) for (b in names(limits)) {
  r <- ref[ref$tarea == t & ref$presupuesto == b, ]
  r <- r[order(r$puesto), ]
  f <- finder(tasks[[t]], limits[[b]])
  if (!identical(f$model, r$modelo) || !all(round(f$score, 3) == r$prob_ganar)) stop("FAIL: top 3 of ", t, " / ", b)
  n <- n + nrow(r)
}
check(paste(n, "scores (4 tasks x 4 budgets) = R/resultados/top3_por_precio.csv"), TRUE)

cat("4. AUC tables\n")
folds7 <- c(paste0("Fold_", 1:5), "Mean_CV", "All_data")
lo <- res("fuerza_rival/auc_48x7_labels_only.csv")
shown <- t(vapply(d$models, function(m) unlist(m$auc), numeric(7)))
check("48 x 7 AUC per model (labels only)", max(abs(shown - as.matrix(lo[match(ids, lo$model), folds7]))) < 1e-9)
for (v in c(aucOpponent = "opponent_only", aucBoth = "labels_opponent")) {
  t <- res(sprintf("fuerza_rival/auc_48x7_%s.csv", v))
  field <- if (v == "opponent_only") "aucOpponent" else "aucBoth"
  check(paste("48 mean AUC,", v), same(num(field), t$Mean_CV[match(ids, t$model)]))
}
columns <- function(rows, name) vapply(rows, function(r) as.numeric(r[[name]]), 0)
ladder <- res("fuerza_rival/escalera_auc.csv")
check("4-row ladder = escalera_auc.csv", identical(vapply(d$ladder, `[[`, "", "Method"), ladder$Method) &&
      all(vapply(folds7, function(k) same(columns(d$ladder, k), ladder[[k]]), TRUE)))
check("ladder = average of the 48 rows (labels only)", max(abs(colMeans(shown) - unlist(ladder[2, folds7]))) < 1e-9)
cmp <- res("regresion_grande_cv_2026-11-18/comparacion_por_voto.csv")
cmp <- cmp[cmp$scenario == "cv5", ]
check("per-vote chart = comparacion_por_voto.csv (6 views x 4 methods)",
      all(vapply(c("auc_big_01", "auc_big_05", "auc_48_regresiones", "auc_ranking_general"),
                 function(k) same(columns(d$comparison, k), cmp[[k]]), TRUE)))
pv <- res("auc/por_voto.csv")
pv <- pv[pv$scenario == "cv5" & pv$fold != "sd", ]
check("KPIs and fold table = auc/por_voto.csv",
      all(vapply(c("n_votes", "auc_regression", "auc_baseline", "auc_difference"),
                 function(k) same(columns(d$auc, k), pv[[k]]), TRUE)))

cat("5. Downloads, design versions and interface text\n")
for (f in d$downloads) check(paste("download =", f$path), identical(enc2utf8(f$text), paste(readLines(f$path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")))
script_of <- function(page) page[seq(grep('^"use strict";$', page), length(page))]
for (v in c("a", "b", "c")) {
  other <- page_data(sprintf("app/mvp/variantes/%s.html", v))
  check(paste0("version ", v, ": same data and same script as ArenaGuide.html"),
        identical(other$json, official$json) && identical(script_of(other$page), script_of(official$page)))
}
visible <- sub('<script type="application/json".*', "", official$page)
check("no 'ChatGPT' credit line in the interface", !any(grepl("prepared with|assisted by", visible, ignore.case = TRUE)))
check("label is 'Preference score', not 'Estimated win rate'",
      any(grepl("Preference score", visible, fixed = TRUE)) && !any(grepl("Estimated win rate", visible, fixed = TRUE)))

cat("6. Why Eli's dashboard showed other numbers (same coefficients, different question)\n")
g <- match("gemini-2.5-pro", ids)
x <- data.frame(
  view = c("Finder: all questions, any price (Eli's default table)", "Finder: all questions, up to $2",
           "Finder: coding, up to $2 (this dashboard's default)", "Finder: coding, any price",
           "Exact profile: ONLY code = 1 (Eli's checkbox panel)"),
  rbind(finder(character(), Inf)[1, ], finder(character(), 2)[1, ], finder("is_code", 2)[1, ],
        finder("is_code", Inf)[1, ], data.frame(model = ids[g], score = score_all[2, g])))
x$score <- sprintf("%.1f%%", 100 * x$score)
print(x, row.names = FALSE, right = FALSE)
cat("Coding questions whose profile is ONLY code:",
    sprintf("%.1f%%", 100 * sum(pc[pm == 1]) / sum(pc[bitwAnd(pm, 1L) > 0])), "\n")
cat("\nPASS:", done, "checks. Every number matched.\n")
