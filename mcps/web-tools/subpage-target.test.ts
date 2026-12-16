import test from 'node:test';
import assert from 'node:assert/strict';
import { readPage } from './pages.ts';
import { Search } from './search.ts';

const root = 'https://docs.test/';
const search = new Search('https://search.test/', readPage);

for (const [type, body] of [
  [
    'text/html',
    '<main><p><a href="/1">Introduction</a> <a href="/2#intro">Details</a> <a href="/2#install"><b>Setup</b> &amp; use</a></p></main>'
  ],
  ['text/markdown', '[Introduction](/1) [Details](/2#intro) [**Setup** &amp; use](/2#install)']
]) {
  test(type + ' subpage hints match visible labels even when an earlier link shares the URL', async (t) => {
    const reads: string[] = [];
    t.mock.method(globalThis, 'fetch', async (url: URL) => {
      if (url.hostname === 'search.test') return Response.json({ results: [{ url: root }] });
      reads.push(url.href);
      if (url.href === root) return new Response(body, { headers: { 'content-type': type } });
      return new Response('Child page');
    });
    const options = { query: 'guide', numResults: 1, subpages: 1, subpageTarget: ['Setup & use'] };
    const [hit] = await search.find('web_search_advanced', options, t.signal);
    assert.deepEqual(reads, [root, root + '2']);
    assert(hit.text.endsWith('Subpage: ' + root + '2\nChild page'));
    reads.length = 0;
    await search.find('web_search_advanced', { ...options, subpageTarget: undefined }, t.signal);
    assert.deepEqual(reads, [root, root + '1']);
  });
}

test('subpage hints match decoded paths without rewriting the requested URL', async (t) => {
  const reads: string[] = [];
  const path = '%C3%9Cberblick%20zur%20API?lang=de%2Btest';
  const body = '[Other](/bad%ZZ) [Read more](/' + path + ')';
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    if (url.hostname === 'search.test') return Response.json({ results: [{ url: root }] });
    reads.push(url.href);
    if (url.href === root) return new Response(body, { headers: { 'content-type': 'text/markdown' } });
    return new Response('Child page');
  });
  const options = { query: 'guide', numResults: 1, subpages: 1, subpageTarget: ['überblick zur api'] };
  await search.find('web_search_advanced', options, t.signal);
  assert.deepEqual(reads, [root, root + path]);
});
