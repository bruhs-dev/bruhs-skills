## Local Surfaces

Reuse the repo's own test/demo harness if one exists. Otherwise assemble a temporary harness in `/tmp/` and clean it up after.

### CLI / TUI

Prefer tmux for managed sessions:

```bash
SESSION="verify-$(date +%s)"
tmux new-session -d -s "$SESSION" -- <command-under-test>
tmux capture-pane -pt "$SESSION" > /tmp/verify-baseline.txt
tmux send-keys -t "$SESSION" "<input>" Enter
# wait for a concrete screen pattern, not a sleep
tmux capture-pane -pt "$SESSION" > /tmp/verify-treatment.txt
tmux kill-session -t "$SESSION"
```

Fall back to a PTY probe (Python `pty` module) if tmux is unavailable. Prefer **deterministic waits on screen patterns** over `sleep`.

### UI

Reuse the project's Playwright/Cypress harness if present. Otherwise a minimal probe:

```javascript
import { chromium } from 'playwright'

const browser = await chromium.launch()
const page = await browser.newPage({ viewport: { width: 1280, height: 800 } })
await page.goto('http://127.0.0.1:<port>')
await page.getByRole('button', { name: /submit/i }).click()
await page.screenshot({ path: '/tmp/verify-after.png', fullPage: true })
await browser.close()
```

Do not add Playwright as a project dependency just for the probe — use what's already in `package.json`.

When the evidence is a behavior someone should watch (and with `--keep-artifacts`), record it with `scripts/record_demo.mjs` into `/tmp/verify-this/<slug>/treatment/`: same steps as the probe, written as a shot list, captured at device pixels with a cursor and zooms on the result. Its `demo.mp4`, `poster.png` and `manifest.json` are the receipt `/bruhs:walk --video` uses. Format → `practices/demo-recording.md`.

For Electron / Chromium apps launched with `--remote-debugging-port=<port>`, use `chromium.connectOverCDP('http://127.0.0.1:<port>')` and select the page by a stable app-root selector, **not** by tab order.

### Performance

```bash
# Baseline
hyperfine --warmup 3 --runs 10 -n baseline '<command>' > /tmp/verify-baseline.json --export-json /tmp/verify-baseline.json

# Treatment (after switching to changed state)
hyperfine --warmup 3 --runs 10 -n treatment '<command>' --export-json /tmp/verify-treatment.json
```

If `hyperfine` is unavailable, fall back to repeated `time` runs with identical warmup. **Same machine, no other heavy processes, same battery/AC state.**

### Memory

Force GC if available, take a heap snapshot, perform the suspected operation N times, force GC again, snapshot again. Compare retained size of the relevant constructor.
