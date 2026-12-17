---
description: Post-merge cleanup — switch to base branch, pull latest, delete the merged feature branch, restore any stash. Use right after a PR merges or when transitioning off a shipped branch.
---

# dip - Clean Up After Merge

`/bruhs:dip` cleans up the current feature branch after merge.

1. Record the current branch and tip, check `git status`, and determine the
   base with `gh repo view --json defaultBranchRef -q '.defaultBranchRef.name'`
   or the origin HEAD. Stop on detached HEAD, unknown base, or if already
   on base. For dirty work offer stash, explicit discard or abort and wait.
   Never discard without specific consent.
2. Switch with `git switch <base>` and fast-forward with `git pull origin <base> --ff-only`.
   Stop if either fails. Look for children with
   `gh pr list --base <feature> --json number,headRefName`. Preserve the parent
   SHA for [restacking](../references/stacked-prs.md) before deletion.
3. Confirm the feature tip is included in the updated base. Use safe
   `git branch -d <feature>` for a merged branch. Git may compare against
   the feature's upstream instead of base, so don't rely on that check alone.
   On unmerged work or a refusal ask “Delete anyway?” with Yes (force delete
   with `git branch -D`) or No (keep) and wait. Leave both copies intact
   without approval. Never delete a remote with unseen commits. When safe
   and authorized, delete an existing matching remote via
   `git push origin --delete <feature>`. Report local and remote results separately.
4. Inspect `git stash list` for the relevant `bruhs:` entry. Show its exact
   ref and message. Offer restore, keep or drop. Wait for the choice and
   target only that entry. Preserve conflicts and the stash on a failed pop.
5. Summarize the active branch, pull, deletions, saved parent tip and stash status.
