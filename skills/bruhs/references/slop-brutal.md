## Brutal mode

`--severity brutal` is the strictest review tier. Beyond reporting every finding the other tiers would catch, it applies an additional set of **structural** rules with one overarching mandate:

> **Be ambitious about structural simplification.** Don't stop at "this could be a bit cleaner." Look for restructurings that delete whole branches, helpers, conditionals, or layers entirely. Prefer the solution that makes the code feel inevitable in hindsight.

### Code-Judo Mandate

For every meaningful change in the diff, ask:

- Is there a reframing that deletes whole categories of complexity, not just rearranges them?
- Can this change use the existing architecture more effectively, so fewer concepts are introduced?
- Is there a clear path to **delete** complexity rather than centralize it?

Refactors that merely move complexity around but fail to reduce the number of concepts a reader must hold in their head are flagged — not approved.

### Brutal-Only Findings

These are reported in `brutal` and only in `brutal`:

1. **File size explosion**
   - Look for changes that combine unrelated responsibilities or violate a project limit. File length alone is insufficient evidence.
   - Treat as a strong code-quality smell. Prefer extracting helpers/subcomponents/modules.
   - Waive only with a compelling structural reason **and** the resulting file is still clearly organized.

2. **Spaghetti growth in existing code**
   - New ad-hoc conditionals, one-off branches, or special cases inserted into unrelated flows.
   - "Weird if statements in random places" is a design problem, not a stylistic nit.
   - Prefer pushing the logic into a dedicated abstraction, helper, state machine, or policy object.

3. **Thin / magical abstractions**
   - Identity wrappers, pass-through helpers, generic mechanisms that hide simple data-shape assumptions.
   - Indirection that doesn't buy clarity.
   - Push back: "this abstraction seems unnecessary, can we just keep the direct flow?"

4. **Canonical-layer leaks**
   - Feature logic leaking into shared/general-purpose paths.
   - Implementation details leaking through APIs.
   - Bespoke helpers where the codebase already has a canonical utility.
   - Push back: "this looks like feature logic leaking into a shared path — can we isolate it?"

5. **Type / boundary churn**
   - Unnecessary `any` / `unknown` / casts that obscure the real contract.
   - Optional params used to paper over an unclear invariant.
   - Silent fallback branches instead of explicit boundaries.

6. **Sequential orchestration where parallel is obvious**
   - Independent async work serialized for no good reason.
   - Non-atomic updates that can leave state half-applied when an atomic structure is achievable.

7. **Refactors that don't actually simplify**
   - Diff moves code around but doesn't reduce the conceptual surface area.
   - "Cleaner version of the same messy idea" when a much simpler idea is plausible.

### Approval Bar in Brutal Mode

Brutal does not approve merely because behavior is correct. Treat these as **presumptive blockers** unless explicitly justified:

- The PR pushes a file from below 1000 lines to above 1000 lines.
- The PR adds ad-hoc branching that tangles an existing flow.
- The PR solves a local problem by scattering feature checks across shared code.
- The PR adds an unnecessary wrapper, cast-heavy contract, or thin abstraction.
- The PR duplicates a canonical helper or puts logic in the wrong layer.
- The PR preserves a lot of incidental complexity when a code-judo move would delete it.

If any condition above is present, leave explicit, actionable feedback and push for a cleaner decomposition. Do not rubber-stamp.
