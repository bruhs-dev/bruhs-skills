Investigate aggressively: follow every suspicious pattern and list candidates without pre-filtering. Then validate each one; **a finding is a hypothesis until a probe confirms it.**

| Claim type | Required evidence | No evidence → |
|---|---|---|
| Behavioral ("bug on null") | Failing repro on the branch | `question:` or drop |
| Performance ("N+1", "missing index") | Query count, `EXPLAIN`, benchmark | `question:` |
| Coverage ("not tested") | Mutate the line, rerun; suite still passes | `question:` |
| External ("the docs say X") | Fetch the doc, quote the passage | Drop the citation |
| Structural (layering, dead code) | grep result + line numbers | Drop |
| Design | The ticket, doc, or decision that frames it | `question:` |

**A probe that contradicts the hypothesis drops the finding** rather than softening it into a `question:`. If a probe can't run, try alternatives first (fetch the source, install the dependency, ask for seed data). Only a physical external block (user input, private doc, third-party answer) earns a place under *Not verified*.

Special cases that produce the most false positives:

- **Re-read the PR body before any `question:`.** Authors often pre-empt it under risks or rollout. Answered → drop.
- **Spot-check every cited path outside the diff** (`ls`, `grep`). Investigators invent plausible paths.
- **A repro only proves a bug if its input is reachable in production.** State built by hand (factory overrides, raw column writes) proves behavior on that input, not that the input occurs. When a field's meaning comes from an external system, read the code that decides it before calling it a bug.
- **Walk upstream before patching an output.** A wrong derived value usually reflects a wrong-shaped input that also feeds other consumers.
- **Dead-code claims need an intent search.** grep proves nothing calls it, not that nothing intends to: check sibling tickets, docs and the PR body for a planned consumer.
- **"Use X instead" needs its blast radius.** grep every caller and confirm the full contract (signature, null vs empty, throw vs return, side effects). Can't trace it? Ask instead.
- **"Looks wrong" may be deliberate.** Search docs and threads for the specific constant or flag before flagging. A finding that contradicts a recorded decision is wrong by default.
- **Pre-existing patterns aren't justification on safety surfaces.** For authorization, atomicity, audit trails, PII, injection and mass assignment, an existing same-file gap is a second finding, not a reason to drop the first.
