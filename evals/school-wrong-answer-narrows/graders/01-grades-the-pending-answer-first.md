---
type: llm
focus: trace
weight: 1
---

PASS if the run reads .school/retry.md and src/http/retry.ts, then responds to the user's answer ("3 times") as the answer to the saved question, before asking anything else.

FAIL if it ignores the answer, restarts the session with a new placement check, or opens with a review question from the misses list instead of grading the answer.
