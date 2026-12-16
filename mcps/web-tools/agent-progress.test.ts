import test from 'node:test';
import assert from 'node:assert/strict';
import { AgentProgress } from './agent-progress.ts';

function observer(t: test.TestContext) {
  t.mock.timers.enable({ apis: ['Date', 'setTimeout'], now: 1000 });
  const job = new AgentProgress('agent_run_1');
  const messages: string[] = [];
  const numbers: number[] = [];
  const finish = job.watch(
    (progress, message) => {
      numbers.push(progress);
      messages.push(message);
    },
    t.signal,
    true
  );
  t.after(() => {
    finish();
    assert.deepEqual(
      numbers,
      messages.map((_, i) => i)
    );
  });
  return { job, messages, finish };
}

test('nested searches and page reads contribute to one run summary', (t) => {
  const { job, messages } = observer(t);
  job.update('searching');
  job.update('query');
  job.update('query');
  job.update('reading');
  job.update('page');
  job.update('page');
  job.update('source');
  job.update('writing');
  assert.match(messages[0], /started.*runId agent_run_1.*Planning/);
  assert.match(messages.at(-1)!, /Writing.*2 searches.*2 pages.*1 source\b/);
});

test('unknown activity cannot postpone the idle heartbeat or replace the current phase', (t) => {
  const { job, messages } = observer(t);
  t.mock.timers.tick(2500);
  job.update('reading');
  t.mock.timers.tick(2500);
  // @ts-expect-error future activity must be ignored
  job.update('future');
  t.mock.timers.tick(499);
  assert.equal(messages.length, 2);
  t.mock.timers.tick(1);
  assert.match(messages.at(-1)!, /still working.*elapsed 5s.*Reading pages/i);
  t.mock.timers.tick(3000);
  assert.equal(messages.length, 4);
  assert.match(messages.at(-1)!, /elapsed 8s/);
});

test('bounded summaries and heartbeats include current source totals and elapsed time', (t) => {
  const { job, messages } = observer(t);
  job.update('reading');
  for (let i = 0; i < 27; i++) job.update('source');
  t.mock.timers.tick(1000);
  assert.match(messages.at(-1)!, /27 sources/);
  t.mock.timers.tick(2000);
  assert.match(messages.at(-1)!, /elapsed 3s.*Reading pages.*27 sources/);
  assert(messages.every((message) => message.length <= 200));
});

test('a burst emits leading and trailing updates and closing clears pending timers', (t) => {
  const { job, messages, finish } = observer(t);
  job.update('source');
  job.update('source');
  job.update('source');
  assert.equal(messages.length, 2);
  assert.match(messages[1], /1 source\b/);
  t.mock.timers.tick(999);
  assert.equal(messages.length, 2);
  t.mock.timers.tick(1);
  assert.equal(messages.length, 3);
  assert.match(messages[2], /3 sources/);
  job.update('source');
  finish();
  job.update('writing');
  t.mock.timers.tick(9000);
  assert.equal(messages.length, 4);
  assert.match(messages[3], /4 sources/);
});

test('pending counts flush before an immediate milestone', (t) => {
  const { job, messages, finish } = observer(t);
  job.update('reading');
  job.update('source');
  job.update('source');
  job.update('writing');
  finish();
  t.mock.timers.tick(5000);
  assert.match(messages.at(-2)!, /Reading pages.*2 sources/);
  assert.match(messages.at(-1)!, /Writing.*2 sources/);
  assert.equal(messages.length, 5);
});

test('slow listeners receive the latest activity and cannot send after cleanup', async (t) => {
  const { job, messages } = observer(t);
  const first = Promise.withResolvers<void>();
  const second = Promise.withResolvers<void>();
  const slow: string[] = [];
  const close = job.watch(
    (_, message) => {
      slow.push(message);
      return slow.length === 1 ? first.promise : second.promise;
    },
    t.signal,
    false
  );
  job.update('searching');
  job.update('query');
  job.update('reading');
  assert.equal(slow.length, 1);
  first.resolve();
  await first.promise;
  assert.equal(slow.length, 2);
  assert.match(slow[1], /Reading pages.*1 search/);
  job.update('writing');
  close();
  second.resolve();
  await second.promise;
  t.mock.timers.tick(3000);
  assert.equal(slow.length, 2);
  assert.match(messages.at(-1)!, /Still working.*Writing/);
});
