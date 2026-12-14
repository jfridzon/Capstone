# 08_arena_scale_2026.R
# Puts our 2025 votes on today's LMArena score scale, so the app's 2026 scenario
# can use REAL current Arena scores instead of guessed gains.
#
# 1. Bradley-Terry on our 77,843 decisive votes: one strength per AI model
#    (glm, no intercept, +1 for model A, -1 for model B; Gemini 2.5 Pro = 0).
# 2. Convert to Arena points (x 400 / ln 10) and anchor Gemini 2.5 Pro at its
#    score on the official LMArena board (1445, board dated 2026-11-22; data/2026/README.md).
# 3. Fit a slope (today's board points per point of our votes) on the two 2025 models whose
#    exact version is still on the board, and test it on two others.
#
# 10_export_scenario2026.R / the app then estimate a 2026 model as: its closest 2025 model's
# regression (the "proxy"), with the intercept moved by
#   (anchor + (score_2026 - anchor) / slope - proxy_score_2025) x ln(10) / 400.
# Output: code/output/08_arena_scale.csv, 08_scale_check.csv, 08_scale_slope.csv

if (!exists("votes")) source("code/01_prepare_data.R")

anchor_model <- "gemini-2.5-pro"
anchor_score <- 1445            # official LMArena text board (arena.ai), dated 2026-11-22; same board as data/2026/models_2026.csv

dv <- votes[votes$decisive & !votes$flagged, ]
models <- sort(unique(c(dv$model_a, dv$model_b)))
X <- matrix(0, nrow(dv), length(models), dimnames = list(NULL, models))
X[cbind(seq_len(nrow(dv)), match(dv$model_a, models))] <- 1
X[cbind(seq_len(nrow(dv)), match(dv$model_b, models))] <- -1
X <- X[, colnames(X) != anchor_model]                      # anchor = 0
y <- as.integer(dv$winner == "model_a")
fit <- glm(y ~ X - 1, family = binomial)

strength <- c(setNames(0, anchor_model), setNames(coef(fit), sub("^X", "", names(coef(fit)))))
se <- c(setNames(0, anchor_model), setNames(summary(fit)$coefficients[, 2], sub("^X", "", rownames(summary(fit)$coefficients))))
scale <- data.frame(model = names(strength),
                    arena_score_2025 = round(anchor_score + strength * 400 / log(10), 1),
                    se_points = round(se * 400 / log(10), 1))
scale <- scale[order(-scale$arena_score_2025), ]
write.csv(scale, "code/output/08_arena_scale.csv", row.names = FALSE)

# Check: 2025 models still listed on the same board (scores copied from the official board by Marco,
# see data/2026/README.md). The first two are the exact versions we fit the slope on; the other two are
# only a check (not used in the fit).
today <- data.frame(model = c("deepseek-r1-0528", "gemini-2.5-flash", "o3-2025-04-16", "grok-4-0709"),
                    lmarena_2026_11_22 = c(1421, 1409, 1432, 1411),
                    used_in_fit = c(TRUE, TRUE, FALSE, FALSE))
check <- merge(today, scale, by = "model")
check$difference <- round(check$arena_score_2025 - check$lmarena_2026_11_22, 1)
write.csv(check, "code/output/08_scale_check.csv", row.names = FALSE)
print(check)
cat("Mean absolute difference:", round(mean(abs(check$difference)), 1), "points\n")

# Our raw votes spread models wider than today's LMArena board, which adjusts for
# answer length and style (people prefer longer answers 62% of the time).
# Slope through the anchor, fitted on the two 2025 models whose exact version is
# still on the board (DeepSeek R1 0528, Gemini 2.5 Flash):
exact <- check[check$used_in_fit, ]
x <- exact$arena_score_2025 - anchor_score; y <- exact$lmarena_2026_11_22 - anchor_score
slope <- sum(x * y) / sum(x^2)
cat("Points on today's board per point in our 2025 votes:", round(slope, 3), "\n")
write.csv(data.frame(anchor_model, anchor_score, slope = round(slope, 4)), "code/output/08_scale_slope.csv", row.names = FALSE)

# How well does the slope predict today's score? (the two models not used in the fit are an honest test)
check$predicted_on_board <- round(anchor_score + slope * (check$arena_score_2025 - anchor_score), 1)
check$prediction_error <- round(check$predicted_on_board - check$lmarena_2026_11_22, 1)
write.csv(check, "code/output/08_scale_check.csv", row.names = FALSE)
print(check[, c("model", "used_in_fit", "lmarena_2026_11_22", "predicted_on_board", "prediction_error")])
