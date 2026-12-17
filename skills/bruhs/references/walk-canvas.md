## Canvas Mode

`--canvas` generates an interactive HTML page with collapsible files, moved-code highlighting (blue/purple instead of red/green), and pseudocode cards alongside the real diff.

### Asset bootstrap

The canvas needs `template.html`, `styles.css`, and `renderer.js`. Bruhs doesn't ship its own — it borrows the Cursor team-kit assets at use time:

```bash
ASSETS_DIR=/tmp/bruhs-walk-assets
mkdir -p "$ASSETS_DIR"
BASE="https://raw.githubusercontent.com/cursor/plugins/3347cbab5b54136f6fba0994c3a01a56f7fb7fca/cursor-team-kit/skills/pr-review-canvas"
for f in template.html styles.css renderer.js; do
  [ -f "$ASSETS_DIR/$f" ] || curl -sf "$BASE/$f" -o "$ASSETS_DIR/$f"
done
```

If any asset 404s, fall back to markdown mode and surface that to the user (don't fabricate a half-broken canvas).

### Build body HTML

Escape all PR-supplied text and attribute values. Write the body HTML directly — header, summary box, file cards, review checklist. Use the prebuilt CSS classes:

| Class | Purpose |
|---|---|
| `.header`, `.header-meta` | Page header |
| `.pill.add` / `.pill.del` / `.pill.files` | Stat badges |
| `.summary` | TL;DR box |
| `.file-card` / `.file-hdr` / `.file-body` | Collapsible file card (use `onclick="toggle(this)"`) |
| `.file-note` | Reviewer annotation inside a file card |
| `.bp-section` / `.bp-hdr` / `.bp-body` | Collapsed pseudocode/boilerplate card (use `onclick="toggleBP(this)"`) |
| `.verdict` | Final review checklist |
| `.ic` | Inline code reference |

For each file, drop a `<div data-diff="<sanitized-filename>"></div>` placeholder. `renderer.js` finds them after DOM load and fills them from a JSON blob embedded in the page.

### Safe assembly (do not skip)

Patch strings contain newlines, `</script>` substrings, and other HTML-fatal sequences. **Never** manually embed them into a `<script>` tag. Use this assembly:

```bash
# 1. Save patches as JSON via jq (handles escaping)
gh api "repos/{owner}/{repo}/pulls/${PR_NUMBER}/files" --paginate --slurp \
  --jq '[.[][] | {key: (.filename | gsub("[^a-zA-Z0-9]"; "_")), value: (.patch // "")}] | from_entries' \
  > "/tmp/walk-pr-${PR_NUMBER}-patches.json"

# 2. Python assembly (escapes <, >, & in the JSON before injection)
CANVAS_DIR=$(mktemp -d)
python3 <<PY
import json
from pathlib import Path

patches = json.loads(Path('/tmp/walk-pr-${PR_NUMBER}-patches.json').read_text())
body    = Path('/tmp/walk-pr-${PR_NUMBER}-body.html').read_text()
css     = Path('${ASSETS_DIR}/styles.css').read_text()
js      = Path('${ASSETS_DIR}/renderer.js').read_text()
tmpl    = Path('${ASSETS_DIR}/template.html').read_text()

safe_json = json.dumps(patches).replace('<', '\\\\u003c').replace('>', '\\\\u003e').replace('&', '\\\\u0026')

out = (tmpl
  .replace('/* INJECT_CSS */', css)
  .replace('/* INJECT_JS */', js)
  .replace('<!-- INJECT_BODY -->', body)
  .replace('{"__PR_DIFFS_PLACEHOLDER__":true}', safe_json))

Path('${CANVAS_DIR}/walk-pr-${PR_NUMBER}.html').write_text(out)
PY
```

### Serve and stop

Serve only the directory containing the assembled page. Use another
available port if 8432 is busy. Keep the PID, directory and port for
cleanup and verify the served URL before sharing it.

```bash
python3 -m http.server 8432 --bind 127.0.0.1 --directory "$CANVAS_DIR" &
CANVAS_PID=$!
```

Return the local URL, for example `http://127.0.0.1:8432/walk-pr-46.html`.
On `--canvas --kill` check that the saved PID still owns this exact server
and directory before stopping it. Never terminate an unrelated process on
the same port. Remove only files created for this walkthrough.
