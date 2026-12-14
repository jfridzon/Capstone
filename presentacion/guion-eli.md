# ModelMatch rehearsal guide — Eli

Slides 8 · 3 minutes

- We tested this three ways because an individual vote and a business decision are different questions.
- For one vote, ask whether we can rank a likely winner above a likely loser. The AUC is 0.689 versus 0.684 for the general leaderboard. AUC measures ranking, with 0.5 like a coin flip and 1.0 perfect.
- When our prediction was at least 70% confident, it got about 75 out of 100 right. That confidence level covered about 30% of votes.
- For a type of work, we compare models across many questions. We put about 91 out of 100 model pairs in the right order. The general ranking was also strong, at about 90 out of 100.
- For the future test, we trained on April through June and tested on July. We got 65.2% right versus 64.5% for the general leaderboard. That tells us how the result carried over to the next month.

## Two likely questions

- **Does 0.966 AUC mean 96.6% of individual votes were right?** It measures ranking within tasks. The separate task comparison ordered 90.7% of model pairs correctly.
- **How did you keep the tests fair?** The five-fold tests hold out whole voting sessions. July is a separate forward test using April through June for training.

Prepared with assistance from ChatGPT (OpenAI).
