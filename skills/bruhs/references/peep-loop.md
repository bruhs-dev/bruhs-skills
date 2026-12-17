### The loop

For each iteration `i`:

1. **Review the PR yourself.** Run peep's own discovery review (Step 3) over the diff: subagent-per-file + adversarial validator (thorough), or 3-pass majority vote (quick). On `i ≥ 2`, focus on what changed since the last iteration's push (plus anything still unresolved), so the loop *converges* instead of re-litigating settled code.
2. **Address actionable findings** under the **same reproduction-first evidence bar** ([Evidence](../commands/peep.md#evidence-for-every-path)) — fan out one isolated subagent per finding (Step 4). Apply `reproduced` / `tooling-confirmed` fixes; for anything it cannot reproduce, record it and **decline** rather than fabricate a fix. There's no external verdict to chase — the bar is real bugs, not a score.
3. **Validate** the full suite (Step 10), **commit** `fix: self-review pass (peep loop iteration <i>)`, and **push**. Draft thread replies and resolutions; post them only after the user confirms.
4. **Re-review** on the new state (next iteration).

### Optional: fold in an installed bot reviewer

If the repo runs an AI reviewer (Greptile, Cursor BugBot, CodeRabbit, …), only with explicit permission to post, each iteration can *also* re-trigger it and merge its unresolved threads into that pass's findings. This is **purely additive** — the loop's spine is the agent's own review and never depends on a bot being present. Detect the bot by its identity on the PR (never invent a mention for a bot that isn't there):

```bash
gh pr view <number> --json reviews,comments \
  --jq '[.reviews[].author.login] + [.comments[].author.login] | unique'
```

| Reviewer | Bot login (examples) | Re-trigger comment |
|---|---|---|
| Greptile | `greptileai[bot]` | `@greptile review` |
| Cursor BugBot | `cursor[bot]` | `@cursor review` |
| CodeRabbit | `coderabbitai[bot]` | `@coderabbitai review` |

### Termination

Stop and report when **any** holds:

- **Clean** — a full review pass produces **no new actionable** (`reproduced` / `tooling-confirmed`) findings and no unresolved actionable threads remain (and any folded-in bot is satisfied).
- **User budget exhausted** — when `--max-iterations N` was supplied and `i == N`.
  Summarize what's still open.
- **No progress (anti-thrash)** — an iteration applied **zero** new fixes. Reviewing again would just resurface the same declined items, so stop and hand back rather than burn the budget.
- **Validation can't pass** — fixes don't survive the suite and can't be made green. Stop and surface it; never push broken code in a loop.

### Guardrails

- **Evidence over appeasement.** The goal is correct code, not a clean-looking score. Never apply a no-op/cosmetic "fix" just to make a finding disappear; an unreproducible finding is declined honestly, exactly as in single-pass peep.
- **Converge, don't re-litigate.** Use the per-PR history ([history](peep-history.md)) so a finding already declined isn't re-raised every iteration; later passes look at the new changes, not the whole diff afresh.
- **Respect the user's work budget.** Each iteration is a full self-review +
  subagent fan-out (+ CI if `--land`). Do not invent or extend a cap.
- **Your own PR only.** The loop pushes code, so it runs only on a branch backing one of your open PRs (`gh pr list --author @me --state open`). On someone else's PR, do a single review and keep the output local.
- **Code pushes are authorized; communication isn't.** Invoking `--loop` (or any "until clean" framing) authorizes pushing fixes to your branch. Replies, thread resolution, reviews and PR-body edits still need the user's explicit yes.
- **Never bypass hooks or force-push.** Same as the rest of peep.
