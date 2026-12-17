### Phase 3: Grilling loop

Once a candidate is chosen, co-design the adoption plan through conversation. **Do not write code, install dependencies, or modify CI.** Produce a plan.

**3a. Frame the layer.** Restate the candidate as a brief any cold reader could pick up:

- Which bug class the layer must catch (the discipline target)
- Constraints (language, CI provider, existing tooling, perf budget for CI)
- Illustrative gate output — concrete, not abstract (e.g., "the build fails with: `coverage on changed lines is 47%, gate is 80%`")
- Whether this is a hard gate from day 1 or an advisory-then-baseline ramp

**3b. Compare meaningful alternatives** using different constraints.
Base thresholds on evidence and team policy.

| Alternative | Constraint |
|---|---|
| **A. Strict from day 1** | Hard gate at production-grade threshold immediately. What breaks? |
| **B. Ratchet-only** | Gate enforces "no worse than baseline" — the floor can only go up. What does the first ratchet look like? |
| **C. Scoped pilot** | Hard gate on one package / one route / one module, expanding monthly. What's the rollout shape? |
| **D. Cross-layer fusion** *(only if this layer replaces or subsumes another)* | Adopt this layer *and* delete the weaker layer it supersedes. What tests-to-delete fall out? |

Each alternative produces: gate specification, threshold and reporting shape, CI integration sketch, rollout plan, trade-offs.

**3c. Compare and recommend.** Contrast on:

- **Discipline floor** — Where does this layer start saying "no"?
- **False-positive rate** — How often does this gate fail for non-bug reasons?
- **Maintainer cost** — Who owns the threshold; how often is it expected to move?
- **Cross-layer effect** — Does adopting this make other layers redundant (delete them) or stronger (keep them)?

Make an **opinionated recommendation**. Optionally propose a hybrid (e.g. "ratchet-only for 4 weeks, then hard gate at the ratchet ceiling").

**3d. Update CONTEXT.md / ADRs** if the conversation produces durable decisions. If the candidate is rejected with a load-bearing reason ("we don't gate mutation kill-ratio because the runner takes 40 minutes and that's load-bearing for our deploy cadence"), draft an ADR so the layer isn't re-suggested.

**3e. Hand off.** When an adoption plan is agreed, output:

- **Adoption plan** suitable for `/bruhs:cook` — what to install, what to configure, what to wire into CI, in what order
- **Gate spec** — exact threshold, exact CI step shape, exact failure message
- **Tests-to-delete list** — old advisory checks or shallow tests that this layer makes waste
- **Rollback plan** — what to do if false-positive rate is too high in the first week
- **Cross-reference** — which other layers this strengthens; whether `/bruhs:drill` should re-run after adoption
