---
description: Ship scoped work through validation, optional Linear tracking, a branch, Conventional Commit and GitHub PR.
---

# yeet

`/bruhs:yeet [ticket]`. Paths start at `<SKILL_DIR>`, the parent of
`commands/`. Use `practices/_common.md` for commit conventions and
`practices/writing.md` for ticket and PR copy. Respect the requested scope.
Check GitHub authentication and remote before writes.

## 0–2. Establish scope

Read project state with `python3 <SKILL_DIR>/scripts/read_bruhs_block.py --kind state --root .`.
For missing config offer claim or git-only unless already chosen. Inspect
`git status`, staged and unstaged diffs, stats and intended untracked files.
If nothing to ship, say “No changes to ship. Make some changes first!” and
stop before creating resources. For existing commits or stacks inspect
the range against the real base. Isolate unrelated work. Clarify ambiguous
scope or multiple independent changes before staging anything.

Choose a Conventional Commits type, optional scope and short imperative
title under 70 characters. If schema or migrations are bundled with app
code, stop and offer a split regardless of size. Ship migrations, journal
and generated schema alone first, then consuming code and tests. State
whether the schema changes behavior. Suggest splitting above roughly 400
reviewable lines, or document why the change belongs together. For stacks,
updates or bottom-up merges follow [stacked PRs](../references/stacked-prs.md).

## 3–5. Ticket and branch

With Linear enabled, use the configured workspace per
[config](../references/config.md). Prefer explicit ticket or cook's
`ticketContext`. Fetch by identifier, keep issue UUID and generated
`gitBranchName`, and never duplicate a ticket. Otherwise create an
authorized issue for the configured team and project with title, behavior,
acceptance criteria, current assignee and matching label IDs. If unavailable,
report the issue and offer git-only mode. In git-only mode skip all Linear
calls, references and status changes.

Create the branch with `git switch -c <branchName>` using Linear's name or
`<type>/<short-description>`. Reuse an existing intended branch safely.
Never overwrite a branch or bypass hooks.

## 5.5–7. Validate, commit and push

Run `bash <SKILL_DIR>/scripts/validate_pr_ready.sh` or project equivalents
for full typecheck, lint and tests. Verify what actually ran. On failure
stop, show the error and offer repair and rerun, abort, or an explicit
user override with unresolved checks disclosed. Confirm regression
coverage for fixes per `practices/engineering-principles.md`.

Stage only intended paths or hunks. Check the staged diff and verify the
tested tree matches the intended commit. Use the conventional title, a
`Fixes <TICKET-ID>` paragraph when applicable, then
`Assisted-by: <Agent>:<running-model-id>`. Never guess the model or add
agent co-authorship. Only rewrite history if requested and follow the
[tree-identity guard](../references/tree-identity.md) before and after.
Stop on a mismatch. Push with `git push -u origin <branch>`.

## 7.5–8. PR

Only for visible changes, use `practices/ui-preview.md`. Reuse current
verified cook artifacts or exercise the UI and capture desktop, mobile
and an interaction recording. Embed approved, accessible media with
captions. If blocked, say the preview is missing, what failed and how
to finish it. Never present a local path as hosted proof.

Fill the repository's PR template headings in order without changing
them. Otherwise use Summary, UI preview when applicable, Linear if linked,
Testing, and Risks. Scale detail to the diff.

- Lead with what changes after merge and why. For a fix include cause.
  For a refactor show evidence behavior is preserved. List checkable
  cases individually, using a table or rendered diagram when clearer.
- Explain intentional oddities and deviations under Decisions. Give
  Review focus and where to start for complex changes. Lead with core
  files and collapse mechanical churn and Background into details.
- Under Testing or the existing test plan include Ran, Mutation-checked
  (actual probe or none), and Not tested (always fill). Only tick satisfied
  boxes. Pair each risk with a watch signal such as a metric or log query.
- Scan against the writing practice. Before create or edit give only the
  body to a fresh reader when available. Check what changes, top risk,
  deviations and undefined terms. Repair unclear claims, including when
  performing this check yourself.

Create via `gh pr create --base <base> --head <branch> --title <title> --body-file <file>`.
Use CODEOWNERS without duplicate requests. Check for an existing PR on retry.

## 9–10. Handoff

After creation resolve the team's In Review state UUID and use
`linear_edit_issue` with issueId and stateId when linked. Report PR URL,
branch, commit, checks, preview gaps and ticket created or reused
(“📋 Using existing ticket” for reuse). In git-only mode say
“⚠ Linear not configured (git-only mode)” and mention `/bruhs:claim`.
For complex architecture suggest doodle, for large or moved diffs suggest
walk, and offer land for CI. Stop before further actions.
