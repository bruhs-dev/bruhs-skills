---
description: Audit a branch diff, selected code or whole repo, or clean up prose without changing its meaning.
---

# slop

`/bruhs:slop [path] [--quick] [--report | --fix] [--severity relaxed|balanced|nitpicky|brutal]`.
Paths here start at `<SKILL_DIR>`, the parent of `commands/`.
Use the narrowest applicable route. Honor a report-only request throughout.

- **Prose target** (including a supplied draft). Follow [prose cleanup](../references/slop-prose.md)
  and `practices/writing.md` only. Skip code analysis.
- **Quick code check**. Use the branch diff below. Skip whole-project
  setup, architecture audits and unrelated stack references.
- **Full or targeted code audit**. Use [full analysis](#full-analysis).
  For a comment-only edit use [comment review](../references/slop-comments.md)
  on the requested lines.

## Quick diff

Resolve the PR base or actual default branch. Use
`git diff --unified=0 <base>...HEAD` scoped to requested paths. Read
surrounding context, report only problems caused by added lines, and
keep fixes within those lines. Defer broader repairs. Preserve behavior.
Check unjustified operational bounds, silent failure, broken invariants,
unsafe casts, redundant guards, swallowed errors, dead code, unnecessary
abstractions, hidden I/O, missing validation and comments that repeat code.
For changed UI check motion, reduced motion and hover gating. Check changed
prose for lost qualifications. Keep the summary short. Use the same fix
permissions and verification as below.

## Full analysis

Read state via `python3 <SKILL_DIR>/scripts/read_bruhs_block.py --kind state --root .`.
Apply `ignore`, `rules`, `autoFix` and `severity` from `state.slop`.
Explicit options win. Default to nitpicky. Relaxed covers critical risks,
balanced includes important issues, nitpicky adds minor findings. For brutal
use [extended checks](../references/slop-brutal.md).

Use `practices/engineering-principles.md` for decision quality. Inspect
actual manifests, project lint/type/test configuration and scope. Run
available read-only static analysis and report missing tools. Trace
patterns to concrete effects across consumers. For typed contracts and
shared conventions use `practices/type-driven-design.md` and
`practices/_common.md`. Consult only relevant sections of stack practices:

- TypeScript React or Hono, use `practices/typescript-react.md` or
  `practices/typescript-hono.md`. For Effect start with `practices/effect-ts.md`.
- Python, use `practices/python.md`, plus `practices/python-fastapi.md`
  for FastAPI. Check SQL parameterization, client lifetimes and independent
  waits. Respect sequential dependencies like cursor pagination.
- Rust, use `practices/rust.md` and a matching framework or ownership
  reference only when the finding depends on it.
- Visible UI, use `practices/ui-design.md` including the live pass. Check
  [local taste](../references/taste-build.md) when present. For motion use
  `practices/design-engineering.md`. Verify external API claims against
  locked source per `practices/source-ground-truth.md`.

## Findings and fixes

Rank by impact, reachability and evidence. Category codes describe the
kind of issue, never override severity. P1 covers type contracts, P2
security, P3 performance. Include error handling, architecture, mutation
and style where applicable. Trace a tolerance flag back to the violated
writer invariant and old data. Check derived state versus external
synchronization, and unstable props that actually defeat memoization.
Respect valid const assertions. Check for N+1, unbounded fan-out and
blocking. Identify missing evidence for limits without guessing replacements.

For full reports group Critical, High, Medium and Low. Cite file and
line, consequence, proof and proposed fix. Deduplicate shared causes,
count findings by category and separate unchecked areas. Without
`--fix` or explicit edit instructions, leave files untouched. Offer interactive
fixes or report only unless already chosen.

With `--fix` auto-apply only provably safe unused imports, debug console
logs, redundant annotations and formatting. Protect side effects, CLI
output and meaningful types. For other changes including secrets, logic,
signatures and architecture show the evidence and ask Apply fix, Skip,
Mark intentional or Show context unless already authorized. Never print
secrets. Preserve unrelated work. After edits review the diff and run
`bash <SKILL_DIR>/scripts/validate_pr_ready.sh` or full project-equivalent
checks including build where applicable. Retain regression checks for
confirmed mistakes. Report counts, changed files, remaining issues and
validation gaps.
