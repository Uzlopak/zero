import test from 'node:test';
import assert from 'node:assert/strict';
import { Jobs } from './jobs.ts';
import { research } from './research.ts';
import { Search } from './search.ts';

const model = { name: 'fixture', url: 'https://model.test/' };
const first = 'https://docs.test/first';
const second = 'https://docs.test/second';

test('research keeps short pages in order and finds late evidence for secondary queries', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const short = 'One. Two. Three. Four. Five. Six. Seven. Eight.';
  const primary = 'planet '.repeat(21).trim();
  const long = 'Introduction. '.repeat(60) + 'The orbital period is 42 days. 🌙';
  const reader = new Search('https://search.test/', async (url) => ({
    url,
    title: 'Guide',
    text: url === first ? short : long,
    links: []
  }));
  const queries: string[] = [];
  let articles: { id: number; text: string }[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test') {
      const q = url.searchParams.get('q')!;
      queries.push(q);
      return Response.json({ results: [{ url: q === primary ? first : second }] });
    }
    articles = JSON.parse(JSON.parse(String(init.body)).messages[1].content).evidence;
    const content = JSON.stringify({ text: '42 days [2]', sourceIds: [2] });
    return Response.json({ choices: [{ message: { content } }] });
  });
  const result = await research(
    'deep_search',
    {
      objective: 'Client question',
      search_queries: [primary, 'orbital period'],
      highlightMaxCharacters: 54
    },
    'owner',
    jobs,
    reader,
    model,
    t.signal
  );
  assert.deepEqual(queries, [primary, 'orbital period']);
  assert.deepEqual(
    articles.map((a) => a.id),
    [1, 2]
  );
  assert.equal(articles[0].text, short);
  assert.match(articles[1].text, /orbital period is 42 days/);
  assert([...articles[1].text].length <= 54);
  assert('grounding' in result);
  assert.equal(result.grounding?.[0].url, second);
});

test('retained research can cite a matching example beyond the default evidence budget', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const code = '~~~js\ninstallPlugin();\n~~~';
  const reader = new Search('https://search.test/', async (url) => ({
    url,
    title: 'Guide',
    text: 'Overview. '.repeat(430) + '\n' + code,
    links: []
  }));
  let passage = '';
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test') return Response.json({ results: [{ url: first }] });
    const input = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
    if (input.evidence) passage = input.evidence[0].text;
    const reply = input.evidence
      ? { text: 'See example [1]', sourceIds: [1] }
      : { queries: ['installPlugin'] };
    return Response.json({ choices: [{ message: { content: JSON.stringify(reply) } }] });
  });
  const result = await research(
    'agent_run',
    { query: 'Plugin setup' },
    'owner',
    jobs,
    reader,
    model,
    t.signal
  );
  assert('status' in result && result.status === 'completed');
  assert(passage.includes(code), 'model missed the fenced example');
  assert([...passage].length <= 4000);
});
