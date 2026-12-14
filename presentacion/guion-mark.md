# ModelMatch rehearsal guide — Mark

Slides 6–7 · 3 minutes

- At LMArena, a person sees two anonymous AI answers and picks the one they prefer. The final analysis used 77,843 votes with a clear winner.
- We fit 48 logistic regressions, one per model. Each asks whether that model won and uses eleven yes-or-no features about the question.
- The app's calculator shows how the selected features become a win estimate. Eli will show how we tested those estimates.

## Two likely questions

- **Why leave ties out?** The main outcome is a clear win or loss. Counting ties as half a win in a separate check gave very similar per-vote ranking results.
- **Why use question features?** They are available at the moment a team has to choose which AI should answer.

Prepared with assistance from ChatGPT (OpenAI).
