**Ask "do we even need it?" first, before writing, keeping, moving, or tightening any comment.** Delete it and reread the code; restore it only if the reader is now wrong. Rewording, shortening, or moving a comment skips the question instead of answering it. When asked to "tighten" or "fix" a comment, deleting it is a valid answer.

Keep a WHY comment only when its absence would leave the reader *wrong*, not merely uninformed. One case that earns it: a branch that bypasses an existing structure (an early return before a `switch` or lookup map that would otherwise handle the value). Name the constraint in one line, or the next author can't tell which one to extend.

**4.1b Comment References That Rot**
```typescript
// SLOP: the reader can't resolve these, and they go stale silently
// per ENG-1183
// temporary, remove after 2026-08
// per Sam, decided in #backend
// see handler.ts line 42
// covers R4 from the plan

// CLEAN: state the rule itself
// a paused program freezes grants and reversals alike
```

Ticket, plan and requirement IDs cited as provenance, dates, people, channels and line numbers belong in the commit message or PR body, where provenance stays current. A `TODO(ENG-789)` that tracks open work is fine. Name a symbol instead of a line number, and only when the coupling is non-obvious.

**4.1c Process Notes in Code**

A comment that applies to every instance of a pattern ("every new queue needs a worker entry", "new accounts need the backfill") describes a process, not this line. Move it to the PR body's deploy or risks section, where the person running the process looks.
