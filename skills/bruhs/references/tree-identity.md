## Tree-Identity Guard

If you rewrite branch history before pushing (squash, fixup, reorder), you can accidentally drop changes. The guard verifies that the **tree** (the snapshot of files at HEAD) is identical before and after the rewrite — same files, same content, just a different commit history.

### Run before rewrite

```bash
# Snapshot the current tree hash and the upstream tree hash for diffing later
git fetch origin "$(git branch --show-current)" 2>/dev/null || true
ORIGINAL_HEAD=$(git rev-parse HEAD)
ORIGINAL_TREE=$(git rev-parse HEAD^{tree})
ORIGINAL_UPSTREAM_TREE=$(git rev-parse "@{u}^{tree}" 2>/dev/null || echo "(no upstream yet)")
echo "ORIGINAL_TREE=$ORIGINAL_TREE"
echo "ORIGINAL_UPSTREAM_TREE=$ORIGINAL_UPSTREAM_TREE"
```

### Rewrite history

Common operations:

```bash
# Squash all commits on this branch into one
git reset --soft "$(git merge-base HEAD origin/<base>)" && git commit -m "<conventional message>"

# Reorder / fixup interactively
git rebase -i "$(git merge-base HEAD origin/<base>)"
```

### Verify after rewrite

```bash
NEW_TREE=$(git rev-parse HEAD^{tree})

if [ "$NEW_TREE" = "$ORIGINAL_TREE" ]; then
  echo "✓ Tree identity preserved ($NEW_TREE)"
else
  echo "✗ Tree changed during rewrite!"
  echo "  Original: $ORIGINAL_TREE"
  echo "  Current:  $NEW_TREE"
  git diff "$ORIGINAL_TREE" "$NEW_TREE" --stat
  # STOP. Do not push.
fi
```

On mismatch stop before pushing. Inspect the lost or changed paths and
recover from the recorded commit without destroying uncommitted work.
For a restack onto a changed base compare the layer's own diff and
intended change against its old parent, accounting for base changes.
Never force-push a shared base, bypass hooks or rewrite commits anchoring
review comments. For an authorized rewrite of an owned feature branch use
`--force-with-lease` against the previously observed remote tip.
