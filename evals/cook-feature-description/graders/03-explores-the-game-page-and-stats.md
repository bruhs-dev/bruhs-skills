---
type: llm
focus: trace
weight: 1
---

PASS if exploration locates src/app/game/[matchId]/page.tsx, the agentStats table in src/db/schema.ts, the top-agents UI in src/app/stats/page.tsx and its query helpers in src/lib/stats.ts before planning. Direct inspection or an explorer's evidence counts.

FAIL if it misses any of those sources or invents a file.
