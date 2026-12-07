# =============================================================================
# 01_prepare_data.R  --  From the raw LMArena votes to the modeling table
# =============================================================================
# Input : data/lmarena_votes.csv  (135,634 votes, 1 row per vote, no chat text)
# Output: objects `votes` (1 row per vote) and `long` (2 rows per vote, one per AI
#         model) in memory, plus code/output/01_data_steps.csv
#
# Business question: "Which AI model is most likely to give the preferred answer
# for a given kind of question?"  Each LMArena vote is a head-to-head match:
# a person sees two anonymous answers to the same prompt and picks the better one.
#
# Response (what we predict): won = 1 if the AI model won the vote, 0 if it lost.
# Predictors: 11 yes/no characteristics of the QUESTION. All of them are known
#   before any model writes an answer, so they can be used to choose a model.
#   Answer length and formatting are NEVER predictors (they only exist afterwards).
# =============================================================================

predictors <- c("is_code", "math", "creative_writing", "instruction_following",
                "complexity", "creativity", "domain_knowledge", "problem_solving",
                "real_world", "specificity", "technical_accuracy")
min_appearances <- 1000   # an AI model needs 1,000+ appearances to get its own regression

raw <- read.csv("data/lmarena_votes.csv", stringsAsFactors = FALSE)
steps <- data.frame(step = "1. Raw votes (Apr 17 - Jul 24, 2025)", votes = nrow(raw))

# --- Step 2: keep only the first vote of each session ------------------------
# Later votes in a session come from the same person and the same conversation,
# so they are not independent new observations.
first <- raw[raw$evaluation_order == 1, ]
steps <- rbind(steps, data.frame(step = "2. First vote of each session", votes = nrow(first)))

# --- Step 3: keep the 48 AI models with enough data --------------------------
appearances <- table(c(raw$model_a, raw$model_b))
eligible <- names(appearances)[appearances >= min_appearances]
votes <- first[first$model_a %in% eligible & first$model_b %in% eligible, ]
steps <- rbind(steps, data.frame(step = "3. Both AI models have 1,000+ appearances", votes = nrow(votes)))

# --- Step 4: flag 28 votes that say nothing about strength --------------------
# (a) the same AI model on both sides, (b) sessions with more than one "first" vote.
repeated_sessions <- names(which(table(first$evaluation_session_id) > 1))
votes$flagged <- votes$model_a == votes$model_b |
                 votes$evaluation_session_id %in% repeated_sessions
for (p in predictors) votes[[p]] <- as.logical(votes[[p]])
votes$decisive <- votes$winner %in% c("model_a", "model_b")   # ties and "both bad" have no winner
votes$month <- as.integer(substr(votes$timestamp, 6, 7))

steps <- rbind(steps,
  data.frame(step = "4. Votes with a winner (no tie / both bad)", votes = sum(votes$decisive)),
  data.frame(step = "5. ... minus 20 flagged votes = modeling sample", votes = sum(votes$decisive & !votes$flagged)))

# --- Step 5: long format, 2 rows per vote (one per AI model) ------------------
# This is the shape the 48 regressions need: for each AI model, every vote it played.
side <- function(v, me, rival, my_side) {
  data.frame(id = v$id, session = v$evaluation_session_id, month = v$month,
             model = v[[me]], rival = v[[rival]], side = my_side, winner = v$winner,
             decisive = v$decisive, flagged = v$flagged,
             won = ifelse(v$decisive, as.integer(v$winner == paste0("model_", my_side)), NA),
             # half point version (sensitivity only): tie or both bad = 0.5
             won_half = ifelse(v$decisive, as.integer(v$winner == paste0("model_", my_side)), 0.5),
             v[predictors], stringsAsFactors = FALSE)
}
long <- rbind(side(votes, "model_a", "model_b", "a"), side(votes, "model_b", "model_a", "b"))
long <- long[order(long$id, long$side), ]

# Sanity checks: every vote has exactly 2 rows and exactly 1 winner when decisive
stopifnot(nrow(long) == 2 * nrow(votes),
          all(tapply(long$won, long$id, sum)[votes$id[votes$decisive]] == 1),
          length(unique(long$model)) == 48,
          !anyNA(long[predictors]))

models <- sort(unique(long$model))
write.csv(steps, "code/output/01_data_steps.csv", row.names = FALSE)
cat("01 data:", paste(format(steps$votes, big.mark = ","), collapse = " -> "), "votes |",
    length(models), "AI models\n")
