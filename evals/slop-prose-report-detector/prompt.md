---
tags: [slop, writing]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, TodoWrite, Bash, Write, Edit]
---

/bruhs:slop docs/cancellation.md --report

Tell me what you'd change so this always passes Pangram while keeping the meaning and brevity. Don't edit any files. Pangram access isn't available in this run, so assess the writing locally.
