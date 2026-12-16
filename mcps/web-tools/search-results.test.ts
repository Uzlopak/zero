import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';
import { readPage } from './pages.ts';

const tool = 'web_search_advanced';
const endpoint = 'https://search.test/';
const snippets = () => new Search(endpoint, async () => assert.fail('unexpected page read'));

test('malformed provider URLs cannot turn into different destinations or consume a result slot', async (t) => {
  const valid = 'https://docs.test/%EF%BF%BD%09guide';
  const results = [
    { url: 'https://docs.test/\ud800guide', content: 'Invalid Unicode' },
    { url: 'https://docs.\ntest/guide', content: 'Split host' },
    { url: 'https://docs.test/part\tial', content: 'Split path' },
    { url: valid, title: 'Guide', content: 'Encoded characters' }
  ];
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results }));
  const options = { query: 'guide', numResults: 1 };
  const cards = await snippets().cards('web_search', options, t.signal);
  assert(cards.includes('URL: ' + valid + '\n'));
  const reads: string[] = [];
  const reader = new Search(endpoint, async (url) => {
    reads.push(url);
    return { url, title: 'Guide', text: 'Article', links: [] };
  });
  await reader.find(tool, options, t.signal);
  assert.deepEqual(reads, [valid]);
});

test('a full set of excerpts still accepts missing metadata from later eligible duplicates', async (t) => {
  const url = 'https://docs.test/article';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: [
        { url, content: 'Original excerpt' },
        { url: 'https://other.test/', title: 'Outside the result limit' },
        { url: url + '#author', author: 'Ada', content: 'Later excerpt' },
        { url, title: 'Guide', author: 'Other', publishedDate: '2025-03-01' }
      ]
    })
  );
  const hits = await snippets().find('web_search', { query: 'guide', numResults: 1 }, t.signal);
  assert.deepEqual(hits, [
    { url, title: 'Guide', author: 'Ada', published: '2025-03-01', text: 'Original excerpt' }
  ]);
});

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

test('engine failures remain visible when all candidates are discarded or filtered', async (t) => {
  const search = new Search(endpoint, async (url) => ({
    url,
    text: 'Article about birds',
    title: 'Guide',
    links: []
  }));
  let degraded = true;
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    const query = url.searchParams.get('q');
    return Response.json({
      results: query === 'invalid' ? [null, { url: 'bad' }] : [{ url: 'https://docs.test/guide' }],
      unresponsive_engines: degraded ? [['private engine', 'timeout']] : []
    });
  });
  const cases = [
    { query: 'invalid', type: 'lite' },
    { query: 'guide', type: 'lite', includeDomains: ['other.test'] },
    { query: 'guide', includeText: ['missing'] }
  ];
  for (const options of cases) {
    await assert.rejects(search.cards(tool, options, t.signal), (error: Error) => {
      assert.match(error.message, /engines were unavailable/);
      assert.doesNotMatch(error.message, /private engine/);
      return true;
    });
  }
  assert.match(
    await search.cards(tool, { query: 'guide', includeText: ['birds'] }, t.signal),
    /Article about birds/
  );
  degraded = false;
  for (const options of cases)
    assert.equal(await search.cards(tool, options, t.signal), 'No search results found.');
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

test('PDF searches select explicit paper downloads and apply scope and deduplication to the chosen URL', async (t) => {
  const article = 'https://journal.test/abs/123';
  const download = 'https://papers.test/pdf/123';
  const direct = 'https://papers.test/456.PDF?v=2';
  const results = [
    { url: article, pdf_url: 'https://outside.test/file.pdf' },
    { url: article, pdf_url: 'https://excluded.papers.test/pdf/123' },
    { url: article, pdf_url: 'http://127.0.0.1/file.pdf' },
    { url: article, pdf_url: download + '#p1', title: 'Paper' },
    { url: article, pdf_url: download + '#p2', title: 'Duplicate' },
    { url: direct, pdf_url: 'https://papers.test/other.pdf' },
    { url: 'https://papers.test/abstract' }
  ];
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results }));
  const query = { query: 'paper', category: 'pdf', type: 'lite' };
  const scoped = await snippets().find(
    tool,
    { ...query, includeDomains: ['papers.test'], excludeDomains: ['excluded.papers.test'] },
    t.signal
  );
  assert.deepEqual(
    scoped.map((s) => s.url),
    [download, direct]
  );
  assert.equal(scoped[0].title, 'Paper');
  const unscoped = await snippets().find(tool, query, t.signal);
  assert(!unscoped.some((s) => s.url.includes('127.0.0.1')));
});

