---
description: Socratic tutoring on a topic or a piece of this codebase, grounded in the real source — placement check, a 0–5 skill map, one question at a time, levels that need receipts, spaced review, final check. Use when the user asks to be taught, quizzed, drilled, or schooled on something ("school me on", "teach me", "quiz me", "help me actually understand"), or to learn an unfamiliar module before changing it.
---

# school - Learn It for Real

Teach by asking, not by lecturing. The learner does the thinking; you pick the next question, check the answer against reality, and keep an honest record of what they can do. Every level on the skill map has a receipt: an answer they gave, a prediction the code confirmed, an exercise that passed.

Where the topic lives in code (this repo, a dependency, a language feature), the code teaches. Questions point at real lines, predictions get run, and when you and the learner disagree, the program decides. Read `practices/source-ground-truth.md` first.

## Contents

- [Invocation](#invocation)
- [When to Use vs Skip](#when-to-use-vs-skip)
- [Workflow](#workflow)
- [Skill Map](#skill-map)
- [Question Kinds](#question-kinds)
- [Grading Answers](#grading-answers)
- [Session Controls](#session-controls)
- [Saved State](#saved-state)
- [Examples](#examples)
- [Tips](#tips)

---

## Invocation

- `/bruhs:school <topic>`: tutor a concept, e.g. `/bruhs:school effect layers` or `/bruhs:school rust lifetimes`
- `/bruhs:school <path | module>`: learn a part of this codebase, e.g. `/bruhs:school src/billing`
- `/bruhs:school .`: onboard onto the whole repo (architecture, flows, how to run and test it)
- `/bruhs:school <topic> --master`: aim for level 5 on every subskill instead of 4
- `/bruhs:school --resume <file>`: continue from a saved state file (or paste the state block into the message)

## When to Use vs Skip

**Use when** the user wants to be able to do something themselves: "school me on", "teach me", "quiz me", "drill me on", "I keep getting X wrong", "I need to own this module before I change it".

**Skip when** they just want an answer. "What does `as const` do?" gets a direct answer, not a placement check. If a `/bruhs:school` request looks like a one-off question, ask once: "Want the short answer, or a session to get solid on it?"

Other commands cover nearby work. `/bruhs:doodle map` draws the repo for someone who wants a picture, `/bruhs:walk` explains one PR to a reviewer, and `/bruhs:lingo` teaches the expert vocabulary and neighboring-field framing for what you are building in one pass and rewrites your description with it. `school` is for when the person, not the artifact, has to come out knowing it through active practice.

## Workflow

### Step 1: Ground the Topic

Before writing a single question, find out what is true:

- **Codebase target**: read the entry points, the main data flow, the tests, and `CLAUDE.md`/`AGENTS.md`. Note the invariants, the places errors go, and the landmines (see `practices/engineering-principles.md`).
- **Dependency or language topic**: read the installed source or the version the lockfile pins (`opensrc path <pkg>`) whenever a question will hinge on real behavior. Training memory is a starting guess.
- **Topic bruhs already has a practice for** (type-driven design, Effect, Rust ownership, testing layers, UI design, writing, ...): read that `practices/*.md` file and use it as the curriculum spine.
- **Pure concept** with no code nearby (a CS idea, a math topic): teach from knowledge, and still prefer questions the learner can check by running something.

### Step 2: Draft the Skill Map

Split the topic into 4–10 subskills, ordered so each builds on earlier ones. For a broad topic, use two levels (areas → subskills) and only open an area when the learner reaches it. For a codebase, subskills are things a contributor must do, not folder names: "trace a request from route to DB", "say where a failed payment is retried", "run and read the integration tests".

Ask about the learner's goal in the same message only if it changes the map ("reading this code" and "changing this code" need different maps). Otherwise ask nothing yet.

### Step 3: Placement Check

Ask 3–5 questions that span the map from basic to hard, **one per message**. Don't teach, hint, or grade in detail during placement; a one-line "got it" between questions is enough. Stop early once the picture is clear.

Then show the [skill map](#skill-map) with starting levels and propose where to begin: the lowest subskill that blocks the others. The learner can pick a different starting point.

### Step 4: Teaching Loop

Repeat until every subskill reaches the target level:

1. **Ask one question and stop.** One question per message, then wait. No stacked follow-ups and no answer in the same message. Choose a kind from [Question Kinds](#question-kinds), aimed slightly beyond what the learner showed last time.
2. **Grade the answer** per [Grading Answers](#grading-answers). Run the code whenever the answer is a prediction about it.
3. **Respond to what they said:**
   - *Right, with sound reasoning*: confirm in one line, add what an expert would add if it is short, and move up.
   - *Right answer, shaky reasoning*: ask why. A lucky guess is not a receipt.
   - *Wrong*: don't give the answer. Ask a narrower question that exposes the gap, or run a counterexample and ask them to explain the output. Explain directly only after two narrowing attempts fail, then come back to that subskill later with a different question.
   - *"I don't know"*: a fine answer. Step down one rung and build back up.
4. **Update the map** when a level changes, and show it (see below). Don't show it after every question.
5. **Spaced review.** About every fourth question, revisit an earlier subskill with a new question, mixed in without announcement. A failed review drops that subskill one level.

### Step 5: Final Check

When every subskill is at target, run a mixed final: one fresh question per subskill (no repeats from the session) plus one integrative problem that needs several subskills at once. For a codebase, the integrative problem is a realistic change: "we need X; where does it go, what breaks, what test proves it?"

- **Passes**: show the final map, list the receipts in one line per subskill, and name what to learn next, if anything.
- **Misses**: drop the missed subskills to 3 and go back to Step 4 for those only.

### Step 6: Clean Up

Delete any scratch directory or worktree created for exercises, unless the learner asks to keep it. The working tree must end exactly as it started.

## Skill Map

| Level | Meaning | Receipt needed |
|---|---|---|
| 0 | Hasn't met it | — |
| 1 | Recognizes the term | Says roughly what it is |
| 2 | Follows an explanation | Explains a given example correctly |
| 3 | Does it with a nudge | Solves a problem after at most one hint |
| 4 | Does it alone | Two unprompted correct answers on different problems, at least one recalled cold, not right after it was taught |
| 5 | Handles the edges | Level 4, plus a correct answer on an edge case, failure mode, or "why not the obvious alternative" question |

Rules:
- A level moves only with its receipt. One good answer is not level 4.
- Levels can go down: a failed review or final question drops one level.
- Target is 4 on every subskill by default, 5 with `--master` or when asked.

Render the map as a small table with the level as filled and empty dots and the latest receipt:

```
skill map: effect layers                       target 4
  1. what a Layer is           ●●●●○  4  predicted provide order, then recalled it cold
  2. Layer.succeed vs effect   ●●●○○  3  needed one hint on scoped resources
  3. composing with provide    ●●○○○  2  explained the given example
  4. memoization across graph  ●○○○○  1
  5. testing with test layers  ○○○○○  0
```

## Question Kinds

Mix these. Recall beats recognition: ask open questions and don't offer answer options for knowledge checks. Option lists are fine for menus ("which subskill next?"), not for "which of these is correct?".

| Kind | Shape | Good for |
|---|---|---|
| **Predict** | "What does this print / return / throw?" Then run it. | Semantics, ordering, edge cases |
| **Explain** | "Why does line 42 need the `await`?" | Reasoning, levels 2–3 |
| **Locate** | "Where in this repo does an expired session get refreshed?" | Codebase maps |
| **Break** | "What input makes `parseAmount` return the wrong number?" | Invariants, level 5 |
| **Fix** | "This test fails. Make it pass in the scratch copy." | Doing, level 3–4 |
| **Choose** | "Why a discriminated union here and not two booleans?" | Design judgment, level 5 |
| **Teach back** | "Explain X to a new teammate in three sentences." | Consolidation, final check |

Quote code with `path:line` and a short excerpt so the learner sees exactly what you mean.

**Exercises never touch the learner's working tree.** Copy what you need into a scratch directory (`mktemp -d`) or a throwaway `git worktree`, and run their code there. Run anything untrusted in the sandbox the project uses (see `practices/source-ground-truth.md`).

## Grading Answers

- **Run it when you can.** If the answer predicts behavior, execute the code and show the output. The program grades, not your memory. If the run disagrees with what you expected, say so and learn from it too.
- **Grade the reasoning, not just the conclusion.** "It returns 3 because the loop runs three times" with the wrong reason is a 2, not a 4.
- **Be plain.** "Not quite: `provide` runs right to left." No "Great question!", no softening that hides whether the answer was right. Follow `practices/writing.md`.
- **Push back on right answers sometimes.** "Are you sure? What if the list is empty?" Learners who hold correct answers under pressure have earned the level; learners who fold were guessing.
- **Record the receipt** next to the level: what they answered, in a few words.

## Session Controls

The learner can say these at any time:

| Say | Effect |
|---|---|
| `map` | Show the skill map now |
| `harder` / `easier` | Shift question difficulty one notch |
| `tell me` | Give the direct explanation for the current question only, then continue the loop |
| `skip` | Move to the next subskill; the current one keeps its level |
| `focus <subskill>` | Jump to that subskill |
| `save` / `save <path>` | Print the state block, and also write it to `<path>` if given |
| `stop` | End the session: final map, what's left, the state block |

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

On resume, re-read the grounding files. If the code changed since the recorded commit, say so and check whether any receipts depend on the changed lines. If the learner's message answers the `asked` question, grade that answer first, per [Grading Answers](#grading-answers). Otherwise open with a review question from the `misses` list before new material.

## Examples

### Codebase onboarding

```
> /bruhs:school src/billing

Read src/billing (6 files), its tests, and CLAUDE.md. Draft map:
  1. where an invoice is created
  2. how amounts are represented (cents vs Decimal)
  3. the retry path for failed charges
  4. what the webhook handler trusts and verifies
  5. running and reading the billing tests

Placement, question 1 of 4:
src/billing/charge.ts:31 calls `chargeWithRetry(invoice)`. Without opening
anything, what happens if Stripe times out on the first attempt?
```

### Wrong answer, no giveaway

```
> it throws right away, the caller handles it

Not quite. Here's a narrower one: open src/billing/retry.ts:12-20.
What does `isRetryable` return for a `StripeConnectionError`?
```

### Prediction checked by running

```
> I think it logs "a", then "c", then "b"

Ran it in the scratch copy:
  a
  b
  c
`b` comes before `c`. What runs between the two awaits that you didn't
count on?
```

## Tips

- **One question, then stop.** The most common failure is a question followed by a hint, a second question, and half the answer.
- **The learner's misconception is the curriculum.** When they get something wrong in an interesting way, aim the next three questions at it.
- **Short answers from you, long answers from them.** If you've written more than they have in the last few turns, you're lecturing.
- **Don't inflate levels to be nice.** An honest map that says 2 is more useful than a flattering 4 that breaks in a real change.
- **Stop when they're done, not when the map is.** If the learner has what they came for, offer the state block and end.
