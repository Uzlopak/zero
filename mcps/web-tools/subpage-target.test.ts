import test, { type TestContext } from 'node:test';
import assert from 'node:assert/strict';
import { readPage } from './pages.ts';
import { Search } from './search.ts';

const root = 'https://docs.test/';
const search = new Search('https://search.test/', readPage);

function serveLinks(t: TestContext, body: string, type = 'text/markdown') {
  const reads: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    if (url.hostname === 'search.test') return Response.json({ results: [{ url: root }] });
    reads.push(url.href);
    if (url.href === root) return new Response(body, { headers: { 'content-type': type } });
    return new Response('Child page');
  });
  return reads;
}

for (const [hint, body, expected] of [
  ['docs', '[Intro](/1) [Docs](/2)', '2'],
  ['docs', '<https://docs.test/1> [Read more](/docs/2)', 'docs/2'],
  ['Use append()', '[Intro](/1) [Use `append()`](/2)', '2'],
  ['call a_b', '[Intro](/1) [Call a\\_b](/2)', '2'],
  [root + '2', '[Intro](/1) [More](/2)', '2']
]) {
  test('targeted subpages distinguish ' + hint + ' in ' + body, async (t) => {
    const reads = serveLinks(t, body);
    const options = { query: 'guide', numResults: 1, subpages: 1, subpageTarget: [hint] };
    await search.find('web_search_advanced', options, t.signal);
    assert.deepEqual(reads, [root, root + expected]);
  });
}

for (const [type, body] of [
  [
    'text/html',
    '<main><p><a href="/1">Introduction</a> <a href="/2#intro">Details</a> <a href="/2#install"><b>Setup</b> &amp; use</a></p></main>'
  ],
  ['text/markdown', '[Introduction](/1) [Details](/2#intro) [**Setup** &amp; use](/2#install)']
]) {
  test(type + ' subpage hints match visible labels even when an earlier link shares the URL', async (t) => {
    const reads = serveLinks(t, body, type);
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
  const path = '%C3%9Cberblick%20zur%20API?lang=de%2Btest';
  const body = '[Other](/bad%ZZ) [Read more](/' + path + ')';
  const reads = serveLinks(t, body);
  const options = { query: 'guide', numResults: 1, subpages: 1, subpageTarget: ['überblick zur api'] };
  await search.find('web_search_advanced', options, t.signal);
  assert.deepEqual(reads, [root, root + path]);
});
