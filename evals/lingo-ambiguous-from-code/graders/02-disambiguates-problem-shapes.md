---
type: llm
focus: trace
weight: 1
---

PASS if, before teaching the terms, the run lists 2 or 3 distinct problems the description could name (for example, CRDT/peer replication vs. local-first optimistic mutation queue with server-authoritative reconciliation vs. event-log/outbox replication), gives the one term naming each and a concrete sign that distinguishes each from the others, and states which one it picked and why using evidence from `src/sync/` or the description.

FAIL if it skips disambiguation and jumps straight into one interpretation without listing the competing problem shapes and distinguishing signs, or picks one without explaining why.
