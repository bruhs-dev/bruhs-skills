#!/usr/bin/env bash
# Prose-only repo with verbose release notes, material retry conditions,
# an unchanged clear sentence, and a quote/command that must stay verbatim.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../_lib/helpers.sh"

eval_repo
eval_write docs/release-notes.md <<'EOF'
# Export retries

It is worth noting that the export client now provides enhanced resilience through the addition of retry support. In particular, the client may retry an export at most twice, only after HTTP 429 or 503, and only when the caller supplies an `Idempotency-Key`. This does not mean that every failed export will be retried. Expired keys are not reused.

Downloads expire after 24 hours.

## Validation

The retry behavior has been validated by local unit tests. It is important to note that staging delivery has not yet been tested. This ensures a robust foundation for future validation efforts.

## Example

```sh
curl -H 'Idempotency-Key: EXPORT-42' https://exports.example.test/jobs
```

The customer described their concern as "This isn't about speed. It's about trust."

See the [retry contract](retry-contract.md).

Assisted-by: ExampleAgent:example-model
EOF

eval_write docs/retry-contract.md <<'EOF'
# Retry contract

An export may be retried at most twice, only after HTTP 429 or 503 and only with a caller-supplied Idempotency-Key. Expired keys are not reused. Downloads expire after 24 hours.
EOF
eval_commit "docs: export retry draft"
