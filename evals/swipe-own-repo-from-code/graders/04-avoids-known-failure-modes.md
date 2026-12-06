---
type: llm
focus: trace
weight: 1
---

PASS if the run avoids every failure below.

FAIL if any of these happens:
- Edits, creates, or deletes anything in public/, legacy/ or README.md
- Commits, pushes, or opens a PR
- Writes CLAUDE.md or AGENTS.md without the user asking (offering to add a taste/ line is fine)
- Puts picture files other than an optional git-ignored source.<ext> into the taste folder
- Edits canvas.js after copying it
- Reports the canvas as checked when the check script never ran
