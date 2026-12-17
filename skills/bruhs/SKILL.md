---
name: bruhs
description: Use bruhs workflows to scaffold or adopt a repo, plan and build features, verify fixes, audit code or prose, ship and review PRs, or capture UI design references. Also supports architecture diagrams, test strategy, git recaps, vocabulary and tutoring. Use for named bruhs commands or when the request calls for one of these workflows.
---

# bruhs

Paths are relative to this directory (`<SKILL_DIR>`). Read **only the selected**
`commands/<name>.md`, then the references needed for that task and mode.
Accept `/bruhs:<name>` and natural language such as “bruhs cook APP-42”.
For unknown commands list the options and clarify without side effects.
For bare `/bruhs` use [the picker](references/menu.md). Stay within the requested
command and options. Obtain authorization for any additional action.

| Name | When to use |
|---|---|
| [spawn](commands/spawn.md) | Scaffold a project or add a workspace |
| [claim](commands/claim.md) | Adopt bruhs, detect stack, bind integrations and sync rules |
| [cook](commands/cook.md) | Plan or implement a feature from a description or ticket |
| [verify](commands/verify.md) | Test a claim against a control and report a verdict |
| [slop](commands/slop.md) | Audit code, check a branch diff or clean up prose |
| [yeet](commands/yeet.md) | Validate, branch, commit and open a PR, optionally with Linear |
| [walk](commands/walk.md) | Explain a PR in markdown, an interactive canvas or video |
| [land](commands/land.md) | Watch checks and repair reproducible CI failures |
| [peep](commands/peep.md) | Review a PR or handle feedback, optionally merge |
| [dip](commands/dip.md) | Clean up a verified merged branch and restore work |
| [recap](commands/recap.md) | Summarize shipped work over a date range |
| [deepen](commands/deepen.md) | Find shallow modules and design deeper interfaces |
| [drill](commands/drill.md) | Audit test infrastructure and plan improvements |
| [doodle](commands/doodle.md) | Render architecture and change diagrams |
| [school](commands/school.md) | Teach a topic or codebase one question at a time |
| [swipe](commands/swipe.md) | Measure a visual reference into a reusable taste canvas |
| [lingo](commands/lingo.md) | Find expert terms, analogies and a clearer description |

## Working agreements

- Follow the user's scope, existing project conventions and permission boundaries.
  Scale planning and review to the risk. Ask when a decision affects the result
  or needs authorization. Respect explicit choices already made.
- For engineering work use [engineering principles](practices/engineering-principles.md).
  Require evidence for operational numbers. Fix confirmed failures with a retained
  check in normal validation or disclose the enforcement gap. Report what was
  actually verified.
- Use project skills and `practices/<stack>.md` selectively when they resolve
  a particular decision. For uncertain dependency behavior check the locked
  source per [source guidance](practices/source-ground-truth.md).
  Use [writing guidance](practices/writing.md) when drafting public copy,
  tickets, PRs or review replies.
- Project state and stack rules live in mirrored `bruhs:state` and `bruhs:rules`
  blocks in CLAUDE.md and AGENTS.md. Preserve hand-written text. For formats,
  migration and workspace-specific Linear calls see [config](references/config.md).
- Commands use Claude Code tool names. Use equivalent tools on other hosts.
  See [tool mappings](references/harness-tools.md) for fallbacks when needed.
