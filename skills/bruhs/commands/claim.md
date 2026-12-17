---
description: Adopt bruhs in an existing repository, migrate legacy configuration, detect the stack and optionally connect Linear.
---

# claim

Run `/bruhs:claim` at the project root. Script paths start at `<SKILL_DIR>`,
the folder containing SKILL.md.

## 1. Respect existing configuration

Run `python3 <SKILL_DIR>/scripts/read_bruhs_block.py --kind state --root .`.
Check for marker blocks in CLAUDE.md and AGENTS.md and for the legacy file
separately because this helper falls back to `.claude/bruhs.json`.
Stop on malformed or conflicting copies and explain the discrepancy.

- Existing marker takes precedence. Mention any dormant legacy file.
  Ask “Reconfigure?” with Yes to re-detect or No to exit. Wait before any
  writes or Linear calls unless already answered.
- Legacy only. Offer Migrate (recommended), Re-detect from scratch or Cancel.
  For migration preserve the JSON verbatim, including unknown fields, skip
  detection and go directly to sync. For re-detection use only current evidence.
- Neither present. Proceed with detection.

## 2–6. Detect and confirm

Run the skill's `scripts/detect_stack.py .` with python3. Verify low-confidence
signals against manifests, workspace directories, lockfiles and source.
Check monorepo packages individually. Distinguish languages, frameworks,
styling, UI libraries, database, auth, tooling, testing and infrastructure.

Run `python3 <SKILL_DIR>/scripts/detect_mcp_servers.py --root .`.
Use [Linear setup](../references/linear-setup.md) only for available
workspaces. With none, announce git-only mode and skip Linear prompts.
Collect installed server names and relevant available skills for the
detected stack (e.g. shadcn, Better Auth, AI SDK or React). Validate via
the available catalog or find-skills without invoking or installing them.

Summarize detected stack and uncertainties. Offer confirmation, corrections
or cancellation. Honor pre-confirmed choices. Don't write before confirmation.

## 7–8. Sync and report

Assemble state per [config](../references/config.md) and follow
[sync](../references/sync.md). After a successful migration or re-detection
with a legacy file, ask “Delete the legacy .claude/bruhs.json?” and wait
for explicit Yes before removing only that file. Report both updated files,
detected and empty fields, actual integrations and retained legacy state.
If Linear is absent, explain how to connect it later by rerunning claim.
