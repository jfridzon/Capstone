# =============================================================================
# 09_check_app.R  --  Check that every number the app shows comes from code/output/
# =============================================================================
# The app (app/) does no statistics of its own. Its numbers live in two places:
#   app/data.js          written by 07_export_app.R  (measured: 2025 votes)
#   app/scenario2026.js  written by 10_export_scenario2026.R from data/2026/  (real 2026 scores and prices; estimated regressions)
# This script reads both and compares them with the CSV files in code/output/
# (the official results). It also recomputes the headline numbers and the savings
# shown in the Plan tab. Every check prints PASS or FAIL; the script stops with an
# error if any check fails, and saves the full list in code/output/09_check_app.csv.
#
# 00_run_all.R runs it last. It only reads files, so it can also be run alone:
#   source("code/09_check_app.R")
# Needs: jsonlite
# =============================================================================
suppressPackageStartupMessages(library(jsonlite))
out <- function(f) read.csv(file.path("code/output", f), check.names = FALSE)
checks <- data.frame(check = character(), expected = character(), found = character(), ok = logical())
add <- function(check, expected, found, ok) {
  checks[nrow(checks) + 1, ] <<- list(check, as.character(expected), as.character(found), isTRUE(ok))
}
near <- function(a, b, tol = 1e-5) length(a) == length(b) && !anyNA(a) && !anyNA(b) && all(abs(a - b) <= tol)
cmp <- function(check, app, csv, tol = 1e-5) {          # app value(s) vs. CSV value(s)
  add(check, paste(signif(csv[1:min(3, length(csv))], 5), collapse = " "), paste(signif(app[1:min(3, length(app))], 5), collapse = " "), near(app, csv, tol))
}

# ---- read app/data.js -------------------------------------------------------
js <- readLines("app/data.js", warn = FALSE)
D <- fromJSON(sub(";$", "", sub("^window.ARENA = ", "", js[grepl("^window.ARENA", js)])), simplifyVector = TRUE, simplifyDataFrame = TRUE)
preds <- D$predictors
M <- D$models

# ---- 1. data funnel ---------------------------------------------------------
st <- out("01_data_steps.csv")
cmp("Data funnel (5 steps)", D$steps$votes, st$votes, 0)

# ---- 2. the 48 regressions: coefficients, standard errors, p-values ---------
co <- out("02_coefficients.csv")
terms <- c("(Intercept)", preds)
for (what in c("estimate", "std_error", "p_value")) {
  app <- unlist(lapply(seq_len(nrow(M)), function(i) switch(what, estimate = M$beta[[i]], std_error = M$se[[i]], p_value = M$p[[i]])))
  csv <- unlist(lapply(M$id, function(m) { d <- co[co$model == m, ]; d[[what]][match(terms, d$term)] }))
  cmp(paste("48 x 12 regression", what), app, csv, 1e-5)
}
sg <- out("02_significance.csv"); sg <- sg[match(M$id, sg$model), ]
cmp("Votes per model", M$votes, sg$votes, 0)
cmp("Wins per model", M$wins, sg$wins, 0)
add("Models significant after Holm correction", sum(sg$p_holm < 0.05), D$significance$models_significant, D$significance$models_significant == sum(sg$p_holm < 0.05))
add("Joint chi-square of the 11 traits", round(sum(sg$lr_chisq)), round(D$significance$pooled_chisq), round(sum(sg$lr_chisq)) == round(D$significance$pooled_chisq))
add("Joint degrees of freedom (11 x 48)", 11 * 48, D$significance$pooled_df, D$significance$pooled_df == 11 * 48)

# ---- 3. prices and cost per answer ------------------------------------------
pc <- out("06_prices_cost.csv"); pc <- pc[match(M$id, pc$model), ]
ok_na <- function(a, b, tol) all(is.na(a) == is.na(b)) && near(a[!is.na(a)], b[!is.na(b)], tol)   # NA = no public price
for (v in list(c("cost1000", "usd_per_1000_answers", 1e-4), c("priceIn", "usd_in_per_1m", 1e-9), c("priceOut", "usd_out_per_1m", 1e-9))) {
  a <- as.numeric(M[[v[1]]])
  add(paste("Price table:", v[1]), "same as 06_prices_cost.csv", "app value", ok_na(a, pc[[v[2]]], as.numeric(v[3])))
}
cmp("Median answer tokens", M$answerTokens, pc$median_answer_tokens, 0)