test('extensionless PDF declarations apply only to the original download, never a redirect', async (t) => {
  const pdf = 'https://docs.test/download';
  const results = [
    { url: 'https://docs.test/abs', pdf_url: pdf },
    { url: 'https://docs.test/another', pdf_url: pdf + '/old' }
  ];
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results }));
  const search = new Search(endpoint, async (url) => ({
    url: url === pdf ? url : 'https://docs.test/login',
    title: 'Paper',
    text: 'Excerpt',
    links: []
  }));
  const hits = await search.find(tool, { query: 'paper', category: 'pdf' }, t.signal);
  assert.deepEqual(
    hits.map((hit) => hit.url),
    [pdf]
  );
});

test('actual PDF bytes yield a clearly marked provider excerpt', async (t) => {
  const pdf = 'https://papers.test/download/123';
  const reads: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    if (url.hostname === 'search.test')
      return Response.json({
        results: [{ url: 'https://papers.test/abstract', pdf_url: pdf, content: 'Abstract text' }]
      });
    reads.push(url.href);
    return new Response('%PDF-1.7', { headers: { 'content-type': 'application/pdf' } });
  });
  const [paper] = await new Search(endpoint, readPage).find(
    tool,
    { query: 'paper', category: 'pdf' },
    t.signal
  );
  assert.deepEqual(reads, [pdf]);
  assert.equal(paper.url, pdf);
  assert.equal(paper.text, 'Abstract text');
  assert.match(paper.notice ?? '', /Search excerpt only.*application\/pdf/);
});

test('a later duplicate can fill an empty snippet at the result limit without relaxing filters', async (t) => {
  const page = 'https://docs.test/article';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: [
        { url: page, title: 'First', publishedDate: '2025-03-01' },
        { url: 'https://docs.test/b', content: 'Outside the result limit' },
        { url: page, content: 'Too old', publishedDate: '2021-01-01' },
        {
          url: page + '#first',
          content: 'Useful',
          author: 'Ada',
          title: 'Second',
          publishedDate: '2025-03-02'
        },
        { url: page, content: 'Other', publishedDate: '2025-03-03' }
      ]
    })
  );
  const hits = await snippets().find(
    tool,
    { query: 'paper', type: 'lite', numResults: 1, startPublishedDate: '2025-01-01' },
    t.signal
  );
  assert.deepEqual(hits, [
    { url: page, title: 'First', text: 'Useful', author: 'Ada', published: '2025-03-01' }
  ]);
});

test('a successful redirect to an earlier failed result replaces its excerpt without changing rank', async (t) => {
  const page = 'https://docs.test/page';
  const other = 'https://docs.test/other';
  const alias = 'https://docs.test/alias';
  const later = 'https://docs.test/later';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: [
        { url: page, title: 'First', content: 'Stale excerpt' },
        { url: other, title: 'Other' },
        { url: alias, title: 'Alias' },
        { url: later, title: 'Later' }
      ]
    })
  );
  const reads: string[] = [];
  const search = new Search(endpoint, async (url) => {
    reads.push(url);
    if (url === page) throw new Error('offline');
    return {
      url: url === alias ? page : url,
      title: 'Guide',
      text: 'Current page',
      links: [],
      author: 'Ada'
    };
  });
  const results = await search.find(tool, { query: 'paper', numResults: 3 }, t.signal);
  assert.deepEqual(reads, [page, other, alias, later]);
  assert.deepEqual(
    results.map((r) => r.url),
    [page, other, later]
  );
  assert.equal(results[0].text, 'Current page');
  assert.equal(results[0].title, 'First');
  assert.equal(results[0].author, 'Ada');
  assert.equal(results[0].notice, undefined);
});

test('a provider URL too long to open after encoding leaves room for the next search result', async (t) => {
  const next = 'https://docs.test/guide';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: [{ url: 'https://docs.test/' + '旅'.repeat(460) }, { url: next }]
    })
  );
  const hits = await snippets().find('web_search', { query: 'guide', numResults: 1 }, t.signal);
  assert.deepEqual(
    hits.map((hit) => hit.url),
    [next]
  );
});
