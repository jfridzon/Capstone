# =============================================================================
# 07_export_app.R  --  Write every number the app shows into app/data.js
# =============================================================================
# The app (app/index.html) does no statistics of its own: it reads this file.
# For any 0/1 question profile it applies the SAME formula as R:
#   eta_m = b0 + sum_k b_k * x_k ;  preference score = plogis(eta_m)
#   P(A beats B) = plogis(eta_A - eta_B)
#   95% interval of the score: plogis(eta_m +/- 1.96 * sqrt(x' V x)), V = vcov(glm)
# Run order: 01 -> 06, then this script (00_run_all.R does it all).
# =============================================================================
if (!exists("cost")) source("code/06_prices_value.R")
for (s in c("level_a", "big", "rows")) if (!exists(s)) stop("run 03, 04 and 05 first (00_run_all.R)")
source("code/display_names.R")
suppressPackageStartupMessages(library(jsonlite))

# Preset tasks for the app = the most common real question profile containing each feature
q <- votes[votes$decisive & !votes$flagged, predictors]
key <- apply(q, 1, function(r) paste(as.integer(r), collapse = ""))
preset <- function(feature) {
  k <- names(sort(table(key[q[[feature]]]), decreasing = TRUE))[1]
  list(feature = feature, bits = as.integer(strsplit(k, "")[[1]]), share = mean(key[q[[feature]]] == k),
       questions = sum(q[[feature]]))
}
profile_counts <- sort(table(key), decreasing = TRUE)


# ---- Insights: who asks what, and who wins (descriptive, for the Insights tab) ----
dv <- votes[votes$decisive & !votes$flagged, ]
company_of <- setNames(cost$company, cost$model)
X <- sapply(dv[predictors], as.numeric)
n_traits <- rowSums(X)
info <- raw[match(dv$id, raw$id), c("answer_a_tokens", "answer_b_tokens", "sum_user_tokens")]
longer_a <- info$answer_a_tokens > info$answer_b_tokens
same_len <- info$answer_a_tokens == info$answer_b_tokens
apps <- long[!long$flagged, ]
apps$company <- company_of[apps$model]
top_co <- names(sort(table(apps$company), decreasing = TRUE))[1:6]
apps$co6 <- ifelse(apps$company %in% top_co, apps$company, "Other")
mshare <- prop.table(table(apps$month, apps$co6), 1)
dec <- apps[apps$decisive, ]
insights <- list(
  questions = nrow(dv),
  prevalence = setNames(as.list(round(colMeans(X), 4)), predictors),
  traitsPerQuestion = as.list(as.integer(table(factor(pmin(n_traits, 11), levels = 0:11)))),
  traitCorr = round(unname(cor(X)), 3),
  outcomes = as.list(table(votes$winner[!votes$flagged])),
  # share of decisive votes (answers of different length) won by the longer answer
  longerWins = round(mean(((dv$winner == "model_a") == longer_a)[!same_len], na.rm = TRUE), 4),
  monthly = lapply(sort(unique(apps$month)), function(mo) list(
    month = mo, votes = sum(votes$month == mo & !votes$flagged),
    share = as.list(round(mshare[as.character(mo), ], 4)),
    traits = as.list(round(colMeans(X[dv$month == mo, , drop = FALSE]), 4)))),
  companies = lapply(names(sort(table(dec$company), decreasing = TRUE)), function(co) {
    d <- dec[dec$company == co, ]
    list(company = co, models = length(unique(d$model)), games = nrow(d), winRate = round(mean(d$won), 4))
  }))
cat("07 insights: longer answer wins", round(100 * insights$longerWins, 1), "% of decisive votes\n")

mods <- lapply(models, function(m) {
  f <- fits_48[[m]]; c0 <- cost[cost$model == m, ]; s0 <- significance[significance$model == m, ]
  list(id = m, name = unname(display_names[m]), company = c0$company,
       beta = unname(round(coef(f), 6)), se = unname(round(sqrt(diag(vcov(f))), 6)),
       vcov = round(unname(vcov(f)), 8), p = unname(round(summary(f)$coefficients[, 4], 6)),
       votes = s0$votes, wins = s0$wins, winRate = round(s0$win_rate, 4), lrP = signif(s0$p_holm, 3),
       priceIn = c0$usd_in_per_1m, priceOut = c0$usd_out_per_1m, cost1000 = round(c0$usd_per_1000_answers, 4),
       answerTokens = c0$median_answer_tokens, reasoning = c0$reasoning == "si",
       officialPrice = c0$official_price == "si", priceDate = c0$price_date, priceSource = c0$price_source,
       julyVotes = sum(votes$month == 7 & (votes$model_a == m | votes$model_b == m)),
       aucQuestion = unname(round(unlist(auc48_labels[auc48_labels$model == m, -1]), 4)),
       aucMatch = unname(round(unlist(auc48_match[auc48_match$model == m, -1]), 4)))
})
data <- list(
  generated = format(Sys.time(), "%Y-%m-%d %H:%M"), predictors = predictors,
  steps = steps, models = mods,
  presets = lapply(predictors, preset),
  commonProfiles = lapply(head(names(profile_counts), 12), function(k) list(bits = as.integer(strsplit(k, "")[[1]]), n = as.integer(profile_counts[k]))),
  vote = level_a, calibration = calibration, confidence = selective,
  confusion = list(tn = cm["0", "0"], fp = cm["1", "0"], fn = cm["0", "1"], tp = cm["1", "1"],
                   precision = precision, recall = recall),
  ceiling = list(mean = mean(ceiling_auc), sd = sd(ceiling_auc)),
  task = level_c, big = big, robustness = rows,
  significance = list(models_significant = sum(significance$p_holm < 0.05),
                      pooled_chisq = sum(significance$lr_chisq), pooled_df = 11 * 48),
  insights = insights,
  auc48 = list(question = round(colMeans(auc48_labels[, -1]), 4), match = round(colMeans(auc48_match[, -1]), 4)))
dir.create("app", showWarnings = FALSE)
writeLines(c("// Generated by code/07_export_app.R. Do not edit by hand.",
             paste0("window.ARENA = ", toJSON(data, auto_unbox = TRUE, digits = NA, na = "null", dataframe = "rows"), ";")),
           "app/data.js", useBytes = TRUE)
cat("07 export: app/data.js written (", round(file.size("app/data.js") / 1024), "KB )\n")
