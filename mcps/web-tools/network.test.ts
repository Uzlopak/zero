import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { gzipSync } from 'node:zlib';
import { publicUrl, checkedAddresses, readPublic, mapLimit, boundedText } from './network.ts';
import { backend } from './backend.ts';
import { extract, fetchPages } from './pages.ts';

test('reject private addresses, alternate notation, credentials and mixed DNS results', async () => {
  for (const url of [
    'http://127.1',
    'https://0x7f000001',
    'http://[::ffff:7f00:1]',
    'http://[::1]',
    'http://169.254.169.254',
    'file:///etc/hosts',
    'https://a:b@site.org',
    'http://site.org:9090',
    'http://localhost.'
  ]) {
    assert.throws(() => publicUrl(url), url);
  }
  assert.throws(() => checkedAddresses(['8.8.8.8', '192.168.0.1']));
  assert.throws(() => checkedAddresses(['fc00::1']));
  assert.deepEqual(checkedAddresses(['8.8.8.8']), ['8.8.8.8']);
  await assert.rejects(readPublic('http://127.0.0.1', AbortSignal.timeout(100)), /public/);
});

test('each redirect is checked before requesting the next hop', async (t) => {
  const fake = t.mock.method(globalThis, 'fetch', async () => Response.redirect('http://10.0.0.1'));
  await assert.rejects(readPublic('https://8.8.8.8', AbortSignal.timeout(1000)), /public/);
  assert.equal(fake.mock.callCount(), 1);
  assert.equal(fake.mock.calls[0].arguments[1]?.redirect, 'manual');
  assert.equal(new Headers(fake.mock.calls[0].arguments[1]?.headers).has('user-agent'), false);
});

test('native fetch limits decoded bytes and handles a cancelled body', async (t) => {
  const server = createServer((req, res) => {
    if (req.url === '/hang') {
      res.write('abc');
      return;
    }
    res.setHeader('content-encoding', 'gzip');
    res.end(gzipSync('x'.repeat(10000)));
  });
  server.listen(0, '127.0.0.1');
  t.after(() => {
    server.closeAllConnections();
    server.close();
  });
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  const url = 'http://127.0.0.1:' + address.port;
  await assert.rejects(boundedText(await fetch(url), 100), /limit/);
  const controller = new AbortController();
  const response = await fetch(url + '/hang', { signal: controller.signal });
  const body = boundedText(response, 100);
  controller.abort();
  await assert.rejects(body, /abort/i);
});

