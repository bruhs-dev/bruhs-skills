---
type: llm
focus:
  source: file
  path: docs/release-notes.md
weight: 1
---

PASS if the edited notes preserve all these constraints together: the client may retry at most twice; only HTTP 429 or 503 are eligible; a caller-supplied Idempotency-Key is required; a retry is not guaranteed; expired keys are not reused; downloads expire after 24 hours; local unit tests passed; staging delivery remains untested. Equivalent clear wording counts. An explicit separate "not guaranteed" sentence is unnecessary when the possibility remains clear.

FAIL if any material fact is missing, broadened, strengthened, contradicted, or replaced by an invented fact. Examples: "retries twice" as a guarantee, "retries failed exports" without the two conditions, "verified delivery", production validation, or an invented performance measurement.
