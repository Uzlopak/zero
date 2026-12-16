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

test('a follow-up can plan from earlier sources without copying private report data into search terms', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const previous = {
    text: 'Private client note about Bluebird [1]',
    grounding: [{ id: 1, title: 'Bluebird documentation', url: 'https://docs.test/guide?tracking=private' }]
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
            input.previousSources?.[0]?.title.includes('Bluebird') ? 'Bluebird license' : 'its license'
          ]
        };
    return Response.json({ choices: [{ message: { content: JSON.stringify(response) } }] });
  });
  const args = { query: 'What is its license?', previousRunId, input: { data: [{ note: 'private row' }] } };
  await assert.rejects(research('agent_run', args, 'other', jobs, search, model, t.signal), /Unknown/);
  assert.equal(prompts.length, 0);
  const result = await research('agent_run', args, 'owner', jobs, search, model, t.signal);
  assert.deepEqual(queries, ['Bluebird license']);
  assert.doesNotMatch(JSON.stringify(prompts[0]), /private/i);
  assert.equal(prompts[1].previousReport, previous.text);
  assert.deepEqual(prompts[1].input, args.input);
  assert('output' in result);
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
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test') {
      queries.push(url.searchParams.get('q')!);
      return Response.json({ results: [{ url: 'https://docs.test/guide' }] });
    }
    const input = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
    const reply = input.evidence
      ? { text: 'Result [1]', sourceIds: [1] }
      : { queries: ['terms', ' terms ', 'license', 'terms', 'outside budget'] };
    return Response.json({ choices: [{ message: { content: JSON.stringify(reply) } }] });
  });
  const result = await research(
    'agent_run',
    { query: 'usage rights', effort: 'low' },
    'owner',
    jobs,
    search,
    model,
    t.signal
  );
  assert('status' in result && result.status === 'completed');
  assert.deepEqual(queries, ['terms', 'license']);
});

test('overlapping queries can recover excerpt evidence from a later result for the same article', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const article = 'https://docs.test/paper';
  const reads: string[] = [];
  const offline = new Search('https://search.test/', async (url) => {
    reads.push(url);
    throw new Error('offline');
  });
  const evidence: unknown[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test') {
      const first = url.searchParams.get('q') === 'primary';
      const row = first
        ? { url: article, title: 'Paper', content: 'N/A' }
        : { url: article + '#intro', title: 'Alternate', content: 'Abstract' };
      return Response.json({ results: [row] });
    }
    const input = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
    evidence.push(...input.evidence);
    return Response.json({
      choices: [{ message: { content: JSON.stringify({ text: 'Abstract [1]', sourceIds: [1] }) } }]
    });
  });
  const result = await research(
    'deep_search',
    { objective: 'Paper', search_queries: ['primary', 'backup'], numResults: 1 },
    'owner',
    jobs,
    offline,
    model,
    t.signal
  );
  assert.deepEqual(reads, [article]);
  assert.deepEqual(evidence, [
    {
      id: 1,
      url: article,
      title: 'Paper',
      text: 'Abstract',
      notice: '[Search excerpt only. Page read failed: offline]'
    }
  ]);
  assert('grounding' in result);
  assert.deepEqual(result.grounding, [{ id: 1, url: article, title: 'Paper' }]);
});

test('a provider placeholder cannot ground a report when the article is unreadable', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const offline = new Search('https://search.test/', async () => {
    throw new Error('offline');
  });
  const provider = t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ results: [{ url: 'https://docs.test/paper', content: ' N/A ' }] })
  );
  await assert.rejects(
    research(
      'deep_search',
      { objective: 'Paper', search_queries: ['paper'] },
      'owner',
      jobs,
      offline,
      model,
      t.signal
    ),
    /No sources/
  );
  assert.equal(provider.mock.callCount(), 1);
});
