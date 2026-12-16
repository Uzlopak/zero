import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempDisposableSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import { Jobs } from './jobs.ts';
import { research } from './research.ts';
import { Search } from './search.ts';

const model = { name: 'fixture', url: 'https://model.test/' };
const search = new Search('https://search.test/', async (url) => ({
  url,
  title: 'Guide',
  text: 'New evidence',
  links: []
}));
const previousRunId = 'agent_run_prior';
const args = { query: 'Update the report', previousRunId };

function reopen(path: string, output: unknown) {
  new Jobs(path).close();
  {
    using db = new DatabaseSync(path);
    const state = { id: previousRunId, status: 'completed', success: true, outputReady: true, output };
    db.prepare('INSERT INTO jobs VALUES (?,?,?,?)').run(
      previousRunId,
      'owner',
      Date.now() + 60000,
      JSON.stringify(state)
    );
  }
  return new Jobs(path);
}

for (const mixed of [true, false]) {
  test(
    'a follow-up keeps structured context with ' + (mixed ? 'partial' : 'non-list') + ' grounding',
    async (t) => {
      using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
      const structured = { details: 'private value' };
      const grounding = mixed
        ? [
            null,
            { field: 'private field', confidence: 0.9 },
            { id: 1, title: 'private service', url: 'http://127.0.0.1/' },
            { id: 2, title: 'private fragment', url: '/local' },
            { id: 3, url: 'https://docs.test/guide?token=private' },
            { id: 3, title: 'private duplicate', url: 'https://other.test/' },
            { id: 'private id', title: 'private label', url: 'https://docs.test/' }
          ]
        : { field: 'private field' };
      const jobs = reopen(join(dir.path, 'jobs.sqlite'), { text: null, structured, grounding });
      try {
        const prompts: Record<string, unknown>[] = [];
        t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
          if (url.hostname === 'search.test')
            return Response.json({ results: [{ url: 'https://new.test/' }] });
          const prompt = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
          prompts.push(prompt);
          const reply = prompt.evidence
            ? { text: 'New evidence [1]', sourceIds: [1] }
            : { queries: ['update'] };
          return Response.json({ choices: [{ message: { content: JSON.stringify(reply) } }] });
        });
        const result = await research('agent_run', args, 'owner', jobs, search, model, t.signal);
        assert('status' in result && result.status === 'completed', JSON.stringify(result));
        assert.equal(prompts.length, 2);
        assert.doesNotMatch(JSON.stringify(prompts[0]), /private/);
        const hints = mixed ? [{ id: 3, title: 'docs.test', host: 'docs.test' }] : [];
        assert.deepEqual(prompts[0].previousSources ?? [], hints);
        assert.deepEqual(prompts[1].previousSources ?? [], hints);
        assert.deepEqual(prompts[1].previousStructured, structured);
        assert('output' in result);
        assert.deepEqual(result.output?.grounding, [{ id: 1, title: 'Guide', url: 'https://new.test/' }]);
        assert.deepEqual(jobs.get('owner', previousRunId).output?.grounding, grounding);
      } finally {
        jobs.close();
      }
    }
  );
}

test('a completed job with no context cannot silently start unrelated research', async (t) => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const jobs = reopen(join(dir.path, 'jobs.sqlite'), null);
  try {
    const provider = t.mock.method(globalThis, 'fetch', async () => assert.fail('unexpected call'));
    const start = t.mock.method(jobs, 'start');
    await assert.rejects(
      research('agent_run', args, 'owner', jobs, search, model, t.signal),
      /previousRunId/
    );
    assert.equal(start.mock.callCount(), 0);
    assert.equal(provider.mock.callCount(), 0);
  } finally {
    jobs.close();
  }
});
