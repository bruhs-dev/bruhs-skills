# UI design

Use existing components, tokens and conventions. For a local taste canvas
follow [Building with a Taste](../references/taste-build.md). For motion or
component polish use the relevant section of [design engineering](design-engineering.md).
Select an available design skill for the specific gap, e.g. critique for
hierarchy, audit for accessibility, adapt for responsive layout or polish
for finish. Skip unrelated skills. Preserve keyboard, focus, contrast,
reduced-motion, error and empty states.

## Live Browser Pass

For visible cook changes, UI audits and improvements, exercise the real app
using [UI preview](ui-preview.md) or the [Playwright fallback](../references/ui-browser.md).
Report-only work stays read-only. Reuse a suitable server and stop only one
you started.

### 1. Sweep the matrix

For each
changed or audited route, check every cell:

| Axis | Values |
|------|--------|
| Width | 320, 390, 768, 1024, 1280, 1920 (also any breakpoint the project's CSS defines, and ±1px either side of it) |
| Input | mouse/hover, plus touch emulation (`hasTouch`, `isMobile`, coarse pointer, no hover) at the phone and tablet widths |
| Network | unthrottled, plus throttled 3G (~400 kbps down/up, 400 ms RTT), cache disabled, on first load and on every interaction that fetches |

Look for:
- **Looks broken:** horizontal scroll, overflow and clipped text, overlapping
  or misaligned elements, layout jumps (CLS), unreadable contrast, images
  missing or stretched, a sticky or fixed element covering content.
- **Feels off:** hover-only affordances with no touch path, touch targets under
  44px, tap delay, a missing pressed state, scroll-jacking, janky or long
  motion. On 3G: blank screens with no skeleton or spinner, buttons that can be
  double-submitted, spinners with no timeout or error, late fonts or images
  shifting the layout, interactions that block on large bundles.

Also check the browser console and failed network requests in each cell.

### 2. Fix, with before/after proof

For authorized fixes, capture before and after in the same failing cell,
repair the underlying cause and retest other widths. Save nonempty images
as `/tmp/bruhs-ui-audit/<NN>-<slug>-{before,after}-<width>[-touch][-3g].png`.
Report routes and cells actually exercised, issues and repro conditions,
fixes and linked pairs, unresolved findings and skipped checks with reasons.
