# Final RStudio walkthrough. Open Capstone.Rproj and run from the project root.
# Run sections in order. Published tables and folds come from R/resultados.
# Prepared by Nessim Betesh with OpenAI Codex assistance.

section <- function(title) cat("\n=== ", title, " ===\n", sep = "")
show_table <- function(data, title) {
  if (interactive() && Sys.getenv("RSTUDIO") == "1") {
    View(data, title = title)
  } else {
    print(data)
  }
}

# ---- 1. Votes, response and question features ----
section("1. Votes, response and the 11 question features")
if (!file.exists("R/resultados/auc/folds_5.csv")) {
  stop("Open Capstone.Rproj from a complete checkout with the published folds.")
}
roc_code <- new.env()
suppressMessages(source("R/15_roc_por_fold.R", local = roc_code))
auc_code <- roc_code$roc11  # R/15 sources R/11 with fitting disabled.
votes <- auc_code$d
features <- auc_code$predictors
print(data.frame(
  Sample = c("Filtered long base", "Decisive votes used for the binomial fits"),
  Votes = c(nrow(auc_code$folds5), sum(votes$lado == "model_a")),
  Rows = c(nrow(auc_code$long_base), nrow(votes))
), row.names = FALSE)
cat("Two rows per vote, one per model. Response: won = 1 for a win, 0 for a loss.\n")
cat("Predictors known before the model answers:\n")
print(features)

# ---- 2. A binomial GLM for one AI model ----
section("2. Gemini 2.5 Pro: intercept, coefficients and p-values")
example_rows <- subset(votes, model == "gemini-2.5-pro")
example_fit <- glm(
  won ~ is_code + math + creative_writing + instruction_following +
    complexity + creativity + domain_knowledge + problem_solving +
    real_world + specificity + technical_accuracy,
  family = binomial(), data = example_rows
)
print(summary(example_fit))
cat("The intercept is the log-odds of winning when all 11 features are off.\n")
cat("A positive coefficient raises the win log-odds with other features fixed.\n")
feature_tests <- coef(summary(example_fit))[-1, , drop = FALSE]
cat("Features with nominal p < 0.05:",
    paste(rownames(feature_tests)[feature_tests[, "Pr(>|z|)"] < 0.05], collapse = ", "),
    "\n")

# ---- 3. Coefficients and heatmap for all 48 models ----
section("3. Coefficients for all 48 models")
eli <- new.env()
source("R/16_graficos_coeficientes.R", local = eli)
coefficients_48 <- read.csv("R/resultados/coeficientes_por_modelo.csv")
coefficient_grid <- xtabs(estimado ~ modelo + termino, coefficients_48)
coefficient_grid <- coefficient_grid[, c("(Intercept)", paste0(features, "TRUE"))]
show_table(coefficient_grid, "Coefficients: 48 binomial regressions")
cat("Heatmap: log-odds per feature. Use Plots > Zoom to read all model IDs.\n")

# A headless run uses a null device unless the caller has opened one.
demo_device <- !interactive() && dev.cur() == 1L
if (demo_device) pdf(file = NULL, width = 11, height = 8)
plot_size <- dev.size("in")
plot_scale <- min(1, plot_size[1] / 9, plot_size[2] / 7)
plot_options <- par(ps = max(6, round(par("ps") * plot_scale)), mex = plot_scale)
tryCatch(eli$heatmap_48(), finally = par(plot_options))

# ---- 4. Per-model AUC on the published session folds ----
section("4. AUC for 48 models: five held-out folds and their mean")
auc_published <- read.csv("R/resultados/auc/por_modelo.csv")
cv <- subset(auc_published, scenario == "cv5")
auc_48 <- xtabs(auc ~ model + fold, cv, na.action = na.fail)
auc_48 <- auc_48[, c(as.character(1:5), "mean")]
stopifnot(identical(dim(auc_48), c(48L, 6L)),
          all(table(cv$model, cv$fold) == 1L), all(is.finite(cv$auc)))
colnames(auc_48) <- c(paste("Fold", 1:5), "Mean CV")
auc_48 <- auc_48[order(-auc_48[, "Mean CV"], rownames(auc_48)), ]
show_table(auc_48, "AUC by model: sorted by mean held-out AUC")
cat("These AUCs ask how each model ranks its own wins and losses.\n")

opponent <- new.env()
source("R/19_fuerza_rival.R", local = opponent)
ladder <- opponent$escalera_auc()
print(ladder[c("Method", "All_data", "Mean_CV")], row.names = FALSE, digits = 4)

