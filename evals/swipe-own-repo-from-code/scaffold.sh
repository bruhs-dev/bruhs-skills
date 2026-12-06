#!/usr/bin/env bash
# A small static marketing app (fernly) whose look lives in public/tokens.css
# and public/app.css. The user asks bruhs to swipe the repo's own taste.
# Planted: inputs use radius 6 in one rule and 8 in another (a disagreement the
# run should surface), and legacy/old-theme.css is a blue theme no page links.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../_lib/helpers.sh"

eval_repo
eval_write public/tokens.css <<'EOF'
:root {
  --ground: #fbfaf7;
  --panel: #f3f1ec;
  --ink: #1c1917;
  --ink-soft: #57534e;
  --line: rgba(28, 25, 23, 0.1);
  --accent: #e4572e; /* primary action only */
  --serif: Georgia, "Times New Roman", serif;
  --sans: system-ui, -apple-system, "Segoe UI", sans-serif;
  --radius-control: 6px;
  --radius-panel: 12px;
  --ease-out: cubic-bezier(0.2, 0.8, 0.2, 1);
}
EOF
eval_write public/app.css <<'EOF'
body { margin: 0; background: var(--ground); color: var(--ink); font: 400 15px/24px var(--sans); letter-spacing: -0.01em; }
h1 { font: 600 56px/60px var(--serif); letter-spacing: -0.02em; margin: 0 0 16px; }
h2 { font: 600 28px/34px var(--serif); letter-spacing: -0.015em; }
.lede { color: var(--ink-soft); font-size: 18px; line-height: 28px; max-width: 40ch; }
.hero { display: grid; grid-template-columns: 5fr 7fr; gap: 48px; padding: 96px 64px; }
.btn { font: 500 14px/20px var(--sans); padding: 10px 16px; border-radius: var(--radius-control); border: 1px solid var(--line); background: transparent; color: var(--ink); transition: background-color 140ms var(--ease-out); }
.btn:hover { background: var(--panel); }
.btn-primary { background: var(--accent); border-color: var(--accent); color: #fff; }
.btn-primary:hover { background: #cf4a23; }
.btn:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
.card { background: var(--panel); border-radius: var(--radius-panel); padding: 24px; border: 1px solid var(--line); }
.field input { border-radius: var(--radius-control); border: 1px solid var(--line); padding: 9px 12px; font: inherit; }
.signup input { border-radius: 8px; }
EOF
eval_write public/index.html <<'EOF'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Fernly · plant care that remembers</title>
<link rel="stylesheet" href="tokens.css">
<link rel="stylesheet" href="app.css">
</head>
<body>
<section class="hero">
  <div>
    <h1>Your plants, on schedule.</h1>
    <p class="lede">Fernly learns each plant's rhythm and nudges you a day before it's thirsty.</p>
    <button class="btn btn-primary">Start free</button>
    <button class="btn">See how it works</button>
  </div>
  <div class="card">
    <h2>Monstera · living room</h2>
    <p>Water in 2 days · bright, indirect light</p>
    <form class="signup field"><input placeholder="you@example.com"></form>
  </div>
</section>
</body>
</html>
EOF
eval_write legacy/old-theme.css <<'EOF'
/* Pre-rebrand theme. Not linked from any page. */
:root { --brand: #2563eb; --brand-dark: #1e40af; --radius: 4px; }
EOF
eval_write README.md <<'EOF'
# fernly

Static marketing site. Open public/index.html directly; there is no build step.
EOF
eval_commit "feat: fernly landing page"
