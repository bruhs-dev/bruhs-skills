# Sync project state and derived rules

From the project root send the same complete JSON via stdin to each of
these commands. Use a checked pipeline (pipefail), check both exit codes
and stop on any error. Never interpolate untrusted JSON into shell text.

```bash
python3 <SKILL_DIR>/scripts/sync_bruhs_block.py --kind state --root .
python3 <SKILL_DIR>/scripts/derive_stack_rules.py | python3 <SKILL_DIR>/scripts/sync_bruhs_block.py --kind rules --root .
```

Verify matching state and rules in CLAUDE.md and AGENTS.md. Check the
diff for preserved hand-written text. If only one update succeeded report
the partial state before retrying. Do not overwrite unrelated edits.