# ---- 5. Two ROC curves on the same held-out fold ----
section("5. ROC examples: highest and lowest mean AUC models on Fold 5")
roc_models <- rownames(auc_48)[c(1L, nrow(auc_48))]
roc_train <- subset(votes, fold != 5 & model %in% roc_models)
roc_test <- subset(votes, fold == 5 & model %in% roc_models)
roc_fits <- auc_code$fit_set(roc_train)$fits
roc_curves <- lapply(roc_models, function(model_id) {
  test <- roc_test[roc_test$model == model_id, ]
  logits <- auc_code$linear_predictor(roc_fits, test$model, test[features])
  auc_code$roc_of(test$y, logits)
})
fold_auc <- vapply(roc_curves, auc_code$auc_of, numeric(1))
stopifnot(all(round(fold_auc, 4) == auc_48[roc_models, "Fold 5"]))
print(data.frame(Model = roc_models, Fold_5_AUC = round(fold_auc, 4),
                 Mean_CV_AUC = auc_48[roc_models, "Mean CV"]), row.names = FALSE)
roc_colors <- c("#0072B2", "#D55E00")
roc_code$dibujar_roc(roc_curves, roc_colors, lwd = 2, lty = c(1, 2),
                    titulo = "Held-out Fold 5: two per-model ROC curves")
legend("bottomright", bty = "n", col = roc_colors, lty = c(1, 2), lwd = 2, cex = 0.8,
       legend = sprintf("%s: %.4f", c("Higher mean AUC", "Lower mean AUC"), fold_auc))
cat("The diagonal is chance. The curves use Fold 5 votes only.\n")

# ---- 6. The two Bradley-Terry fits ----
section("6. Bradley-Terry: 0/1 and half-point training compared")
bt <- new.env()
bt_options <- options(correr_20 = FALSE)
tryCatch(source("R/20_regresion_grande_cv.R", local = bt),
         finally = options(bt_options))
invisible(capture.output(vote_comparison <- bt$tabla_regresion_grande()))
cat("The big model uses one row per vote and scores A relative to B.\n")
cat("The 0/1 fit uses decisive votes. The half-point fit also includes ties\n",
    "and both-bad votes, coded 0.5. Both test on the same decisive votes.\n", sep = "")
print(vote_comparison[c("fold", "auc_big_01", "auc_big_05")], row.names = FALSE)

# ---- 7. Methods compared on the same votes ----
section("7. Per-vote AUC: 48 regressions, big model and general ranking")
comparison <- vote_comparison[c("fold", "n_votes", "auc_48_regresiones",
  "auc_big_01", "auc_big_05", "auc_ranking_general")]
comparison$fold <- c("All data (in sample)", paste("Fold", 1:5), "Mean CV")
names(comparison) <- c("Evaluation", "Votes", "48 GLMs", "BT 0/1",
  "BT 0.5", "General")
print(comparison, row.names = FALSE, digits = 4)

# ---- 8. A head-to-head prediction from the published coefficients ----
section("8. A vs B: a coding question that needs problem solving")
pair <- c(A = "gemini-2.5-pro", B = "o3-2025-04-16")
profile <- auc_code$env02$pregunta(c("is_code", "problem_solving"))
terms_in_use <- c("(Intercept)", paste0(names(profile)[unlist(profile, use.names = FALSE)], "TRUE"))
pair_terms <- xtabs(estimado ~ termino + modelo,
  subset(coefficients_48, modelo %in% pair & termino %in% terms_in_use))
pair_terms <- pair_terms[terms_in_use, pair]
print(setNames(as.integer(unlist(profile)), names(profile)))
print(pair_terms)
logits <- colSums(pair_terms)
p_a <- plogis(logits[1] - logits[2])  # The same logit difference as R/11.
pair_result <- data.frame(Side = names(pair), Model = unname(pair),
                         Logit = unname(logits), Win_probability = c(p_a, 1 - p_a))
print(pair_result, row.names = FALSE, digits = 4)
cat("P(A wins) = logistic(A logit - B logit); P(B wins) = 1 - P(A wins).\n")
cat("Higher probability:", pair_result$Model[which.max(pair_result$Win_probability)], "\n")

# ---- 9. Confusion matrices on the held-out votes ----
section("9. Held-out confusion matrices at a threshold of 0.5")
cm <- new.env()
cm_options <- options(correr_21 = FALSE)
tryCatch(source("R/21_matriz_confusion.R", local = cm),
         finally = options(cm_options))
invisible(capture.output(confusion <- cm$matriz_confusion(umbral = 0.5)))
totals <- subset(confusion$tabla, scenario == "cv5" & fold == "total")
saved <- subset(read.csv("R/resultados/matriz_confusion/matriz_confusion_por_voto.csv"),
                scenario == "cv5" & fold == "total")
saved <- saved[match(totals$method, saved$method), ]
counts <- c("n_votes", "TP", "FP", "FN", "TN")
stopifnot(all(as.matrix(totals[counts]) == as.matrix(saved[counts])))
cat("Predict A when P(A wins) exceeds 0.5. Rows are predictions; columns are actual results.\n")
print(confusion$matrices)
print(totals[c("method", "accuracy", "precision", "recall")],
      row.names = FALSE, digits = 4)

# ---- 10. Sensitivity to excluding ties ----
section("10. Sensitivity: exclude ties, count half points or use an ordinal model")
print(eli$tabla_sensibilidad(), row.names = FALSE)
if (demo_device) invisible(dev.off())
