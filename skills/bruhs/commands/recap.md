---
description: Summarize your authored commits over a time window into a short status update — bugfix / tech-debt / net-new classification, 2-5 bullets max. Use for standups, weekly retros, sprint reviews, "what did I get done" check-ins.
---

# recap - Status Update From Git Log

## Invocation

- `/bruhs:recap` — Default: last 7 days, current branch's repo, current git user
- `/bruhs:recap yesterday`
- `/bruhs:recap "last 3 days"`
- `/bruhs:recap "last week"` — Adds the bugfix/tech-debt/net-new classification paragraph
- `/bruhs:recap "2026-05-14..2026-05-21"` — Explicit date range
- `/bruhs:recap --all-authors` — Recap for the whole team, not just you
- `/bruhs:recap --branch main` — Restrict to a specific branch's history
- `/bruhs:recap --linear` — Cross-reference Linear ticket IDs in commit messages and pull ticket titles

## Workflow

Resolve the [window](#time-window-resolution) in the user's timezone.
Print absolute dates. Use the requested branch or HEAD. Unless
`--all-authors`, read `git config user.email` and stop if missing.
Use exact author email matching. Exclude merges, unstaged and staged work.

```bash
git log --no-merges --since="<from>" --until="<to>" --shortstat \
  --pretty=format:'%h%x09%ae%x09%ai%x09%s%x09%b%x1e' <branch>
```

Filter records by author before counting commits, file changes and lines.
If zero remain, say so and stop. Never attribute another author's work
to this user. With `--linear`, resolve linked ticket titles in the configured
workspace. If unavailable, keep the IDs and report that limitation.

Group by ticket or outcome. Collapse fixups, formatting and nits. Write
2–5 concise functional bullets where possible, without inflating impact
or claiming deployment from commit history. Use the [short or long
format](#output-templates). Include [classification](#classification-rules)
for weekly, 5+ day or Linear recaps. Check `practices/writing.md` for voice.

## Time Window Resolution

| User input | Resolution |
|---|---|
| (empty) | `7 days ago` → `now` |
| `yesterday` | `1 day ago 00:00` → `1 day ago 23:59:59` (one calendar day) |
| `today` | `today 00:00` → `now` |
| `last N days` | `N+1 days ago` → `now` |
| `last week` | `8 days ago` → `1 day ago` (excludes today) |
| `this week` | most recent Monday → `now` |
| `<YYYY-MM-DD>..<YYYY-MM-DD>` | Use literally |

Always convert relative inputs to absolute dates **before** running `git log`, and surface those absolute dates in the output. Future-you (or the user) reading the recap a month later needs to know what "last week" meant.

## Classification Rules

Map each grouped bullet to one of three buckets, based on commit subject prefix, ticket label (if Linear), or — fallback — diff inspection:

| Bucket | Signals |
|---|---|
| **Bugfix** | `fix:` prefix, `bug` / `Bug` Linear label, reverts, hotfix branches |
| **Tech debt** | `refactor:`, `chore:`, `docs:`, dependency bumps, type-only changes, test infra changes, deletions outnumbering additions by > 2× |
| **Net-new** | `feat:` prefix, `Feature` Linear label, new files in `src/` (not `__tests__`), new exported APIs |

Edge cases:
- A commit that fixes a regression in a feature shipped this same window → **Bugfix** (regression dominates).
- A refactor that enables a new feature still pending → **Tech debt** (capability isn't shipped yet).
- A test file added for a behavior that already existed → **Tech debt**, not Net-new.

## Output Templates

### Short (default, < 5-day window)

```
Recap — <from> → <to>  (<N> commits, <files> files, +<add>/-<del> LOC)

- <bullet 1>
- <bullet 2>
- <bullet 3>
```

### Long (≥ 5-day window or `--linear`)

```
Recap — <from> → <to>  (<N> commits, <files> files, +<add>/-<del> LOC)

- <bullet 1>          [PROJ-123]
- <bullet 2>          [PROJ-145, PROJ-149]
- <bullet 3>          (no ticket)

Classification:
  <one sentence on bugfix mix, tech-debt mix, and net-new>
```
