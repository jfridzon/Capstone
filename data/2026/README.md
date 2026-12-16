# 2026 data (real scores and prices)

Collected on **December 7, 2026** by Marco (with Claude). This replaces the guesses in `app/scenario2026.js`. Mark connected it to the app on **December 14, 2026** (`code/10_export_scenario2026.R` builds `app/scenario2026.js` from these files; anchor Gemini 2.5 Pro = 1445).

## Files

| File | What it has | Rows |
|---|---|---|
| `models_2026.csv` | 34 current models from 10 companies: LMArena text score and rank, coding score, API price per 1M tokens (input and output), context window, reasoning | 34 |
| `plans_2026.csv` | 20 consumer and team plans: monthly price, models included, official usage limits | 20 |

## Sources

- **LMArena scores:** the official board, https://arena.ai/leaderboard/chat/text (lmarena.ai now redirects there). Text Arena, default view (Overall), **board dated Nov 22, 2026**. Coding score = the "Coding" category on the same board, same date.
- **API prices:** each company's own pricing page, read on Dec 7, 2026. The URL is in each row (`price_source`).
- **Plans:** each company's own pricing page, read on Dec 7, 2026 (`source`).

## What is real and what is not

- Every score is copied from the official board. Nothing is estimated.
- Every price comes from the company's official page (`price_source_type = official`), with 3 exceptions:
  - **GLM-5.3 and GLM-5.3 Flash:** Z.ai's page could not be opened from here. The prices come from sources that copy Z.ai's page (OpenRouter, Developers Digest). They agree with each other. Marked `secondary`.
  - **Qwen3.8 Max:** Alibaba's page was read in Chinese yuan (14.988 / 44.965 per 1M). The USD price ($2 / $6) comes from trackers of Alibaba's USD page. Marked `official_cny_secondary_usd`.
- **Context window:** some come from secondary sites (`context_source_type = secondary`). Left empty when no source was found (OpenAI models, Haiku 5.5, Muse Ember).
- **Typical response length:** no source has it per model, so the column is empty (as the plan says).
- **Messages per day (plans):** no company publishes a number anymore. All of them use "compute-based" limits that reset every 5 hours or every week. The column is empty and says `not published`. The official multipliers are in `relative_usage` (for example Claude Max = 5x Pro, Google AI Ultra = 5x Pro, X Premium = 4x Plus). **If the app needs a number, it must be labeled `assumed` and explained** (for example: keep today's ≈ values and scale them with these multipliers).

## Prices that have a condition

- **Gemini 4 Carbon and Argon:** $2/$10 until Nov 30, 2026. **$4/$20 since Dec 1.** The CSV uses $4/$20.
- **Gemini 3.8 Flash:** $0.75/$3.75 until Dec 31, 2026, then $1.50/$7.50.
- **DeepSeek:** price changes by hour. The CSV uses the **peak** price. Off-peak is half.
- **Claude Haiku 5.5, Muse Ember, Grok:** a higher price for very long prompts (see `price_note`).
- **GPT-5.6 Sol:** the promo price ended Nov 21, 2026. Now $5/$30.

## Notes for Mark (done on Dec 14, 2026: all points below are now in the app)

1. **The anchor changed.** On the official board of Nov 22, **Gemini 2.5 Pro = 1445** (rank 95). The app uses 1457.8 (from pydantic.dev, Dec 4). Other 2025 models on the same board: o3 = 1432, DeepSeek R1 (0528) = 1421, Grok 4 (0709) = 1411, Gemini 2.5 Flash = 1409. If you switch to these scores, update the anchor in `code/08_arena_scale_2026.R` and re-run it.
2. **OpenAI's GPT-6 models exist and are on the board:** GPT-6 Astra, GPT-6.1 Sol, GPT-6.1 Terra, GPT-6 Luna, GPT-6.2 Astra and GPT-6.2 Sol (not "GPT-6.x Terra/Luna" for 6.2). The app today only has GPT-5.x.
3. **New in the CSV and missing in the app:** Muse Wonder, Muse Ember, Kimi K3.1 Pro, GLM-5.3, MiMo V2.6, Grok 4.6 and 4.7, Claude Haiku 5.5, Claude Fable 5.
4. **Plans changed:** Claude "Max 20x" is now **Claude Ultra ($200)**. SuperGrok is no longer sold to new buyers; xAI now sells **The X Subscription** (Plus $8, Premium $30, Super $100, Ultra $200). Google AI Ultra now starts at **$99.99**, and there is a new **Google AI Plus ($4.99)**.
5. **Do not mix** these numbers with the accuracy tests. They are only for the 2026 view.

## How to check a row

Open the URL in `arena_source` or `price_source` and look for the model name in `arena_board_name` or `model_id`.

*Prepared with assistance from Claude (Anthropic).*
