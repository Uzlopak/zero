import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';

const tool = 'web_search_advanced';
const endpoint = 'https://search.test/';
const first = 'https://docs.test/first';
const second = 'https://docs.test/second';

test('summarizing Markdown without subpages leaves link discovery lazy', async (t) => {
  let linkReads = 0;
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url: first }] }));
  const search = new Search(
    endpoint,
    async (url) => ({
      url,
      title: 'Guide',
      text: '[Documentation](/guide)',
      get links() {
        linkReads++;
        return [];
      }
    }),
    async (page) => page.text
  );
  const [hit] = await search.find(tool, { query: 'guide', enableSummary: true }, t.signal);
  assert.equal(hit.text, '[Documentation](/guide)');
  assert.equal(linkReads, 0);
});

test('focused summaries receive late passages independently of highlights and displayed text', async (t) => {
  const example = '~~~ts\nconst orbit = 42; // days 🌙\n~~~';
  const article = 'Preface. '.repeat(1600) + '\n' + example;
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url: first }] }));
  const search = new Search(
    endpoint,
    async (url) => ({ url, text: article, title: 'Guide', links: [] }),
    async (page, focus) => {
      assert.equal(focus, 'orbit days');
      assert([...page.text].length <= 12000, 'model input exceeded the page budget');
      assert(page.text.includes(example), 'the only answer was past the prefix');
      return '42 days';
    }
  );
  const [source] = await search.find(
    tool,
    {
      query: 'Guide',
      enableSummary: true,
      summaryQuery: ' orbit days ',
      enableHighlights: true,
      highlightsQuery: 'Preface',
      highlightsNumSentences: 1,
      textMaxCharacters: 8
    },
    t.signal
  );
  assert.equal(source.text, 'Preface.\n42 days\nPreface.');
});

test('a clipped URL alone cannot prompt a summary or crowd out a usable page', async (t) => {
  const article = 'One. Two. Three. Four. Five. Six. Seven. Orbit details.';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ results: [{ url: first }, { url: second }] })
  );
  const calls: string[] = [];
  const search = new Search(
    endpoint,
    async (url) => ({
      url,
      text: url === first ? 'https://example.org/orbit/' + 'a'.repeat(12000) : article,
      title: 'Guide',
      links: []
    }),
    async (page) => {
      calls.push(page.text);
      return 'Summary';
    }
  );
  const hits = await search.find(tool, { query: 'orbit', enableSummary: true, numResults: 1 }, t.signal);
  assert.deepEqual(
    hits.map((hit) => hit.url),
    [second]
  );
  assert.deepEqual(calls, [article]);
});

test('a summary without a matching term keeps the available opening context in order', async (t) => {
  const article = 'Topic.\n'.repeat(60) + 'Important detail. ' + 'More background. '.repeat(800);
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url: first }] }));
  const search = new Search(
    endpoint,
    async (url) => ({ url, text: article, title: 'Guide', links: [] }),
    async (page) => {
      assert.equal(page.text.length, 12000);
      assert(page.text === article.slice(0, 12000));
      return 'Summary';
    }
  );
  const [hit] = await search.find(tool, { query: 'overview', enableSummary: true }, t.signal);
  assert.equal(hit.text, 'Summary');
});
