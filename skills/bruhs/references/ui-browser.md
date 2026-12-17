### Playwright reference (fallback driver)

```javascript
import { chromium, devices } from 'playwright'

const browser = await chromium.launch()
// Touch emulation: a phone profile sets hasTouch, isMobile, a coarse pointer and the UA
const ctx = await browser.newContext({ ...devices['iPhone 13'] })
const page = await ctx.newPage()

// Throttled 3G via CDP (Chromium only)
const cdp = await ctx.newCDPSession(page)
await cdp.send('Network.enable')
await cdp.send('Network.setCacheDisabled', { cacheDisabled: true })
await cdp.send('Network.emulateNetworkConditions', {
  offline: false, latency: 400,
  downloadThroughput: (400 * 1024) / 8, uploadThroughput: (400 * 1024) / 8,
})

await page.goto('http://127.0.0.1:<port>/<route>')
await page.screenshot({ path: '/tmp/bruhs-ui-audit/01-nav-before-390-touch-3g.png', fullPage: true })

// Width sweep (desktop context, no touch)
const desk = await browser.newContext()
const dp = await desk.newPage()
for (const w of [320, 768, 1024, 1280, 1920]) {
  await dp.setViewportSize({ width: w, height: 900 })
  await dp.goto('http://127.0.0.1:<port>/<route>')
  const overflow = await dp.evaluate(() => document.documentElement.scrollWidth > innerWidth)
  // overflow === true → horizontal scroll bug at this width
}
await browser.close()
```
