# =============================================================================
# 05_robustness.R  --  Do the conclusions survive other reasonable choices?
# =============================================================================
# 1. Ties as half a win (0.5, quasibinomial) instead of leaving them out.
# 2. Predict the FUTURE: train on April-June, test on July (time split).
# 3. More pre-answer predictors: language, prompt length, multi-turn chats.
# 4. Dark data: how much would information we DON'T have before answering
#    (answer length) add? Shown only to size the missing data; it can NOT be
#    used to choose a model, because it only exists after the answer is written.
# Output: code/output/05_robustness.csv
# =============================================================================
if (!exists("oos")) source("code/03_validate.R")

cv_auc <- function(rows_fit, formula, family = binomial, extra = NULL) {
  aucs <- sapply(1:5, function(k) {
    tr <- rows_fit[rows_fit$fold != k, ]; te <- model_data[model_data$fold == k & model_data$side == "a", ]
    te_b <- model_data[model_data$fold == k & model_data$side == "b", ]
    te_b <- te_b[match(te$id, te_b$id), ]
    if (!is.null(extra)) { te <- extra(te); te_b <- extra(te_b); tr <- extra(tr) }
    f <- setNames(lapply(models, function(m) suppressWarnings(glm(formula, family, tr[tr$model == m, ]))), models)
    ea <- eta_48(f, te); eb <- eta_48(f, te_b)
    auc_of(te$won, plogis(ea - eb))
  })
  mean(aucs)
}
rows <- data.frame()
add <- function(check, value, note) rows <<- rbind(rows, data.frame(check, value, note))
add("Main: 48 regressions, 0/1, 5-fold AUC per vote", mean(level_a$auc_48[1:5]), "reference")

# 1. Ties = 0.5 (fit on decisive + tie votes, evaluated on the same decisive votes)
half <- long[!long$flagged, ]; half$fold <- folds$fold[match(half$id, folds$id)]; half$won <- half$won_half
add("Ties counted as 0.5 (quasibinomial)", cv_auc(half, formula_48, quasibinomial), "same conclusion: ties do not change the result")

# 2. Time split: fit April-June, test July (only AI models present in training)
tr <- model_data[model_data$month < 7, ]; te <- model_data[model_data$month == 7, ]
te <- te[te$model %in% tr$model & te$rival %in% tr$model, ]
f <- setNames(lapply(models, function(m) if (any(tr$model == m)) glm(formula_48, binomial, tr[tr$model == m, ]) else NULL), models)
f <- f[!vapply(f, is.null, logical(1))]
eta_t <- function(rows, who) { out <- numeric(nrow(rows)); for (m in names(f)) { i <- rows[[who]] == m; if (any(i)) out[i] <- predict(f[[m]], rows[i, ]) }; out }
ta <- te[te$side == "a", ]; p_jul <- plogis(eta_t(ta, "model") - eta_t(ta, "rival"))
wr <- tapply(tr$won, tr$model, mean); p_jul_base <- plogis(qlogis(wr[ta$model]) - qlogis(wr[ta$rival]))
add("July (future) accuracy, 48 regressions", mean((p_jul > .5) == ta$won), paste(nrow(ta), "July votes"))
add("July (future) accuracy, general ranking", mean((p_jul_base > .5) == ta$won), "baseline")
add("July (future) AUC, 48 regressions", auc_of(ta$won, p_jul), "")
add("July (future) AUC, general ranking", auc_of(ta$won, p_jul_base), "")

# 3. Extra pre-answer predictors
info <- raw[, c("id", "language", "sum_user_tokens", "turns", "answer_a_tokens", "answer_b_tokens")]
top_lang <- names(sort(table(info$language), decreasing = TRUE))[1:5]
extra <- function(d) {
  i <- info[match(d$id, info$id), ]
  d$lang <- factor(ifelse(i$language %in% top_lang, i$language, "other"), levels = c(top_lang, "other"))
  d$log_prompt <- log1p(i$sum_user_tokens); d$multi_turn <- i$turns > 1
  mine <- ifelse(d$side == "a", i$answer_a_tokens, i$answer_b_tokens)
  theirs <- ifelse(d$side == "a", i$answer_b_tokens, i$answer_a_tokens)
  d$longer_answer <- log1p(mine) - log1p(theirs)       # ONLY known after answering
  d
}
f_more <- update(formula_48, . ~ . + lang + log_prompt + multi_turn)
add("+ language, prompt length, multi-turn (pre-answer)", cv_auc(model_data, f_more, extra = extra),
    "adds almost nothing: the missing signal is not in the question metadata")
f_len <- update(formula_48, . ~ . + longer_answer)
add("DARK DATA ONLY: + answer length difference (after answering)", cv_auc(model_data, f_len, extra = extra),
    "not usable to choose a model; shows the decisive information is in the answers")

write.csv(rows, "code/output/05_robustness.csv", row.names = FALSE)
cat("05 robustness:\n"); print(transform(rows, value = round(value, 4))[, 1:2], row.names = FALSE)