# ---- 4. validation: per vote, per model (48 x 7), per task ------------------
pv <- out("03_A_per_vote.csv")
vote <- D$vote; vote <- vote[match(c(pv$fold), vote$fold), ]
for (col in c("auc_48", "auc_general", "accuracy_48", "logloss_48", "brier_48")) cmp(paste("Per-vote", col, "(5 folds + pooled)"), vote[[col]], pv[[col]], 1e-6)
for (kind in c("match", "question_only")) {
  csv <- out(paste0("03_B_auc_48x7_", kind, ".csv")); csv <- csv[match(M$id, csv$model), -1]
  app <- do.call(rbind, if (kind == "match") M$aucMatch else M$aucQuestion)
  cmp(paste("48 x 7 AUC table,", kind), as.vector(app), as.vector(as.matrix(csv)), 1e-4)
  cmp(paste("48 x 7 column means,", kind), D$auc48[[if (kind == "match") "match" else "question"]], colMeans(csv), 1e-4)
}
cb <- out("03_A_calibration.csv"); cmp("Calibration (10 bins)", c(D$calibration$predicted, D$calibration$observed, D$calibration$votes), c(cb$predicted, cb$observed, cb$votes), 1e-6)
cf <- out("03_A_confidence.csv"); cmp("Accuracy by confidence", c(D$confidence$share_of_votes, D$confidence$accuracy), c(cf$share_of_votes, cf$accuracy), 1e-6)
cm <- out("03_A_confusion_and_ceiling.csv")
add("Confusion matrix", paste(cm$X0[1], cm$X1[1], cm$X0[2], cm$X1[2]), paste(D$confusion$tn, D$confusion$fn, D$confusion$fp, D$confusion$tp), near(c(D$confusion$tn, D$confusion$fn, D$confusion$fp, D$confusion$tp), c(cm$X0[1], cm$X1[1], cm$X0[2], cm$X1[2]), 0))
cmp("Noise ceiling (mean, sd)", c(D$ceiling$mean, D$ceiling$sd), c(cm$ceiling_auc_mean[1], cm$ceiling_auc_sd[1]), 1e-6)
tk <- out("03_C_per_task.csv"); cmp("Per-task metrics", c(D$task$task_aware_48, D$task$general_ranking), c(tk$task_aware_48, tk$general_ranking), 1e-6)
bg <- out("04_big_model.csv"); cmp("Big Bradley-Terry model, AUC per fold", D$big$auc_big_01, bg$auc_big_01, 1e-6)
rb <- out("05_robustness.csv"); cmp("Robustness checks (8 values)", D$robustness$value, rb$value, 1e-6)

# ---- 5. numbers typed in the app text (they must match the outputs) ---------
oc <- unlist(D$insights$outcomes)
add("'77,843 votes' in the app text", st$votes[5], 77843, st$votes[5] == 77843)
add("'135,634 raw votes' in the app text", st$votes[1], 135634, st$votes[1] == 135634)
add("'106,602 first votes (ties included)' in the app text", sum(oc), 106602, sum(oc) == 106602)
add("'48 AI models' in the app text", nrow(sg), 48, nrow(sg) == 48)

# ---- 6. headline numbers in PROYECTO.md -------------------------------------
pm <- D$vote[D$vote$fold == "pooled", ]
add("Per-task AUC 0.966 vs 0.956", "0.966 / 0.956", paste(round(tk$task_aware_48[1], 3), round(tk$general_ranking[1], 3)), round(tk$task_aware_48[1], 3) == 0.966 && round(tk$general_ranking[1], 3) == 0.956)
add("Pairs in the right order 90.7%", 0.907, round(tk$task_aware_48[3], 3), round(tk$task_aware_48[3], 3) == 0.907)
add("Mean 48 x 7 AUC 0.638, all above 0.60", "0.638 / 48", paste(round(D$auc48$match[6], 3), sum(sapply(M$aucMatch, `[`, 6) > 0.6)), round(D$auc48$match[6], 3) == 0.638 && all(sapply(M$aucMatch, `[`, 6) > 0.6))
add("Per-vote AUC 0.689 vs 0.684", "0.689 / 0.684", paste(round(pm$auc_48, 3), round(pm$auc_general, 3)), round(pm$auc_48, 3) == 0.689 && round(pm$auc_general, 3) == 0.684)
add("Noise ceiling about 0.70", "0.70", round(D$ceiling$mean, 3), abs(D$ceiling$mean - 0.70) < 0.01)
c70 <- cf[abs(cf$min_confidence - 0.7) < 1e-9, ]
add("75% accurate when at least 70% confident, on 30% of votes", "0.75 / 0.30", paste(round(c70$accuracy, 2), round(c70$share_of_votes, 2)), round(c70$accuracy, 2) == 0.75 && round(c70$share_of_votes, 2) == 0.30)
add("July test accuracy 65.2% vs 64.5%", "0.652 / 0.645", paste(round(rb$value[3], 3), round(rb$value[4], 3)), round(rb$value[3], 3) == 0.652 && round(rb$value[4], 3) == 0.645)
add("Big model AUC 0.691 (mean of folds)", 0.691, round(mean(bg$auc_big_01), 3), round(mean(bg$auc_big_01), 3) == 0.691)
add("Ties as 0.5: AUC 0.6895; extra predictors 0.6897; dark data 0.705", "0.6895 / 0.6897 / 0.705", paste(round(rb$value[2], 4), round(rb$value[7], 4), round(rb$value[8], 3)), round(rb$value[2], 4) == 0.6895 && round(rb$value[7], 4) == 0.6897 && round(rb$value[8], 3) == 0.705)
add("26 of 48 models significant", 26, sum(sg$p_holm < 0.05), sum(sg$p_holm < 0.05) == 26)

