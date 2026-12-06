#!/usr/bin/env bash
# A mostly clear draft: overediting can erase an exception or fake testing.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../_lib/helpers.sh"

eval_repo
eval_write docs/cancellation.md <<'EOF'
# Cancellations

Users may cancel within 30 days, except for custom orders.

It is worth noting that refunds may take up to 10 business days after approval. This ensures a seamless experience.

Customers do not need to return a damaged item until support provides instructions.
EOF
eval_commit "docs: cancellation policy draft"
