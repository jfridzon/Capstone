# =============================================================================
# 04_big_model.R  --  The "one big model": Bradley-Terry with question covariates
# =============================================================================
# Professor (11/16): "try the one with everything together".
# One logistic regression for ALL votes at once (1 row per vote):
#
#   P(A beats B | question) = plogis( s_A(question) - s_B(question) )
#   s_m(question) = beta_m + sum_k gamma_{m,k} * x_k      (strength of model m)
#
# Columns: x_m = +1 if m is side A, -1 if side B, 0 otherwise (47 base strengths,
# 1 reference model fixed at 0) plus x_m * characteristic_k (47 x 11 = 517
# interactions) = 564 coefficients. No intercept (sides are assigned at random).
# Ridge penalty (glmnet, alpha = 0) on the interactions only, so AI models with
# few votes don't get extreme effects. Lambda chosen INSIDE the training folds.
# Unlike the 48 regressions, it controls exactly for who the rival was.
#
# Two versions (professor, 11/16): 0/1 (ties left out, binomial) = main;
# 0.5 (ties and both-bad count as half a win) = sensitivity.
# Output: code/output/04_big_model.csv
# =============================================================================
if (!exists("oos")) source("code/03_validate.R")
suppressPackageStartupMessages({ library(Matrix); library(glmnet) })

v <- votes[!votes$flagged, ]
v$fold <- folds$fold[match(v$id, folds$id)]
v$y <- ifelse(v$winner == "model_a", 1, ifelse(v$winner == "model_b", 0, 0.5))
reference <- "claude-opus-4-20250514"           # most voted model; its strength is fixed at 0
others <- setdiff(models, reference)
ia <- match(v$model_a, others); ib <- match(v$model_b, others)
X0 <- sparseMatrix(i = c(seq_len(nrow(v))[!is.na(ia)], seq_len(nrow(v))[!is.na(ib)]),
                   j = c(ia[!is.na(ia)], ib[!is.na(ib)]),
                   x = c(rep(1, sum(!is.na(ia))), rep(-1, sum(!is.na(ib)))),
                   dims = c(nrow(v), length(others)))
X <- do.call(cbind, c(list(X0), lapply(predictors, function(k) X0 * as.numeric(v[[k]]))))
penalty <- c(rep(0, length(others)), rep(1, length(others) * length(predictors)))

fit_big <- function(rows) {
  foldid <- match(v$fold[rows], sort(unique(v$fold[rows])))   # inner CV = the other training folds
  cv.glmnet(X[rows, ], cbind(1 - v$y[rows], v$y[rows]), family = "binomial", alpha = 0,
            intercept = FALSE, standardize = FALSE, penalty.factor = penalty, foldid = foldid,
            lambda = 10^seq(-1, -5, length.out = 12), type.measure = "deviance")
}
big <- do.call(rbind, lapply(1:5, function(k) {
  test <- which(v$fold == k & v$y != 0.5)
  out <- data.frame(fold = k, votes = length(test))
  for (version in c("01", "05")) {
    train <- which(v$fold != k & (version == "05" | v$y != 0.5))
    f <- fit_big(train)
    p <- drop(predict(f, X[test, ], s = "lambda.min", type = "response"))
    out[[paste0("auc_big_", version)]] <- auc_of(v$y[test], p)
    out[[paste0("lambda_", version)]] <- f$lambda.min
  }
  out$auc_48 <- level_a$auc_48[level_a$fold == as.character(k)]
  out$auc_general <- level_a$auc_general[level_a$fold == as.character(k)]
  out
}))
big <- rbind(big, data.frame(fold = "mean", t(colMeans(big[, -1]))))
write.csv(big, "code/output/04_big_model.csv", row.names = FALSE)
m <- big[big$fold == "mean", ]
cat(sprintf("04 big model : AUC 0/1 %.4f | 0.5 %.4f | 48 regressions %.4f | general %.4f\n",
            m$auc_big_01, m$auc_big_05, m$auc_48, m$auc_general))
