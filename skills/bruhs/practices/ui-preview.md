# UI preview

Exercise changed routes, forms, styles and templates in a real browser.
Prefer `/expect` with chrome-devtools. When unavailable, perform equivalent
checks with existing browser tools or project Playwright. Try rapid clicks,
invalid input, empty data, overflow, mobile and keyboard interaction. Apply
the [browser matrix](ui-design.md) for UI audits and visible cook changes.
Fix in-scope breakage and retest before presenting a successful preview.
If blocked, list missing checks. Never imply you used a tool you didn't run.

## Capture

Use safe sample data. Redact secrets, emails and customer data before
capture. Save screenshots under `/tmp/bruhs-ui-preview/` at desktop
1280×800 and mobile 390×844. Capture a comparable baseline when meaningful
without disturbing user work. Reject blank images and failed navigations.
See [capture tools](../references/capture-tools.md) for examples.

Record the changed interaction and its result. Use
[demo recording](demo-recording.md) for shots, device settings and redaction.

```bash
DEMO="$(git rev-parse --absolute-git-dir)/bruhs/demo/<slug>"
node <SKILL_DIR>/scripts/record_demo.mjs observe http://127.0.0.1:<port>/<route>   # roles and names for targets
node <SKILL_DIR>/scripts/record_demo.mjs check  "$DEMO/shots.json"
node <SKILL_DIR>/scripts/record_demo.mjs record "$DEMO/shots.json" --out "$DEMO"         # demo.mp4 + poster.png
```

Use a mobile flow for responsive changes. If the recorder cannot run,
disclose the fallback to browser recording. Inspect the actual media for
accuracy and sensitive content. Preserve verified artifacts for yeet.

## PR handoff

Only publish approved media to an authorized destination. For embedding,
see [hosting and PR template](../references/preview-hosting.md). Report
the verification performed, hosted URLs or missing upload steps honestly.
Stop only servers you started and clean up only your own temporary files
after handoff.
