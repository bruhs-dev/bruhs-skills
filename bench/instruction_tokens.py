"""Measure full-file instruction sizes. Run with uv run --script instruction_tokens.py [revision]."""
# /// script
# requires-python = ">=3.10"
# dependencies = ["tiktoken>=0.9"]
# ///
import argparse
import subprocess
from pathlib import Path

import tiktoken

ROOT = Path(__file__).resolve().parents[1]
SKILL = ROOT / "skills/bruhs"
# Explicit scenarios allow the same comparison even after a practice becomes optional.
SCENARIOS = {
    "cook + principles": ["commands/cook", "practices/engineering-principles"],
    "cook + typed UI + motion": [
        "commands/cook", "practices/engineering-principles", "practices/_common",
        "practices/type-driven-design", "practices/typescript-react",
        "practices/ui-design", "practices/design-engineering",
    ],
}


def measure(revision):
    encoder = tiktoken.get_encoding("o200k_base")

    def count(name):
        path = SKILL / f"{name}.md"
        if revision:
            content = subprocess.check_output(
                ["git", "show", f"{revision}:{path.relative_to(ROOT)}"], cwd=ROOT
            ).decode()
        else:
            content = path.read_text()
        return len(encoder.encode_ordinary(content))

    sizes = {"SKILL": count("SKILL")}
    for path in sorted((SKILL / "commands").glob("*.md")):
        sizes[path.stem] = count(f"commands/{path.stem}")
    sizes["command files total"] = sum(sizes.values()) - sizes["SKILL"]
    for folder in ("practices", "references"):
        if revision:
            names = subprocess.check_output(
                ["git", "ls-tree", "--name-only", revision, f"{SKILL.relative_to(ROOT)}/{folder}/"],
                cwd=ROOT, text=True,
            ).splitlines()
            paths = [Path(name).relative_to(SKILL.relative_to(ROOT)) for name in names]
        else:
            paths = [path.relative_to(SKILL) for path in (SKILL / folder).glob("*.md")]
        sizes[f"{folder} total"] = sum(count(path.with_suffix("")) for path in paths if path.suffix == ".md")
    sizes["all instruction files"] = (
        sizes["SKILL"] + sizes["command files total"] + sizes["practices total"] + sizes["references total"]
    )
    for label, paths in SCENARIOS.items():
        sizes[label] = sizes["SKILL"] + sum(map(count, paths))
    return sizes


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("revision", nargs="?", help="compare against this git revision")
    args = parser.parse_args()
    current = measure(None)
    before = measure(args.revision) if args.revision else {}
    print(f"{'Instructions':30} {'Current':>8}" + ("    Before    Change" if before else ""))
    for label, size in current.items():
        row = f"{label:30} {size:8,d}"
        if before:
            old = before[label]
            row += f"  {old:8,d}  {size / old - 1:+8.1%}"
        print(row)
