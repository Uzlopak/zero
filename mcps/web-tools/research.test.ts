import test from 'node:test';
import assert from 'node:assert/strict';
import { Jobs } from './jobs.ts';
import { research } from './research.ts';
import { Search } from './search.ts';

const model = { name: 'fixture', url: 'https://model.test/' };
const search = new Search('https://search.test/', async (url) => ({
  url,
  title: 'Guide',
  text: 'License details',
  links: []
}));

test('a follow-up resolves sparse citation IDs without copying private report data into searches', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const previous = {
    text: 'Private client note about Bluebird [4] and Finch [1]',
    grounding: [
      { id: 4, title: 'Bluebird documentation', url: 'https://docs.test/guide?tracking=private' },
      { id: 1, title: 'Finch documentation', url: 'https://docs.test/finch' }
    ]
  };
  const previousRunId = jobs.start('owner', 10000, async () => previous);
  await jobs.wait('owner', previousRunId, t.signal);
  const prompts: Record<string, unknown>[] = [];
  const queries: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test') {
      queries.push(url.searchParams.get('q')!);
      return Response.json({ results: [{ url: 'https://docs.test/license' }] });
    }
    const input = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
    prompts.push(input);
    const response = input.evidence
      ? { text: 'License found [1]', sourceIds: [1] }
      : {
          queries: [
            input.previousSources
              ?.find((source: { id: number }) => source.id === 4)
              ?.title.includes('Bluebird')
              ? 'Bluebird license'
              : 'its license'
          ]
        };
    return Response.json({ choices: [{ message: { content: JSON.stringify(response) } }] });
  });
  const args = {
    query: 'What license does [4] mention?',
    previousRunId,
    input: { data: [{ note: 'private row' }] }
  };
  await assert.rejects(research('agent_run', args, 'other', jobs, search, model, t.signal), /Unknown/);
  assert.equal(prompts.length, 0);
  const result = await research('agent_run', args, 'owner', jobs, search, model, t.signal);
  assert.deepEqual(queries, ['Bluebird license']);
  assert.doesNotMatch(JSON.stringify(prompts[0]), /private/i);
  assert.deepEqual(prompts[0].previousSources, [
    { id: 4, title: 'Bluebird documentation', host: 'docs.test' },
    { id: 1, title: 'Finch documentation', host: 'docs.test' }
  ]);
  assert.deepEqual(prompts[1].previousSources, prompts[0].previousSources);
  assert.equal(prompts[1].previousReport, previous.text);
  assert.deepEqual(prompts[1].input, args.input);
  assert('output' in result);
  assert.equal(result.output?.grounding?.[0].id, 1);
  assert.equal(result.output?.grounding?.[0].url, 'https://docs.test/license');
});

test('a cancelled create starts no job and discloses no run ID', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const start = t.mock.method(jobs, 'start');
  const notify = t.mock.fn();
  await assert.rejects(
    research('agent_run', { query: 'cancelled' }, 'owner', jobs, search, model, AbortSignal.abort(), notify),
    /abort/i
  );
  assert.equal(start.mock.callCount(), 0);
  assert.equal(notify.mock.callCount(), 0);
});

test('repeated planned queries do not consume the research effort allowance', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const queries: string[] = [];
  const start = t.mock.method(jobs, 'start');
  let effort: string | undefined;
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test') {
      queries.push(url.searchParams.get('q')!);
      return Response.json({ results: [{ url: 'https://docs.test/guide' }] });
    }
    const input = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
    if (input.evidence) effort = input.effort;
    const reply = input.evidence
      ? { text: 'Result [1]', sourceIds: [1] }
      : { queries: ['terms', ' terms ', 'license', 'terms', 'patents', 'outside budget'] };
    return Response.json({ choices: [{ message: { content: JSON.stringify(reply) } }] });
  });
  const result = await research(
    'agent_run',
    {
      query: 'usage rights',
      effort: 'medium',
      dataSources: [{ provider: 'searxng' }],
      budget: { maxDurationSeconds: 30 }
    },
    'owner',
    jobs,
    search,
    model,
    t.signal
  );
  assert('status' in result && result.status === 'completed');
  assert.deepEqual(queries, ['terms', 'license', 'patents']);
  assert.equal(effort, 'medium');
  assert.equal(start.mock.calls[0].arguments[1], 30000);
});

test('status-only sessions can follow the running job guidance without agent_run', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const runId = jobs.start('owner', 10000, async () => new Promise(() => {}));
  const state = await research('agent_run_status', { runId }, 'owner', jobs, search, model, t.signal);
  assert('id' in state && state.id === runId && state.status === 'running');
  assert.match(state.message ?? '', /runId/);
  assert.doesNotMatch(state.message ?? '', /\bagent_run\b/);
});
