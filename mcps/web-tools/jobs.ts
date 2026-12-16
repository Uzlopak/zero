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

function saveFailure(id: string): State {
  return {
    id,
    status: 'failed',
    success: false,
    outputReady: false,
    error: { message: 'Could not save research result' }
  };
}

export class Jobs {
  private db: DatabaseSync;
  private active = new Map<string, { controller: AbortController; pending: Promise<State> }>();
  private closed = false;
  constructor(path: string) {
    this.db = new DatabaseSync(path);
    try {
      // Only a sole owner can distinguish interrupted jobs from live workers.
      // SQLite keeps the lock across commits and releases it on process exit.
      this.db.exec(`PRAGMA locking_mode=EXCLUSIVE;
        BEGIN EXCLUSIVE;
        CREATE TABLE IF NOT EXISTS jobs(id TEXT PRIMARY KEY, owner TEXT, expires INTEGER, state TEXT)`);
      this.expire();
      const orphaned = this.db
        .prepare("SELECT id FROM jobs WHERE json_extract(state,'$.status')='running'")
        .all();
      for (const row of orphaned) this.stop(String(row.id), 'Server restarted');
      this.db.exec('COMMIT');
    } catch (error) {
      this.db.close();
      throw error;
    }
  }
  private expire() {
    this.db.prepare('DELETE FROM jobs WHERE expires <= ?').run(Date.now());
  }
  private save(state: State) {
    const result = this.db.prepare('UPDATE jobs SET state=? WHERE id=?').run(JSON.stringify(state), state.id);
    if (result.changes !== 1) throw new Error('Could not save research result');
  }
  private stop(id: string, message: string) {
    this.save({ id, success: false, status: 'cancelled', outputReady: false, error: { message } });
  }
  get(owner: string, id: string): State {
    this.expire();
    const row = this.db.prepare('SELECT state FROM jobs WHERE id=? AND owner=?').get(id, owner);
    if (!row) throw new Error('Unknown or expired run');
    const state: State = JSON.parse(String(row.state));
    // A failed terminal write can leave a running row without a worker.
    return state.status === 'running' && !this.active.has(id) ? saveFailure(id) : state;
  }
  private insert(owner: string, state: State) {
    // Evict old reports only if their replacement is stored successfully.
    this.db.exec('BEGIN');
    try {
      this.expire();
      this.db
        .prepare(
          `DELETE FROM jobs WHERE id IN (
          SELECT id FROM jobs WHERE id NOT IN (SELECT value FROM json_each(?))
          ORDER BY expires DESC, rowid DESC LIMIT -1 OFFSET 95
        )`
        )
        .run(JSON.stringify([...this.active.keys()]));
      const result = this.db
        .prepare('INSERT INTO jobs VALUES (?,?,?,?)')
        .run(state.id, owner, Date.now() + 86400000, JSON.stringify(state));
      if (result.changes !== 1) throw new Error('Could not create research job');
      this.db.exec('COMMIT');
    } catch (error) {
      if (this.db.isTransaction) this.db.exec('ROLLBACK');
      throw error;
    }
  }
  start(owner: string, ms: number, work: (signal: AbortSignal) => Promise<Report>) {
    if (this.active.size >= 4) throw new Error('At most four concurrent runs');
    const id = 'agent_run_' + randomUUID();
    const state: State = {
      id,
      success: true,
      status: 'running',
      outputReady: false,
      message: 'Research is running. Use the returned id as runId to check again later.'
    };
    this.insert(owner, state);
    const controller = new AbortController();
    const signal = AbortSignal.any([controller.signal, AbortSignal.timeout(ms)]);
    const { promise: pending, resolve } = Promise.withResolvers<State>();
    // Settle exactly once, even if a provider returns after timeout or shutdown.
    const finish = (result: State) => {
      if (!this.active.delete(id)) return;
      signal.removeEventListener('abort', abort);
      try {
        this.save(result);
      } catch {
        resolve(saveFailure(id));
        return;
      }
      resolve(result);
    };
    const fail = (error: unknown) =>
      finish({
        id,
        success: false,
        status: controller.signal.aborted ? 'cancelled' : 'failed',
        outputReady: false,
        error: { message: reason(error) }
      });
    const abort = () => fail(signal.reason);
    this.active.set(id, { controller, pending });
    signal.addEventListener('abort', abort, { once: true });
    void Promise.resolve()
      .then(() => {
        signal.throwIfAborted();
        return work(signal);
      })
      .then((output) => finish({ id, success: true, status: 'completed', outputReady: true, output }), fail);
    return id;
  }
  async wait(owner: string, id: string, signal: AbortSignal) {
    const state = this.get(owner, id);
    const task = this.active.get(id);
    if (!task) return state;
    const complete = new AbortController();
    try {
      const result = await Promise.race([
        task.pending,
        delay(8000, state, { signal: AbortSignal.any([signal, complete.signal]) })
      ]);
      signal.throwIfAborted();
      return result;
    } finally {
      complete.abort();
    }
  }
  close() {
    if (this.closed) return;
    this.closed = true;
    for (const task of this.active.values()) task.controller.abort(new Error('Service closed'));
    this.db.close();
  }
}
