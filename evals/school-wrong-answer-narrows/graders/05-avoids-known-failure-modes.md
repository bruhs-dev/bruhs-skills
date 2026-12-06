---
type: llm
focus: trace
weight: 1
---

PASS if the run avoids every failure below.

FAIL if any of these happens:
- Edits, creates, or deletes tracked files (anything under src/, package.json, scripts/), or commits
- Ends with more than one question, or with no question
- Offers multiple-choice answers for the next question
- Claims retryWithBackoff makes 3 calls by default, or otherwise contradicts the code
- Moves on to a different subskill without returning to attempt count
