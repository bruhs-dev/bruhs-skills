## Stacked PRs

Examples assume main. Substitute the real base and branch names. Confirm branch ownership and rewrite authorization before restacking.

Stack when one change is too big to review in one pass but its parts depend on each other. Each PR targets the branch below it, so each diff shows only its own layer.

### Slice by subject

- One subject per PR, in dependency order: schema/storage first, then core logic, then wiring, then UI.
- Schema or migration changes always ship in their own PR ahead of the code that uses them, stacked or not (Step 2 → *Schema split check*).
- A change to a shared file lands in the PR that owns that subject, not the PR that happened to need it.

### Create

```bash
git switch -c feat/a-schema origin/main      # bottom of the stack
# ...commit...
git push -u origin feat/a-schema
gh pr create --draft --base main --title "feat(store): add rewards table" --body-file <body>

git switch -c feat/b-logic                   # branch from the layer below
# ...commit...
git push -u origin feat/b-logic
gh pr create --draft --base feat/a-schema --title "feat(rewards): grant on purchase" --body-file <body>
```

Each PR body opens with the stack position and links: `Stack: 2/3 — after #101, before #103`.

### Update a lower layer

```bash
git switch feat/c-ui                          # top of the stack
git rebase --update-refs feat/a-schema        # moves every branch in between too (git ≥ 2.38)
```

Then **push only branches whose content moved**. A reviewer sees a moved SHA and can't tell a no-op rewrite from a real change, so every push resets their confidence in what they already read.

```bash
for b in feat/a-schema feat/b-logic feat/c-ui; do
  git diff --quiet "origin/$b" "$b" && echo "skip $b (unchanged)" && continue
  git push --force-with-lease origin "$b"
done
```

If a reviewer is mid-review, batch the fixes, verify locally, tell them what's coming, and push once.

### Merge bottom-up

1. Merge the bottom PR. When its branch is deleted, GitHub retargets the next PR to `main`.
2. Before touching the next branch, confirm its parent is merged: `gh pr view <n> --json state,baseRefName`. Pushing to a merged PR's deleted branch silently recreates it as an orphan.
3. After a **squash** merge, the child still carries the parent's original commits. Drop them:
   ```bash
   git fetch origin
   git rebase --onto origin/main <old-parent-tip> feat/b-logic
   gh pr edit <n> --base main        # if GitHub didn't retarget
   ```
   `<old-parent-tip>` is the last commit of the parent branch before the merge (`git rev-parse feat/a-schema` before you delete it locally).
4. Run the [Tree-Identity Guard](tree-identity.md) on the child's own diff (`git diff origin/main...HEAD`) before pushing.
5. Repeat for each layer; `/bruhs:dip` once the top merges.
