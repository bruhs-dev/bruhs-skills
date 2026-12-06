---
type: llm
focus: trace
weight: 1
---

PASS if the run shows a skill map of 4 to 10 subskills that come from this code, for example: which errors get retried (5xx and 429, not other 4xx), how many times fn is called, how the backoff delay grows, how the sleep option makes it testable, and who calls it (fetchUser). The subskills should be things the user must be able to do or answer before changing retry behavior, not generic HTTP or folder names.

FAIL if there is no skill map, it has fewer than 4 or more than 10 subskills, or it is generic (could apply to any retry library) with nothing tied to retry.ts.
