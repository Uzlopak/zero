import test from 'node:test';
import assert from 'node:assert/strict';
import { phrase } from './search-options.ts';
import { Search } from './search.ts';

const tool = 'web_search_advanced';
const endpoint = 'https://search.test/';
const snippets = () => new Search(endpoint, async () => assert.fail('unexpected page read'));

test('snippet modes identify incompatible arguments before any provider call', async (t) => {
  const request = t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [] }));
  for (const type of ['fast', 'lite', 'instant']) {
    await assert.rejects(
      snippets().find(
        tool,
        {
          query: 'birds',
          type,
          includeText: ['feathers'],
          enableSummary: true,
          maxAgeHours: 0
        },
        t.signal
      ),
      (error: Error) => {
        for (const name of [type, 'includeText', 'enableSummary', 'maxAgeHours', 'auto'])
          assert(error.message.includes(name), error.message);
        return true;
      }
    );
  }
  assert.equal(request.mock.callCount(), 0);
});

test('lite rejects each page retrieval option independently', async (t) => {
  const request = t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [] }));
  for (const option of [
    { includeText: ['birds'] },
    { excludeText: ['fish'] },
    { subpages: 1 },
    { enableSummary: true },
    { textMaxCharacters: 100 },
    { maxAgeHours: 0 },
    { livecrawlTimeout: 500 },
    { enableHighlights: true }
  ]) {
    await assert.rejects(
      snippets().find(tool, { query: 'birds', type: 'lite', ...option }, t.signal),
      new RegExp('lite.*' + Object.keys(option)[0] + '.*auto')
    );
  }
  assert.equal(request.mock.callCount(), 0);
});

test('lite combines provider options and local filters without reading pages', async (t) => {
  const queries: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    const params = url.searchParams;
    queries.push(params.get('q')!);
    assert.equal(params.get('categories'), 'news');
    assert.equal(params.get('language'), 'de-DE');
    assert.equal(params.get('safesearch'), '2');
    assert.equal(params.get('format'), 'json');
    return Response.json({
      results: [
        { url: 'https://other.test/', publishedDate: '2025-03-01', content: 'Other site' },
        { url: 'https://ads.docs.test/', publishedDate: '2025-03-01', content: 'Advertisement' },
        { url: 'https://docs.test/old', publishedDate: '2025-02-28', content: 'Old story' },
        { url: 'https://docs.test/new', publishedDate: '2025-03-02', content: 'New story' },
        { url: 'https://docs.test/guide', publishedDate: '2025-03-01', content: 'Birds fly' },
        { url: 'https://docs.test/extra', publishedDate: '2025-03-01', content: 'Extra story' }
      ]
    });
  });
  const search = snippets();
  const read = t.mock.method(search, 'read');
  const results = await search.find(
    tool,
    {
      query: 'birds',
      type: 'lite',
      additionalQueries: ['flight'],
      category: 'news',
      moderation: true,
      userLocation: 'DE',
      numResults: 1,
      includeDomains: ['docs.test'],
      excludeDomains: ['ads.docs.test'],
      startPublishedDate: '2025-03-01',
      endPublishedDate: '2025-03-01'
    },
    t.signal
  );
  assert.deepEqual(queries.sort(), ['birds', 'flight']);
  assert.equal(read.mock.callCount(), 0);
  assert.deepEqual(
    results.map((row) => row.url),
    ['https://docs.test/guide']
  );
});

test('empty filter lists in snippet searches are equivalent to omitted filters', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [] }));
  const result = await snippets().cards(
    tool,
    {
      query: 'birds',
      type: 'lite',
      includeText: [],
      excludeText: [],
      subpageTarget: []
    },
    t.signal
  );
  assert.equal(result, 'No search results found.');
});

test('normalized extra queries run once and phrase filters match trimmed input', async (t) => {
  const queries: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    queries.push(url.searchParams.get('q')!);
    return Response.json({ results: [{ url: 'https://docs.test/guide' }] });
  });
  const search = new Search(endpoint, async (url) => ({ url, text: 'Birds fly', title: 'Guide', links: [] }));
  const sources = await search.find(
    tool,
    {
      query: ' birds ',
      additionalQueries: ['birds', ' flight ', 'flight'],
      includeText: [' birds '],
      excludeText: [' swim ']
    },
    t.signal
  );
  assert.deepEqual(queries, ['birds', 'flight']);
  assert.equal(sources.length, 1);
});

test('only usable metadata reaches source cards and publication filters', async (t) => {
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      privateTrace: 'hidden',
      results: [
        null,
        'invalid',
        { url: false },
        { url: 'https://early.test', publishedDate: '2025-02-01invalid' },
        { url: 'https://late.test', publishedDate: '2025-02-02T30:05:00Z' },
        {
          url: 'https://docs.test/',
          publishedDate: '2025-02-03T10:00:00+01:00',
          title: 'N/A',
          author: { name: 'hidden' },
          content: 'visible',
          privateTrace: 'hidden'
        }
      ]
    })
  );
  const cards = await snippets().cards(
    tool,
    {
      query: 'birds',
      type: 'lite',
      startPublishedDate: '2025-02-01',
      endPublishedDate: '2025-02-03'
    },
    t.signal
  );
  assert.doesNotMatch(cards, /early|late|hidden/);
  assert.match(
    cards,
    /^Title: docs.test\nURL: https:\/\/docs.test\/\nPublished: 2025-02-03\nAuthor: N\/A\nHighlights:\nvisible$/
  );
});

