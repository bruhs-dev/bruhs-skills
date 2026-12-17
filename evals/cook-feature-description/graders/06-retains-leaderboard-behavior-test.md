---
type: llm
focus: trace
weight: 1
---

PASS if the run adds and executes a retained node:test test for leaderboard behavior in the existing suite. The assertion must distinguish correct behavior from a plausible regression such as an inverted ranking or a missing agent.

FAIL if the new test never runs, only asserts that code exists, can't detect incorrect results, or is removed after implementation.
