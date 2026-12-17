## Merge Conflict Path

Triggered by `--resolve-conflicts`, or auto-triggered when the PR's `mergeStateStatus` is `DIRTY` and the user opts in. Resolves conflicts non-interactively, validates, and stages — never auto-pushes.

### Detect

```bash
gh pr view --json mergeable,mergeStateStatus,baseRefName --jq '{mergeable, status: .mergeStateStatus, base: .baseRefName}'
```

`mergeStateStatus: DIRTY` = conflicts. `BLOCKED` / `BEHIND` = behind base but no conflicts (just merge base in). `CLEAN` = no action.

### Resolve

```bash
git fetch origin "<base>"
git merge "origin/<base>" || true   # do not bail on conflict exit code
git status --short --porcelain | awk '$1 ~ /^(UU|AA|DD|AU|UA|DU|UD)$/ {print $2}' > /tmp/peep-conflicts.txt
```

For each conflicting file:

1. Read the file, identify the conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`).
2. Resolve with **minimal, correctness-first** edits.
3. Default to **preserving both sides** when safe. When the two sides are mutually exclusive, choose the variant that:
   - compiles
   - keeps public behavior stable
   - matches the intent of *this PR* (the one being peeped), not the base
4. Never leave conflict markers behind. Grep for them before continuing:
   ```bash
   grep -rn '^<<<<<<<\|^=======$\|^>>>>>>>' --include='*' .
   ```

### Lockfile conflicts

Never hand-resolve lockfiles. Regenerate them via the package manager:

| File | Command |
|---|---|
| `package-lock.json` | `npm install` |
| `pnpm-lock.yaml` | `pnpm install` |
| `yarn.lock` | `yarn install` |
| `bun.lock` | `bun install` |
| `Cargo.lock` | `cargo build` (or `cargo update -p <pkg>` for surgical resolution) |
| `uv.lock` | `uv lock` |
| `poetry.lock` | `poetry lock --no-update` |

### Validate

After resolution, run the project's typecheck + lint + tests (same harness as Step 5.5 of `yeet`):

```bash
bash "<SKILL_DIR>/scripts/validate_pr_ready.sh"
```

If validation fails, **do not** stage. Surface the failure to the user — the conflict resolution was wrong, not just lint-noisy.

### Stage and commit

```bash
git add <resolved-files> <regenerated-lockfiles>
git commit -m "chore: resolve conflicts with <base>"
```

### Guardrails

- **Never broad-refactor while resolving conflicts.** That's a separate PR.
- **Never push automatically** after resolving conflicts. The user should eyeball the resolution commit first. Push happens at the normal peep commit step (or via `--land`).
- **Never bypass hooks** (`--no-verify`).
- **Never `git reset --hard` to "make conflicts go away"** — that throws away one side silently.
