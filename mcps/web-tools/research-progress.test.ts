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
      const ids: string[] = [];
      const notify = (id: string) => {
        ids.push(id);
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
      assert.deepEqual(ids, [run.id]);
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
      assert.deepEqual(ids, [run.id]);
      assert.equal(provider.mock.callCount(), 3);
    }
  );
}