# ---- 7. 2026 scenario: scale, proxies, scores -------------------------------
sc_txt <- readLines("app/scenario2026.js", warn = FALSE)
slope <- out("08_scale_slope.csv"); scale <- out("08_arena_scale.csv")
num <- function(pat, x = sc_txt) as.numeric(sub(pat, "\\1", regmatches(x, regexpr(pat, x))))
add("2026 scale: anchor (Gemini 2.5 Pro) and slope", paste(slope$anchor_score, round(slope$slope, 3)), paste(num(".*anchor: ([0-9.]+).*", sc_txt[grepl("scale:", sc_txt)]), num(".*slope: ([0-9.]+).*", sc_txt[grepl("scale:", sc_txt)])),
    num(".*anchor: ([0-9.]+).*", sc_txt[grepl("scale:", sc_txt)]) == slope$anchor_score && num(".*slope: ([0-9.]+).*", sc_txt[grepl("scale:", sc_txt)]) == round(slope$slope, 3))
ml <- sc_txt[grepl("^\\s*\\{ id: \"", sc_txt) & grepl("proxy:", sc_txt) & grepl("priceIn:", sc_txt)]
field <- function(l, f, num = TRUE) { r <- sub(paste0(".*", f, ": ", if (num) "([0-9.]+)" else "\"([^\"]*)\"", ".*"), "\\1", l); if (num) as.numeric(r) else r }
S <- data.frame(id = field(ml, "id", FALSE), name = field(ml, "name", FALSE), company = field(ml, "company", FALSE), score = field(ml, "score"), priceIn = field(ml, "priceIn"), priceOut = field(ml, "priceOut"),
                proxy = field(ml, "proxy", FALSE), proxyScore = field(ml, "proxyScore"), stringsAsFactors = FALSE)
real26 <- read.csv("data/2026/models_2026.csv", stringsAsFactors = FALSE)
add("2026 scenario: one model per row of data/2026/models_2026.csv", nrow(real26), nrow(S), nrow(S) == nrow(real26) && setequal(S$id, real26$model_id))
r26m <- real26[match(S$id, real26$model_id), ]
add("2026 scores = official board scores in data/2026/models_2026.csv", "all equal", paste(sum(S$score == r26m$arena_text_score), "of", nrow(S)), all(S$score == r26m$arena_text_score))
add("2026 API prices (input and output) = data/2026/models_2026.csv", "all equal", paste(sum(abs(S$priceIn - r26m$input_usd_per_1m) < 1e-3 & abs(S$priceOut - r26m$output_usd_per_1m) < 1e-3), "of", nrow(S)),
    all(abs(S$priceIn - r26m$input_usd_per_1m) < 1e-3 & abs(S$priceOut - r26m$output_usd_per_1m) < 1e-3))
pl_txt <- sc_txt[grepl("^\\s*\\{ co: \"", sc_txt)]
real_pl <- read.csv("data/2026/plans_2026.csv", stringsAsFactors = FALSE)
pl_price <- field(pl_txt, "price"); pl_name <- field(pl_txt, "name", FALSE)
add("2026 plan names and monthly prices = data/2026/plans_2026.csv (3 free plans kept from the earlier estimate)", paste(nrow(real_pl), "+ 3"),
    paste(sum(pl_name %in% real_pl$plan), "+", sum(!pl_name %in% real_pl$plan)),
    all(real_pl$plan %in% pl_name) && length(pl_name) == nrow(real_pl) + 3 && all(abs(pl_price[match(real_pl$plan, pl_name)] - real_pl$usd_per_month) < 1e-3))
add("2026 proxy exists in the 48 models", "all", paste(sum(S$proxy %in% M$id), "of", nrow(S)), all(S$proxy %in% M$id))
true_proxy <- scale$arena_score_2025[match(S$proxy, scale$model)]
add("2026 proxyScore = 2025 Arena score in 08_arena_scale.csv", "all within 0.1", paste("max diff", max(abs(true_proxy - S$proxyScore))), near(true_proxy, S$proxyScore, 0.1))
sck <- out("08_scale_check.csv")
add("Slope check: 2 models in the fit, 2 only as a test (same official board)", paste(sck$model, collapse = ", "), paste(sck$lmarena_2026_11_22, collapse = ", "), nrow(sck) == 4 && sum(sck$used_in_fit) == 2)

