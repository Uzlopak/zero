import test from 'node:test';
import assert from 'node:assert/strict';
import { Jobs } from './jobs.ts';
import { research } from './research.ts';
import { Search } from './search.ts';

const model = { name: 'fixture', url: 'https://model.test/' };
const search = new Search('https://search.test/', async (url) => ({
  url,
  title: 'Guide',
  text: 'Supporting evidence',
  links: []
}));

test('repeated agent handoffs and cancelled resumes keep one running job', async (t) => {
  t.mock.timers.enable({ apis: ['Date', 'setTimeout'] });
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const ready = Promise.withResolvers<{ text: string }>();
  const work = t.mock.fn(() => ready.promise);
  const id = jobs.start('owner', 60000, work);
  const updates: { progress: number; message: string }[] = [];
  const notify = (progress: number, message: string) => {
    updates.push({ progress, message });
  };
  const resume = (signal = t.signal) =>
    research('agent_run', { runId: id }, 'owner', jobs, search, model, signal, notify);
  for (let i = 0; i < 2; i++) {
    updates.length = 0;
    const pending = resume();
    t.mock.timers.tick(3000);
    t.mock.timers.tick(3000);
    t.mock.timers.tick(2000);
    assert.partialDeepStrictEqual(await pending, {
      id,
      status: 'running',
      success: true,
      outputReady: false
    });
    assert.deepEqual(
      updates.map((u) => u.progress),
      [0, 1, 2]
    );
    assert.match(updates[0].message, /resumed/i);
    assert(updates[0].message.includes(id));
    assert.match(updates[1].message, new RegExp('elapsed ' + (3 + 8 * i) + 's'));
    assert.match(updates[2].message, /still working/i);
  }
  const controller = new AbortController();
  const interrupted = resume(controller.signal);
  controller.abort();
  await assert.rejects(interrupted, /abort/i);
  await assert.rejects(resume(controller.signal), /abort/i);
  assert.equal(jobs.get('owner', id).status, 'running');
  const count = updates.length;
  t.mock.timers.tick(9000);
  assert.equal(updates.length, count);
  const next = resume();
  ready.resolve({ text: 'Finished' });
  assert.partialDeepStrictEqual(await next, {
    id,
    status: 'completed',
    success: true,
    outputReady: true,
    output: { text: 'Finished' }
  });
  assert.match(updates.at(-1)!.message, /resumed/);
  const finalCount = updates.length;
  t.mock.timers.tick(9000);
  assert.equal(updates.length, finalCount);
  assert.equal(work.mock.callCount(), 1);
});

test('only active waits for the same owner receive updates from a background job', async (t) => {
  t.mock.timers.enable({ apis: ['Date', 'setTimeout'] });
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const ready = Promise.withResolvers<{ text: string }>();
  const id = jobs.start('owner', 60000, async (_, progress) => {
    progress.update('searching');
    progress.update('query');
    progress.update('reading');
    return ready.promise;
  });
  const listener = t.mock.fn();
  await assert.rejects(jobs.wait('other', id, t.signal, listener), /Unknown/);
  assert.equal(listener.mock.callCount(), 0);
  const cancel = new AbortController();
  const first = jobs.wait('owner', id, cancel.signal, listener);
  const second = t.mock.fn();
  const concurrent = jobs.wait('owner', id, t.signal, second);
  cancel.abort();
  await assert.rejects(first, /abort/i);
  t.mock.timers.tick(3000);
  assert.equal(listener.mock.callCount(), 1);
  assert.equal(second.mock.callCount(), 2);
  assert.match(second.mock.calls[0].arguments[1], /resumed.*Reading pages.*1 search/);
  assert.match(second.mock.calls[1].arguments[1], /Still working.*Reading pages.*1 search/);
  ready.reject(new Error('private provider error'));
  assert.equal((await concurrent).status, 'failed');
  t.mock.timers.tick(3000);
  assert.equal(second.mock.callCount(), 2);
});

for (const failure of ['throws', 'rejects', 'stalls']) {
  test(
    'a progress listener that ' + failure + ' cannot lose the job ID or block completion',
    { timeout: 3000 },
    async (t) => {
      const jobs = new Jobs(':memory:');
      t.after(() => jobs.close());
      const provider = t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
        if (url.hostname === 'search.test')
          return Response.json({ results: [{ url: 'https://docs.test/' }] });
        const input = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
        const answer = input.evidence ? { text: 'Answer [1]', sourceIds: [1] } : { queries: ['guide'] };
        return Response.json({ choices: [{ message: { content: JSON.stringify(answer) } }] });
      });
      const messages: string[] = [];
      const notify = (_progress: number, message: string) => {
        messages.push(message);
        if (failure === 'throws') throw new Error('closed listener');
        if (failure === 'rejects') return Promise.reject(new Error('closed listener'));
        return new Promise<void>(() => {});
      };
      const run = await research(
        'agent_run',
        { query: 'guide' },
        'owner',
        jobs,
        search,
        model,
        t.signal,
        notify
      );
      assert('id' in run && run.status === 'completed');
      assert.equal(messages.length, 1);
      assert(messages[0].includes(run.id));
      assert.match(run.id, /^agent_run_/);
      const resumed = await research(
        'agent_run',
        { runId: run.id },
        'owner',
        jobs,
        search,
        model,
        t.signal,
        notify
      );
      assert.deepEqual(JSON.parse(JSON.stringify(run)), resumed);
      assert.equal(messages.length, 1);
      assert.equal(provider.mock.callCount(), 3);
    }
  );
}
