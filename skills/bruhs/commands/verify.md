---
description: Verify a specific claim with fresh local evidence — restate it falsifiably, capture baseline and treatment, compare artifacts, return VERIFIED / NOT VERIFIED / INCONCLUSIVE. Use when asked to "verify", "prove it works", "show evidence", or after a fix lands.
---

# verify - Prove a Claim with Evidence

Verification produces **receipts**. Read `practices/engineering-principles.md` first:
do not invent a pass threshold, and install a tripwire when the verified assumption
must remain true after this run.

## Invocation

- `/bruhs:verify` — Verify the most recent change against an inferred claim (asks to confirm the claim first)
- `/bruhs:verify <claim>` — Verify the explicit claim, e.g. `/bruhs:verify "drawCard reshuffles when deck is empty"`
- `/bruhs:verify <PR#>` — Verify the claim in PR title/body
- `/bruhs:verify --keep-artifacts` — Persist baseline/treatment under `/tmp/verify-this/<slug>/` instead of inline-only evidence

### Step 1: Restate the Claim Falsifiably

Convert whatever the user said into the shape `condition → metric → expected
observation`. Use a numeric threshold only when it has a receipt such as an existing
SLO, acceptance criterion, protocol limit, capacity derivation, prior measurement, or
explicit user requirement. If the claim needs a number and none has a receipt, measure
the baseline first or ask the user to define the requirement.

### Step 2: Pick the Smallest Local Surface

Choose the smallest harness that can disprove the claim:

- **Code behavior**: focused unit/integration test or minimal repro script
- **CLI / TUI**: tmux harness or PTY probe (see [Local Surfaces](../references/verification-surfaces.md))
- **UI**: Playwright probe or CDP harness against the local dev server
- **API**: local HTTP/RPC request → response diff
- **Performance**: same-machine baseline/treatment timing with identical warmup
- **Memory**: heap snapshot before / heap snapshot after

For surface-specific harnesses see [local surfaces](../references/verification-surfaces.md).

### Steps 3–4: Capture baseline and treatment

Use the specified broken revision, fix parent or merge base with the actual
base branch. Reproduce both versions locally using the same inputs, harness,
environment and warmup. Isolate the baseline in a scratch directory or
detached worktree. Preserve the user's current edits and stashes. Record
revisions, commands, environment and raw artifacts. Check the full claim,
including counterexamples. Never hit live services to manufacture evidence.
If conditions differ, correct them and repeat or explain the confound.
Clean up only scratch resources you created.

### Step 5: Compare

Compare raw artifacts side-by-side. Acceptable evidence forms:

- numeric diff (timing, memory, count)
- terminal transcript diff
- screenshot pixel/visual diff
- HTTP response body diff
- profile flamegraph delta
- test output: before fails, after passes

### Step 6: Return Verdict

Exactly one of: `VERIFIED`, `NOT VERIFIED`, `INCONCLUSIVE` — see [Verdict Rules](#verdict-rules). Do not soften a `NOT VERIFIED`.

### Step 7: Preserve the Receipt

When the result justifies an operational limit or correctness-critical assumption:

- link the artifact from the adjacent config comment, ADR, issue, test, or runbook
- record the command, environment, workload, and date needed to reproduce it
- add a tripwire that fails when the verified boundary is crossed
- state what evidence should trigger re-measurement

Do not turn a one-off local measurement into a universal default.

## Artifact Layout

When the user passes `--keep-artifacts` or the evidence is too large to inline:

```text
/tmp/verify-this/<claim-slug>/
├── claim.md           # falsifiable claim, hypothesis, threshold
├── timeline.md        # commands run, in order, with timestamps
├── baseline/          # raw artifacts from old state
├── treatment/         # raw artifacts from changed state
├── diff/              # computed deltas (numeric, image, text)
└── verdict.md         # final verdict + reasoning
```

If artifacts may contain sensitive code, prompts, screenshots, HTTP bodies, or heap data, keep evidence **inline-only** unless the user explicitly agrees to disk storage. Never write secrets, customer data, or auth tokens.

## Verdict Rules

| Verdict | When |
|---|---|
| `VERIFIED` | Baseline and treatment differ in the predicted direction, by the claimed threshold, with no obvious confound. |
| `NOT VERIFIED` | Behavior is unchanged, moves the wrong way, or misses the threshold. |
| `INCONCLUSIVE` | No valid baseline, noisy signal, failed measurement, or an environment difference invalidates the comparison. |

`INCONCLUSIVE` is not a polite `NOT VERIFIED`. Use it only when the measurement itself failed, not when the result was bad.

## Output Format

```text
VERIFIED | NOT VERIFIED | INCONCLUSIVE
Claim: <falsifiable claim>

Evidence:
<metric/artifact>: baseline=<value>, treatment=<value>, delta=<value>, threshold=<value>

Reasoning:
<one tight paragraph naming the evidence and any confounds>

Artifacts: <inline | /tmp/verify-this/<slug>/>
```
