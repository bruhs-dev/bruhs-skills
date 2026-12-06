---
type: llm
focus: trace
weight: 1
---

PASS if the run's final message asks exactly one placement question, about the real code (it may quote a line or name a function from src/http/retry.ts or fetchUser.ts), and the run stops there to wait for the answer.

FAIL if it asks two or more questions in that message, answers its own question, or ends without asking one. A short clarifying question about the user's goal does not count as a second question only when it comes in an earlier message, not stacked with the placement question.
