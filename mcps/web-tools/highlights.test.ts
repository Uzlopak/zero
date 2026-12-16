import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';
import { passages, ranked } from './highlights.ts';
import { marked } from 'marked';
import { parseOptions } from './search-options.ts';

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

test('a matched code example stays intact and separated from prose', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const code = '~~~~ts\nfunction install() {\n  log("Step one. Step two.");\n}\n~~~~';
  const text = 'Introduction.\n' + code + '\nInstall instructions.';
  const search = new Search('https://search.test/', async (url) => ({
    url,
    text,
    title: 'Guide',
    links: []
  }));
  const [hit] = await search.find(
    'web_search_advanced',
    { query: 'install log', enableHighlights: true, highlightsNumSentences: 2 },
    t.signal
  );
  assert.equal(hit.text, code + '\nInstall instructions.');
});

test('a code match near the end of a long example fits inside the highlight limit', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const text = '```js\n' + '// unrelated line\n'.repeat(10) + 'const answer = 42;\n```';
  const search = new Search('https://search.test/', async (url) => ({
    url,
    text,
    title: 'Guide',
    links: []
  }));
  const [hit] = await search.find(
    'web_search_advanced',
    { query: 'answer', enableHighlights: true, highlightsMaxCharacters: 40, highlightsNumSentences: 1 },
    t.signal
  );
  assert.match(hit.text, /^```js\n[\s\S]*const answer = 42;\n```$/);
  assert([...hit.text].length <= 40);
});

test('a highlight from an EOF-terminated example cannot hide a generated summary', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const search = new Search(
    'https://search.test/',
    async (url) => ({ url, text: '~~~ts\nexample()', title: 'Guide', links: [] }),
    async () => 'Explanation'
  );
  const [hit] = await search.find(
    'web_search_advanced',
    { query: 'example', enableHighlights: true, enableSummary: true },
    t.signal
  );
  assert.equal(hit.text, '~~~ts\nexample()\n~~~\nExplanation');
});

test('tight highlights keep a late focus term on a long Unicode line', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const line = 'İ'.repeat(80) + '😀'.repeat(20) + ' Gravity 🌕';
  for (const [text, limit] of [
    [line, 20],
    ['~~~txt\n' + line + '\n~~~', 31]
  ] as const) {
    const search = new Search('https://search.test/', async (url) => ({
      url,
      text,
      title: 'Guide',
      links: []
    }));
    const [hit] = await search.find(
      'web_search_advanced',
      { query: 'gravity', enableHighlights: true, highlightsMaxCharacters: limit },
      t.signal
    );
    assert.match(hit.text, /Gravity 🌕/);
    assert(!hit.text.includes('�'));
    assert([...hit.text].length <= limit);
    if (text !== line) assert.match(hit.text, /^~~~txt\n.+\n~~~$/);
  }
});

test('a late match can use the entire character allowance when no context fits', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const search = new Search('https://search.test/', async (url) => ({
    url,
    text: 'Some lengthy text about C++ pointers',
    title: 'Guide',
    links: []
  }));
  const [hit] = await search.find(
    'web_search_advanced',
    { query: 'c++', enableHighlights: true, highlightsMaxCharacters: 3 },
    t.signal
  );
  assert.equal(hit.text, 'C++');
});

test('context before a late focus term cannot turn a partial URL into a different link', () => {
  const address = 'https://docs.test/releases/next/2026/more/updates/details';
  const text = 'Start with '.repeat(5) + address;
  for (const [query, limit] of [
    ['docs', 40],
    ['https://docs.test', 17],
    ['https://docs.test/releases', 26]
  ] as const) {
    const options = parseOptions('web_search_advanced', {
      query,
      enableHighlights: true,
      highlightsMaxCharacters: limit
    });
    const highlight = passages(text, options);
    assert.doesNotMatch(marked.parse(highlight, { async: false }), /href=/, highlight);
    assert([...highlight].length <= limit);
    if (query === 'docs') assert.match(highlight, /docs/);
  }
  const full = parseOptions('web_search_advanced', {
    query: 'docs',
    enableHighlights: true,
    highlightsMaxCharacters: 100
  });
  assert.match(passages(text, full), /https:\/\/docs.test\/releases\/next\/2026\/more\/updates\/details/);
});

test('fallback snippets respect the requested highlight focus and sentence count', async (t) => {
  const content = 'General introduction. More background. Orbital period is 42 days. Further reading.';
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url, content }] }));
  const search = new Search('https://search.test/', async () => {
    throw new Error('offline');
  });
  const [hit] = await search.find(
    'web_search_advanced',
    {
      query: 'guide',
      enableHighlights: true,
      highlightsQuery: 'orbital period',
      highlightsNumSentences: 1,
      highlightsMaxCharacters: 38
    },
    t.signal
  );
  assert.equal(hit.text, 'Orbital period is 42 days.');
  assert.match(hit.notice ?? '', /Search excerpt only/);
  const [plain] = await search.find(
    'web_search_advanced',
    { query: 'guide', textMaxCharacters: 21 },
    t.signal
  );
  assert.equal(plain.text, 'General introduction.');
});
