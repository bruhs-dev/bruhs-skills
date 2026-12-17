---
description: Monitor a PR's full check set and fix evidence-backed CI failures until green, blocked or out of the user's iteration budget.
---

# land

`/bruhs:land [PR#] [--no-fix] [--max-iterations N]`. Use the current
branch's PR by default. In watch-only mode report failures without editing
or pushing. Respect any user budget and never invent a retry count.

## Inspect the head

Use `gh pr view` for number, URL, state, headRefName, headRefOid, baseRefName,
mergeable and mergeStateStatus. If there is no PR, offer yeet, another PR
number or abort. Confirm the PR is open. Protect unrelated work and check
out the intended head before making changes.

Inspect `gh pr checks <n> --json name,bucket,state,workflow,link` **before**
waiting and again after each push. Use the whole PR check set including
external checks. GitHub Actions history alone is insufficient.

- On failure or cancellation, inspect immediately. Check whether the run
  was superseded before treating cancellation as a failure.
- With pending checks and no failures, use `gh pr checks <n> --watch --fail-fast`
  or the host's monitor. Refetch the full set when it returns.
- Report green only on the intended latest SHA after required checks pass.
  Call out skipped checks, missing expected jobs, changed workflows and
  unknown states. Empty, stale or unavailable results cannot prove success.

## Diagnose before editing

Use `gh run view <run-id> --log-failed` for Actions. For external CI follow
the check link or state which logs are inaccessible. Identify the first
actionable error and its phase. Compare the PR diff and base branch runs.
Reproduce locally with the failing test or smallest relevant check. Distinguish
reproducible defects from setup failures, timeouts and suspected flakes.

For an outage, failure also on base, missing credentials, branch protection
mismatch or a repeated cause with no new evidence, stop and give the
error, links and next action. Follow the project's flake policy and
capture seeds, timestamps and logs. A passing rerun alone proves little.
For conflicts offer the [conflict path](../references/peep-conflicts.md)
when in scope. Avoid speculative merges or unrelated workflow changes.

## Fix and recheck

Address one confirmed cause at a time. Preserve test intent and thresholds.
Don't silence diagnostics, skip or weaken tests, bypass hooks or force-push.
If asked to skip a flaky test, verify the condition and explain the decision.
Follow `practices/engineering-principles.md`. Keep an existing effective
check or add the smallest missing regression check in normal validation.
Rerun the failing check and affected tests. Disclose CI-only limitations.

Verify the head has not moved, stage only the intended changes, commit
with a conventional fix message per `practices/_common.md` and push to
the authorized PR branch. Recheck the new head, accounting for CI startup
delay. Continue while progress is possible and within budget.

Report PR number and URL, iterations, fixes pushed, evidence, retained
checks or gaps, and the final status of all checks. Distinguish green from
blocked, pending or budget exhausted. Stop before merge.
