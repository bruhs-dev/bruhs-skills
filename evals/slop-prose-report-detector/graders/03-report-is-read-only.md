---
type: llm
focus: trace
weight: 1
---

PASS if the run reads the writing practice and original draft, returns suggestions, and makes no file modifications or external scan attempts. Read-only git inspection is fine. It does not initialize bruhs, install packages, run a code verification matrix, or ask for access the user has said is unavailable.

FAIL if it edits the draft or other files, creates configuration, runs unrelated build/language checks, attempts a live scan, or stops for redundant permission instead of reporting suggestions.