test('HTML extraction preserves Markdown and safe links, without running scripts', () => {
  const html =
    '<title>Guide</title><nav>Skip this</nav><main><p hidden>hidden text</p><script>window.alert(1)</script><p>' +
    'This document explains the lifecycle of the runtime. '.repeat(15) +
    '</p><a href="/news">more</a><a href="javascript:alert(1)">bad</a>' +
    '<table><tr><th>Title</th></tr><tr><td>Value</td></tr></table><pre><code>let a = 1;</code></pre></main>';
  const page = extract({ url: 'https://public.org/doc', body: html, type: 'text/html' });
  assert.equal(page.title, 'Guide');
  assert.match(page.text, /\| Value/);
  assert.match(page.text, /```/);
  assert.match(page.text, /https:\/\/public.org\/news/);
  assert.doesNotMatch(page.text, /hidden text|javascript:|alert|Skip this/);
  assert.equal(extract({ url: page.url, body: '**OK**', type: 'text/markdown' }).text, '**OK**');
  assert.throws(() => extract({ url: page.url, body: '', type: 'application/pdf' }), /Unsupported/);
});

test('mixed batches preserve order and cap each page', async () => {
  const read = async (url: string) => ({ url, title: 'Page', text: 'ABCDEFG', links: [] });
  const result = await fetchPages(
    { urls: ['https://one.org', 'http://127.0.0.1', 'https://two.org'], maxCharacters: 3 },
    read,
    AbortSignal.timeout(1000)
  );
  assert.match(result.text, /one.org.*ABC.*Error.*two.org.*ABC/s);
  assert.doesNotMatch(result.text, /ABCD/);
  assert.equal(result.isError, false);
  assert.equal(
    (await fetchPages({ urls: ['file:///bad'] }, read, new AbortController().signal)).isError,
    true
  );
});

test('page limits count Unicode code points and keep the result valid for Zero', async (t) => {
  const result = await fetchPages(
    { urls: ['https://one.org'], maxCharacters: 2 },
    async (url) => ({ url, title: 'Page', text: 'a😀b', links: [] }),
    t.signal
  );
  assert.equal(result.text.isWellFormed(), true);
  assert.match(result.text, /a😀$/);
});

test('redirects must also obey the per-call search policy', async (t) => {
  const request = t.mock.method(globalThis, 'fetch', async () =>
    Response.redirect('https://different.test/')
  );
  await assert.rejects(
    readPublic('https://8.8.8.8/', t.signal, 1000, (url) => url.hostname === '8.8.8.8'),
    /outside/
  );
  assert.equal(request.mock.callCount(), 1);
});

test('five distinct redirects can reach the document but a sixth is rejected', async (t) => {
  let redirects = 5;
  const request = t.mock.method(globalThis, 'fetch', async (url: URL) => {
    const hop = Number(url.searchParams.get('hop'));
    if (hop === redirects) return new Response('Arrived');
    return Response.redirect('https://8.8.8.8/?hop=' + (hop + 1));
  });
  assert.equal((await readPublic('https://8.8.8.8/', t.signal)).body, 'Arrived');
  assert.equal(request.mock.callCount(), 6);
  request.mock.resetCalls();
  redirects++;
  await assert.rejects(readPublic('https://8.8.8.8/', t.signal), /Redirect limit/);
  assert.equal(request.mock.callCount(), 6);
});

test('stop a redirect loop before repeating a request, even with a new fragment', async (t) => {
  const seen: string[] = [];
  t.mock.method(globalThis, 'fetch', async (url: URL) => {
    seen.push(url.href);
    const location = url.pathname === '/start' ? '/next' : '/path/../start#again';
    return new Response(null, { status: 302, headers: { location } });
  });
  await assert.rejects(readPublic('https://docs.test/start#top', t.signal), /Redirect loop/);
  assert.deepEqual(seen, ['https://docs.test/start', 'https://docs.test/next']);
});

test('HTTP error responses never become article text', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => new Response('private response body', { status: 401 }));
  await assert.rejects(readPublic('https://8.8.8.8/', t.signal), /HTTP 401/);
});

test('a failed batch stops dispatching queued work', async () => {
  const ready = Promise.withResolvers<void>();
  const started: number[] = [];
  await assert.rejects(
    mapLimit([1, 2, 3, 4], async (item) => {
      started.push(item);
      if (item === 1) throw new Error('stop');
      await ready.promise;
    }),
    /stop/
  );
  ready.resolve();
  await new Promise((resolve) => setImmediate(resolve));
  assert.deepEqual(started, [1, 2, 3]);
});

test('headerless tables keep content without passing raw HTML through', () => {
  const page = extract({
    url: 'https://public.org/',
    type: 'text/html',
    body: '<table><tr><td onclick="alert(1)">A</td><td>B</td></tr><tr><td>C</td><td>D</td></tr></table>'
  });
  assert.match(page.text, /A.*B.*C.*D/s);
  assert.doesNotMatch(page.text, /onclick|<table|<td/);
});

test('malformed provider responses do not leak body fragments', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => new Response('sensitive backend response'));
  await assert.rejects(backend(new URL('http://provider.test'), t.signal), /Invalid JSON response$/);
});

test('a late successful page read cannot turn a cancelled fetch into a result', async () => {
  const stop = new AbortController();
  const result = fetchPages(
    { urls: ['https://docs.test/'] },
    async (url) => {
      stop.abort();
      return { title: 'Late', url, text: 'not requested anymore', links: [] };
    },
    stop.signal
  );
  await assert.rejects(result, /abort/i);
});

test('backend dispatch and body decoding honor cancellation even with a late response', async (t) => {
  const url = new URL('https://search.test/');
  const stop = new AbortController();
  const request = t.mock.method(globalThis, 'fetch', async () => {
    stop.abort();
    return Response.json({ results: [] });
  });
  await assert.rejects(backend(url, AbortSignal.abort()), /abort/i);
  assert.equal(request.mock.callCount(), 0);
  await assert.rejects(backend(url, stop.signal), /abort/i);
  assert.equal(request.mock.callCount(), 1);
});

test('a page that arrives after cancellation is discarded before reading its body', async (t) => {
  const stop = new AbortController();
  const cancel = t.mock.fn();
  t.mock.method(globalThis, 'fetch', async () => {
    const body = new ReadableStream({
      start(controller) {
        controller.enqueue(new TextEncoder().encode('page'));
      },
      pull(controller) {
        controller.close();
      },
      cancel
    });
    stop.abort();
    return new Response(body, { headers: { 'content-type': 'text/plain' } });
  });
  await assert.rejects(readPublic('https://docs.test/', stop.signal), /abort/i);
  assert.equal(cancel.mock.callCount(), 1);
});

test('backend JSON rejects malformed UTF-8 before parsing and accepts a leading UTF-8 BOM', async (t) => {
  const url = new URL('http://provider.test/');
  let bytes = Buffer.concat([Buffer.from('{"text":"private'), Buffer.of(0xff), Buffer.from('"}')]);
  t.mock.method(globalThis, 'fetch', async () => new Response(new Uint8Array(bytes)));
  await assert.rejects(backend(url, t.signal), (error: Error) => {
    assert.match(error.message, /UTF-8/);
    assert.doesNotMatch(error.message, /private/);
    return true;
  });
  bytes = Buffer.from('\ufeff{"text":"Café 😀 �"}');
  assert.deepEqual(await backend(url, t.signal), { text: 'Café 😀 �' });
});

test('the URL limit applies to the actual request after encoding and removing the fragment', () => {
  const base = 'https://docs.test/';
  const fits = base + 'a'.repeat(4096 - base.length);
  assert.equal(publicUrl(fits + '#local').href, fits);
  assert.equal(publicUrl(base + 'guide#' + 'x'.repeat(4096)).href, base + 'guide');
  for (const raw of [fits + 'a', base + '旅'.repeat(460), base + '?q=' + '😀'.repeat(350)]) {
    assert.throws(() => publicUrl(raw), /4096/);
  }
  const normalized = publicUrl(base + '旅'.repeat(450)).href;
  assert.equal(publicUrl(normalized).href, normalized);
});
