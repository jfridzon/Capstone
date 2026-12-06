# =============================================================================
# 03_validate.R  --  How accurate is it? 5-fold cross-validation
# =============================================================================
# Every number here is OUT OF SAMPLE: the votes being predicted were never used
# to fit the regressions that predict them.
#
# Folds: 5 random groups of voting SESSIONS (seed 2026). A session never sits in
# two folds, so a person's vote can't be "seen" in training and tested later.
# Folds file: R/resultados/auc/folds_5.csv (the same one the whole team used).
#
# Three levels of accuracy, from hardest to the one a business actually uses:
#   A. One vote      : which of the 2 AI models wins this single vote?
#   B. One AI model  : professor's 48 x 7 AUC table (5 folds + mean + all data)
#   C. One task      : which AI models win most matchups on this kind of task?
#
# Baseline to beat everywhere: the GENERAL RANKING (each AI model's overall win
# rate, ignoring the question) = what a standard leaderboard does.
# =============================================================================
if (!exists("fits_48")) source("code/02_fit_48_regressions.R")
suppressPackageStartupMessages(library(pROC))

folds_file <- "R/resultados/auc/folds_5.csv"
make_folds <- function(v, k = 5, seed = 2026) {          # recipe used to create the file
  sessions <- sort(unique(v$evaluation_session_id)); set.seed(seed)
  f <- setNames(sample(rep_len(1:k, length(sessions))), sessions)
  data.frame(id = v$id, fold = unname(f[v$evaluation_session_id]))
}
folds <- if (file.exists(folds_file)) read.csv(folds_file, stringsAsFactors = FALSE) else make_folds(votes)
model_data$fold <- folds$fold[match(model_data$id, folds$id)]
stopifnot(!anyNA(model_data$fold),
          all(tapply(model_data$fold, model_data$session, function(f) length(unique(f))) == 1))

auc_of <- function(y, s) if (length(unique(y)) < 2) NA_real_ else
  as.numeric(auc(roc(y, s, levels = c(0, 1), direction = "<", quiet = TRUE)))
logloss <- function(p, y) -mean(y * log(p) + (1 - y) * log(1 - p))

# --- Out-of-sample predictions for every row -----------------------------------
oos <- list()
for (k in 1:5) {
  train <- model_data[model_data$fold != k, ]
  test  <- model_data[model_data$fold == k, ]
  f <- fit_48(train)
  test$eta_own   <- eta_48(f, test, "model")        # this AI model's strength on this question
  test$eta_rival <- eta_48(f, test, "rival")        # the rival's strength on the same question
  wr <- tapply(train$won, train$model, mean)        # general ranking, from training folds only
  test$base_own <- qlogis(wr[test$model]); test$base_rival <- qlogis(wr[test$rival])
  oos[[k]] <- test
}
oos <- do.call(rbind, oos)
oos$p_task  <- plogis(oos$eta_own - oos$eta_rival)  # P(this model beats this rival | question)
oos$p_base  <- plogis(oos$base_own - oos$base_rival)
oos$pref    <- plogis(oos$eta_own)                  # preference score vs the average rival
oos$pref_base <- plogis(oos$base_own)

# ===== A. One vote (row of side "a" = 1 row per vote) =========================
va <- oos[oos$side == "a", ]
level_a <- do.call(rbind, lapply(c(1:5, 0), function(k) {
  d <- if (k == 0) va else va[va$fold == k, ]
  data.frame(fold = if (k == 0) "pooled" else as.character(k), votes = nrow(d),
             auc_48 = auc_of(d$won, d$p_task), auc_general = auc_of(d$won, d$p_base),
             accuracy_48 = mean((d$p_task > .5) == d$won), accuracy_general = mean((d$p_base > .5) == d$won),
             logloss_48 = logloss(d$p_task, d$won), logloss_general = logloss(d$p_base, d$won),
             brier_48 = mean((d$p_task - d$won)^2), brier_general = mean((d$p_base - d$won)^2))
}))
delong <- roc.test(roc(va$won, va$p_task, quiet = TRUE), roc(va$won, va$p_base, quiet = TRUE),
                   method = "delong", paired = TRUE)
level_a$delong_p_pooled <- delong$p.value

# Calibration: when the model says 70%, does it happen 70% of the time?
va$bin <- cut(va$p_task, seq(0, 1, 0.1), include.lowest = TRUE)
calibration <- aggregate(cbind(predicted = p_task, observed = won) ~ bin, va, mean)
calibration$votes <- as.vector(table(va$bin)[as.character(calibration$bin)])

# Confidence: accuracy when the tool is at least c% sure
va$conf <- pmax(va$p_task, 1 - va$p_task)
selective <- do.call(rbind, lapply(c(.5, .6, .65, .7, .75, .8), function(c) {
  d <- va[va$conf >= c, ]
  data.frame(min_confidence = c, share_of_votes = nrow(d) / nrow(va),
             accuracy = mean((d$p_task > .5) == d$won))
}))

# Confusion matrix at a 0.5 threshold (professor, 11/16)
pred <- as.integer(va$p_task > 0.5)
confusion <- as.data.frame.matrix(table(predicted_A_wins = pred, actual_A_wins = va$won))
cm <- table(pred, va$won)
precision <- cm["1", "1"] / sum(cm["1", ]); recall <- cm["1", "1"] / sum(cm[, "1"])

