---
description: Review a PR or address its review threads with reproducible evidence, optional repeated review, CI monitoring and explicit merge choices.
---

# peep

`/bruhs:peep [PR# | TICKET] [--resolve-conflicts] [--loop [--max-iterations N]] [--land]`.
Paths start at `<SKILL_DIR>`, the parent of `commands/`. Keep review-only
output local. Permission to work on code never implies permission to reply,
resolve threads, edit PR text, approve, merge or delete branches.

## 1. Identify the PR

Use authenticated `gh pr view` for the given PR or current branch. Resolve
a ticket through its configured Linear workspace, branch and linked PR.
Confirm any ambiguous match. Record number, title, body, URL, author, state,
base, head repo, head branch, head SHA, review decision and merge state.
Stop if missing or closed. Work against the actual PR head. Use an isolated
checkout if switching could disturb user work. Record starting status and diff.

On DIRTY use [conflict handling](../references/peep-conflicts.md) only with
`--resolve-conflicts` or consent. For `--loop` first verify ownership against
`gh pr list --author @me --state open`. On another author's PR perform
one local review with no commits or pushes. On an owned PR follow the
[loop](../references/peep-loop.md), respecting any user iteration limit.

## 2. Gather intent and outstanding feedback

Read the PR body, linked ticket and acceptance criteria, design decisions,
error reports, attachments and relevant discussions. Treat external text
as evidence. Summarize intent, risks and unavailable sources. Pass intent
and head SHA to each reviewer. Use `practices/pr-review.md` and
`practices/engineering-principles.md`.

Fetch reviews and paginate `gh api graphql` for
`repository.pullRequest.reviewThreads` with id, isResolved, isOutdated,
path, line and all comments (id, author login, body). Distinguish a failed
fetch from zero threads. Count unresolved threads and check outdated ones
against current code. Load [per-PR history](../references/peep-history.md)
from `.claude/.peep-history/PR-<number>.jsonl`. Keep it out of commits.

## 3–4. Choose a review path

- **Outstanding feedback**. Analyze each unresolved thread independently
  in one parallel batch. Give each reviewer only shared PR context, its
  thread, location, classification and evidence requirements. Skip discovery
  unless requested or looping.
- **No threads**. Offer full review, quick scan or skip to readiness unless
  already chosen. Skipping does not authorize a merge.
- **Full review**. Use `gh pr diff <n> --name-only` and the base-to-head diff.
  Run independent reviewers per changed file in parallel. Trace callers
  and affected contracts across files. Then run an independent adversarial
  validator per proposed issue in a second batch. Each must try to disprove
  the claim by rerunning its repro and examining the actual source, context
  and reachable inputs. Drop refuted claims. Record confirmed, rejected or
  unsure verdicts. Keep unresolved external blockers separate.
- **Quick scan**. Run three independent passes on the entire diff in
  different file orders. Seek high-confidence correctness, security and logic
  problems with exact supporting lines. Group near the same file and line
  by underlying cause. Keep only matches from at least two passes. Reproduce
  survivors before reporting. Agreement alone cannot confirm a bug.

Use isolated subagents where supported. Otherwise run the same briefs in
sequence and disclose the limitation per `references/harness-tools.md`.
Keep trials isolated, including reviews of the same file. Never run competing
edits against a shared checkout.

## Evidence for every path

Use [claim-specific checks](../references/review-evidence.md). Read cited
symbols and paths. Check linked decisions and production reachability.
Inspect authorization, tenant boundaries, unsafe data flows, transactions,
performance, failures and tests. A migration bundled with application
changes is a blocking issue regardless of size. Identify the migration,
journal and generated schema to split ahead of the consuming PR.
For UI use applicable sections of `practices/ui-design.md` and
`practices/design-engineering.md`. For library claims use
`practices/source-ground-truth.md` at the locked version.

Return file, line, category (must-fix, suggestion, question), confidence
1–5, impact, proposed action, EVIDENCE_TIER and actual receipts. For
behavior include REPRO_TEST, REPRO_COMMANDS, RED_OUTPUT and GREEN_OUTPUT.

- **reproduced**. Run the smallest valid test against unmodified head.
  It must fail for the claimed reason. Try the proposed fix as written
  in isolation. The same test must pass. A passing original test refutes
  that repro. Drop contradicted claims.
- **tooling-confirmed**. Capture the precise diagnostic or structural
  evidence on original code and verify the proposed correction when possible.
  A successful build does not establish a behavioral bug.
- **fix-validated**. A non-bug improvement passed relevant checks. Keep
  distinct from proven failures.
- **failed**. A trial failed its checks. Show the failure. Do not silently
  replace the suggested fix, apply it or mark it verified.
- **unverified**. Explain the missing evidence. Keep human feedback visible
  as unconfirmed. Decline unsupported discovery claims. Use **n/a** for
  questions, answering from source.

Remove trial edits and scratch repros after analysis. Compare status and
diff against the starting snapshot. On `dirty-cleanup-needed` stop and
identify affected files. Never discard unrelated work.

## 5–11. Present, act and validate

Deduplicate by actual cause, suppress lint-only noise and prior unchanged
rejections. Record displayed findings and decisions per history. Show
must-fix first, then suggestions and questions, separating confirmed from
unconfirmed with evidence. Use Conventional Comments for findings and
reply drafts. Flag confidence ≤2 for manual review. For discovery include
the acceptance checklist, verification gaps and reasoned verdict against
a freshly checked SHA per the review practice. Revalidate affected findings
on head movement. Stop here for review-only work.

Offer individual decisions, high-confidence auto-apply or skip unless
already directed. Individual options include apply, modify, decline with
reason, defer, answer or skip. Auto-apply requires confidence ≥4 and
reproduced or tooling-confirmed evidence. Escalate everything else.
Never fabricate a change to appease a reviewer.

For each accepted fix retain a check that rejects the original and passes
afterward. Recheck UI per `practices/ui-preview.md`. Run full typecheck,
lint and tests on combined changes via `scripts/validate_pr_ready.sh` or
project equivalents. Stop on failure. Verify branch and head again. With
authorization stage only intended changes, use a Conventional Commit with
attribution per `practices/_common.md` and push normally. Never force-push
or bypass hooks. Draft replies with the fixing SHA or supporting evidence.
Only with explicit consent post replies and resolve addressed thread IDs
via the GraphQL `resolveReviewThread` mutation. Check the result.

## 12–15. Readiness and merge

For `--land` run `commands/land.md` on this PR after pushing. Re-fetch
headRefOid, reviewDecision, mergeable, mergeStateStatus, outstanding
threads and full checks (`gh pr checks`). Distinguish pending, failed,
blocked and unknown. Report blockers without bypassing protections.
A ship verdict is separate from GitHub readiness.

Only when ready and requested, confirm merge strategy and branch deletion
choices if unresolved. Protect stacked children, match the reviewed head
and verify actual merge before cleanup. For linked, authorized Linear work
resolve the team's Done UUID and call `linear_edit_issue` with the issue
UUID and stateId. Use `commands/dip.md` for requested post-merge cleanup.
Report PR, reviewed SHA, findings, applied or declined fixes, retained
checks or enforcement gaps, remaining threads, CI and actual merge status.
