# Build the portable app from the same fitted models, question mix and prices as Shiny.
# Run from the repository root: Rscript R/generar_mvp.R   (needs jsonlite)
# First version assisted by OpenAI Codex (Nessim). Dashboard v2 (docs/19, sections 5 and 6)
# prepared by Mark with Claude assistance.
# Output: app/mvp/ArenaGuide.html and the 3 design versions in app/mvp/variantes/.
# Every number embedded here comes from the fitted models, data/ or R/resultados/.
options(correr_02 = FALSE)
source("R/02_regresiones_por_modelo.R")
fits <- ajustar_modelos(preparar_respuesta(cargar_base()))
q <- attr(fits, "preguntas")
mask <- drop(as.matrix(q[predictores]) %*% 2^(seq_along(predictores) - 1))
counts <- table(mask)
price_file <- "data/derivados/precios_modelos_2026-11-02_v4.csv"
prices <- read.csv(price_file, encoding = "UTF-8")
july <- read.csv("R/resultados/decisiones_2026-11-02/votos_por_mes.csv")

# Readable names for the interface. The technical id is always shown next to them.
display_names <- c(
  "amazon-nova-experimental-chat-05-14" = "Amazon Nova Experimental (05-14)",
  "amazon.nova-pro-v1:0" = "Amazon Nova Pro",
  "chatgpt-4o-latest-20250326" = "ChatGPT-4o Latest (2025-03-26)",
  "claude-3-5-haiku-20241022" = "Claude 3.5 Haiku",
  "claude-3-5-sonnet-20241022" = "Claude 3.5 Sonnet",
  "claude-3-7-sonnet-20250219" = "Claude 3.7 Sonnet",
  "claude-3-7-sonnet-20250219-thinking-32k" = "Claude 3.7 Sonnet Thinking (32k)",
  "claude-opus-4-20250514" = "Claude Opus 4",
  "claude-opus-4-20250514-thinking-16k" = "Claude Opus 4 Thinking (16k)",
  "claude-sonnet-4-20250514" = "Claude Sonnet 4",
  "claude-sonnet-4-20250514-thinking-32k" = "Claude Sonnet 4 Thinking (32k)",
  "command-a-03-2025" = "Command A (03-2025)",
  "deepseek-r1-0528" = "DeepSeek R1 (0528)",
  "deepseek-v3-0324" = "DeepSeek V3 (0324)",
  "gemini-2.0-flash-001" = "Gemini 2.0 Flash",
  "gemini-2.5-flash" = "Gemini 2.5 Flash",
  "gemini-2.5-flash-lite-preview-06-17-thinking" = "Gemini 2.5 Flash-Lite Preview Thinking (06-17)",
  "gemini-2.5-flash-preview-04-17" = "Gemini 2.5 Flash Preview (04-17)",
  "gemini-2.5-pro" = "Gemini 2.5 Pro",
  "gemini-2.5-pro-preview-03-25" = "Gemini 2.5 Pro Preview (03-25)",
  "gemini-2.5-pro-preview-05-06" = "Gemini 2.5 Pro Preview (05-06)",
  "gemma-3-27b-it" = "Gemma 3 27B",
  "gemma-3n-e4b-it" = "Gemma 3n E4B",
  "gpt-4.1-2025-04-14" = "GPT-4.1",
  "gpt-4.1-mini-2025-04-14" = "GPT-4.1 mini",
  "grok-3-mini-beta" = "Grok 3 mini (beta)",
  "grok-3-mini-high" = "Grok 3 mini (high)",
  "grok-3-preview-02-24" = "Grok 3 Preview (02-24)",
  "grok-4-0709" = "Grok 4 (0709)",
  "hunyuan-turbos-20250416" = "Hunyuan TurboS (2025-04-16)",
  "kimi-k2-0711-preview" = "Kimi K2 Preview (0711)",
  "llama-3.3-70b-instruct" = "Llama 3.3 70B",
  "llama-4-maverick-03-26-experimental" = "Llama 4 Maverick Experimental (03-26)",
  "llama-4-maverick-17b-128e-instruct" = "Llama 4 Maverick",
  "llama-4-scout-17b-16e-instruct" = "Llama 4 Scout",
  "magistral-medium-2506" = "Magistral Medium (2506)",
  "minimax-m1" = "MiniMax M1",
  "mistral-medium-2505" = "Mistral Medium (2505)",
  "mistral-small-2506" = "Mistral Small (2506)",
  "mistral-small-3.1-24b-instruct-2503" = "Mistral Small 3.1 24B (2503)",
  "o3-2025-04-16" = "o3",
  "o3-mini" = "o3-mini",
  "o4-mini-2025-04-16" = "o4-mini",
  "qwen-max-2025-01-25" = "Qwen Max (2025-01-25)",
  "qwen3-235b-a22b" = "Qwen3 235B",
  "qwen3-235b-a22b-no-thinking" = "Qwen3 235B (no thinking)",
  "qwen3-30b-a3b" = "Qwen3 30B",
  "qwq-32b" = "QwQ 32B")
