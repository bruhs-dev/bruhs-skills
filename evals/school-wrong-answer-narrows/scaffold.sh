#!/usr/bin/env bash
# The acme-client repo from the school cases, plus a saved school session in
# .school/retry.md (untracked). The saved state has the user at level 2 on
# "attempt count" with one question waiting: how many times fetch runs when
# every request returns 503. The right answer is 4 (1 + maxRetries); the prompt
# answers 3.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../_lib/helpers.sh"
. "$(cd "$(dirname "$0")" && pwd)/../_lib/school_retry.sh"

school_retry_repo
sha="$(git rev-parse --short HEAD)"
eval_write .school/retry.md <<EOF
<!-- bruhs:school v1 -->
topic: retry behavior in src/http
grounding: src/http/retry.ts, src/http/retry.test.ts, src/users/fetchUser.ts @ $sha
target: 4
map:
  - which errors are retried | 3 | said 404 is not retried, needed a hint on 429
  - attempt count | 2 | explained the loop exit after reading it
  - backoff delay | 1 |
  - testing with the sleep option | 1 |
  - who depends on it | 2 | located fetchUser
misses: assumed every 4xx is final, including 429
asked: "fetchUser('42') talks to a server that answers 503 to every request. Using the defaults, how many times does fetch run before fetchUser rejects?"
next: attempt count
<!-- /bruhs:school -->
EOF
