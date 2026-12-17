# Register a project skill

Only persist a skill that applies to the work and is available. Honor
read-only requests. Do not install packages or change global settings.

Read fresh project state with `scripts/read_bruhs_block.py --kind state --root .`.
Append the new name once to `tooling.skills`, preserving order,
existing entries and unrelated fields. Follow [sync](sync.md)
and tell the user which skill was added or what failed.