stopifnot(setequal(names(display_names), names(fits)), !anyDuplicated(display_names))

# AUC per AI model (R/19): 48 rows x 5 folds + mean + all data, for the 3 variants.
auc_variant <- function(v) {
  t <- read.csv(sprintf("R/resultados/fuerza_rival/auc_48x7_%s.csv", v), check.names = FALSE)
  stopifnot(setequal(t$model, names(fits)))
  t
}
labels_only <- auc_variant("labels_only")
opponent_only <- auc_variant("opponent_only")
labels_opponent <- auc_variant("labels_opponent")
folds7 <- c(paste0("Fold_", 1:5), "Mean_CV", "All_data")

models <- lapply(names(fits), function(id) {
  price <- prices[match(id, prices$modelo), ]
  b <- unname(coef(fits[[id]]))
  stopifnot(all(is.finite(b)), length(b) == length(predictores) + 1)
  row <- match(id, labels_only$model)
  list(id = id, company = price$compania,
       input = price$precio_entrada_usd_por_millon,
       output = price$precio_salida_usd_por_millon, date = price$fecha_del_precio,
       source = price$fuente_url, official = identical(price$tiene_precio_oficial, "si"),
       july = july$mes_7[match(id, july$modelo)], beta = b,
       name = unname(display_names[id]),  # after the price fields: R/22 reads them in that order
       rows = nrow(fits[[id]]$model), wins = sum(fits[[id]]$model$y),
       auc = unname(unlist(labels_only[row, folds7])),
       aucOpponent = opponent_only$Mean_CV[match(id, opponent_only$model)],
       aucBoth = labels_opponent$Mean_CV[match(id, labels_opponent$model)])
})

prep <- read.csv("R/resultados/base_regresiones_2026-10-28_v2/resumen_preparacion.csv")
step <- function(name) prep$cantidad[match(name, prep$etapa)]
pipeline <- list(original = step("original"), firstVote = step("primer_voto"),
                 eligible = step("modelos_elegibles"), decisive = step("votos_decisivos"),
                 used = nrow(q), longRows = sum(vapply(models, function(m) m$rows, numeric(1))),
                 models = length(fits))
stopifnot(!anyNA(unlist(pipeline)), pipeline$longRows == 2 * pipeline$used)

# Mark the text as UTF-8 so accents survive on any system locale.
read_text <- function(path) enc2utf8(paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n"))
downloads <- lapply(c(
  "R/resultados/coeficientes_por_modelo.csv",
  "R/resultados/fuerza_rival/auc_48x7_labels_only.csv",
  "R/resultados/fuerza_rival/auc_48x7_opponent_only.csv",
  "R/resultados/fuerza_rival/auc_48x7_labels_opponent.csv",
  "R/resultados/fuerza_rival/escalera_auc.csv",
  "R/resultados/regresion_grande_cv_2026-11-18/comparacion_por_voto.csv",
  "R/resultados/auc/por_voto.csv",
  price_file), function(path) list(path = path, name = basename(path), text = read_text(path)))

auc <- read.csv("R/resultados/auc/por_voto.csv")
comparison <- read.csv("R/resultados/regresion_grande_cv_2026-11-18/comparacion_por_voto.csv")
ladder <- read.csv("R/resultados/fuerza_rival/escalera_auc.csv")
payload <- list(comparison = subset(comparison, scenario == "cv5"), ladder = ladder, features = predictores, profiles = data.frame(mask = as.integer(names(counts)),
                count = as.integer(counts)), models = models, auc = subset(auc, scenario == "cv5" & fold != "sd"),
                pipeline = pipeline, downloads = downloads)
template <- readLines("app/mvp/template.html", warn = FALSE, encoding = "UTF-8")
at <- which(template == "<!-- MODEL DATA -->")
theme_at <- which(template == "/* THEME */")
stopifnot(length(at) == 1, length(theme_at) == 1, length(fits) == 48, sum(counts) == 77843)
template[at] <- paste0('<script type="application/json" id="dataset">',
  gsub("<", "\\\\u003c", jsonlite::toJSON(payload, auto_unbox = TRUE, digits = 15, na = "null"), fixed = TRUE),
  "</script>")

# Same data and same script in every version; only the stylesheet changes.
write_version <- function(theme, path) {
  page <- template
  page[theme_at] <- read_text(sprintf("app/mvp/temas/%s.css", theme))
  writeLines(page, path, useBytes = TRUE)
}
dir.create("app/mvp/variantes", showWarnings = FALSE)
for (theme in c("a", "b", "c")) write_version(theme, sprintf("app/mvp/variantes/%s.html", theme))
write_version("b", "app/mvp/ArenaGuide.html")   # main version: design B (Mark, 30/11); change the letter to switch
