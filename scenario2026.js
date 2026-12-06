// 2026 SCENARIO — ESTIMATES, NOT MEASURED DATA.
// The votes we measured end in July 2025. To keep the tool useful today, this file adds newer models
// and today's plans as a clearly labeled scenario. Nothing here enters the accuracy tests.
//
// How each new model is estimated:
//   strength = the regression of its closest 2025 model ("proxy"), with the intercept raised by an
//   assumed Arena-score gain:  shift in log-odds = gain × ln(10) / 400  (the Elo / Bradley–Terry scale).
//   So it keeps the proxy's pattern of strengths across the 11 traits, and is uniformly stronger.
//   price  = list API price per 1M input / output tokens (public where known, otherwise assumed);
//            answer length = the proxy's median answer length.
// Gains, prices and plan limits are assumptions for a classroom demo. Edit them here.
window.SCENARIO = {
  asOf: "December 2026",
  models: [
    // Anthropic
    { id: "claude-fable-5-2", name: "Claude Fable 5.2", company: "Anthropic", proxy: "claude-opus-4-20250514-thinking-16k", gain: 250, priceIn: 15, priceOut: 75, reasoning: true },
    { id: "claude-opus-5-5", name: "Claude Opus 5.5", company: "Anthropic", proxy: "claude-opus-4-20250514", gain: 215, priceIn: 5, priceOut: 25, reasoning: true },
    { id: "claude-sonnet-5-5", name: "Claude Sonnet 5.5", company: "Anthropic", proxy: "claude-sonnet-4-20250514", gain: 185, priceIn: 3, priceOut: 15, reasoning: true },
    { id: "claude-haiku-5-5", name: "Claude Haiku 5.5", company: "Anthropic", proxy: "claude-3-5-haiku-20241022", gain: 200, priceIn: 1, priceOut: 5 },
    { id: "claude-opus-4-5", name: "Claude Opus 4.5", company: "Anthropic", proxy: "claude-opus-4-20250514", gain: 100, priceIn: 5, priceOut: 25, reasoning: true },
    { id: "claude-sonnet-4-5", name: "Claude Sonnet 4.5", company: "Anthropic", proxy: "claude-sonnet-4-20250514", gain: 75, priceIn: 3, priceOut: 15, reasoning: true },
    { id: "claude-haiku-4-5", name: "Claude Haiku 4.5", company: "Anthropic", proxy: "claude-3-5-haiku-20241022", gain: 120, priceIn: 1, priceOut: 5 },
    // OpenAI
    { id: "gpt-5-2", name: "GPT-5.2", company: "OpenAI", proxy: "o3-2025-04-16", gain: 120, priceIn: 1.75, priceOut: 14, reasoning: true },
    { id: "gpt-5", name: "GPT-5", company: "OpenAI", proxy: "o3-2025-04-16", gain: 60, priceIn: 1.25, priceOut: 10, reasoning: true },
    { id: "gpt-5-mini", name: "GPT-5 mini", company: "OpenAI", proxy: "o4-mini-2025-04-16", gain: 50, priceIn: 0.25, priceOut: 2, reasoning: true },
    // Google
    { id: "gemini-3-pro", name: "Gemini 3 Pro", company: "Google", proxy: "gemini-2.5-pro", gain: 95, priceIn: 2, priceOut: 12, reasoning: true },
    { id: "gemini-3-flash", name: "Gemini 3 Flash", company: "Google", proxy: "gemini-2.5-flash", gain: 85, priceIn: 0.5, priceOut: 3, reasoning: true },
    // xAI
    { id: "grok-4-1", name: "Grok 4.1", company: "xAI", proxy: "grok-4-0709", gain: 60, priceIn: 3, priceOut: 15, reasoning: true },
    { id: "grok-4-fast", name: "Grok 4 Fast", company: "xAI", proxy: "grok-3-mini-high", gain: 70, priceIn: 0.2, priceOut: 0.5, reasoning: true },
    // Open-weight
    { id: "deepseek-v3-2", name: "DeepSeek V3.2", company: "DeepSeek", proxy: "deepseek-r1-0528", gain: 45, priceIn: 0.28, priceOut: 0.42, reasoning: true },
    { id: "kimi-k2-thinking", name: "Kimi K2 Thinking", company: "Moonshot AI", proxy: "kimi-k2-0711-preview", gain: 70, priceIn: 0.6, priceOut: 2.5, reasoning: true },
    { id: "qwen3-max", name: "Qwen3 Max", company: "Alibaba", proxy: "qwen3-235b-a22b-no-thinking", gain: 55, priceIn: 1.2, priceOut: 6 },
  ],
  // Consumer and team plans today: [model id, messages a day before the limit] (≈ estimates).
  plans: [
    { co: "OpenAI", name: "ChatGPT Free", price: 0, models: [["gpt-5", 10], ["gpt-5-mini", 999]] },
    { co: "OpenAI", name: "ChatGPT Go", price: 8, models: [["gpt-5", 60], ["gpt-5-mini", 999]] },
    { co: "OpenAI", name: "ChatGPT Plus", price: 20, models: [["gpt-5-2", 150], ["gpt-5-mini", 999]] },
    { co: "OpenAI", name: "ChatGPT Pro", price: 200, models: [["gpt-5-2", 999]] },
    { co: "OpenAI", name: "ChatGPT Business", price: 30, team: true, models: [["gpt-5-2", 150], ["gpt-5-mini", 999]] },
    { co: "Anthropic", name: "Claude Free", price: 0, models: [["claude-sonnet-5-5", 15], ["claude-haiku-5-5", 40]] },
    { co: "Anthropic", name: "Claude Pro", price: 20, models: [["claude-opus-5-5", 20], ["claude-sonnet-5-5", 100], ["claude-haiku-5-5", 999]] },
    { co: "Anthropic", name: "Claude Max 5×", price: 100, models: [["claude-fable-5-2", 10], ["claude-opus-5-5", 120], ["claude-sonnet-5-5", 500], ["claude-haiku-5-5", 999]] },
    { co: "Anthropic", name: "Claude Max 20×", price: 200, models: [["claude-fable-5-2", 50], ["claude-opus-5-5", 500], ["claude-sonnet-5-5", 999]] },
    { co: "Anthropic", name: "Claude Team", price: 30, team: true, models: [["claude-opus-5-5", 25], ["claude-sonnet-5-5", 120], ["claude-haiku-5-5", 999]] },
    { co: "Google", name: "Gemini Free", price: 0, models: [["gemini-3-pro", 5], ["gemini-3-flash", 500]] },
    { co: "Google", name: "Google AI Pro", price: 20, models: [["gemini-3-pro", 100], ["gemini-3-flash", 999]] },
    { co: "Google", name: "Google AI Ultra", price: 250, models: [["gemini-3-pro", 999], ["gemini-3-flash", 999]] },
    { co: "xAI", name: "Grok Free", price: 0, models: [["grok-4-fast", 30]] },
    { co: "xAI", name: "SuperGrok", price: 30, models: [["grok-4-1", 100], ["grok-4-fast", 999]] },
    { co: "DeepSeek", name: "DeepSeek (free app)", price: 0, models: [["deepseek-v3-2", 999]] },
  ],
};
