## Saved State

On `save` or `stop`, print a block the learner can paste back or pass to `--resume`:

```markdown
<!-- bruhs:school v1 -->
topic: effect layers
grounding: packages/server/src/layers/*.ts @ 4c805a5
target: 4
map:
  - what a Layer is | 4 | predicted provide order, recalled cold
  - Layer.succeed vs effect | 3 | one hint on scoped resources
  - composing with provide | 2 | explained given example
  - memoization across graph | 1 |
  - testing with test layers | 0 |
misses: thinks provide runs left to right; confuses Layer.scoped with Effect.scoped
asked: "In AppLive (packages/server/src/layers/app.ts:8), which layer is built first, and why?"
next: composing with provide
<!-- /bruhs:school -->
```

`asked` holds the question waiting for an answer, verbatim; leave it out when none is.

On resume, re-read the grounding files. If the code changed since the recorded commit, say so and check whether any receipts depend on the changed lines. If the learner's message answers the `asked` question, grade that answer first, per [Grading Answers](../commands/school.md#grading-answers). Otherwise open with a review question from the `misses` list before new material.
