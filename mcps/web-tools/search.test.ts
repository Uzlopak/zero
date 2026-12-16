import test, { type TestContext } from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';
import { readPage, singleLine } from './pages.ts';

const tool = 'web_search_advanced';
const url = (i: number) => 'https://docs.test/' + i;
function provider(t: TestContext, count = 1) {
  const results = Array.from({ length: count }, (_, i) => ({
    url: url(i),
    title: 'Guide',
    content: 'abc😀def'
  }));
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results }));
}

test('metadata, text, highlights and combined search context preserve Unicode boundaries', async (t) => {
  provider(t);
  const search = new Search('https://search.test', async (url) => ({
    url,
    title: 'Guide',
    text: 'a😀b',
    links: []
  }));
  const prefix = 'x'.repeat(511);
  assert.equal(singleLine(prefix + '😀y'), prefix + '😀');
  const [source] = await search.find(
    tool,
    {
      query: 'x',
      enableHighlights: true,
      highlightsMaxCharacters: 2,
      textMaxCharacters: 2
    },
    t.signal
  );
  assert.equal(source.text, 'a😀\na😀');
  const full = await search.cards(tool, { query: 'x' }, t.signal);
  const contextMaxCharacters = full.indexOf('😀') + 1;
  assert.match(await search.cards(tool, { query: 'x', contextMaxCharacters }, t.signal), /a😀$/);
});

test('each subpage must independently pass both phrase filters before truncation', async (t) => {
  provider(t);
  const pages = ['primary MATCH', 'excluded match BLOCK', 'missing', '😀 child Match'];
  const search = new Search('https://search.test', async (address) => ({
    url: address,
    title: 'Guide',
    text: pages[Number(new URL(address).pathname.slice(1))],
    links: [url(1), url(2), url(3)]
  }));
  const [source] = await search.find(
    tool,
    {
      query: 'x',
      numResults: 1,
      subpages: 3,
      includeText: ['match'],
      excludeText: ['block'],
      textMaxCharacters: 1
    },
    t.signal
  );
  assert.equal(source.text, 'p\nSubpage: ' + url(3) + '\n😀');
});

test('filtered results are replaced in provider order without reading past the requested count', async (t) => {
  provider(t, 6);
  const reads: string[] = [];
  const search = new Search('https://search.test', async (address) => {
    reads.push(address);
    if (address === url(2)) throw new Error('unavailable');
    return { url: address, title: 'Guide', text: address === url(0) ? 'skip' : 'match', links: [] };
  });
  const found = await search.find(tool, { query: 'x', numResults: 2, includeText: ['match'] }, t.signal);
  assert.deepEqual(
    found.map((s) => s.url),
    [url(1), url(3)]
  );
  assert.deepEqual(reads, [url(0), url(1), url(2), url(3)]);
});

test('replacement reads share the 30-page budget with subpages', async (t) => {
  provider(t, 40);
  let reads = 0;
  const search = new Search('https://search.test', async (address) => {
    reads++;
    return {
      url: address,
      title: 'Guide',
      text: address === url(0) ? 'match' : 'skip',
      links: [url(100), url(101)]
    };
  });
  const results = await search.find(
    tool,
    {
      query: 'x',
      numResults: 2,
      subpages: 2,
      includeText: ['match']
    },
    t.signal
  );
  assert.equal(results.length, 1);
  assert.equal(reads, 30);
});

