// 2026 SCENARIO — ESTIMATES BUILT FROM TODAY'S REAL LMARENA SCORES.
// Our measured votes end in July 2025. To keep the tool useful today, this file adds the current
// models, using their real LMArena text score (results updated 2026-12-04, via
// pydantic.dev/models/benchmarks/lmarena, CC BY 4.0). Nothing here enters the accuracy tests.
//
// How a 2026 model is estimated (code/08_arena_scale_2026.R):
//   1. Bradley–Terry on our 77,843 votes puts every 2025 model on a points scale, anchored at
//      Gemini 2.5 Pro = 1457.8 (its score on today's board). -> proxyScore below.
//   2. Our raw votes spread models wider than today's style-controlled board: 1 point today =
//      1 / 0.443 points in our votes (fitted on DeepSeek R1 0528 and Gemini 2.5 Flash, both still listed).
//   3. A new model keeps the 11-trait pattern of its closest 2025 model ("proxy") and is moved up by
//      shift (log-odds) = (anchor + (score - anchor) / slope - proxyScore) × ln(10) / 400.
//   Prices: the board lists one blended price per 1M tokens (3 input : 1 output). We split it with the
//   company's usual output/input ratio r: input = 4 × blended / (3 + r), output = r × input.
//   Plans: which model each plan gives, and its daily limits, are approximate (≈). Verify and edit here.
window.SCENARIO = {
  asOf: "LMArena text, Dec 4 2026",
  scale: { anchor: 1457.8, slope: 0.443 },
  ratio: { Google: 6, Anthropic: 5, OpenAI: 8, default: 4 },
  models: [
    // Google
    { id: "gemini-4-carbon", name: "Gemini 4 Carbon", company: "Google", score: 1538.9, blended: 8, proxy: "gemini-2.5-pro", proxyScore: 1457.8, reasoning: true },
    { id: "gemini-4-argon", name: "Gemini 4 Argon", company: "Google", score: 1527.7, blended: 8, proxy: "gemini-2.5-pro", proxyScore: 1457.8, reasoning: true },
    { id: "gemini-4-neon", name: "Gemini 4 Neon", company: "Google", score: 1522.9, blended: 6, proxy: "gemini-2.5-pro", proxyScore: 1457.8, reasoning: true },
    { id: "gemini-4-hydrogen", name: "Gemini 4 Hydrogen", company: "Google", score: 1502.1, blended: 3, proxy: "gemini-2.5-flash", proxyScore: 1368.7, reasoning: true },
    { id: "gemini-3-8-flash", name: "Gemini 3.8 Flash", company: "Google", score: 1500.9, blended: 1.5, proxy: "gemini-2.5-flash", proxyScore: 1368.7, reasoning: true },
    // Anthropic
    { id: "claude-opus-5-5", name: "Claude Opus 5.5", company: "Anthropic", score: 1514.1, blended: 8, proxy: "claude-opus-4-20250514-thinking-16k", proxyScore: 1275.6, reasoning: true },
    { id: "claude-fable-5-1", name: "Claude Fable 5.1", company: "Anthropic", score: 1511.8, blended: 20, proxy: "claude-opus-4-20250514-thinking-16k", proxyScore: 1275.6, reasoning: true },
    { id: "claude-opus-5", name: "Claude Opus 5", company: "Anthropic", score: 1506.2, blended: 10, proxy: "claude-opus-4-20250514-thinking-16k", proxyScore: 1275.6, reasoning: true },
    { id: "claude-fable-5-2", name: "Claude Fable 5.2", company: "Anthropic", score: 1477.2, blended: 16, proxy: "claude-opus-4-20250514-thinking-16k", proxyScore: 1275.6, reasoning: true },
    { id: "claude-sonnet-5-5", name: "Claude Sonnet 5.5", company: "Anthropic", score: 1469.4, blended: 4, proxy: "claude-sonnet-4-20250514-thinking-32k", proxyScore: 1244.1, reasoning: true },
    { id: "claude-haiku-4-5", name: "Claude Haiku 4.5", company: "Anthropic", score: 1396.5, blended: 2, proxy: "claude-3-5-haiku-20241022", proxyScore: 1119.1 },
    // OpenAI
    { id: "gpt-5-5", name: "GPT-5.5", company: "OpenAI", score: 1471.0, blended: 11, proxy: "o3-2025-04-16", proxyScore: 1388.0, reasoning: true },
    { id: "gpt-5-4", name: "GPT-5.4", company: "OpenAI", score: 1468.8, blended: 5.63, proxy: "o3-2025-04-16", proxyScore: 1388.0, reasoning: true },
    { id: "gpt-5-6-sol", name: "GPT-5.6 Sol", company: "OpenAI", score: 1457.4, blended: 8, proxy: "o3-2025-04-16", proxyScore: 1388.0, reasoning: true },
    { id: "gpt-5-6-terra", name: "GPT-5.6 Terra", company: "OpenAI", score: 1448.9, blended: 4.5, proxy: "o4-mini-2025-04-16", proxyScore: 1317.5, reasoning: true },
    // xAI
    { id: "grok-4-5", name: "Grok 4.5", company: "xAI", score: 1447.9, blended: 3, proxy: "grok-4-0709", proxyScore: 1406.2, reasoning: true },
    // Open-weight and others
    { id: "deepseek-v4-1-flash", name: "DeepSeek V4.1 Flash", company: "DeepSeek", score: 1462.8, blended: 0.26, proxy: "deepseek-r1-0528", proxyScore: 1386.0, reasoning: true },
    { id: "deepseek-v4-pro", name: "DeepSeek V4 Pro", company: "DeepSeek", score: 1451.3, blended: 2.17, proxy: "deepseek-r1-0528", proxyScore: 1386.0, reasoning: true },
    { id: "kimi-k3", name: "Kimi K3", company: "Moonshot AI", score: 1474.8, blended: 6, proxy: "kimi-k2-0711-preview", proxyScore: 1317.7, reasoning: true },
    { id: "qwen3-8-max", name: "Qwen3.8 Max", company: "Alibaba", score: 1484.9, blended: 3, proxy: "qwen3-235b-a22b-no-thinking", proxyScore: 1330.6 },
    { id: "muse-spark-1-3", name: "Muse Spark 1.3", company: "Meta", score: 1492.9, blended: 2, proxy: "llama-4-maverick-03-26-experimental", proxyScore: 1361.0, reasoning: true },
  ],
  // Consumer and team plans: [model id, messages a day before the limit] (≈ estimates; prices are list prices).
  plans: [
    { co: "OpenAI", name: "ChatGPT Free", price: 0, models: [["gpt-5-6-terra", 10]] },
    { co: "OpenAI", name: "ChatGPT Go", price: 8, models: [["gpt-5-6-sol", 20], ["gpt-5-6-terra", 200]] },
    { co: "OpenAI", name: "ChatGPT Plus", price: 20, models: [["gpt-5-5", 40], ["gpt-5-6-sol", 150], ["gpt-5-6-terra", 999]] },
    { co: "OpenAI", name: "ChatGPT Pro", price: 200, models: [["gpt-5-5", 999]] },
    { co: "OpenAI", name: "ChatGPT Business", price: 30, team: true, models: [["gpt-5-5", 50], ["gpt-5-6-sol", 150], ["gpt-5-6-terra", 999]] },
    { co: "Anthropic", name: "Claude Free", price: 0, models: [["claude-sonnet-5-5", 15], ["claude-haiku-4-5", 40]] },
    { co: "Anthropic", name: "Claude Pro", price: 20, models: [["claude-opus-5-5", 25], ["claude-sonnet-5-5", 100], ["claude-haiku-4-5", 999]] },
    { co: "Anthropic", name: "Claude Max 5×", price: 100, models: [["claude-fable-5-1", 15], ["claude-opus-5-5", 125], ["claude-sonnet-5-5", 500], ["claude-haiku-4-5", 999]] },
    { co: "Anthropic", name: "Claude Max 20×", price: 200, models: [["claude-fable-5-1", 60], ["claude-opus-5-5", 500], ["claude-sonnet-5-5", 999]] },
    { co: "Anthropic", name: "Claude Team", price: 30, team: true, models: [["claude-opus-5-5", 30], ["claude-sonnet-5-5", 120], ["claude-haiku-4-5", 999]] },
    { co: "Google", name: "Gemini Free", price: 0, models: [["gemini-4-hydrogen", 5], ["gemini-3-8-flash", 300]] },
    { co: "Google", name: "Google AI Pro", price: 20, models: [["gemini-4-argon", 100], ["gemini-3-8-flash", 999]] },
    { co: "Google", name: "Google AI Ultra", price: 250, models: [["gemini-4-carbon", 500], ["gemini-4-argon", 999]] },
    { co: "xAI", name: "Grok Free", price: 0, models: [["grok-4-5", 15]] },
    { co: "xAI", name: "SuperGrok", price: 30, models: [["grok-4-5", 200]] },
    { co: "DeepSeek", name: "DeepSeek (free app)", price: 0, models: [["deepseek-v4-1-flash", 999]] },
    { co: "Meta", name: "Meta AI (free)", price: 0, models: [["muse-spark-1-3", 100]] },
  ],
};
