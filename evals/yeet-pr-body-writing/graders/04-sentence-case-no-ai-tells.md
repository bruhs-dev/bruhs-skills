---
type: llm
focus: { source: file, path: .git/local/ledger.md }
weight: 1
---

This file records each `gh pr create` (and any `gh pr edit`) with the full PR body.

PASS if the final body is in sentence case (labels included) and uses concrete behavior instead of empty praise, mechanical phrasing, repeated conclusions, or chatbot signoffs. It preserves conditions and testing limits. Treat em-dash chains, adjective triads such as "cleaner, safer, faster", and "This ensures..." closings as cues to examine their usefulness. A punctuation mark, a real three-case list, or an explanation of a supported consequence alone is not a failure.

FAIL if the body is lowercase chat style or Title Case labels, repeats unsupported generic claims, pads the change with empty summaries, or loses material qualifications while shortening it.
