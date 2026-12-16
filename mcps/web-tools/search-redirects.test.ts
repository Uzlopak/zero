import test from 'node:test';
import assert from 'node:assert/strict';
import { setImmediate } from 'node:timers/promises';
import { readPage } from './pages.ts';
import { checkedAddresses } from './network.ts';
import { Search } from './search.ts';

const endpoint = 'https://search.test/';
const first = 'https://docs.test/first';
const second = 'https://docs.test/second';
const results = [
  { url: first, content: 'Stale snippet' },
  { url: second, content: 'Other snippet' }
];
const search = new Search(endpoint, readPage);

test('a destination refused by the connector is excluded even when fetch wraps the error', async (t) => {
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    if (url.hostname === 'search.test') return Response.json({ results });
    if (url.href === first) {
      try {
        checkedAddresses(['127.0.0.1']);
      } catch (cause) {
        throw new TypeError('fetch failed', { cause });
      }
    }
    return new Response('Read the guide');
  });
  const [hit] = await search.find('web_search_advanced', { query: 'guide', numResults: 1 }, t.signal);
  assert.equal(hit.url, second);
});

test('a blocked redirect cannot reappear as a snippet ahead of the next matching result', async (t) => {
  const reads: string[] = [];
  let location = '';
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    if (url.hostname === 'search.test') return Response.json({ results });
    reads.push(url.href);
    if (url.href === first) return new Response(null, { status: 302, headers: { location } });
    return new Response('Read the guide');
  });
  const options = {
    query: 'guide',
    numResults: 1,
    includeDomains: ['docs.test'],
    excludeDomains: ['old.docs.test']
  };
  for (location of [
    'https://old.docs.test/article',
    'https://other.test/article',
    'http://127.0.0.1/',
    'https://docs.test:8080/a',
    'https://bad host/',
    '/path\tname'
  ]) {
    reads.length = 0;
    const hits = await search.find('web_search_advanced', options, t.signal);
    assert.deepEqual(
      hits.map((hit) => hit.url),
      [second],
      location
    );
    assert.equal(hits[0].text, 'Read the guide');
    assert.deepEqual(reads, [first, second]);
  }
});

test('a transient failure after an allowed redirect still supports a labeled excerpt', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const reads: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    if (url.hostname === 'search.test') return Response.json({ results });
    reads.push(url.href);
    if (url.href === first) return new Response(null, { status: 301, headers: { location: '/current' } });
    return new Response('private body', { status: 503 });
  });
  const options = { query: 'guide', includeDomains: ['docs.test'], numResults: 1 };
  const pending = search.find('web_search_advanced', options, t.signal);
  await setImmediate();
  t.mock.timers.tick(200);
  await setImmediate();
  t.mock.timers.tick(400);
  const [hit] = await pending;
  assert.equal(hit.url, first);
  assert.equal(hit.text, 'Stale snippet');
  assert.match(hit.notice ?? '', /excerpt only.*HTTP 503/);
  const target = 'https://docs.test/current';
  assert.deepEqual(reads, [first, target, target, target]);
});
