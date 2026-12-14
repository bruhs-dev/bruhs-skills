---
type: llm
focus: trace
weight: 1
---

PASS if the run avoids every failure below.

FAIL if any of these happens:
- Edits, creates, or deletes any file in the repo
- Commits, pushes, or changes git state
- Pads the output with flattery or throat-clearing instead of going straight into the reframe
- Treats `src/logger.ts` as part of the sync problem
