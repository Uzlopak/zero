import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempDisposableSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import { Jobs } from './jobs.ts';
import { parseModelOutput } from './model-output.ts';

test('a saved structured report beyond SQLite JSON depth survives reopening with other jobs', async (t) => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const path = join(dir.path, 'jobs.sqlite');
  const db = new Jobs(path);
  const nested = '['.repeat(1001) + '42' + ']'.repeat(1001);
  const { structured } = parseModelOutput('{"structured":' + nested + '}');
  const id = db.start('owner', 10000, async () => ({ text: 'Example [1]', structured }));
  const other = db.start('owner', 10000, async () => ({ text: 'Saved' }));
  try {
    assert.equal((await db.wait('owner', id, t.signal)).status, 'completed');
    assert.equal((await db.wait('owner', other, t.signal)).status, 'completed');
  } finally {
    db.close();
  }
  const next = new Jobs(path);
  try {
    assert.equal(JSON.stringify(next.get('owner', id).output?.structured), nested);
    assert.equal(next.get('owner', other).output?.text, 'Saved');
  } finally {
    next.close();
  }
});

test('one unreadable job cannot prevent recovery of a separate interrupted job', () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const path = join(dir.path, 'jobs.sqlite');
  new Jobs(path).close();
  {
    using db = new DatabaseSync(path);
    const insert = db.prepare('INSERT INTO jobs VALUES (?,?,?,?)');
    insert.run('broken', 'owner', Date.now() + 60000, '{"text":"private data"');
    insert.run('working', 'owner', Date.now() + 60000, JSON.stringify({ id: 'working', status: 'running' }));
  }
  const next = new Jobs(path);
  try {
    assert.equal(next.get('owner', 'working').status, 'cancelled');
    assert.throws(() => next.get('other', 'broken'), /Unknown/);
    const state = next.get('owner', 'broken');
    assert.equal(state.status, 'failed');
    assert.match(state.error?.message ?? '', /read/i);
    assert.doesNotMatch(JSON.stringify(state), /private data/);
  } finally {
    next.close();
  }
  using saved = new DatabaseSync(path, { readOnly: true });
  assert.equal(
    saved.prepare('SELECT state FROM jobs WHERE id=?').get('broken')?.state,
    '{"text":"private data"'
  );
});

test('recover missing legacy flags but reject inconsistent or malformed terminal states', () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const path = join(dir.path, 'jobs.sqlite');
  new Jobs(path).close();
  const legacy = { id: 'legacy', status: 'completed', output: { text: 'saved' } };
  const bad = [
    { ...legacy, id: 'conflict', success: false },
    { ...legacy, id: 'pending', outputReady: false },
    { ...legacy, id: 'extra', internal: 'private' },
    { id: 'broken', status: 'failed', error: 'private' }
  ];
  {
    using db = new DatabaseSync(path);
    const insert = db.prepare('INSERT INTO jobs VALUES (?,?,?,?)');
    for (const row of [legacy, ...bad]) insert.run(row.id, 'owner', Date.now() + 60000, JSON.stringify(row));
  }
  const jobs = new Jobs(path);
  try {
    assert.deepEqual(jobs.get('owner', legacy.id), { ...legacy, success: true, outputReady: true });
    for (const { id } of bad) {
      assert.deepEqual(jobs.get('owner', id), {
        id,
        status: 'failed',
        success: false,
        outputReady: false,
        error: { message: 'Could not read research result' }
      });
    }
  } finally {
    jobs.close();
  }
});
