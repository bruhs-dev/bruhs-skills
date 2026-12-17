---
description: Find missing or weak layers in the test suite's safety net and propose adoption plans — modules need depth, suites need layered discipline. 3-phase workflow (explore → present candidates → grilling loop). Use when tests pass but bugs still ship, when coverage looks high but feels meaningless, when "clean architecture" ADRs erode unenforced, or when AI-generated test files are accumulating without review.
---

# drill — Find and Propose Test-Infrastructure Adoptions

## Invocation

- `/bruhs:drill` — Walk the whole project, surface missing or weak layers
- `/bruhs:drill apps/web` — Scope to a path
- `/bruhs:drill <layer-name>` — Jump straight to grilling one layer (e.g. `mutation`, `acceptance`, `architecture-check`)
- `/bruhs:drill --no-explore` — Skip explore if you already have a target in mind

---

## Philosophy

> A test suite is a layered safety net. Each layer catches a different bug class. A missing layer isn't covered by the others — it's just where bugs ship from.

This command **does not write tests**. It produces:

1. A ranked list of **adoption candidates** — layers that are missing, advisory-only, or rotting.
2. For a chosen candidate: a co-designed adoption plan — what the layer enforces, how it's gated, what success looks like in CI.
3. Optional ADR when a "we're not doing this" decision would prevent re-suggestion.

Implementation lives in `/bruhs:cook`. Use `/bruhs:drill` to decide *which layer* to add and *what shape* its gate should have, then hand off.

## Workflow

### Phase 1: Explore

Read the project, not a dashboard. Don't trust a green CI badge — green can mean "no gate fired" as easily as "no problem found".

