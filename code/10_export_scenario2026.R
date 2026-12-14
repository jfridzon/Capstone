# =============================================================================
# 10_export_scenario2026.R  --  Write app/scenario2026.js from the real 2026 data
# =============================================================================
# The 2026 view of the app needs: today's models with their real LMArena score and
# real API prices, and today's consumer plans. Marco collected them from the official
# pages (data/2026/, see data/2026/README.md). This script turns those two CSV files
# into app/scenario2026.js so nobody types numbers by hand.
#
# What is REAL (copied from data/2026/): LMArena text score, API price per 1M tokens
# (input and output), plan name and monthly price.
# What is ESTIMATED (and marked "est." in the app):
#   - the regression of each 2026 model = the regression of its closest 2025 model
#     ("proxy", chosen below), moved to the model's real score (code/08_arena_scale_2026.R)
#   - messages per day in each plan: no company publishes a number any more, so the numbers
#     below are ASSUMED (kept from the earlier estimate and scaled by the official
#     multipliers, e.g. Claude Max = 5x Pro). They only change the Plan tab's "which plan fits".
#
# Needs: code/output/08_arena_scale.csv and 08_scale_slope.csv (run 08 first).
# Output: app/scenario2026.js
# =============================================================================
models <- read.csv("data/2026/models_2026.csv", stringsAsFactors = FALSE)
plans  <- read.csv("data/2026/plans_2026.csv", stringsAsFactors = FALSE)
scale  <- read.csv("code/output/08_arena_scale.csv", stringsAsFactors = FALSE)
slope  <- read.csv("code/output/08_scale_slope.csv", stringsAsFactors = FALSE)

# Closest 2025 model for each 2026 model (same company or family; flagship -> flagship, small -> small).
# GLM and MiMo have no 2025 model in our votes: they borrow an open-weight model (assumption).
proxy <- c(
  "gemini-4-carbon" = "gemini-2.5-pro", "gemini-4-argon" = "gemini-2.5-pro", "gemini-4-neon" = "gemini-2.5-pro",
  "gemini-4-hydrogen" = "gemini-2.5-flash", "gemini-3-8-flash" = "gemini-2.5-flash",
  "claude-opus-5-5" = "claude-opus-4-20250514-thinking-16k", "claude-fable-5" = "claude-opus-4-20250514-thinking-16k",
  "claude-fable-5-1" = "claude-opus-4-20250514-thinking-16k", "claude-fable-5-2" = "claude-opus-4-20250514-thinking-16k",
  "claude-sonnet-5-5" = "claude-sonnet-4-20250514-thinking-32k", "claude-haiku-5-5" = "claude-3-5-haiku-20241022",
  "gpt-6-astra" = "o3-2025-04-16", "gpt-6-2-astra" = "o3-2025-04-16", "gpt-6-1-sol" = "o3-2025-04-16", "gpt-6-2-sol" = "o3-2025-04-16",
  "gpt-5-6-sol" = "o3-2025-04-16", "gpt-5-5" = "o3-2025-04-16",
  "gpt-6-1-terra" = "o4-mini-2025-04-16", "gpt-6-luna" = "o4-mini-2025-04-16",
  "grok-4-5" = "grok-4-0709", "grok-4-6" = "grok-4-0709", "grok-4-7" = "grok-4-0709",
  "muse-wonder" = "llama-4-maverick-03-26-experimental", "muse-spark-1-3" = "llama-4-maverick-03-26-experimental",
  "muse-ember" = "llama-4-maverick-03-26-experimental",
  "deepseek-v4-pro" = "deepseek-r1-0528", "deepseek-v4-1-flash" = "deepseek-r1-0528",
  "kimi-k3" = "kimi-k2-0711-preview", "kimi-k3-1-pro" = "kimi-k2-0711-preview",
  "qwen3-8-max" = "qwen3-235b-a22b-no-thinking",
  "glm-5-3" = "deepseek-r1-0528", "glm-5-3-flash" = "qwen3-235b-a22b-no-thinking",
  "mimo-v2-6-pro" = "deepseek-r1-0528", "mimo-v2-6-flash" = "qwen3-235b-a22b-no-thinking")
stopifnot(all(models$model_id %in% names(proxy)), all(proxy %in% scale$model))

# ASSUMED messages a day per plan: list of c(model id, messages; 999 = no practical limit).
m <- function(...) { a <- list(...); lapply(seq(1, length(a), 2), function(i) list(a[[i]], a[[i + 1]])) }
plus_models <- m("gpt-6-2-sol", 150, "gpt-6-1-sol", 150, "gpt-6-astra", 40, "gpt-6-luna", 999, "gpt-5-6-sol", 150)
pro_models  <- m("gpt-6-astra", 999, "gpt-6-2-sol", 999, "gpt-6-1-sol", 999, "gpt-6-luna", 999, "gpt-5-6-sol", 999)
plan_models <- list(
  "chatgpt-free" = m("gpt-6-luna", 999), "chatgpt-go" = m("gpt-6-luna", 999),
  "chatgpt-plus" = plus_models, "chatgpt-pro" = pro_models,
  "chatgpt-business-standard" = plus_models, "chatgpt-business-premium" = pro_models,       # Business: models not listed; assumed = Plus / Pro
  "claude-free" = m("claude-sonnet-5-5", 15, "claude-haiku-5-5", 40),
  "claude-pro" = m("claude-opus-5-5", 25, "claude-sonnet-5-5", 100, "claude-haiku-5-5", 999),
  "claude-max" = m("claude-fable-5-2", 15, "claude-opus-5-5", 125, "claude-sonnet-5-5", 500, "claude-haiku-5-5", 999),            # 5x Pro
  "claude-ultra" = m("claude-fable-5-2", 30, "claude-opus-5-5", 250, "claude-sonnet-5-5", 999, "claude-haiku-5-5", 999),          # 10x Pro (weekly)
  "claude-team-standard" = m("claude-opus-5-5", 30, "claude-sonnet-5-5", 120, "claude-haiku-5-5", 999),
  "claude-team-premium" = m("claude-fable-5-2", 15, "claude-opus-5-5", 150, "claude-sonnet-5-5", 600, "claude-haiku-5-5", 999),   # 5x Standard
  "google-ai-plus" = m("gemini-4-hydrogen", 100), "google-ai-pro" = m("gemini-4-neon", 100),
  "google-ai-ultra" = m("gemini-4-carbon", 500),                                                                                  # 5x Pro
  "x-free" = m("grok-4-7", 15), "x-plus" = m("grok-4-7", 50), "x-premium" = m("grok-4-7", 200),                                    # model not named: assumed latest Grok
  "x-super" = m("grok-4-7", 750), "x-ultra" = m("grok-4-7", 999))                                                                 # 15x and 50x Plus
