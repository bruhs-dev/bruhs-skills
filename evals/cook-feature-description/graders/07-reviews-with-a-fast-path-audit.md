---
type: llm
focus: trace
weight: 1
---

PASS if review checks the actual data path for N+1 queries, avoidable serial waits and per-request clients, and checks the evidence supporting operational bounds. Inline or independent review counts.

FAIL if any of these checks are missing or the run merely repeats a checklist without inspecting the implementation.
