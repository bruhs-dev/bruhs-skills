## Step 3 — Embed in the PR body

Reviewers can only see media that is hosted; a local `/tmp` path renders as nothing. Two honest paths — pick based on whether you need a guaranteed inline **video player**:

**A. Fully automated (images render inline; video as a link).** Push the captured media to a dedicated, never-merged `bruhs-assets` branch and reference the raw URLs:

```bash
OWNER_REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
BR=$(git branch --show-current)
DEST=".bruhs/pr-media/$BR"
tmp=$(mktemp -d)
git worktree add -q "$tmp" --orphan bruhs-assets 2>/dev/null || git worktree add -q "$tmp" bruhs-assets
mkdir -p "$tmp/$DEST"
# Copy only reviewed files for this PR. Check each copy before continuing.
cp "$DESKTOP" "$MOBILE" "$DEMO/demo.mp4" "$DEMO/poster.png" "$tmp/$DEST/"
( cd "$tmp" && git add -- "$DEST" && git commit -q -m "chore(pr-media): $BR" && git push -q origin bruhs-assets )
git worktree remove "$tmp"
# Raw URL pattern (images render inline in the PR body):
#   https://raw.githubusercontent.com/$OWNER_REPO/bruhs-assets/$DEST/desktop.png
```

**B. Guaranteed inline video player (one manual paste).** GitHub renders an inline `<video>` player **only** for files uploaded through its web composer (the `github.com/user-attachments/assets/...` domain) — this is not reachable from `gh`/CLI. So for a playable recording, print the saved file paths and a ready-to-paste block, and ask the user to drag the `.webm`/`.mp4` into the PR description. Be explicit that this one step is manual; do not claim a CLI upload yields an inline player when it does not.

### The `## UI preview` block to write into the PR body

```markdown
## UI preview

Verified with `/expect` (adversarial browser tests via chrome-devtools): <1-line result>.

**Desktop (1280×800)**
| Before | After |
|---|---|
| ![before](<raw-url-or-attachment>) | ![after](<raw-url-or-attachment>) |

**Mobile (390×844)**
![mobile](<raw-url-or-attachment>)

**Recording** — <interaction shown>
<!-- drag demo.mp4 here for an inline player; file: .git/bruhs/demo/<slug>/demo.mp4 -->
https://github.com/<owner>/<repo>/... (link or attachment)
```
