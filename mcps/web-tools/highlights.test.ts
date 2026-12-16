import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';
import { ranked } from './highlights.ts';

const url = 'https://docs.test/guide';

test('highlights can find a later match after a long preamble and keep ties in source order', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const text =
    'First line.\n' +
    'Contents. '.repeat(1500) +
    'Arc driver details.\nArc instructions. Driver notes.\nLast line.';
  const search = new Search('https://search.test/', async (url) => ({
    url,
    text,
    title: 'Guide',
    links: []
  }));
  const [hit] = await search.find(
    'web_search_advanced',
    {
      query: 'guide',
      enableHighlights: true,
      highlightsQuery: 'driver arc',
      highlightsNumSentences: 3
    },
    t.signal
  );
  assert.equal(hit.text, 'Arc driver details. Arc instructions. Driver notes.');
});

test('highlights recognize CR-only line breaks in plain text', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const search = new Search('https://search.test/', async (url) => ({
    url,
    text: 'Title\rNew release\rMore',
    title: 'Guide',
    links: []
  }));
  const [hit] = await search.find(
    'web_search_advanced',
    { query: 'release', enableHighlights: true, highlightsNumSentences: 1 },
    t.signal
  );
  assert.equal(hit.text, 'New release');
});

test('ranking stops consuming input once enough passages match every distinct term', () => {
  function* items() {
    yield 'unrelated';
    yield 'First match';
    yield 'Second match';
    assert.fail('A later sentence cannot displace an earlier perfect match');
  }
  assert.deepEqual(ranked(items(), ['match', 'MATCH'], 2), ['First match', 'Second match']);
});
