import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';

const tool = 'web_search_advanced';
const endpoint = 'https://search.test/';
const snippets = () => new Search(endpoint, async () => assert.fail('unexpected page read'));

test('additional queries can recover from an empty degraded search without losing rank order', async (t) => {
  const batches: Record<string, number[]> = { empty: [], failed: [], first: [1, 2, 3, 4], second: [2, 5] };
  t.mock.method(globalThis, 'fetch', async (request: URL) => {
    const query = request.searchParams.get('q')!;
    return Response.json({
      results: batches[query].map((id) => ({ url: 'https://docs.test/' + id })),
      unresponsive_engines: query === 'failed' ? [['engine', 'timeout']] : []
    });
  });
  const options = { query: 'failed', type: 'lite', additionalQueries: ['empty'] };
  const search = snippets();
  await assert.rejects(search.find(tool, options, t.signal), /engines were unavailable/);
  const hits = await search.find(
    tool,
    { ...options, additionalQueries: ['first', 'second'], numResults: 4 },
    t.signal
  );
  assert.deepEqual(
    hits.map((hit) => hit.url),
    [1, 2, 5, 3].map((id) => 'https://docs.test/' + id)
  );
});

test('paper results use author lists and valid fallback dates without losing the article link', async (t) => {
  const article = 'https://journals.test/abs/123';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: [
        {
          url: article,
          pdf_url: 'https://papers.test/pdf/123',
          title: 'Paper',
          author: 'N/A',
          authors: ['Ada\nLovelace', null, { name: 'hidden' }, '', 'N/A', 'Charles Babbage'],
          publishedDate: 'unknown',
          pubdate: '2025-02-02 12:00:00+0000'
        },
        {
          url: 'https://journals.test/abs/456',
          author: 'Author',
          authors: ['Ignored'],
          publishedDate: {},
          published_date: '2025-02-03'
        },
        { url: 'https://journals.test/abs/789', pubdate: '2025-02-01 11:00:00+0000' }
      ]
    })
  );
  const hits = await snippets().find(
    tool,
    { query: 'paper', type: 'lite', startPublishedDate: '2025-02-02' },
    t.signal
  );
  assert.deepEqual(
    hits.map(({ url, author, published }) => ({ url, author, published })),
    [
      { url: article, author: 'Ada Lovelace, Charles Babbage', published: '2025-02-02' },
      { url: 'https://journals.test/abs/456', author: 'Author', published: '2025-02-03' }
    ]
  );
});

test('article metadata replaces missing provider values but preserves real titles and authors', async (t) => {
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: [
        { url: 'https://docs.test/1', title: 'N/A', author: 'N/A' },
        { url: 'https://docs.test/2', title: 'Provider title', author: 'Provider author' }
      ]
    })
  );
  const search = new Search(endpoint, async (url) => ({
    url,
    title: 'Article title',
    author: 'Article author',
    text: 'Excerpt',
    links: []
  }));
  const results = await search.find(tool, { query: 'test' }, t.signal);
  assert.deepEqual(
    results.map(({ title, author }) => [title, author]),
    [
      ['Article title', 'Article author'],
      ['Provider title', 'Provider author']
    ]
  );
});
