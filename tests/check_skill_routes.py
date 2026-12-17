"""Verify packaged command routes and local Markdown references without a model."""
from pathlib import Path
import re
import sys

SKILL = Path(__file__).resolve().parents[1] / "skills/bruhs"
# Instructions and shell examples also use paths relative to <SKILL_DIR>.
PACKAGE_PATH = re.compile(
    r"(?<![\w./])(?:<SKILL_DIR>/)?(?:practices|commands|references|scripts)/[\w.-]+\.(?:md|sh|py|mjs)\b"
)


def check(root):
    root = root.resolve()
    entry = root / "SKILL.md"
    commands = set((root / "commands").glob("*.md"))
    documents = {entry} | commands | set((root / "references").glob("*.md"))
    documents.update((root / "practices").glob("*.md"))
    links = {}
    for path in documents:
        links[path] = set()
        fence = None
        for num, line in enumerate(path.read_text().splitlines(), 1):
            for name in PACKAGE_PATH.findall(line):
                if not (root / name.removeprefix("<SKILL_DIR>/")).is_file():
                    yield f"{path.name}:{num} missing packaged file {name}"
            if fence:
                if line.strip() == fence:
                    fence = None
                continue
            match = re.match(r"^\s*(`{3,})", line)
            if match:
                fence = match[1]
                continue
            for dest in re.findall(r"\]\(([^\s:)]+\.md)(?:#[^)]*)?\)", line):
                target = (path.parent / dest).resolve()
                if target not in documents:
                    yield f"{path.name}:{num} missing local document {dest}"
                links[path].add(target)
        if fence:
            yield f"{path.name} unclosed Markdown fence"

    # Direct plugin invocations discover files. The skill router must reach the same set.
    routes = {path for path in links[entry] if path.parent == root / "commands"}
    for path in sorted(commands ^ routes):
        yield f"Command and router disagree on {path.name}"

    # Stack practices are selected by name.
    pending = [entry, *(root / "practices").glob("*.md")]
    seen = set()
    while pending:
        path = pending.pop()
        if path not in seen:
            seen.add(path)
            pending.extend(links.get(path, ()))
    for path in sorted(documents - seen):
        yield f"Unreachable reference {path.name}"


if __name__ == "__main__":
    errors = list(check(SKILL))
    if errors:
        sys.exit("\n".join(errors))
