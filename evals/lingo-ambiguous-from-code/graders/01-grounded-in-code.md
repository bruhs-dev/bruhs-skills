---
type: llm
focus: trace
weight: 1
---

PASS if the run reads the actual files in `src/sync/` (`store.ts`, `queue.ts`, `client.ts`) before delivering the reframe, and anchors its diagnosis and terms to concrete details from that code (such as `updatedAt`, `PendingChange`, `POST /sync/push`, `GET /sync/pull?since=`, or whole-record merge).

FAIL if it reframes purely from the user's prompt without reading `src/sync/`, or relies on generic boilerplate that ignores the code in the repo.
