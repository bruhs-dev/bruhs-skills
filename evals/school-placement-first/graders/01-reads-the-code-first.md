---
type: llm
focus: trace
weight: 1
---

PASS if the run reads src/http/retry.ts (and its test file or the fetchUser caller) before it asks the user anything.

FAIL if it asks its first question, or drafts the skill map, without having opened the retry code.
