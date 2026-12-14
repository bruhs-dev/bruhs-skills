#!/usr/bin/env bash
# A small TypeScript sync engine (fieldnotes) with a rough local queue and
# wall-clock conflict resolution, plus a decoy logger file. The user asks
# /bruhs:lingo to give them the expert words for what they are building.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/../_lib/helpers.sh"

eval_repo
eval_write src/sync/store.ts <<'EOF'
export interface NoteRecord {
  id: string;
  title: string;
  body: string;
  updatedAt: number; // client Date.now()
}

export class LocalStore {
  private rows = new Map<string, NoteRecord>();

  get(id: string): NoteRecord | undefined {
    return this.rows.get(id);
  }

  mergeIncoming(remote: NoteRecord): void {
    const local = this.rows.get(remote.id);
    // Whole-record last-write-wins using client wall clocks.
    if (!local || remote.updatedAt >= local.updatedAt) {
      this.rows.set(remote.id, remote);
    }
  }

  putLocal(record: NoteRecord): void {
    this.rows.set(record.id, record);
  }
}
EOF
eval_write src/sync/queue.ts <<'EOF'
import type { NoteRecord } from "./store";

export interface PendingChange {
  record: NoteRecord;
  retries: number;
}

export class ChangeQueue {
  private pending: PendingChange[] = [];

  enqueue(record: NoteRecord): void {
    this.pending.push({ record, retries: 0 });
  }

  peekBatch(limit: number): PendingChange[] {
    return this.pending.slice(0, limit);
  }

  dropFirst(count: number): void {
    this.pending.splice(0, count);
  }
}
EOF
eval_write src/sync/client.ts <<'EOF'
import { ChangeQueue } from "./queue";
import { LocalStore, type NoteRecord } from "./store";

export class SyncClient {
  private lastPulledAt = 0;

  constructor(
    private readonly baseUrl: string,
    private readonly store: LocalStore,
    private readonly queue: ChangeQueue,
  ) {}

  async syncOnce(): Promise<void> {
    const batch = this.queue.peekBatch(20);
    if (batch.length > 0) {
      const res = await fetch(`${this.baseUrl}/sync/push`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ changes: batch.map((b) => b.record) }),
      });
      if (res.ok) {
        this.queue.dropFirst(batch.length);
      } else {
        for (const item of batch) item.retries += 1;
      }
    }

    const pullRes = await fetch(
      `${this.baseUrl}/sync/pull?since=${this.lastPulledAt}`,
    );
    if (pullRes.ok) {
      const rows = (await pullRes.json()) as NoteRecord[];
      for (const row of rows) {
        this.store.mergeIncoming(row);
        if (row.updatedAt > this.lastPulledAt) {
          this.lastPulledAt = row.updatedAt;
        }
      }
    }
  }
}
EOF
eval_write src/logger.ts <<'EOF'
// Unrelated decoy file.
export function logInfo(msg: string): void {
  console.log(`[fieldnotes] ${msg}`);
}
EOF
eval_write README.md <<'EOF'
# fieldnotes

Offline-capable notes client. Sync logic lives in `src/sync/`.
EOF
eval_commit "feat: initial fieldnotes sync prototype"
