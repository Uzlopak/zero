import test from 'node:test';
import assert from 'node:assert/strict';
import { Jobs } from './jobs.ts';
import { research } from './research.ts';
import { Search } from './search.ts';

const model = { name: 'fixture', url: 'https://model.test/' };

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

test('research sends available bylines and publication dates with the correct source IDs', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const article = 'https://docs.test/paper';
  const review = 'https://docs.test/review';
  const reader = new Search('https://search.test/', async (url) => ({
    url,
    title: 'Review',
    text: 'Full page',
    links: [],
    author: 'Grace Hopper',
    published: '2025-03-02T03:04:05Z'
  }));
  let evidence: unknown;
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test')
      return Response.json({
        results: [
          {
            url: article,
            title: 'Paper',
            authors: ['Ada', 'Charles'],
            publishedDate: '2024-01-02',
            other: 'omit'
          },
          { url: review }
        ]
      });
    evidence = JSON.parse(JSON.parse(String(init.body)).messages[1].content).evidence;
    return Response.json({
      choices: [
        { message: { content: JSON.stringify({ text: 'Review [2]. Paper [1].', sourceIds: [1, 2] }) } }
      ]
    });
  });
  const result = await research(
    'deep_search',
    { objective: 'Who published what, and when?', search_queries: ['paper'] },
    'owner',
    jobs,
    reader,
    model,
    t.signal
  );
  assert.deepEqual(evidence, [
    {
      id: 1,
      title: 'Paper',
      url: article,
      text: 'Full page',
      author: 'Ada, Charles',
      published: '2024-01-02'
    },
    {
      id: 2,
      title: 'Review',
      url: review,
      text: 'Full page',
      author: 'Grace Hopper',
      published: '2025-03-02'
    }
  ]);
  assert('grounding' in result);
  assert.deepEqual(
    result.grounding?.map((ref) => ref.url),
    [review, article]
  );
});
