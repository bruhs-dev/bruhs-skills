#!/usr/bin/env bash
# A small HTTP client repo (acme-client) on a clean main branch. The user asks
# to be schooled on src/http, which holds retryWithBackoff and its tests;
# src/users/fetchUser.ts is its only caller and formatUser.ts is a decoy.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../_lib/helpers.sh"
. "$(cd "$(dirname "$0")" && pwd)/../_lib/school_retry.sh"

school_retry_repo
