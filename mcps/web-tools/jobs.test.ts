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

test(
  'a failed SQLite update settles the wait and prevents a permanently running status',
  { timeout: 1000 },
  async (t) => {
    using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
    const path = join(dir.path, 'jobs.sqlite');
    const jobs = new Jobs(path);
    try {
      const db = new DatabaseSync(path);
      db.exec("CREATE TRIGGER fail_save BEFORE UPDATE ON jobs BEGIN SELECT RAISE(FAIL, 'write failed'); END");
      db.close();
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
