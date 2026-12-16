import test from 'node:test';
import assert from 'node:assert/strict';
import { getEventListeners } from 'node:events';
import { Jobs } from './jobs.ts';

test('cancelling one wait preserves its reason and leaves other waiters and research running', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const ready = Promise.withResolvers<{ text: string }>();
  const work = t.mock.fn(() => ready.promise);
  const id = jobs.start('owner', 60000, work);
  const stop = new AbortController();
  const reason = new Error('Client disconnected');
  const first = jobs.wait('owner', id, stop.signal);
  const second = jobs.wait('owner', id, t.signal);
  stop.abort(reason);
  await assert.rejects(first, (error) => error === reason);
  assert.equal(getEventListeners(stop.signal, 'abort').length, 0);
  assert.equal(jobs.get('owner', id).status, 'running');
  ready.resolve({ text: 'done' });
  assert.equal((await second).output?.text, 'done');
  await assert.rejects(jobs.wait('owner', id, stop.signal), (error) => error === reason);
  assert.equal(work.mock.callCount(), 1);
});

test('each call window hands off the same ID and releases the caller before completion', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const ready = Promise.withResolvers<{ text: string }>();
  const work = t.mock.fn(() => ready.promise);
  const id = jobs.start('owner', 60000, work);
  const caller = new AbortController();
  const first = jobs.wait('owner', id, caller.signal);
  t.mock.timers.tick(8000);
  const handoff = await first;
  assert.equal(handoff.id, id);
  assert.equal(handoff.status, 'running');
  assert.equal(handoff.outputReady, false);
  assert.equal(getEventListeners(caller.signal, 'abort').length, 0);
  const next = jobs.wait('owner', id, caller.signal);
  ready.resolve({ text: 'finished' });
  const final = await next;
  assert.equal(final.status, 'completed');
  assert.equal(final.id, id);
  assert.equal(getEventListeners(caller.signal, 'abort').length, 0);
  assert.equal(work.mock.callCount(), 1);
});
