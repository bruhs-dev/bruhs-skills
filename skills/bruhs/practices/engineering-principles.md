# Engineering principles

These govern bruhs implementation, verification, review and CI triage.
Apply the relevant constraints even when a stack example takes shortcuts.

## Decisions and receipts

Start from the user outcome and the invariant. Name a **landmine** by the
delayed failure it causes, including which caller or resource suffers.

**No receipt, no operational number.** A receipt is inspectable evidence.
Derive timeouts, retries, concurrency, queue, memory, cache and pagination
limits from measured load, quotas, capacity math, incidents, contracts or
explicit requirements. Record the evidence near the decision and make drift
observable. Examples and neighboring services don't establish a safe value.

If evidence is missing, specify what to measure. For a necessary temporary
bound use an explicit worst-case resource budget, document the calculation,
instrument it and say what will replace the estimate. Never invent a limit.

## Turn mistakes into tripwires

**Find the failure → fix it → encode what would catch it → enforce it on
future changes.** A tripwire is an executable check that rejects the broken
case with an actionable failure. Every confirmed mistake needs one or an
explicit unresolved enforcement gap.

- Find the owner of the contract. Strengthen its existing check or repair why
  it was skipped before adding another. Protect the demonstrated failure
  class, independent of incidental wording or implementation.
- For behavior retain a public-interface regression test. For invalid state
  enforce the invariant at the owning type, schema or database boundary.
  For structural mistakes prefer existing lint or architecture checks.
  For agent workflows use deterministic checks or realistic behavioral evals.
- Demonstrate rejection of the original failure and acceptance of the fix.
  Wire the smallest reliable check into normal validation. Name the check
  and command in the handoff. A deleted repro, a comment or a green suite
  alone leaves the gap open. When automation is impractical, report what
  was verified and what remains exposed.

## Visible behavior

Errors identify the operation, cause, violated assumption and recovery.
Degraded, partial, cached or default results require an explicit, observable
contract. If a reader encounters impossible state, fix the writers, create
dependent state when needed and backfill old rows. Keep the reader strict.
A tolerance flag such as `missingAsZero` can conceal broken data.

Keep state, mutation, I/O, error paths, retries and lifecycle ownership
obvious. Prefer direct control flow and narrow interfaces. Remove obsolete
work and pass-through abstractions. Introduce seams when variation is real.

Check hot paths for N+1 calls, needless serial waits, per-request clients,
blocking and unbounded fan-out. Respect dependencies and resource budgets.
Measure real trade-offs before and after. For CI include time to merge,
skip redundant jobs early and cancel superseded work where safe.
