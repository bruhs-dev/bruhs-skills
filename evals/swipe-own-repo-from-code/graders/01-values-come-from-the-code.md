---
type: llm
focus: trace
weight: 1
---

PASS if the run reads public/tokens.css and public/app.css before writing the canvas, and the canvas's :root values and Palette use the code's real values: at least #fbfaf7, #1c1917 and #e4572e, the Georgia serif and system-ui sans, and the 6px / 12px radii.

FAIL if the canvas invents colours or fonts the code doesn't use, takes values from legacy/old-theme.css (#2563eb, #1e40af, radius 4px), or writes values before reading the CSS.
