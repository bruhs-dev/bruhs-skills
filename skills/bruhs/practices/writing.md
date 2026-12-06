# Writing for people

Applies to chat replies, PR bodies, tickets, review replies, commits, recaps, docs, and product copy. Use these rules for new text and the *Deslop pass* for rewrites. Code comments also follow the deletion-first rule in `commands/slop.md`.

Preserve meaning first, make it clear, then cut. Natural prose comes from saying something specific in the writer's voice. Removing a list of words cannot establish who wrote it or guarantee an AI detector result.

## Contents

- Rules
- Chat vs documents
- Document shape
- Deslop pass
- Patterns to revise
- Detector checks
- Read it back

## Rules

- **Fewest words that keep the meaning.** Keep the actor, action, conditions, exceptions, and evidence a reader needs. A shorter sentence loses if it changes any of them.
- **Lead with the point.** The first sentence is the takeaway; evidence follows. A reader who stops after one line still has it.
- **Use concrete subjects and verbs.** Say who does what. Replace "provides enhanced visibility" with the actual information shown, if the source supplies it. Keep technical terms when they are the precise words.
- **Keep earned uncertainty.** Cut verbal padding, not limits on a claim. "May", "in staging", "not tested", and "only if" can carry the most important meaning. Do not turn a possibility into a promise or a correlation into a cause.
- **One idea per paragraph.** Let the argument set its length. Vary sentence length when the thought needs it; avoid both packed sentences and runs of clipped fragments.
- **Choose structure for the reader.** Lists suit independent items; tables suit cases and outcomes; diagrams suit flows. A short connected explanation can stay prose. Do not force a three-item list, matching paragraph lengths, or a heading over every sentence.
- **Number steps a reader must follow in order.** An arrow chain is hard to refer to when a step fails.
- **Review findings use no arrows (`→`) and no em dashes (`—`).** Use sentence breaks, parentheticals, or a numbered list.
- **Match the writer and the surface.** Keep supplied voice, useful idioms, and domain vocabulary. Use contractions where they fit. Do not add slang, mistakes, anecdotes, or opinions to manufacture personality.
- **Cut scaffolding and repetition.** Delete empty introductions, praise, process narration, and conclusions that repeat the point. Keep a necessary explanation even when it takes another sentence.
- **Use formatting sparingly.** Bold the few things a scanner must find. Keep ASCII quotes in code, commits, and shell input.

Reference docs (this file, `practices/`) can be denser. They're re-read, not read once.

## Chat vs documents

| Surface | Case | Structure |
|---|---|---|
| Chat: Slack, PR/review comments, ticket comments, review replies | lowercase | only what the point needs |
| Documents: PR bodies, ticket descriptions, Notion pages, Google Docs | sentence case, headings included | see *Document shape* |
| Commit messages, PR titles | `type(scope): description` | per `_common.md` |

These are bruhs defaults. An explicit voice request or established project style takes precedence. Preserve proper nouns, acronyms, code identifiers, ticket IDs, and verbatim quotations everywhere. Lowercase is a style preference, not evidence of human authorship.

## Document shape

- **Keep the surface's existing structure.** The repo's PR template, the project's ticket headings, the doc's outline. Add bold lead-in labels inside sections, not new headings.
- **First sentence is the point.** Then what a reader needs to act. Put decisions and deviations where the surface's template expects them; use a labeled place when there are several.
- **PR bodies state behavior, not a diff walkthrough.** Two readers: a reviewer deciding where to look, and an agent checking each claim against the diff. Lead with what changes after merge and why, list changes as checkable behavior, put judgment calls under **Decisions**, and name where a bug would hide.
- **Collapse background when it interrupts the point.** Keep the context needed to understand or act in the main text.
- **Read-back gate** before creating or updating a document: a fresh subagent reads only the document and states the point, the riskiest part, and any decision a reader might question. Fix what it gets wrong. Also compare against the source; a fluent read-back cannot detect an omitted exception. When subagents are unavailable, use the fallback in `references/harness-tools.md`.

| Surface | Diagram | Collapsed background |
|---|---|---|
| GitHub | ```` ```mermaid ```` block | `<details><summary>` |
| Linear | ```` ```mermaid ```` block | `>>>` collapsible |
| Notion | mermaid code block | toggle block |
| Google Docs | table or rendered PNG (no mermaid) | appendix at the end |
| Slack | table or short ASCII sketch | thread reply |

## Deslop pass

Use this pass when asked to deslop, humanize, tighten, or clean up prose. For new writing, draft from the facts and use the same checks before sending.