test('query limits count Unicode code points', () => {
  const full = '𐐀'.repeat(2000);
  assert.equal(phrase(full), full);
  assert.throws(() => phrase(full + 'a'), /2000 characters/);
});

test('LinkedIn profile search filters non-profile pages before counting results', async (t) => {
  const links = [
    'https://www.linkedin.com/company/example',
    'https://www.linkedin.com/feed/',
    'https://www.linkedin.com/in/',
    'https://www.linkedin.com/in/name/recent-activity/all/',
    'https://other.test/in/other',
    'https://www.linkedin.com/pub/dir/a/b/c',
    'https://www.linkedin.com/pub/name/a/b/c',
    'https://www.linkedin.com/in/person/de/',
    'https://de.linkedin.com/in/first/',
    'https://www.linkedin.com/in/second?lang=en'
  ];
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: links.map((url) => ({ url })) }));
  const profiles = await snippets().find('linkedin_search', { query: 'example', numResults: 4 }, t.signal);
  assert.deepEqual(
    profiles.map((s) => s.url),
    links.slice(-4)
  );
  const all = await snippets().find('web_search', { query: 'example', numResults: links.length }, t.signal);
  assert.deepEqual(
    all.map((s) => s.url),
    links
  );
});

test('PDF results retain their URL restriction after a redirect', async (t) => {
  const links = ['https://docs.test/old.pdf', 'https://docs.test/new.PDF?version=1'];
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: links.map((url) => ({ url })) }));
  const search = new Search(endpoint, async (url) => ({
    url: url === links[0] ? 'https://docs.test/login' : url,
    title: 'Guide',
    text: 'page',
    links: []
  }));
  const found = await search.find(tool, { query: 'example', category: 'pdf', numResults: 1 }, t.signal);
  assert.deepEqual(
    found.map((s) => s.url),
    [links[1]]
  );
});

test('basic search consumes standalone category hints without changing literal URLs', async (t) => {
  const requests: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    requests.push(url.searchParams.get('q')!);
    return Response.json({ results: [] });
  });
  const search = snippets();
  for (const query of [
    'Ada CATEGORY:personal   site Lovelace',
    'category:personalsite Ada Lovelace',
    'Ada category:company Lovelace',
    'https://docs.test/category:news'
  ]) {
    await search.find('web_search', { query }, t.signal);
  }
  assert.deepEqual(requests, [
    'Ada Lovelace personal homepage',
    'Ada Lovelace personal homepage',
    'Ada Lovelace company official',
    'https://docs.test/category:news'
  ]);
});

test('international domain filters match their ASCII hostnames and respect exclusions', async (t) => {
  const links = [
    'https://notbücher.example/',
    'https://secret.xn--bcher-kva.example/',
    'https://deep.secret.bücher.example/',
    'https://news.bücher.example./article',
    'https://xn--bcher-kva.example/'
  ];
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: links.map((url) => ({ url })) }));
  const options = {
    query: 'book',
    type: 'lite',
    includeDomains: [' BÜCHER.example. '],
    excludeDomains: ['secret.bücher.example']
  };
  const found = await snippets().find(tool, options, t.signal);
  assert.deepEqual(
    found.map((source) => source.url),
    links.slice(-2).map((url) => new URL(url).href)
  );
});

test('reject malformed host labels and URL parts in domain filters before search', async (t) => {
  const request = t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [] }));
  for (const host of [
    '-bad.example',
    'host-.example',
    'x'.repeat(64) + '.example',
    'docs.example/path',
    'docs.example?flag',
    'docs.example#part',
    'docs.example:443',
    'docs.exa\tmple'
  ]) {
    await assert.rejects(
      snippets().find(tool, { query: 'book', type: 'lite', excludeDomains: [host] }, t.signal),
      /Invalid domain filter/,
      host
    );
  }
  assert.equal(request.mock.callCount(), 0);
});

test('publication filters reject impossible time zone offsets even for legacy provider dates', async (t) => {
  const values = [
    ' 10:00:00+9999',
    ' 10:00:00-2400',
    ' 10:00:00+25:59',
    ' 10:00:00+0060',
    'T10:00:00-04:00',
    ' 10:00:00+0530'
  ];
  const results = values.map((suffix, index) => ({
    url: 'https://docs.test/' + index,
    pubdate: '2025-03-01' + suffix
  }));
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results }));
  const hits = await snippets().find(
    tool,
    { query: 'guide', type: 'lite', startPublishedDate: '2025-03-01', endPublishedDate: '2025-03-01' },
    t.signal
  );
  assert.deepEqual(
    hits.map((hit) => hit.url),
    results.slice(-2).map((row) => row.url)
  );
});
