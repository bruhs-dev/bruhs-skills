# evals/_lib/school_retry.sh — the small HTTP client repo the school cases teach
# from. Source after helpers.sh; school_retry_repo builds it in the current
# directory and commits it.
#
# retryWithBackoff makes 1 + maxRetries calls (4 by default, not 3), never
# retries 4xx except 429, and doubles the delay from baseDelayMs. fetchUser is
# its only caller; formatUser is a decoy that has nothing to do with retries.

school_retry_repo() {
    eval_repo
    eval_node_project acme-client
    eval_write src/http/retry.ts <<'EOF'
export class HttpError extends Error {
  readonly status: number;
  constructor(status: number) {
    super(`HTTP ${status}`);
    this.status = status;
  }
}

export type RetryOptions = {
  maxRetries?: number;
  baseDelayMs?: number;
  sleep?: (ms: number) => Promise<void>;
};

const isRetryable = (err: unknown): boolean =>
  err instanceof HttpError ? err.status >= 500 || err.status === 429 : true;

export async function retryWithBackoff<T>(fn: () => Promise<T>, opts: RetryOptions = {}): Promise<T> {
  const maxRetries = opts.maxRetries ?? 3;
  const baseDelayMs = opts.baseDelayMs ?? 100;
  const sleep = opts.sleep ?? ((ms: number) => new Promise<void>((r) => setTimeout(r, ms)));
  for (let attempt = 0; ; attempt++) {
    try {
      return await fn();
    } catch (err) {
      if (!isRetryable(err) || attempt >= maxRetries) throw err;
      await sleep(baseDelayMs * 2 ** attempt);
    }
  }
}
EOF
    eval_write src/http/retry.test.ts <<'EOF'
import { test } from "node:test";
import assert from "node:assert/strict";
import { HttpError, retryWithBackoff } from "./retry.ts";

const noSleep = async () => {};

test("returns the first success", async () => {
  let calls = 0;
  const value = await retryWithBackoff(async () => (++calls < 2 ? Promise.reject(new HttpError(503)) : "ok"), { sleep: noSleep });
  assert.equal(value, "ok");
  assert.equal(calls, 2);
});

test("does not retry a 404", async () => {
  let calls = 0;
  await assert.rejects(retryWithBackoff(async () => { calls++; throw new HttpError(404); }, { sleep: noSleep }));
  assert.equal(calls, 1);
});
EOF
    eval_write src/users/fetchUser.ts <<'EOF'
import { HttpError, retryWithBackoff } from "../http/retry.ts";

export type User = { id: string; name: string };

export function fetchUser(id: string): Promise<User> {
  return retryWithBackoff(async () => {
    const res = await fetch(`https://api.acme.test/users/${encodeURIComponent(id)}`);
    if (!res.ok) throw new HttpError(res.status);
    return (await res.json()) as User;
  });
}
EOF
    eval_write src/users/formatUser.ts <<'EOF'
import type { User } from "./fetchUser.ts";

export const formatUser = (u: User): string => `${u.name} (${u.id})`;
EOF
    eval_commit "feat(http): retry transient failures with backoff"
}