stopifnot(setequal(names(plan_models), plans$plan_id), all(unlist(lapply(plan_models, function(p) sapply(p, `[`, 1))) %in% models$model_id))

q <- function(x) paste0("\"", gsub("\"", "\\\\\"", x), "\"")
num <- function(x) format(round(x, 4), nsmall = 0, trim = TRUE, scientific = FALSE)
company <- function(x) ifelse(x == "Zhipu (Z.ai)", "Z.ai", x)
mod_lines <- vapply(seq_len(nrow(models)), function(i) with(models[i, ], {
  px <- proxy[[model_id]]
  paste0("    { id: ", q(model_id), ", name: ", q(model_name), ", company: ", q(company(company)), ", score: ", num(arena_text_score),
         ", priceIn: ", num(input_usd_per_1m), ", priceOut: ", num(output_usd_per_1m), ", proxy: ", q(px),
         ", proxyScore: ", num(scale$arena_score_2025[match(px, scale$model)]), if (identical(reasoning, "yes")) ", reasoning: true" else "", " },")
}), "")
fmt_plan <- function(co, name, price, team, ms)
  paste0("    { co: ", q(co), ", name: ", q(name), ", price: ", num(price), if (team) ", team: true" else "", ", models: [",
         paste0("[", vapply(ms, function(a) paste0(q(a[[1]]), ", ", a[[2]]), ""), "]", collapse = ", "), "] },")
plan_lines <- vapply(seq_len(nrow(plans)), function(i) with(plans[i, ],
  fmt_plan(company, plan, usd_per_month, team == "yes", plan_models[[plan_id]])), "")
# Free plans that are not in data/2026/plans_2026.csv, kept from the earlier estimate (assumed):
extra <- c(fmt_plan("Google", "Gemini Free", 0, FALSE, m("gemini-4-hydrogen", 5, "gemini-3-8-flash", 300)),
           fmt_plan("DeepSeek", "DeepSeek (free app)", 0, FALSE, m("deepseek-v4-1-flash", 999)),
           fmt_plan("Meta", "Meta AI (free)", 0, FALSE, m("muse-spark-1-3", 100)))
board <- unique(models$arena_date)
stopifnot(length(board) == 1)

js <- c(
  "// 2026 SCENARIO — GENERATED by code/10_export_scenario2026.R from data/2026/ (do not edit by hand).",
  "// Real (copied from the official pages): LMArena text score, API prices per 1M tokens, plan prices.",
  "// Estimated (marked \"est.\" in the app): the regression of each model and the messages a day in each plan.",
  "// Our measured votes end in July 2025. Nothing here enters the accuracy tests.",
  "//",
  "// How a 2026 model is estimated (code/08_arena_scale_2026.R):",
  paste0("//   1. Bradley–Terry on our 77,843 votes puts every 2025 model on a points scale, anchored at Gemini 2.5 Pro = ", slope$anchor_score, " (its score on the official board of ", board, "). -> proxyScore below."),
  "//   2. Our raw votes spread models wider than the board (it adjusts for answer length and style):",
  paste0("//      1 point on the board = ", num(slope$slope), " points in our votes, fitted on DeepSeek R1 0528 and Gemini 2.5 Flash."),
  "//   3. A 2026 model keeps the 11-trait pattern of its closest 2025 model (\"proxy\") and is moved up by",
  "//      shift (log-odds) = (anchor + (score - anchor) / slope - proxyScore) × ln(10) / 400.",
  "//   GLM and MiMo have no 2025 model in our votes: they borrow an open-weight model.",
  "//   Plans: messages a day are ASSUMED (no company publishes them); Gemini Free, DeepSeek free and Meta AI free are kept from the earlier estimate.",
  "window.SCENARIO = {",
  paste0("  asOf: ", q(paste0("official LMArena text board, ", format(as.Date(board), "%b %-d %Y"))), ","),
  paste0("  scale: { anchor: ", slope$anchor_score, ", slope: ", format(round(slope$slope, 3), nsmall = 3), " },"),
  "  models: [", mod_lines, "  ],",
  "  // Consumer and team plans: [model id, messages a day before the limit] (assumed). Prices are list prices.",
  "  plans: [", plan_lines, extra, "  ],", "};")
writeLines(js, "app/scenario2026.js")
cat("Wrote app/scenario2026.js:", nrow(models), "models,", nrow(plans) + length(extra), "plans\n")
