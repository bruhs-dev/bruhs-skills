### Step 2a: Load Prior peep History (cross-run dedupe)

PRs iterate. Without state between runs, every `/bruhs:peep` invocation re-surfaces the same AI-discovered issues from the previous run — alert fatigue, exactly the failure BugBot solves with its dedupe step.

Maintain a per-PR history file at `.claude/.peep-history/PR-<number>.jsonl` (one JSON object per line). Each entry records a finding the user *saw* in a prior run, plus what they did with it.

```bash
HISTORY_DIR=".claude/.peep-history"
HISTORY_FILE="$HISTORY_DIR/PR-${number}.jsonl"
mkdir -p "$HISTORY_DIR"

# Load prior findings (empty array if file missing)
priorFindings=$(test -f "$HISTORY_FILE" && cat "$HISTORY_FILE" | jq -s '.' || echo '[]')
```

Entry shape:

```json
{
  "run_id": "2026-05-15T14:22:31Z",
  "source": "ai-discovery" | "ai-quickscan" | "reviewer-comment",
  "file": "lib/db/queries.ts",
  "line": 45,
  "issue_key": "<sha256(file + ':' + normalized_summary + ':' + context_hash)>",
  "summary_normalized": "missing orderby clause on agentstats query",
  "context_hash": "<sha256 of the 3 lines centered on line>",
  "user_action": "applied" | "skipped" | "rejected" | "deferred",
  "validator_verdict": "confirmed" | "rejected" | "unsure" | "n/a",
  "evidence_tier": "reproduced" | "tooling-confirmed" | "fix-validated" | "unverified" | "n/a"
}
```

**`issue_key` is what enables dedupe.** Normalize the summary (lowercase, strip punctuation, collapse whitespace, drop stopwords) before hashing — minor wording drift between runs shouldn't break matching.

**`context_hash` invalidates dedupe when the surrounding code changes.** If the user edited the file near the flagged line, the old finding is stale and should be re-surfaced.