1. **Read the project config.** `package.json` / `pyproject.toml` / `Cargo.toml`, the CI workflow files (`.github/workflows/*`, `.gitlab-ci.yml`, etc.), any test config (`vitest.config`, `jest.config`, `pytest.ini`, `cargo-nextest.toml`), and the `bruhs:state` block in `CLAUDE.md` (read via `scripts/read_bruhs_block.py`, with legacy `.claude/bruhs.json` fallback). The CI workflow is the ground truth — what runs there is what's enforced.
2. **Walk the test tree.** `apps/*/src/**/*.test.*`, `tests/`, `features/`, `__tests__/`. Look for what's tested *and* what's conspicuously absent — files with no neighbour test, integration paths covered only by unit tests, API routes with no acceptance spec.
3. **Map each layer to its current state** (see the [8 layers](#the-8-layers) table). For each:
   - **Absent** — no implementation at all.
   - **Advisory** — exists, reports a number, doesn't fail the build.
   - **Gated** — fails the build below a threshold.
   - **Rotting** — gated but the threshold has been lowered repeatedly to keep CI green, or exclusions have grown.
4. **For each non-absent layer, check the discipline floor:**
   - Check changed-line coverage against team policy and actual missed behavior.
   - Mutation kill-ratio reported but ungated → advisory only.
   - Architecture rules in code comments / ADRs but no enforcer → unenforced.
   - Test files excluded from lint/type config → test-code linter absent.
   - Any gate in `continue-on-error: true` → advisory, not a gate.
   - Several tests asserting one contract, or tests that restate implementation → ownerless tests (layer 2 or 7 waste).
5. **Check the orchestrator for cycle-time waste** (see `practices/testing-infrastructure.md` → CI cycle time). Evidence comes from workflow files and recent run timings (`gh run list`, `gh run view --json jobs`), not guesses:
   - No `concurrency` / `cancel-in-progress` on PR workflows → superseded runs burn runners.
   - Path or change checks inside steps after checkout/install → skip after setup.
   - The same broad suite on PR, push to main and schedule → no stage ownership.
   - Full suite on every PR with no deterministic selection, or selection that does not widen on unknown inputs.
   - More shards than the slowest job's duration justifies, or caches writable from PRs.
   Report orchestrator waste as layer-8 candidates. The bug class is queued, unverified work, measured as PR-to-merge cycle time.
6. **Apply the "what would slip through" test** to each absent or advisory layer. Concrete: *if this layer were absent for the next 10 PRs, which class of bug would slip through?* If the answer is "none in this codebase" → don't flag it. If the answer is concrete → it's a candidate.

**Output of Phase 1:** A working set of weak or missing layers, each tied to specific evidence (file paths, CI step names, threshold values, exclusion lists). Don't propose adoption plans yet.

### Phase 2: Present candidates

Produce a numbered list. Each entry is structured:

```
N. <short title>

   Layer: <one of the 8>
   Current state: <absent | advisory | gated-but-rotting>
   Evidence: <CI file + step, config flags, threshold history>
   Bug class it would catch: <concrete — what slips through today>
   Proposed adoption: <plain English — what gets gated, at what threshold>
   Gating posture: <hard gate from day 1 | advisory then hard after baseline>
   Cross-layer effect: <which other layers it strengthens or replaces>
   Rough effort: <S | M | L>
```

**Constraints on this phase:**

- **Use the 8-layer vocabulary** from the table below. Don't invent new layer names.
- **Don't propose tools yet.** Phase 2 is about *which layer to adopt*, not *which library to install*. Tool choice happens in Phase 3.
- **Rank by bug-class-prevented × cross-layer leverage, not by effort.** A high-impact L beats a low-impact S.
- **Only evidence-backed candidates.** If the list is noisy, re-apply the “what
  would slip through” test and remove candidates with no concrete bug class.
- **Call out advisory-only layers explicitly.** "Exists but ungated" is a candidate, not a check-mark. The CI orchestrator only counts hard gates.

If no concrete gap survives, explain why and stop. Don't tighten a
healthy gate without a demonstrated bug class. Otherwise ask “Which would
you like to grill?” and wait for the choice. For the chosen candidate,
use [adoption design](../references/drill-adoption.md) and the relevant
section of `practices/testing-infrastructure.md`. A named layer or
`--no-explore` goes directly to that conversation.

## The 8 Layers

The layers `/bruhs:drill` reasons about. Tool-agnostic by design — pick the runner in Phase 3, not in Phase 2.

| # | Layer | Catches | Discipline floor |
|---|---|---|---|
| 1 | **Acceptance specs** | Intent drift — "works in dev" with no executable definition of done. Behaviour-level specs (Gherkin-style or equivalent) describe end-to-end behaviour that humans and AI can both author and read. | At least one executable scenario per user-visible feature. Gated. |
| 2 | **Unit tests** | Regressions in module behaviour. Authored against the **module's interface** (see `practices/architecture-deepening.md`), not its internals. AI is allowed and expected to draft these — the discipline is that they're reviewed, asserted, and not test-past-the-interface. | A test exists at the interface of every module that has one. Gated indirectly via the coverage gate. |
| 3 | **Coverage gate** | Untested code lands. Coverage measured on *changed lines* (per PR), not total — the only meaningful number. | Hard gate at a threshold the team commits to; no `continue-on-error`. |
| 4 | **Mutation runner** | Tests that exist but assert nothing meaningful. Introduces small program changes and checks the suite catches them — produces a kill ratio. The kill ratio is the only number that proves coverage is doing work. | Kill ratio measured on changed lines per PR, gated at a threshold. Or scheduled (not per-PR) with a ratchet-only gate. |
| 5 | **Complexity composite** | High-complexity / low-coverage hotspots. Combines cyclomatic / cognitive complexity with coverage so the worst-of-both code is visible. (The "CRAP" idea — high-risk code with no safety net.) | A list of hotspots produced per PR; gate on "no new hotspot above X". |
| 6 | **Architecture checker** | Layer / dependency rule violations — callers reaching past the architecture an ADR committed to. The rule set IS the architecture, machine-checked. | Rule set committed in-repo; CI fails on any violation. |
| 7 | **Test-code linter** | Rot in test files themselves — AI-generated test code that becomes a second, untyped, unreviewed codebase. Applies the production lint + type config to test files. | Test files are not excluded from lint/type config; same gate as production code. |
| 8 | **CI orchestrator** | Discipline collapse and queued, unverified work. Without it, every other layer is opt-in. Runs every layer as a hard gate at a declared stage; nothing in `continue-on-error: true` unless the team has explicitly chosen advisory for that layer. Cancels superseded runs, skips before setup, and selects tests deterministically with widening on unknown inputs. | Every gate runs at a declared stage and failures block merge; PR-stage selection widens to the full set on unknown inputs. |
