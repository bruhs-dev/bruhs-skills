---
description: Find shallow modules and propose architectural deepenings — modules that hide more behaviour behind smaller interfaces. 3-phase workflow (explore → present candidates → grilling loop). Use when a codebase feels like it bounces between many small files, when tests feel like they're testing the wrong thing, or when you suspect modules aren't earning their keep.
---

# deepen — Find and Propose Architectural Deepenings

## Invocation

- `/bruhs:deepen` — Walk the whole codebase, surface candidates
- `/bruhs:deepen src/billing` — Scope to a path
- `/bruhs:deepen <module-name>` — Jump straight to grilling a known shallow module
- `/bruhs:deepen --no-explore` — Skip the explore phase if you already have a target in mind

---

## Philosophy

> A deep module hides a lot of behaviour behind a small interface. A shallow module's interface is nearly as complex as its implementation. The goal of architectural refactoring is to grow depth.

This command **does not refactor code**. It produces:

1. A ranked list of **deepening candidates** with plain-English problem statements.
2. For a chosen candidate: a co-designed interface, dependency strategy, and testing plan.
3. Optional ADR when a rejection reason would prevent future re-suggestion.

Implementation lives in `/bruhs:cook`. Use `/bruhs:deepen` to decide *what* to deepen and *what shape* it should take, then hand off.

## Workflow

For a named module or `--no-explore`, go directly to Phase 3 with that target.

### Phase 1: Explore

Walk the codebase organically. Don't run a static linter — read.

1. **Read the domain glossary first.** Look for `CONTEXT.md`, `ARCHITECTURE.md`, `docs/adrs/`, `README.md`. If none exist, infer the domain vocabulary from type names, package boundaries, and tests.
2. **Trace representative call paths end-to-end until the domain and dependency
   shape stop changing.** Include materially different paths such as a request from
   ingress, a job from queue to outcome, or a UI action to persistence. You're
   hunting for **bouncing** — concepts that require the reader to jump between many
   small modules to understand one operation.
3. **Note friction points** as you go. Use the diagnostic table in `practices/architecture-deepening.md`:
   - Bouncing (single concept, many small modules)
   - Pass-through (1:1 forwarding to a dependency)
   - Leaky implementation (callers must know transport/encoding/storage)
   - Boolean-flag interfaces
   - Scattered invariants (validation repeats at every call site)
   - Untested call patterns (common patterns awkward to test)
   - Coupled lifecycle (fixed creation/teardown order across callers)
   - Type signatures that lie (function name says one thing, signature hides side effects)
4. **Apply the deletion test** to suspected shallow modules. *If I deleted this, where would the complexity go?* If it scatters across N callers → the module was earning its keep, but maybe its interface should grow. If it vanishes → the module was a pass-through and a candidate for elimination/merging.

**Output of Phase 1:** A working set of friction points, each tied to specific files. Don't propose interfaces yet.

### Phase 2: Present candidates

Produce a numbered list. Each entry is structured:

```
N. <short title>

   Files: <list of paths>
   Problem: <plain English — what bounces, what leaks, what scatters>
   Proposed deepening: <plain English — what gets hidden, what stays>
   Benefits:
     - Leverage: <what callers no longer need to know>
     - Locality: <where change/bugs/tests will concentrate>
   Dependency category: <in-process | local-substitutable | remote-owned | true-external>
   Rough effort: <S | M | L>
```

**Constraints on this phase:**

- **Use domain vocabulary** from CONTEXT.md / inferred glossary. *"Charge"*, *"Subscription"*, *"Reservation"* — not generic *"manager"*, *"service"*.
- **Use architectural language** exactly: module, interface, depth, seam, adapter, leverage, locality.
- **Don't propose interfaces yet.** Phase 2 is about *what to deepen*, not *what shape*. Interface design happens in Phase 3.
- **Rank by leverage × locality, not by effort.** A high-impact L beats a low-impact S.
- **Only high-leverage candidates.** If the list is noisy, re-apply the deletion
  test and remove candidates that cannot name a concrete maintenance failure.

Then ask: *"Which would you like to grill?"*

### Phase 3: Grilling loop

Once a candidate is chosen, co-design the deepened module through conversation. **Do not write code.** Produce a design.

**3a. Frame the problem.** Restate the candidate as a brief any cold reader could pick up:

- What the module *must* hide (the depth target)
- Constraints (dependency category, perf, deployment, language idioms)
- Illustrative caller code — concrete, not abstract

**3b. Compare distinct interfaces** only when a real constraint changes
the design. Consider minimal, extensible and caller-optimized options.
Use ports and adapters for real remote variation. Include usage,
implementation sketch, dependency and test strategy, and trade-offs.
Consult `practices/architecture-deepening.md` for seam discipline.

**3c. Compare and recommend.** Contrast on:

- **Depth** — Behaviour hidden behind the interface
- **Locality** — Where change concentrates
- **Seam placement** — Where behaviour can vary; is the variation real?
- **Caller cost** — How much must callers learn?

Make an **opinionated recommendation**. Optionally propose a hybrid.

**3d. Propose updates to CONTEXT.md** with new terms introduced. Refine fuzzy ones as decisions crystallize. If the candidate is rejected and the reason is durable (e.g., "we evaluated this and chose to keep them split because of deployment topology"), draft an ADR so the candidate isn't re-suggested later.

**3e. Hand off.** When a design is agreed, output:

- **Implementation plan** suitable for `/bruhs:cook` to pick up
- **Test plan** at the new interface (tests at the *external* seam — see `practices/architecture-deepening.md`)
- **Migration plan** if callers must change
- **Tests-to-delete list** — old shallow-module tests that become waste