test('failed reads respect excerpt limits and still identify the fallback', async (t) => {
  provider(t);
  const search = new Search('https://search.test', async () => {
    throw new Error('offline');
  });
  for (const options of [{ textMaxCharacters: 4 }, { enableHighlights: true, highlightsMaxCharacters: 4 }]) {
    const [source] = await search.find(tool, { query: 'x', ...options }, t.signal);
    assert.equal(source.text, 'abc😀');
    const cards = await search.cards(tool, { query: 'x', ...options }, t.signal);
    assert.match(cards, /abc😀\n\[Search excerpt only/);
  }
});

test('a failed summary cancels other reads before they can request another summary', async (t) => {
  provider(t, 3);
  const release = Promise.withResolvers<void>();
  const signals: AbortSignal[] = [];
  const calls: string[] = [];
  const search = new Search(
    'https://search.test',
    async (address, signal) => {
      signals.push(signal);
      if (address !== url(0)) await release.promise;
      return { url: address, title: 'Guide', text: 'page', links: [] };
    },
    async (page) => {
      calls.push(page.url);
      throw new Error('model offline');
    }
  );
  await assert.rejects(search.find(tool, { query: 'x', enableSummary: true }, t.signal), /model offline/);
  release.resolve();
  await new Promise((resolve) => setImmediate(resolve));
  assert.deepEqual(calls, [url(0)]);
  assert.equal(signals.length, 3);
  assert(signals.every((s) => s.aborted));
  assert(!t.signal.aborted);
});

test('redirect aliases share a summary and leave room for the next distinct page', async (t) => {
  provider(t, 4);
  const calls: string[] = [];
  const search = new Search(
    'https://search.test',
    async (address) => {
      if (address === url(0)) await new Promise((resolve) => setImmediate(resolve));
      const final = address === url(0) || address === url(1) ? url(99) : address;
      return { url: final, title: 'Guide', text: 'page', links: [] };
    },
    async (page) => {
      calls.push(page.url);
      return 'summary';
    }
  );
  const found = await search.find(tool, { query: 'x', enableSummary: true, numResults: 2 }, t.signal);
  assert.deepEqual(
    found.map((s) => s.url),
    [url(99), url(2)]
  );
  assert.deepEqual(calls, [url(99), url(2)]);
});

test('context limits never create a truncated search result URL', async (t) => {
  provider(t, 2);
  const search = new Search('https://search.test', async () => assert.fail('unexpected read'));
  const opts = { query: 'x', type: 'lite' };
  const full = await search.cards(tool, opts, t.signal);
  const first = full.split('\n\n---\n\n')[0];
  const cut = (i: number) => [...full.slice(0, full.indexOf(url(i)) + url(i).length - 1)].length;
  assert.equal(await search.cards(tool, { ...opts, contextMaxCharacters: cut(1) }, t.signal), first);
  await assert.rejects(
    search.cards(tool, { ...opts, contextMaxCharacters: cut(0) }, t.signal),
    /contextMaxCharacters/
  );
});

test('blank focus strings use the search query for highlights and summaries', async (t) => {
  provider(t);
  const search = new Search(
    'https://search.test',
    async (url) => ({ url, title: 'Guide', text: 'Intro. Node releases.', links: [] }),
    async (_, focus) => 'Summary for ' + focus
  );
  const [source] = await search.find(
    tool,
    {
      query: 'Node',
      enableHighlights: true,
      highlightsQuery: '  ',
      highlightsNumSentences: 1,
      enableSummary: true,
      summaryQuery: '\n '
    },
    t.signal
  );
  assert.equal(source.text, 'Node releases.\nSummary for Node');
});

test('passage ranking skips blank lines and counts each focus term once', async (t) => {
  provider(t);
  const search = new Search('https://search.test', async (url) => ({
    url,
    title: 'Guide',
    text: '\nAlpha. Beta Gamma.',
    links: []
  }));
  const [source] = await search.find(
    tool,
    {
      query: 'Guide',
      enableHighlights: true,
      highlightsQuery: 'alpha ALPHA Alpha beta gamma',
      highlightsNumSentences: 1
    },
    t.signal
  );
  assert.equal(source.text, 'Beta Gamma.');
  const [fallback] = await search.find(
    tool,
    {
      query: 'Guide',
      enableHighlights: true,
      highlightsNumSentences: 1
    },
    t.signal
  );
  assert.equal(fallback.text, 'Alpha.');
});

test('subpage redirects cannot repeat the parent or an earlier child', async (t) => {
  provider(t);
  const links = [url(1), url(2), url(3), url(4), url(5), url(6)];
  const reads: string[] = [];
  const search = new Search('https://search.test', async (address) => {
    reads.push(address);
    const final = address === url(1) ? url(0) : address === url(2) || address === url(3) ? url(4) : address;
    return { url: final, title: 'Guide', text: 'page ' + final.at(-1), links };
  });
  const [source] = await search.find(tool, { query: 'x', numResults: 1, subpages: 4 }, t.signal);
  assert.deepEqual(reads, [url(0), url(1), url(2), url(3), url(5)]);
  assert.equal(source.text, 'page 0\nSubpage: ' + url(4) + '\npage 4\nSubpage: ' + url(5) + '\npage 5');
});

test('equivalent subpage target hints do not outweigh two distinct matches', async (t) => {
  provider(t);
  const links = ['https://docs.test/alpha', 'https://docs.test/beta/gamma'];
  const search = new Search('https://search.test', async (url) => ({
    url,
    title: 'Guide',
    text: 'page',
    links
  }));
  const [source] = await search.find(
    tool,
    {
      query: 'x',
      numResults: 1,
      subpages: 1,
      subpageTarget: ['alpha', 'ALPHA', 'Alpha', 'beta', 'gamma']
    },
    t.signal
  );
  assert.match(source.text, /beta\/gamma/);
});

test('advanced search follows a targeted Markdown subpage within the requested budget', async (t) => {
  const reads: string[] = [];
  t.mock.method(globalThis, 'fetch', async (address: URL) => {
    if (address.hostname === 'search.test') return Response.json({ results: [{ url: url(0) }] });
    reads.push(address.href);
    const body = address.href === url(0) ? '[Other](/other) [API](/api#docs)' : 'API details';
    return new Response(body, { headers: { 'content-type': 'text/markdown' } });
  });
  const search = new Search('https://search.test', readPage);
  const [found] = await search.find(
    tool,
    { query: 'docs', numResults: 1, subpages: 1, subpageTarget: ['api'] },
    t.signal
  );
  assert.deepEqual(reads, [url(0), 'https://docs.test/api']);
  assert.match(found.text, /Subpage: https:\/\/docs.test\/api\nAPI details/);
});

test('cancellation during the final summary prevents a late result and further page reads', async (t) => {
  provider(t, 4);
  const stop = new AbortController();
  const reads: string[] = [];
  const search = new Search(
    'https://search.test',
    async (url) => {
      reads.push(url);
      return { url, title: 'Guide', text: 'Full page', links: [] };
    },
    async () => {
      stop.abort();
      return 'Late summary';
    }
  );
  await assert.rejects(
    search.find(tool, { query: 'x', numResults: 1, enableSummary: true }, stop.signal),
    /abort/i
  );
  assert.deepEqual(reads, [url(0)]);
});

test('shared subpages are read once per search even across batches and on failure', async (t) => {
  provider(t, 5);
  const reads: string[] = [];
  const search = new Search('https://search.test', async (address, _, __, allowed) => {
    reads.push(address);
    if (address === url(10) || address === url(11)) {
      assert(allowed);
      assert(allowed(new URL(address)));
      assert(!allowed(new URL('https://elsewhere.test/')));
      if (address === url(11)) throw new Error('offline');
      return { url: address, title: 'Child', text: 'match details', links: [] };
    }
    const text = address === url(2) ? 'skip' : 'match';
    return { url: address, title: 'Guide', text, links: [url(10), url(11), url(12)] };
  });
  for (let i = 0; i < 2; i++) {
    reads.length = 0;
    const results = await search.find(
      tool,
      { query: 'x', numResults: 3, includeText: ['match'], subpages: 2 },
      t.signal
    );
    assert.deepEqual(
      results.map((s) => s.url),
      [url(0), url(1), url(3)]
    );
    for (const result of results)
      assert.equal(
        result.text,
        'match\nSubpage: ' + url(10) + '\nmatch details\nSubpage unavailable: offline'
      );
    assert.deepEqual(reads.sort(), [0, 1, 2, 3, 10, 11].map(url).sort());
  }
});

test('a shared subpage leaves the last read in the budget for a replacement', async (t) => {
  provider(t, 30);
  const reads: string[] = [];
  const search = new Search('https://search.test', async (address) => {
    reads.push(address);
    const match = [url(0), url(1), url(28), url(99)].includes(address);
    return { url: address, title: 'Guide', text: match ? 'match' : 'skip', links: [url(99)] };
  });
  const results = await search.find(
    tool,
    { query: 'x', numResults: 3, includeText: ['match'], subpages: 1 },
    t.signal
  );
  assert.deepEqual(
    results.map((s) => s.url),
    [url(0), url(1), url(28)]
  );
  assert.equal(reads.length, 30);
});
