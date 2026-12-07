# =============================================================================
# 02_fit_48_regressions.R  --  The core model: 1 logistic regression per AI model
# =============================================================================
# For EACH of the 48 AI models m (professor's request, class of 10/26):
#
#   glm(won ~ is_code + math + creative_writing + instruction_following +
#             complexity + creativity + domain_knowledge + problem_solving +
#             real_world + specificity + technical_accuracy,
#       family = binomial, data = votes where m played)
#
#   P(m wins | question x) = 1 / (1 + exp(-(b0 + b1*x1 + ... + b11*x11)))
#
# - Same 11 predictors in all 48 regressions, so they can be compared
#   (professor, 11/16: "just use these variables in each case").
# - Ties and "both bad" are left out (0/1 response, binomial). The 0.5 version is
#   only a sensitivity check (05_robustness.R). Professor, 11/16.
# - Reading a coefficient: b_code = +0.30 means that on coding questions the odds
#   that this AI model wins go up by exp(0.30) = 1.35x, other things equal.
#
# Two ways to use the 48 regressions (both are used in the app):
#   1. Preference score of m for question x = P(m wins | x) against the mix of
#      rivals it met (rivals are assigned at random by LMArena).
#   2. Head-to-head A vs B on question x: P(A beats B) = plogis(eta_A(x) - eta_B(x)),
#      where eta is each regression's linear predictor (log-odds). This is the
#      Bradley-Terry form: only the DIFFERENCE in strength matters.
#
# Output: fits_48 (list of glm), code/output/02_coefficients.csv,
#         code/output/02_significance.csv
# =============================================================================
if (!exists("long")) source("code/01_prepare_data.R")

model_data <- long[long$decisive & !long$flagged, ]          # 155,686 rows = 77,843 votes x 2
formula_48 <- as.formula(paste("won ~", paste(predictors, collapse = " + ")))

fit_48 <- function(rows, formula = formula_48, family = binomial) {
  setNames(lapply(models, function(m) glm(formula, family = family, data = rows[rows$model == m, ])),
           models)
}
# Linear predictor (log-odds) of each row's AI model, or of its rival (who = "rival")
eta_48 <- function(fits, rows, who = "model") {
  out <- numeric(nrow(rows))
  for (m in models) {
    i <- rows[[who]] == m
    if (any(i)) out[i] <- predict(fits[[m]], newdata = rows[i, ], type = "link")
  }
  out
}

fits_48 <- fit_48(model_data)
stopifnot(all(vapply(fits_48, function(f) f$converged, logical(1))))

# --- Coefficients with standard errors and p-values ---------------------------
coef_table <- do.call(rbind, lapply(models, function(m) {
  s <- summary(fits_48[[m]])$coefficients
  data.frame(model = m, term = rownames(s), estimate = s[, 1], std_error = s[, 2],
             z = s[, 3], p_value = s[, 4], row.names = NULL)
}))
coef_table$term <- sub("TRUE$", "", coef_table$term)

# --- Do the 11 question characteristics matter? (statistical significance) ----
# Likelihood-ratio test of each regression against an intercept-only model
# (= the AI model's overall win rate, which ignores the type of question).
significance <- do.call(rbind, lapply(models, function(m) {
  f <- fits_48[[m]]
  lr <- f$null.deviance - f$deviance
  data.frame(model = m, votes = nrow(f$model), wins = sum(f$model$won),
             win_rate = mean(f$model$won), lr_chisq = lr, df = 11,
             p_value = pchisq(lr, 11, lower.tail = FALSE))
}))
significance$p_holm <- p.adjust(significance$p_value, "holm")   # 48 tests -> correct for multiplicity

write.csv(coef_table, "code/output/02_coefficients.csv", row.names = FALSE)
write.csv(significance, "code/output/02_significance.csv", row.names = FALSE)
cat("02 regressions: 48 fitted |", sum(significance$p_holm < 0.05),
    "of 48 have question effects significant at 5% (Holm) | rows per model:",
    min(significance$votes), "to", max(significance$votes), "\n")