# ---- 8. Plan tab: monthly savings from routing each task to its own model ----
# Same rules as app.js (planBase): pool = priced models with 100+ July votes; for each task,
# send it to the cheapest model whose win chance is within `tol` of the best; compare with the
# best single model for the whole mix. Default mix: 40% coding, 30% expert, 10% each math, writing, chat.
plogis <- function(x) 1 / (1 + exp(-x))
ALLT <- c("complexity", "creativity", "domain_knowledge", "problem_solving", "real_world", "specificity", "technical_accuracy")
bits <- function(tr) as.numeric(preds %in% tr)
tasks <- list(coding = bits(c("is_code", ALLT)), math = D$presets$bits[[which(D$presets$feature == "math")]],
              writing = D$presets$bits[[which(D$presets$feature == "creative_writing")]], expert = bits(ALLT), simple = bits(character()))
w <- c(coding = .40, math = .10, writing = .10, expert = .30, simple = .10)
cost_of <- function(i) M$cost1000[i]
route_saving <- function(beta, cost, tol, center = NULL) {          # beta: models x 12 matrix
  eta <- function(x) as.vector(beta %*% c(1, x)) - if (is.null(center)) 0 else center(x)
  P <- sapply(tasks, function(x) plogis(eta(x)))                      # models x tasks
  routed <- sapply(names(tasks), function(t) { p <- P[, t]; ok <- which(p >= max(p) - tol - 1e-9); ok[order(cost[ok], -p[ok])][1] })
  c_routed <- sum(w * cost[routed]); p_routed <- sum(w * P[cbind(routed, seq_along(routed))])
  one <- which.max(as.vector(P %*% w)); c_one <- cost[one]; p_one <- sum(w * P[one, ])
  list(saving = 1 - c_routed / c_one, p_routed = p_routed, p_one = p_one)
}
B25 <- do.call(rbind, M$beta); pool25 <- which(!is.na(M$cost1000) & M$julyVotes >= 100)
r25 <- route_saving(B25[pool25, ], M$cost1000[pool25], 0.10)
add("Plan tab, 2025: saving when accepting 10 points worse (PROYECTO.md: ~73%)", "0.73", round(r25$saving, 3), abs(r25$saving - 0.73) < 0.01)

# 2026 estimate = regression of the 2025 proxy, intercept moved to the real 2026 score; win chance centered on the average 2026 model
ref <- which(M$id == "gemini-2.5-pro"); prompt_tok <- (M$cost1000[ref] * 1000 - M$answerTokens[ref] * M$priceOut[ref]) / M$priceIn[ref]
shift <- ((slope$anchor_score + (S$score - slope$anchor_score) / round(slope$slope, 3)) - S$proxyScore) * log(10) / 400
B26 <- B25[match(S$proxy, M$id), , drop = FALSE]; B26[, 1] <- B26[, 1] + shift
pin <- S$priceIn; pout <- S$priceOut; ans <- M$answerTokens[match(S$proxy, M$id)]
cost26 <- (prompt_tok * pin + ans * pout) / 1e6 * 1000
center <- function(x) mean(as.vector(B26 %*% c(1, x)))
r26 <- route_saving(B26, cost26, 0.10, center)
add("Plan tab, 2026 estimate: saving when accepting 10 points worse (PROYECTO.md: ~79%)", "0.79", round(r26$saving, 3), abs(r26$saving - 0.79) < 0.01)
add("Plan tab, 2026: win chance 68% -> 62% (PROYECTO.md)", "0.68 / 0.62", paste(round(r26$p_one, 2), round(r26$p_routed, 2)), round(r26$p_one, 2) == 0.68 && round(r26$p_routed, 2) == 0.62)
cat("   (Plan tab savings: 2025 ", round(100 * r25$saving, 1), "%, 2026 ", round(100 * r26$saving, 1), "%)\n", sep = "")

# ---- report -----------------------------------------------------------------
write.csv(checks, "code/output/09_check_app.csv", row.names = FALSE)
for (i in seq_len(nrow(checks))) cat(if (checks$ok[i]) "PASS  " else "FAIL  ", checks$check[i], if (!checks$ok[i]) paste0("  [expected ", checks$expected[i], " | found ", checks$found[i], "]") else "", "\n", sep = "")
cat("\n", sum(checks$ok), " of ", nrow(checks), " checks passed\n", sep = "")
if (!all(checks$ok)) stop("Some numbers in the app do not match code/output/. See the FAIL lines above.")
cat("ALL CHECKS PASSED\n")
