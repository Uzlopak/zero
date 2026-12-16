import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempDisposableSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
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
