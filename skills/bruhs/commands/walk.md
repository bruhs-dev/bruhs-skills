---
description: Generate a reviewer walkthrough for a PR — markdown by default (postable as a PR comment), interactive HTML canvas or a narrated video (local voice) opt-in. Categorizes files into core vs mechanical, summarizes verbose code as pseudocode, surfaces risk and migration order. Use when posting a PR for review, or asked to "walk through this PR".
---

# walk - PR Reviewer Walkthrough

## Invocation

- `/bruhs:walk` — Walkthrough for the current branch's PR (markdown)
- `/bruhs:walk 42` — Walkthrough for PR #42
- `/bruhs:walk --canvas` — Interactive HTML page served locally
- `/bruhs:walk --canvas --kill` — Stop only this walkthrough’s server and return before fetching the PR
- `/bruhs:walk --post` — Post the markdown walkthrough as a PR comment
- `/bruhs:walk --commit-body` — Update the PR body's Walkthrough section with the walkthrough
- `/bruhs:walk --max-pseudocode N` — Apply a user-chosen changed-line threshold for pseudocode summaries
- `/bruhs:walk --video` — Narrated video walkthrough, rendered and voiced locally, for the author to watch first
- `/bruhs:walk --video --post` — After the author approves it, post the transcript comment and hand over the video to attach
- `/bruhs:walk --video --tts piper|say|espeak-ng|none` — Force a narration engine (default: best available)

Default to local markdown. For canvas or video load only the requested
[canvas](../references/walk-canvas.md) or [video](../references/walk-video.md)
workflow. Video posting always requires author review of the render.
For `--commit-body`, preserve unrelated sections in the latest PR body.

## Workflow

### Step 1: Fetch PR Data

```bash
# An explicit PR takes precedence. Omit the argument for the current branch.
pr=$(gh pr view ${PR_NUMBER:+"$PR_NUMBER"} --json number,title,body,baseRefName,headRefName,additions,deletions,changedFiles,author)
PR_NUMBER=$(printf %s "$pr" | jq -r .number)

# Pull file-level diffs (used for both modes)
gh api "repos/{owner}/{repo}/pulls/${PR_NUMBER}/files" --paginate \
  --jq '.[] | {filename, status, additions, deletions, patch}' \
  > /tmp/walk-pr-${PR_NUMBER}-files.json

# Existing review comments (so we can hint at unresolved threads)
gh api "repos/{owner}/{repo}/pulls/${PR_NUMBER}/comments" \
  --jq '.[] | {user: .user.login, body, path, line}' \
  > /tmp/walk-pr-${PR_NUMBER}-comments.json
```

### Step 2: Read the Diff

Open each changed file's patch from `/tmp/walk-pr-<N>-files.json`. Build a mental model:

- What is this PR doing? Write the shortest TL;DR that preserves the behavior and why.
- Which files contain the **core logic**?
- Which files are **mechanical** (lockfiles, generated code, formatting, imports)?
- Are there **moved blocks** deleted in one location and added identically elsewhere?
- What's the **migration order** if the changes need to land in a specific sequence?
- Where's the **risk**? New code paths, dropped error handling, behavior changes hidden in refactors?

### Step 3: Categorize Files

See [File Categorization](#file-categorization). For each file decide: `core` | `mechanical` | `moved` | `test`.

### Step 4: Identify Pseudocode Candidates

Any file that is harder to review as a raw diff and boils down to a recognizable
algorithm (retry/backoff, validator, state machine, RPC handler, paginator) is a
**pseudocode candidate**. When the user supplied `--max-pseudocode`, also apply that
explicit threshold. See [Pseudocode Summaries](#pseudocode-summaries).

### Step 5: Deliver

- **markdown (default)**: print the walkthrough to the chat so the user can copy-paste.
- **Markdown `--post` only**: write the markdown to `/tmp/walk-pr-<N>-body.md`, then
  ```bash
  gh pr comment <PR#> --body-file /tmp/walk-pr-<N>-body.md
  ```
  Output the resulting comment URL.
- **`--commit-body`**: write back to PR body, replacing or appending a `## Walkthrough` section.
  ```bash
  gh pr edit <PR#> --body-file <complete-updated-body>
  ```
- **`--canvas`**: see [Canvas Mode](../references/walk-canvas.md).
- **`--video`**: see [Video Mode](../references/walk-video.md).

## File Categorization

| Category | What goes here |
|---|---|
| **core** | Files where reviewers should spend most of their time. New logic, behavior changes, public API edits, schema/migration files. |
| **moved** | Files with a meaningful verbatim block moved between locations (often refactor extractions). Tag them and link the source/destination. |
| **test** | Test files. Useful as evidence the change is covered; usually skim, not read line-by-line. |
| **mechanical** | Lockfiles (`package-lock.json`, `pnpm-lock.yaml`, `Cargo.lock`, `uv.lock`), generated code (`*.gen.ts`, Convex `_generated/`, GraphQL codegen, `openapi.*.ts`), pure formatting, import-only rearranges, copyright headers. Collapse by default. |

Check the actual content before collapsing a rename, move or generated file.
Highlight any behavior changes inside moves as core changes. Fetch missing
or truncated patches from the base and head. Order by dependency and risk.

Detection heuristics:

```bash
# Mechanical signals
- file matches: '.*lock(file)?\.(json|yaml|toml)$', '_generated/', '\.gen\.(ts|tsx|js)$', 'dist/', 'build/'
- file's diff has 0 net change in non-whitespace, non-import lines
- file's diff is exclusively renames/case changes

# Moved-block detection
- find consecutive `-` lines that match (verbatim, modulo whitespace) consecutive `+` lines elsewhere in the diff
- if matches found across files, tag both ends with the same `moved:N` group label
```

## Pseudocode Summaries

For a verbose file that implements a recognizable shape, replace the diff with a plain-English pseudocode block. Keep the real diff one click away (collapsed in canvas, in a `<details>` in markdown).

Good shapes for pseudocode:

- retry/backoff loops
- validators (input → result)
- state machines (states → transitions)
- pagination / cursor logic
- request handlers (parse → authorize → execute → respond)
- reducers / event handlers

Bad shapes for pseudocode (just show the diff):

- type definitions
- config / schema
- tests (the assertions *are* the summary)

## Markdown Template

```markdown
# Walkthrough — PR #<N>: <title>

**Author:** @<author>  **Base:** `<base>` ← `<head>`  **Size:** +<add> / -<del> across <files> files

## TL;DR
<1-2 sentence summary of what this PR does and why>

## Where to start
<which file or section to read first; for non-trivial PRs, give a reading order>

## Core changes

### `<path/to/file.ts>` — `+<add> / -<del>`
**Why this matters:** <one sentence>

<inline diff snippet OR pseudocode summary if file is large>

### `<path/to/other.ts>` — `+<add> / -<del>`
…

## Moved code

- `<from>` → `<to>`: <what moved, why>

## Mechanical changes (skim only)

<details>
<summary><N> mechanical files (lockfiles, generated, formatting)</summary>

- `pnpm-lock.yaml` — `+128 / -64`
- `convex/_generated/api.d.ts` — `+12 / -8`
- …
</details>

## Risk callouts

- [ ] <risky behavior change> — reviewer please double-check <file:line>
- [ ] <migration order required>: deploy <X> before <Y>
- [ ] <existing unresolved review thread>

## Test plan
<from PR body, or derived from the new tests in this diff>
```
