---
description: Teach the expert words for what you are building, borrow words from neighboring fields that solved the same shape of problem, name what you didn't mention, then rewrite your description with them. Use when you have a rough idea or homegrown code and want the precise domain vocabulary, prior art, and sharper framing before building or prompting an agent ("give me the lingo", "what is this called", "reframe this", "give me the expert words for what I'm building").
---

# lingo - Name What You Are Building

Teach the user the expert words for what they are building, borrow vocabulary from neighboring fields that solved the same shape of problem, surface what they left out, and rewrite their description with the new words.

The right name collapses a paragraph of hand-waving into a known problem class, known failure modes, and a concrete prompt an agent can execute cleanly. This command is read-only: it produces vocabulary and a rewritten brief, not code.

## Contents

- [Invocation](#invocation)
- [When to Use vs Skip](#when-to-use-vs-skip)
- [Workflow](#workflow)
- [Citation Verification](#citation-verification)
- [Output Shape](#output-shape)
- [Anti-Patterns](#anti-patterns)
- [Examples](#examples)

---

## Invocation

- `/bruhs:lingo <description>`: learn the expert words for a feature, system, or problem statement and rewrite it (still reads relevant files in the current repo first)
- `/bruhs:lingo <path | .> [description]`: start from code, schemas, tests, or notes at `<path>`, plus an optional description of what you are trying to build
- `/bruhs:lingo`: inspect the current repo's entry points and ask for a one-sentence description if the target is unclear

## When to Use vs Skip

**Use when** a description feels handmade ("a thing that keeps local edits in sync and merges conflicts"), a team is reinventing a mechanism without knowing its literature, or you want the exact terms that let you steer `/bruhs:cook` or another agent cleanly.

**Skip when** you want interactive Socratic practice to master an already-named concept or module (use `/bruhs:school`), want a structural refactor plan for shallow modules (use `/bruhs:deepen`), or already have a crisp spec ready to build (use `/bruhs:cook`).

---

## Workflow

### Step 1: Read the Real Artifacts First

Start from the user's own files, code, and description — never from a summary or directory names.

- Read the files, types, schemas, tests, design notes, or diff that embody what they are building.
- Note concrete mechanisms and constraints already in the code (data shapes, clocks, queues, retries, boundaries, invariants) alongside the exact words in their description.
- If they gave only a description and there is no repo or matching code, work from their exact wording without inventing code that isn't there.

### Step 2: Disambiguate If the Description Fits Multiple Problems

Before teaching any terms, check whether the description (and code) could name more than one distinct problem.

If it could:
1. List the **2 or 3 problems** it could be.
2. For each, give:
   - the **one term** that names it
   - the **sign** (an observable constraint, code detail, or requirement) that tells it apart from the others
3. Pick the **most likely one**, state **why** you picked it using evidence from their files or description, and teach the words for that one.

If the problem shape is unambiguous, skip this block and go straight to Step 3.

### Step 3: Deliver the Reframe

Produce all four sections in order. Follow `practices/writing.md`: point first, plain sentences, no padding.

#### 1. Expert terms (8 to 12, ranked)

Give **8 to 12 terms**, ranked by **how much each term would change what gets built** (highest architectural or behavioral leverage first — never alphabetical).

For each term, include all four pieces:
- **Term and meaning:** the word and its meaning in one plain sentence.
- **In your work:** the exact phrase in their description and/or the file/symbol in their code that it names.
- **In the wild:** one real project, paper, or system that uses the term that way, with a verified link (see [Citation Verification](#citation-verification)).
- **Lets you ask an agent for:** a concrete directive or prompt the term unlocks (for `/bruhs:cook` or any coding agent).

#### 2. Neighboring fields (2 to 3)

Pick **2 or 3 neighboring fields** that solved the same shape of problem under different names.

For each field, cover all three:
- **What carries over:** the mechanism, invariant, or failure mode that transfers directly.
- **Where the analogy breaks:** the boundary where copying that field's solution would mislead or create a landmine.
- **Terms that come back:** the specific words from that field worth bringing back into their design.

#### 3. What you didn't mention, but should care about

Name the unstated failure modes, invariants, edge cases, or operational constraints that come with the problem shape you identified. Tie each one to what their code or description currently leaves open.

#### 4. Rewritten description

Rewrite their original description using the new words. Keep it tight, concrete, and ready to paste into a ticket, design doc, or `/bruhs:cook`. Do not invent requirements they didn't ask for; sharpen the framing of what they described and call out any open choice you flagged in Section 3 only if it blocks the description.

---

## Citation Verification

Every external link needs a receipt.

- **Open every link before including it** using `WebFetch` / `WebSearch` (or the harness equivalent in `references/harness-tools.md`) and confirm the page, paper, or repository actually uses the term in the way you claim.
- **Cut any citation you can't confirm.** A dead link, a paywalled page you couldn't read, or a source that uses the term differently gets dropped or replaced with one you verified. Never guess a URL or cite from memory as if verified.
- **When web access is unavailable** (offline environment or no web tools): say so plainly once at the top of Section 1, omit external URLs instead of fabricating or pretending you checked them, and still name real projects, papers, or systems only where you are certain — clearly marked as unverified offline.

---

## Output Shape

```markdown
### Problem shape (only when ambiguous)
Your description could name three different problems:
- **<Term A>** — distinguishing sign: <what proves it's A>
- **<Term B>** — distinguishing sign: <what proves it's B>
- **<Term C>** — distinguishing sign: <what proves it's C>

Picked **<Term B>** because <concrete evidence from files/description>.

### 1. Expert terms (ranked by impact on what gets built)
1. **<Term>** — <one plain sentence meaning>.
   - **Names:** <phrase from their description / `path:line` or symbol>
   - **Used in:** [<Project / Paper / System>](<verified URL>) — <how it uses the term>
   - **Ask an agent for:** "<concrete prompt/directive>"
... (8 to 12 total)

### 2. Neighboring fields
- **<Field 1>**
  - **Carries over:** ...
  - **Where the analogy breaks:** ...
  - **Terms that come back:** ...
... (2 to 3 total)

### 3. What you didn't mention
- ...

### 4. Rewritten description
> <their description rewritten with the new words>
```

---

## Anti-Patterns

- **Working from a summary instead of reading the files.** If there is code in the repo, read it first and anchor terms to real symbols and behaviors.
- **Alphabetical or textbook glossaries.** Rank strictly by how much each term changes what gets built. Drop low-leverage buzzwords.
- **Unverified or fabricated links.** Open every link and verify the usage; cut any citation you cannot confirm.
- **Forcing analogies that don't break.** Every cross-field analogy breaks somewhere. Naming the break is what prevents borrowing the wrong design.
- **Padding, flattery, or preamble.** No "Great idea!", no recap of what the command is about to do, no closing summary that repeats Section 4.
- **Editing files.** `lingo` is read-only. Hand the rewritten description to `/bruhs:cook` when the user is ready to build, or to `/bruhs:school` if they want to drill one of the terms deeply.

---

## Examples

### Reframing from code + rough description

```
> /bruhs:lingo src/webhooks — sending event callbacks to customer URLs without hammering broken endpoints or losing events during outages

Read src/webhooks/dispatch.ts, src/webhooks/worker.ts, src/webhooks/schema.sql.

### Problem shape
Your description could name three different problems:
- **Transactional outbox with per-tenant webhook delivery** — distinguishing sign: events are persisted alongside domain writes, then dispatched asynchronously to untrusted external HTTP endpoints with per-destination isolation.
- **Pub/sub message broker** — distinguishing sign: subscribers hold open connections or pull from durable partitions and manage their own offsets.
- **Job queue / workflow orchestrator** — distinguishing sign: internal workers run multi-step code against trusted services with step-level checkpoints.

Picked **transactional outbox with per-tenant webhook delivery** because `src/webhooks/schema.sql` writes rows to `outbound_events` in the same Postgres database as domain state and `src/webhooks/dispatch.ts` posts signed JSON to arbitrary customer URLs.

### 1. Expert terms (ranked by impact on what gets built)
1. **Exponential backoff with jitter** — Increasing the delay between retries exponentially while adding randomness so failed deliveries do not retry in lockstep and overload a recovering endpoint.
   - **Names:** "without hammering broken endpoints" and the fixed `60_000` ms retry delay in `src/webhooks/worker.ts:48`.
   - **Used in:** [AWS Builders' Library — Timeouts, retries, and backoff with jitter](https://builder.aws.com/content/3EumjoZascWd1oZiEgL8ORlv3qE/timeouts-retries-and-backoff-with-jitter) — derives capped exponential backoff with full jitter to spread retry waves and bound recovery load.
   - **Ask an agent for:** "Replace the fixed 60s delay in `src/webhooks/worker.ts` with capped exponential backoff plus full jitter, and persist `next_attempt_at` on `outbound_events`."
...

### 2. Neighboring fields
- **SMTP mail transfer agents (Postfix / Sendmail)**
  - **Carries over:** Per-destination deferred queues, bounce classification (4xx transient vs. 5xx permanent), and slowing down a single unresponsive host without blocking mail to healthy domains.
  - **Where the analogy breaks:** Email tolerates multi-day delivery delays and out-of-order arrival; many webhook consumers expect near-real-time delivery and care about event ordering or replay protection.
  - **Terms that come back:** deferred queue, soft bounce vs. hard bounce, per-destination concurrency cap, dead-letter queue.
...

### 3. What you didn't mention
- **Head-of-line blocking across tenants:** `src/webhooks/worker.ts:22` pulls one global FIFO batch; one slow customer endpoint holding connections open for 30s stalls delivery for every other customer.
- **SSRF on customer URLs:** `src/webhooks/dispatch.ts:15` calls `fetch(endpoint.url)` without blocking private/link-local IP ranges after DNS resolution.
...

### 4. Rewritten description
> Build a transactional-outbox webhook delivery system with per-endpoint isolation: persist outbound events in the same transaction as state changes, dispatch via per-destination concurrency caps with exponential backoff and full jitter on transient failures, move exhausted or permanently rejected deliveries to a dead-letter queue, sign payloads with replay-protected timestamps, and guard outbound HTTP requests against SSRF.
```
