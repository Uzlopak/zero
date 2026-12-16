import { DatabaseSync } from 'node:sqlite';
import { randomUUID } from 'node:crypto';
import { setTimeout as delay } from 'node:timers/promises';
import { reason } from './network.ts';

export type Report = {
  text: string;
  structured?: unknown;
  grounding?: { id: number; url: string; title: string }[];
};
type State = {
  id: string;
  status: 'running' | 'failed' | 'cancelled' | 'completed';
  success: boolean;
  outputReady: boolean;
  output?: Report;
  error?: { message: string };
  message?: string;
};

export class Jobs {
  private db: DatabaseSync;
  private active = new Map<string, { controller: AbortController; pending: Promise<void> }>();
  private closed = false;
  constructor(path: string) {
    this.db = new DatabaseSync(path);
    this.db.exec(
      'CREATE TABLE IF NOT EXISTS jobs(id TEXT PRIMARY KEY, owner TEXT, expires INTEGER, state TEXT)'
    );
    // A restart never replays requests that may already have reached a backend.
    const orphaned = this.db
      .prepare("SELECT id FROM jobs WHERE json_extract(state,'$.status')='running'")
      .all();
    for (const row of orphaned) this.stop(String(row.id), 'Server restarted');
    this.expire();
  }
  private expire() {
    this.db.prepare('DELETE FROM jobs WHERE expires <= ?').run(Date.now());
  }
  private save(state: State) {
    this.db.prepare('UPDATE jobs SET state=? WHERE id=?').run(JSON.stringify(state), state.id);
  }
  private stop(id: string, message: string) {
    this.save({ id, success: false, status: 'cancelled', outputReady: false, error: { message } });
  }
  get(owner: string, id: string): State {
    this.expire();
    const row = this.db.prepare('SELECT state FROM jobs WHERE id=? AND owner=?').get(id, owner);
    if (!row) throw new Error('Unknown or expired run');
    return JSON.parse(String(row.state));
  }
  start(owner: string, ms: number, work: (signal: AbortSignal) => Promise<Report>) {
    this.expire();
    if (this.active.size >= 4) throw new Error('At most four concurrent runs');
    this.db.exec(
      "DELETE FROM jobs WHERE id IN (SELECT id FROM jobs WHERE json_extract(state,'$.status') != 'running' ORDER BY expires DESC LIMIT -1 OFFSET 95)"
    );
    const id = 'agent_run_' + randomUUID();
    const state: State = {
      id,
      success: true,
      status: 'running',
      outputReady: false,
      message: 'Wait with agent_run and this runId.'
    };
    this.db
      .prepare('INSERT INTO jobs VALUES (?,?,?,?)')
      .run(id, owner, Date.now() + 86400000, JSON.stringify(state));
    const controller = new AbortController();
    const signal = AbortSignal.any([controller.signal, AbortSignal.timeout(ms)]);
    const pending = Promise.resolve()
      .then(() => work(signal))
      .then((output) => {
        signal.throwIfAborted();
        this.save({ id, success: true, status: 'completed', outputReady: true, output });
      })
      .catch((error) => {
        if (!this.closed)
          this.save({
            id,
            success: false,
            status: 'failed',
            outputReady: false,
            error: { message: reason(error) }
          });
      })
      .finally(() => this.active.delete(id));
    this.active.set(id, { controller, pending });
    return id;
  }
  async wait(owner: string, id: string, signal: AbortSignal) {
    const state = this.get(owner, id);
    const task = this.active.get(id);
    if (!task) return state;
    const complete = new AbortController();
    try {
      await Promise.race([
        task.pending,
        delay(8000, undefined, { signal: AbortSignal.any([signal, complete.signal]) })
      ]);
      signal.throwIfAborted();
      return this.get(owner, id);
    } finally {
      complete.abort();
    }
  }
  close() {
    if (this.closed) return;
    this.closed = true;
    for (const [id, task] of this.active) {
      task.controller.abort();
      this.stop(id, 'Service closed');
    }
    this.db.close();
  }
}