# Noise ceiling: if our probabilities were EXACTLY the truth, what AUC would a
# perfect model get? Simulate the votes 200 times from the predicted probabilities.
set.seed(1)
ceiling_auc <- replicate(200, { y <- rbinom(nrow(va), 1, va$p_task); auc_of(y, va$p_task) })

# ===== B. One AI model: the 48 x 7 table ======================================
per_model <- function(score_col) {
  t <- do.call(rbind, lapply(models, function(m) {
    d <- oos[oos$model == m, ]
    row <- sapply(1:5, function(k) auc_of(d$won[d$fold == k], d[[score_col]][d$fold == k]))
    data.frame(model = m, Fold_1 = row[1], Fold_2 = row[2], Fold_3 = row[3], Fold_4 = row[4],
               Fold_5 = row[5], Mean_CV = mean(row))
  }))
  t
}
# Version 1 (what the team showed on 11/16): the model's own score only. It ignores
# WHO the rival was, and the rival is random, so most of the outcome is unexplained.
auc48_labels <- per_model("pref")
# Version 2: the same 48 regressions, scored the way a match is actually decided:
# my strength on this question MINUS my rival's strength on the same question.
auc48_match  <- per_model("p_task")
# "All data" column = in-sample (fit and score on everything), as the professor asked
model_data$eta_own_all   <- eta_48(fits_48, model_data, "model")
model_data$eta_rival_all <- eta_48(fits_48, model_data, "rival")
all_data <- sapply(models, function(m) { d <- model_data[model_data$model == m, ]
  c(labels = auc_of(d$won, d$eta_own_all), match = auc_of(d$won, d$eta_own_all - d$eta_rival_all)) })
auc48_labels$All_data <- all_data["labels", models]
auc48_match$All_data  <- all_data["match", models]

# ===== C. One task: what a business decides ===================================
# Cell = (AI model, type of question, fold) with 50+ held-out rows. Compare the
# predicted win rate with the win rate actually observed in the held-out votes.
groups <- c(list(all_questions = rep(TRUE, nrow(oos))),
            lapply(setNames(predictors, predictors), function(p) oos[[p]]))
cells <- do.call(rbind, lapply(names(groups), function(g) {
  d <- oos[groups[[g]], ]
  a <- aggregate(cbind(observed = won, predicted = pref, predicted_general = pref_base) ~ model + fold, d, mean)
  a$n <- aggregate(won ~ model + fold, d, length)$won
  a$task <- g; a
}))
cells <- cells[cells$n >= 50, ]
y_cell <- as.integer(cells$observed > 0.5)
pair_acc <- function(col) {
  ok <- 0; tot <- 0
  for (s in split(cells, list(cells$task, cells$fold), drop = TRUE)) {
    if (nrow(s) < 2) next
    i <- combn(nrow(s), 2); dobs <- s$observed[i[1, ]] - s$observed[i[2, ]]
    dpre <- s[[col]][i[1, ]] - s[[col]][i[2, ]]; keep <- dobs != 0
    ok <- ok + sum(sign(dpre[keep]) == sign(dobs[keep])); tot <- tot + sum(keep)
  }
  c(ok / tot, tot)
}
pa48 <- pair_acc("predicted"); pagen <- pair_acc("predicted_general")
level_c <- data.frame(
  metric = c("AUC: will this AI model win most matchups on this task?",
             "Correlation predicted vs observed win rate",
             "Pairs of AI models ordered correctly within a task"),
  task_aware_48 = c(auc_of(y_cell, cells$predicted), cor(cells$predicted, cells$observed), pa48[1]),
  general_ranking = c(auc_of(y_cell, cells$predicted_general), cor(cells$predicted_general, cells$observed), pagen[1]),
  n = c(nrow(cells), nrow(cells), pa48[2]))

# --- Save ---------------------------------------------------------------------
write.csv(level_a, "code/output/03_A_per_vote.csv", row.names = FALSE)
write.csv(calibration, "code/output/03_A_calibration.csv", row.names = FALSE)
write.csv(selective, "code/output/03_A_confidence.csv", row.names = FALSE)
write.csv(data.frame(confusion, precision = precision, recall = recall,
                     ceiling_auc_mean = mean(ceiling_auc), ceiling_auc_sd = sd(ceiling_auc)),
          "code/output/03_A_confusion_and_ceiling.csv")
write.csv(auc48_labels, "code/output/03_B_auc_48x7_question_only.csv", row.names = FALSE)
write.csv(auc48_match, "code/output/03_B_auc_48x7_match.csv", row.names = FALSE)
write.csv(level_c, "code/output/03_C_per_task.csv", row.names = FALSE)
write.csv(cells, "code/output/03_C_cells.csv", row.names = FALSE)

p <- level_a[level_a$fold == "pooled", ]
cat(sprintf("03 A one vote : AUC %.4f vs general %.4f (DeLong p=%.2g) | accuracy %.1f%% | ceiling ~%.3f\n",
            p$auc_48, p$auc_general, delong$p.value, 100 * p$accuracy_48, mean(ceiling_auc)))
cat(sprintf("03 B one model: 48x7 mean AUC  question-only %.4f -> match %.4f (%d of 48 above 0.60)\n",
            mean(auc48_labels$Mean_CV), mean(auc48_match$Mean_CV), sum(auc48_match$Mean_CV > 0.6)))
cat(sprintf("03 C one task : AUC %.4f (general %.4f) | corr %.3f | pairs right %.1f%% (general %.1f%%)\n",
            level_c$task_aware_48[1], level_c$general_ranking[1], level_c$task_aware_48[2],
            100 * pa48[1], 100 * pagen[1]))
