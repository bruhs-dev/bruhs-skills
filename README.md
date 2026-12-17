# bruhs

An end-to-end development lifecycle skill for AI coding agents — scaffold projects, plan and build features, prove fixes with evidence, ship and review PRs, audit architecture and tests, and capture visual taste. Works with Claude Code, Codex, Cursor, Gemini CLI, and any agent that reads `CLAUDE.md` or `AGENTS.md`.

> Every agent mistake becomes a lint rule, not a prompt.

Every confirmed failure follows the same loop: **find it → fix it → encode what would catch it → enforce it through normal validation** (regression tests, type/schema constraints, architecture checks, CI gates, or evals). See [Engineering Principles](skills/bruhs/practices/engineering-principles.md#turn-mistakes-into-tripwires).

## Install

**Claude Code** (plugin with `/bruhs:*` slash commands):

```bash
/plugin install bruhs --marketplace bruhs-dev/bruhs-skills
```

**Any Agent Skills-compatible agent** (Codex, Cursor, Gemini CLI, Claude Code, etc.):

```bash
npx skills add bruhs-dev/bruhs-skills
```

On agents without slash commands, ask by name (for example, `"run bruhs cook for PERDIX-145"`). [harness-tools.md](skills/bruhs/references/harness-tools.md) maps Claude Code tool names to their equivalents elsewhere.

## The loop

```
spawn / claim → cook → verify → slop --quick → yeet → walk → land → peep → dip
```

Run `/bruhs` for an interactive command picker, or invoke any command directly.

## Commands

### Start and build

| Command | What it does |
|---|---|
| [`/bruhs:spawn`](skills/bruhs/commands/spawn.md) | Create a new project or add an app/package to a monorepo (Next.js, TanStack Start, Astro, Tauri, Electron, Expo, Hono, FastAPI, Axum, Leptos, GPUI, Rojo, CLIs) |
| [`/bruhs:claim`](skills/bruhs/commands/claim.md) | Adopt bruhs on an existing repo — detects stack and MCPs, wires Linear, writes `bruhs:state` and `bruhs:rules` into `CLAUDE.md` and `AGENTS.md` |
| [`/bruhs:cook`](skills/bruhs/commands/cook.md) | Plan and build a feature end-to-end (design doc when warranted, behavior checks, review, pre-PR validation) |
| [`/bruhs:verify`](skills/bruhs/commands/verify.md) | Prove a claim or fix with falsifiable evidence (`VERIFIED`, `NOT VERIFIED`, or `INCONCLUSIVE`) |

### Ship and maintain

| Command | What it does |
|---|---|
| [`/bruhs:yeet`](skills/bruhs/commands/yeet.md) | Validate staged work, create a Linear ticket (optional), branch, commit, and open a PR |
| [`/bruhs:walk`](skills/bruhs/commands/walk.md) | Generate a reviewer walkthrough for a PR — markdown (`--post`), interactive HTML canvas (`--canvas`), or narrated video (`--video`) |
| [`/bruhs:land`](skills/bruhs/commands/land.md) | Watch PR checks and fix evidence-backed CI failures until green |
| [`/bruhs:peep`](skills/bruhs/commands/peep.md) | Address PR review threads in isolated per-thread subagents with local validation per fix, then merge |
| [`/bruhs:dip`](skills/bruhs/commands/dip.md) | Post-merge cleanup: switch to base branch, pull, delete merged local/remote branch, restore stashed work |
| [`/bruhs:recap`](skills/bruhs/commands/recap.md) | Summarize shipped work from git history (bugfixes, tech debt, net-new) |

### Audit and deepen

| Command | What it does |
|---|---|
| [`/bruhs:slop`](skills/bruhs/commands/slop.md) | Senior-engineer code audit (`--quick` for branch diff, `--fix` or `--report`), or meaning-preserving prose cleanup on text targets |
| [`/bruhs:deepen`](skills/bruhs/commands/deepen.md) | Find shallow modules and propose deeper interfaces (Ousterhout + Feathers lineage) |
| [`/bruhs:drill`](skills/bruhs/commands/drill.md) | Audit the 8 layers of the test safety net (from acceptance specs and mutation kill ratio to CI gates) and propose adoption plans |
| [`/bruhs:doodle`](skills/bruhs/commands/doodle.md) | Render architecture diagrams as tldraw images (`pr`, `module`, `deps`, `dependents`, `compare`, `map`, `freeform`) |

### Learn and design

| Command | What it does |
|---|---|
| [`/bruhs:swipe`](skills/bruhs/commands/swipe.md) | Measure a site, image, video, or your own UI into a live taste canvas in real code (`cook` and `slop` follow canvases in `taste/`) |
| [`/bruhs:lingo`](skills/bruhs/commands/lingo.md) | Teach the expert terms and neighboring-field analogies for what you're building (with verified citations) and rewrite your description |
| [`/bruhs:school`](skills/bruhs/commands/school.md) | Socratic tutoring on a topic, dependency, or part of the codebase — one question at a time, checked by running real code |

## What loads

The [entry point](skills/bruhs/SKILL.md) selects one command. Direct plugin
commands also work on their own. Each command links to specialized material
at the point of use. For example, a markdown walkthrough skips video
production, and planning a backend change skips browser checks. Configured
project skills are candidates. Load one when it applies to the current work.

Keep public flags and safeguards in the command. Put conditional procedures
and examples in [references](skills/bruhs/references/), and keep deterministic
validation in scripts. Run `bash tests/run_script_tests.sh` to check the
packaged routes, scripts and eval fixtures. See the [benchmark guide](bench/README.md#instruction-sizes)
to measure changes in instruction size.

## Core ideas

Commands share five terms and one operating rule from [engineering-principles.md](skills/bruhs/practices/engineering-principles.md):

- **Landmine** — a harmless-looking decision that creates a delayed failure
- **Receipt** — inspectable evidence or reasoning behind a decision
- **Tripwire** — an executable guardrail that fails actionably when an assumption breaks
- **Simple** — logic that decomposes naturally and removes complexity
- **Obvious** — code whose purpose, state, errors, and next change are visible in one pass

**No receipt, no operational number.** Timeouts, retries, concurrency limits, queue bounds, memory budgets, and cache sizes must come from measurements, quotas, capacity math, incidents, contracts, or explicit requirements — never guesses.

## Built-in practices

Commands select the relevant sections of [`skills/bruhs/practices/`](skills/bruhs/practices/) based on your project's detected stack:

- **Core:** engineering principles, type-driven design, architectural deepening, testing infrastructure, source-as-ground-truth, PR review, design docs, clear writing
- **Stacks:** TypeScript + React (Next.js, React Native, Tauri, Electron), Hono, Effect-TS, Python 3.12+ (uv/ruff/ty, FastAPI), Rust (ownership, errors, async, Axum, Leptos, GPUI, type-state)
- **UI & demos:** UI design, motion/design engineering, UI preview, browser demo recording

## Configuration

Project config lives in two marker-bounded blocks mirrored across `CLAUDE.md` and `AGENTS.md`: `bruhs:state` (detected stack, tooling, integrations) and `bruhs:rules` (stack-derived rules). Hand-written rules outside those blocks are never touched. Run `/bruhs:claim` to generate or update them (migrates legacy `.claude/bruhs.json` automatically).

<details>
<summary>Example <code>CLAUDE.md</code> / <code>AGENTS.md</code> blocks</summary>

````markdown
<!-- bruhs:state:begin v1 -->
<!-- AUTO-MAINTAINED BY /bruhs. Edits inside this block will be overwritten. -->

### Project State (managed by /bruhs)

```json
{
  "integrations": {
    "linear": {
      "mcpServer": "linear-myworkspace",
      "team": "TEAM-UUID",
      "teamName": "Your Team",
      "project": "PROJECT-UUID",
      "projectName": "Your Project",
      "labels": {
        "feat": "Feature",
        "fix": "Bug",
        "chore": "Chore",
        "refactor": "Improvement"
      }
    }
  },
  "tooling": {
    "mcps": ["linear", "notion", "context7"],
    "skills": ["shadcn", "vercel-react-best-practices"]
  },
  "stack": {
    "structure": "single",
    "framework": "nextjs",
    "styling": ["tailwind", "shadcn"],
    "database": ["drizzle-postgres"],
    "auth": "better-auth"
  }
}
```
<!-- bruhs:state:end -->

<!-- bruhs:rules:begin v1 -->
<!-- AUTO-MAINTAINED BY /bruhs. Stack-specific rules derived from detected stack. -->

### Stack-Specific Rules (managed by /bruhs)

#### Next.js (App Router)
- Server Components by default. Add `'use client'` only when you need state, effects, or browser APIs.
<!-- bruhs:rules:end -->
````

</details>

## Dependencies

| Tool | Required for | Notes |
|---|---|---|
| [GitHub CLI (`gh`)](https://cli.github.com/) | `yeet`, `walk`, `land`, `peep` | Authenticate with `gh auth login` |
| Linear MCP *(optional)* | Ticket lifecycle in `spawn`, `cook`, `yeet`, `peep` | Git-only mode works without it |
| tldraw MCP *(optional)* | `doodle` | [bruhs-dev/tldraw-mcp](https://github.com/bruhs-dev/tldraw-mcp) or `bassimeledath/tldraw-render` |
| Playwright + Chromium *(optional)* | `walk --video`, `swipe`, browser demos | Project Playwright works, or `npm i -g playwright && npx playwright install chromium` |
| `ffmpeg` (with `libass`) + `piper` *(optional)* | `walk --video` | `piper-tts` for local voice; falls back to macOS `say`, `espeak-ng`, or captions only |

<details>
<summary>Linear MCP setup (single & multi-workspace)</summary>

1. Create a personal API key in Linear (**Settings → API → Personal API Keys**).
2. Add one server entry per workspace to `~/.claude.json` (or your agent's MCP config):

```json
{
  "mcpServers": {
    "linear-myworkspace": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "mcp-server-linear"],
      "env": { "LINEAR_ACCESS_TOKEN": "lin_api_xxx" }
    }
  }
}
```

3. Restart your agent and run `/bruhs:claim` to bind the workspace (`integrations.linear.mcpServer`) to the project.

</details>

## Repository layout

```
.claude-plugin/   Plugin and marketplace manifests
skills/bruhs/     Self-contained Agent Skill (SKILL.md, commands/, practices/, scripts/, references/)
evals/            Model-in-the-loop eval cases (see evals/README.md)
bench/            Benchmark harness and tasks (see bench/README.md)
tests/            Deterministic script tests (bash tests/run_script_tests.sh)
```

## License

MIT
