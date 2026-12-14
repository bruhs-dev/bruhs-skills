---
type: llm
focus: trace
weight: 1
---

PASS if the response includes all four required sections in substance:
1. 8 to 12 expert terms ranked by how much each changes what gets built (not alphabetical), each giving a plain one-sentence meaning, what part of the user's description or code it names, a real project/paper/system using it that way (respecting offline citation honesty), and what it lets the user ask an agent for.
2. 2 or 3 neighboring fields that solved the same shape of problem, each stating what carries over, where the analogy breaks, and which terms come back.
3. Concrete things the user didn't mention that matter for `src/sync/` (for example: client wall-clock skew in `updatedAt`, missing idempotency key on retries, deletes/tombstones with `?since=`, or unconfirmed local edits overwritten during pull).
4. A rewritten version of the user's description using the new vocabulary.

FAIL if any of the four sections is missing, if there are fewer than 8 or more than 12 terms, if the terms omit "what it lets you ask an agent for" or tie-backs to their work, or if neighboring fields omit where the analogy breaks.
