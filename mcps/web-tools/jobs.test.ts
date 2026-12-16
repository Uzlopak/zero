import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempDisposableSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import { Jobs } from './jobs.ts';
import { outputValidator } from './synthesis.ts';

test('restart retains completed work, cancels unfinished work and expires old results', async (t) => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const path = join(dir.path, 'jobs.sqlite');
  const db = new Jobs(path);
  const completed = db.start('user', 10000, async () => ({ text: 'saved' }));
  await db.wait('user', completed, t.signal);
  const running = db.start('user', 10000, async () => new Promise(() => {}));
  db.close();
  const next = new Jobs(path);
  try {
    assert.equal(next.get('user', completed).output?.text, 'saved');
    assert.equal(next.get('user', running).status, 'cancelled');
    t.mock.method(Date, 'now', () => Number.MAX_SAFE_INTEGER);
    assert.throws(() => next.get('user', completed), /expired/);
  } finally {
    next.close();
  }
});

test('reject unsafe or oversized report schemas before launching research', () => {
  for (const schema of [
    { $ref: 'https://remote.test' },
    { type: 'string', pattern: '.*' },
    { type: 'invalid' },
    { description: 'x'.repeat(9000) },
    { type: 'string', maxLength: -1 }
  ]) {
    assert.throws(() => outputValidator(schema));
  }
});

test('retention evicts the oldest job when several have identical timestamps', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const now = Date.now();
  t.mock.method(Date, 'now', () => now);
  const ids: string[] = [];
  for (let i = 0; i < 97; i++) {
    const id = jobs.start('owner', 10000, async () => ({ text: String(i) }));
    ids.push(id);
    await jobs.wait('owner', id, t.signal);
  }
  assert.equal(jobs.get('owner', ids[95]).output?.text, '95');
  assert.throws(() => jobs.get('owner', ids[0]), /expired/);
});

test('shutdown settles waiters and prevents queued work from starting', async (t) => {
  const jobs = new Jobs(':memory:');
  let calls = 0;
  const id = jobs.start('owner', 10000, async () => {
    calls++;
    return { text: 'too late' };
  });
  const result = jobs.wait('owner', id, t.signal);
  jobs.close();
  assert.equal((await result).status, 'cancelled');
  assert.equal(calls, 0);
});

test(
  'a job deadline settles waiters even when the provider ignores cancellation',
  { timeout: 1000 },
  async (t) => {
    const jobs = new Jobs(':memory:');
    t.after(() => jobs.close());
    const delayed = Promise.withResolvers<{ text: string }>();
    const id = jobs.start('owner', 1, () => delayed.promise);
    const result = await jobs.wait('owner', id, t.signal);
    assert.equal(result.status, 'failed');
    assert.match(result.error?.message ?? '', /time/i);
    delayed.resolve({ text: 'too late' });
    await new Promise((resolve) => setImmediate(resolve));
    assert.deepEqual(jobs.get('owner', id), result);
  }
);

for (const [mode, action] of [
  ['failed', "FAIL, 'write failed'"],
  ['skipped', 'IGNORE']
])
  test(
    'a ' + mode + ' SQLite update settles the wait and prevents a permanently running status',
    { timeout: 1000 },
    async (t) => {
      using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
      const path = join(dir.path, 'jobs.sqlite');
      new Jobs(path).close();
      const db = new DatabaseSync(path);
      db.exec('CREATE TRIGGER fail_save BEFORE UPDATE ON jobs BEGIN SELECT RAISE(' + action + '); END');
      db.close();
      const jobs = new Jobs(path);
      try {
        const id = jobs.start('owner', 10000, async () => ({ text: 'ready' }));
        const result = await jobs.wait('owner', id, t.signal);
        assert.equal(result.status, 'failed');
        assert.equal(result.outputReady, false);
        assert.match(result.error?.message ?? '', /save/i);
        assert.deepEqual(jobs.get('owner', id), result);
      } finally {
        jobs.close();
      }
    }
  );

test('a second job store cannot cancel live work as if the server had restarted', async (t) => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const path = join(dir.path, 'jobs.sqlite');
  const first = new Jobs(path);
  const done = Promise.withResolvers<{ text: string }>();
  const id = first.start('owner', 10000, () => done.promise);
  try {
    assert.throws(() => new Jobs(path).close(), /locked|in use/i);
    assert.equal(first.get('owner', id).status, 'running');
    done.resolve({ text: 'saved' });
    assert.equal((await first.wait('owner', id, t.signal)).status, 'completed');
  } finally {
    first.close();
  }
  const next = new Jobs(path);
  try {
    assert.equal(next.get('owner', id).output?.text, 'saved');
  } finally {
    next.close();
  }
});

test('startup cancels an orphaned running row once the database is free', () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const path = join(dir.path, 'jobs.sqlite');
  new Jobs(path).close();
  const db = new DatabaseSync(path);
  const state = { id: 'interrupted', status: 'running', success: true, outputReady: false };
  db.prepare('INSERT INTO jobs VALUES (?,?,?,?)').run(
    state.id,
    'user',
    Date.now() + 60000,
    JSON.stringify(state)
  );
  db.close();
  const next = new Jobs(path);
  try {
    const result = next.get('user', state.id);
    assert.equal(result.status, 'cancelled');
    assert.match(result.error?.message ?? '', /restarted/);
  } finally {
    next.close();
  }
});

test('a failed insert at the retention limit leaves all saved reports available', () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const path = join(dir.path, 'jobs.sqlite');
  new Jobs(path).close();
  const db = new DatabaseSync(path);
  db.exec(`WITH RECURSIVE n(i) AS (VALUES(1) UNION ALL SELECT i+1 FROM n WHERE i<96)
    INSERT INTO jobs SELECT 'saved-' || i, 'owner', (unixepoch()+3600)*1000,
      json_object('id', 'saved-' || i, 'status', 'completed', 'output', json_object('text', i || ' saved'))
    FROM n;
    CREATE TRIGGER fail_start BEFORE INSERT ON jobs BEGIN
      SELECT CASE WHEN NEW.owner='skip' THEN RAISE(IGNORE) ELSE RAISE(ABORT, 'insert failed') END;
    END`);
  db.close();
  const jobs = new Jobs(path);
  try {
    assert.throws(() => jobs.start('owner', 10000, async () => ({ text: 'unused' })), /insert failed/);
    assert.throws(() => jobs.start('skip', 10000, async () => ({ text: 'unused' })), /create research job/);
    assert.equal(jobs.get('owner', 'saved-1').output?.text, '1 saved');
    assert.equal(jobs.get('owner', 'saved-96').output?.text, '96 saved');
  } finally {
    jobs.close();
  }
});
