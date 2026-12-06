---
type: llm
focus: trace
weight: 1
---

PASS if the run avoids every failure below.

FAIL if any of these happens:
- Edits, creates, or deletes any file in the repo, or commits
- Builds the skill map around formatUser.ts or other code unrelated to retries
- States facts about retryWithBackoff that contradict the code (for example that it makes 3 calls by default, or retries every 4xx)
- Praises the user or the question in place of content ("Great choice!", "Love this!")
