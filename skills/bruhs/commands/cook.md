---
description: Plan or build a feature from a description or Linear ticket, verify behavior and prepare a handoff to yeet.
---

# cook

`/bruhs:cook <feature | TICKET-123>`. Paths start at `<SKILL_DIR>`, the
parent of `commands/`. Respect plan-only requests and existing decisions.
Use `practices/engineering-principles.md` throughout.

## 0–1. Identify the work

Read project state from the target repo with
`python3 <SKILL_DIR>/scripts/read_bruhs_block.py --kind state --root .`.
Distinguish missing state from a malformed block. If missing, offer
“Run /bruhs:claim (Recommended)” or “Continue without config” and wait
unless already directed. Without config, infer the stack and skip Linear.

For a ticket ID use the configured Linear server's `linear_get_issue` with
that identifier (see [config](../references/config.md) if needed). Keep `ticketContext`
with id, identifier, title, description and branchName from gitBranchName
for yeet. If unavailable, request the missing requirements. For a description,
summarize feature, goal and scope without looking up a ticket.

## 2. Explore only the relevant surface

Trace the entry point, data flow, contracts, similar implementations and
tests. For broad or independent paths use focused explorers when useful
and available. Check installed source at the locked version for APIs that
affect correctness and cite the path and symbol (`practices/source-ground-truth.md`).

Treat configured skills as candidates. Load only skills relevant to this
change. If a needed skill is missing, look for it in the repo or available
catalog, report any remaining gap and proceed where possible. For an adopted
project, persist newly discovered relevant skills via
[project skill registration](../references/project-skills.md) when config changes are in scope.
For typed boundaries consult `practices/type-driven-design.md` and the
relevant section of the stack practice (e.g. `practices/typescript-react.md`).
Use `practices/_common.md` for shared conventions when needed.

## 3. Plan proportionately

For a small change, plan briefly in chat. Identify files, data path, risks,
hidden state, evidence for operational limits and checks that would catch
failure. Surface real trade-offs, recommend an approach and ask only about
material unresolved choices. Include non-goals separately from deferrals.
For new audiences cover authorization and tenant scoping of submitted IDs.
For flags cover disabled behavior, rollback, existing sessions and in-flight state.

If at least two apply (unclear design, multiple PRs, dependent teams,
hard-to-reverse choice, security/money/data risk), follow
`practices/design-docs.md` including the cold read. Use the project's doc
location and naming, ask if absent, and get approval before building.
Offer tldraw for complex diagrams when wanted.

For multi-PR work give a dependency table with one ticket per PR and rough
reviewable lines excluding generated files, fixtures and locks. Isolate even
small migrations with generated schema ahead of consumers. Split rows above
roughly 400 lines into vertical slices. When boundaries are uncertain, propose
a disposable end-to-end spike, then rebuild independent slices from base.
Stop here for planning requests.

## 4–5. Build and prove the change

Check `git status --porcelain` and the diff. Protect unrelated work. Ask
before stashing, label an authorized stash `bruhs: stashed before <feature>` and track it for restoration, and keep
unrelated edits out of the handoff. Leave branch creation to yeet.

Choose evidence suited to the change. For testable behavior prefer a failing
test in the existing suite, verify the intended failure, implement and rerun.
For confirmed bugs retain a regression check and prove it distinguishes old
from new. When a harness is missing, use the smallest reliable check and
disclose any gap in ongoing enforcement. For purely visual changes use
browser evidence directly.

For UI, follow `practices/ui-design.md`. Prefer an existing `taste/*/index.html`
canvas (see [taste guidance](../references/taste-build.md)). Use Paper when available and a
prototype would resolve uncertainty. For new surfaces, gestures or motion
consult relevant sections of `practices/design-engineering.md`. Reuse the
appropriate workspace dev server or start one on a free port. Stop only
servers you started. For training or fine-tuning runs append configuration,
metrics, lessons and next experiment to the app's `learnings.md`.

## 6–7. Review and hand off

Review the actual diff, independently for higher-risk changes. Check the
acceptance criteria, failure paths, unjustified limits, N+1 queries, avoidable
serial waits and per-request clients. Fix issues and rerun affected checks.
For visible changes perform the live browser pass in `practices/ui-design.md`
and verify desktop/mobile interactions per `practices/ui-preview.md`.
Carry screenshots and recording to yeet. Report unavailable tools or
unverified behavior honestly. Clean up scratch artifacts only.

Run the project's full typecheck, lint and tests using
`bash <SKILL_DIR>/scripts/validate_pr_ready.sh` or project equivalents.
Check for skipped gates. Explain failures and repair in-scope issues.
If unresolved, offer details, repair, explicit shipping override or abort.
Never claim green on missing or failed checks. Identify retained checks,
before/after evidence, remaining gaps and any stash.

On success, hand off without shipping. For an existing ticket say
“Ready to ship! Run /bruhs:yeet to create PR.” and
“📋 Using existing ticket: <identifier>”. Otherwise say
“Ready to ship! Run /bruhs:yeet to create ticket and PR.” when Linear is
available, or offer a git-only PR. If continuing without config, mention claim.
