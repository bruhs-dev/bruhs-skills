**Screenshots — chrome-devtools MCP** (the tool `/expect` already uses). If connected, drive navigation + screenshots through it:

```javascript
// Detect: ToolSearch("select:mcp__chrome-devtools__take_screenshot")
// then navigate to the route and take_screenshot per viewport.
// Tools are prefixed mcp__chrome-devtools__* (navigate, set viewport, screenshot).
```

**Scripted measurement — [agent-browser](https://github.com/vercel-labs/agent-browser)** (`npm i -g agent-browser && agent-browser install`). It drives its own Chrome, so it doesn't touch the user's browser, and one pass can interact, measure and record. Use it when a parity claim needs a number ("the icon sits 4px off") or when chrome-devtools isn't connected:

```bash
agent-browser set viewport 1280 800 2                                  # 2 = retina
agent-browser record start /tmp/bruhs-ui-preview/video/demo.mp4 http://127.0.0.1:<port>/<route> --cursor
agent-browser wait --text "<visible text>"
agent-browser snapshot                                                 # get @eN refs
agent-browser click @e2
agent-browser eval "JSON.stringify(document.querySelector('<sel>').getBoundingClientRect())"
agent-browser screenshot /tmp/bruhs-ui-preview/desktop-after.png
agent-browser record stop                                              # needs ffmpeg (agent-browser doctor)
```

It starts from a fresh profile, so log in as part of the flow for authenticated pages.

**Fallback — the project's Playwright** (do not add it as a dep just for this; use what's in `package.json`). Its `recordVideo` captures CSS pixels (half resolution on a 2x screen) with no cursor, so use it for a recording only when `record_demo.mjs` can't run:

```javascript
import { chromium } from 'playwright'

const OUT = '/tmp/bruhs-ui-preview'
const browser = await chromium.launch()
// recordVideo on the context captures the whole session as .webm
const ctx = await browser.newContext({
  viewport: { width: 1280, height: 800 },
  recordVideo: { dir: `${OUT}/video`, size: { width: 1280, height: 800 } },
})
const page = await ctx.newPage()
await page.goto('http://127.0.0.1:<port>/<route>')
await page.screenshot({ path: `${OUT}/desktop.png`, fullPage: true })

// Drive the key interaction so the recording SHOWS the behavior, not a static page
await page.getByRole('button', { name: /ship it/i }).click()
await page.screenshot({ path: `${OUT}/desktop-after.png`, fullPage: true })

// Mobile viewport
await page.setViewportSize({ width: 390, height: 844 })
await page.screenshot({ path: `${OUT}/mobile.png`, fullPage: true })

await ctx.close()   // finalizes the .webm recording
await browser.close()
```

Verified-real capture flow (proven): `navigate → screenshot` produces a true PNG of the rendered page (e.g. `1280×720 PNG`, ~160 KB). If a screenshot comes back empty/0-byte or the navigate step errored, the capture is invalid — do not embed it.