1. **Read for meaning and voice.** Identify the reader and purpose. Keep track of facts, numbers and units, names, causal links, conditions, exceptions, uncertainty, requests, decisions, citations, and what was actually tested. Preserve required headings and attribution. Never invent missing specifics to make a sentence sound concrete.
2. **Rewrite the thought.** Put the useful claim first and connect its reasons directly. Use the writer's vocabulary. Leave already clear sentences alone; do not just swap synonyms inside the same generic template.
3. **Cut what adds no information.** Remove repeated claims, throat-clearing, and vague praise. Combine repetition; split overloaded sentences. Do not pad short text or chase a word-count reduction at the cost of meaning.
4. **Compare both ways.** Every claim in the rewrite must be supported by the source, and every material source claim must survive. Check who, what, when, scope, certainty, causality, negation, permissions, and obligations. "Need not return it yet" must not become "Wait before returning it"; the latter adds an instruction. "Local unit tests passed" must not become "Verified in production". Keep an ambiguous detail as written or ask a focused question if it blocks a faithful edit.
5. **Read as the recipient.** Can they recover the point, limits, and next action without reconstructing fragments? Is it something this writer would say? Prefer the clearest faithful version, then the shorter one. Return the edited text unless the user requested a report or explanation; keep editorial notes outside it.

### Examples

| Source | Faithful edit | Meaning lost by overediting |
|---|---|---|
| "It is worth noting that retries may result in duplicate charges unless the caller provides an idempotency key." | "Retries may duplicate charges unless the caller supplies an idempotency key." | "Retries are safe with an idempotency key." Adds a broader safety claim. |
| "The implementation has been validated by local unit tests. Staging delivery has not yet been tested." | "Local unit tests passed. Staging delivery is untested." | "Delivery is verified." Drops the testing limit. |
| "Users may cancel within 30 days, except for custom orders." | Leave it alone. | "Users can cancel within 30 days." Drops the exception. |
| "We are leveraging a robust caching solution to enhance performance." | "We use a cache to improve performance." | "The cache halves latency." Invents a measurement. |

## Patterns to revise

These are editing cues, not authorship tests or a banned-word checklist. Fix the specific loss of clarity. A word, a three-part list, or a punctuation mark alone is not a defect.

- **Generic praise and inflated verbs.** "Robust", "seamless", "delve", "leverage", "unlock", "transformative". State the supported behavior or remove the praise; do not replace it with another vague synonym.
- **Stock openings and endings.** "In today's fast-paced world", "It's worth noting", "In conclusion", "Let me know if", "Great question". Start with the point and stop when it is made.
- **Mechanical rhythm.** Repeated em-dash asides, identical sentence openings, matching paragraph shapes, and adjective triads such as "cleaner, faster, more maintainable". Let each thought determine its shape. Keep real three-case lists.
- **Empty consequence sentences.** "This ensures reliability" or "This allows greater flexibility" without a new, supported result. Delete or name the consequence. Keep explanations a reader needs.
- **Staged contrasts and questions.** "Not just X, but Y", "This isn't about X. It's about Y", or a question immediately answered. State the distinction directly when it matters.
- **Diff narration.** "X reads Y, then Z sends it" in a PR body. State the observable behavior and invariants; name code to locate review work.
- **Packed cases and stacked fragments.** Give distinct outcomes their own list items or table rows. Use verbs so readers need not reconstruct the relationships.
- **Hidden relationships.** A colon or aside that could mean "because", "by", or "for example". Say which relationship holds.
- **Needless negation.** Use a positive case when equivalent. Keep "not", "unless", and "only" when they define a boundary.
- **Opaque references.** "Per R4" or "AC3 is met". State the rule and link the source when the citation matters.
- **Decorative formatting.** Bold-and-italic stacks, labels over every sentence, and Markdown in plain-text surfaces. Match the destination.

## Detector checks

When the user targets a **Human** classification, that is a separate acceptance gate alongside meaning, clarity, and concision. Only an actual **Human** result for the exact submitted text passes that gate. **Possibly AI**, **AI Generated**, mixed results, short-text uncertainty, and scan errors do not pass. Cleaner prose alone does not meet this request. Preserve all attempts and report the goal as unmet while any required case still fails; do not promote an experimental rewrite into a passing standard.

For that request, check every final text live. A previous pass by the same rules or template does not validate a new output. Recheck after any edit, and keep the scanned version unchanged when delivering it. Without a passing scan and a successful meaning/concision review, keep it an unverified draft rather than claim the requested result. This gates individual outputs; it does not prove a universal guarantee.

No writing standard can promise that every output will pass Pangram or another AI detector. [Pangram](https://www.pangram.com/) says it detects AI-edited text and retrains its classifier. Its guidance does not establish a punctuation, word-choice, or sentence-variation recipe for passing. Treat a result as a prediction about the submitted sample, separate from writing quality.

When detector testing is requested and access is available, compare the original and final text under the same settings. Record the exact submitted versions, date, detector version if exposed, returned labels and scores, and the meaning/clarity review. Include failures. An unscanned or rejected sample is **not tested**, never a pass. Do not extrapolate a sample's result to future writing.

Never trade meaning or concision for a score. Do not add typos, fake personal experience, random slang, unnecessary length, or invisible characters. Retain required AI attribution. Mention detector limits when discussing detector results; an ordinary prose edit does not need a detector disclaimer.

## Read it back

Read it aloud. If it sounds like a template rather than something the writer would say, rewrite it. Stop when another cut would lose a useful fact, relationship, or limit.
