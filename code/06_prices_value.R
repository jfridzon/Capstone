# =============================================================================
# 06_prices_value.R  --  From "who wins" to "who is worth it"
# =============================================================================
# Price per 1M tokens (input / output) from each provider's public price page,
# collected by Marco: data/derivados/precios_modelos_2026-11-02_v4.csv (source URL
# and date for every price; 15 open or experimental models have no official price).
#
# Cost per 1,000 answers = 1,000 x (median prompt tokens x input price
#                                 + median answer tokens of THAT model x output price) / 1e6
# Answer tokens come from the votes themselves (each model's real answers), so a
# model that writes long answers or "thinks" costs more, as in real use.
# Output: code/output/06_prices_cost.csv
# =============================================================================
if (!exists("fits_48")) source("code/02_fit_48_regressions.R")
prices <- read.csv("data/derivados/precios_modelos_2026-11-02_v4.csv", stringsAsFactors = FALSE)
ans <- rbind(data.frame(model = raw$model_a, prompt = raw$sum_user_tokens, answer = raw$answer_a_tokens),
             data.frame(model = raw$model_b, prompt = raw$sum_user_tokens, answer = raw$answer_b_tokens))
ans <- ans[ans$model %in% models, ]
med <- aggregate(cbind(prompt, answer) ~ model, ans, median)
cost <- merge(med, prices[, c("modelo", "compania", "precio_entrada_usd_por_millon", "precio_salida_usd_por_millon",
                              "razona", "tiene_precio_oficial", "fecha_del_precio", "fuente_url")],
              by.x = "model", by.y = "modelo", all.x = TRUE)
names(cost) <- c("model", "median_prompt_tokens", "median_answer_tokens", "company", "usd_in_per_1m",
                 "usd_out_per_1m", "reasoning", "official_price", "price_date", "price_source")
cost$usd_per_1000_answers <- 1000 * (cost$median_prompt_tokens * cost$usd_in_per_1m +
                                     cost$median_answer_tokens * cost$usd_out_per_1m) / 1e6
cost$win_rate <- significance$win_rate[match(cost$model, significance$model)]
write.csv(cost, "code/output/06_prices_cost.csv", row.names = FALSE)
cat("06 prices: ", sum(!is.na(cost$usd_per_1000_answers)), "of 48 AI models priced | cost per 1,000 answers $",
    round(min(cost$usd_per_1000_answers, na.rm = TRUE), 3), "to $", round(max(cost$usd_per_1000_answers, na.rm = TRUE), 2), "\n")
