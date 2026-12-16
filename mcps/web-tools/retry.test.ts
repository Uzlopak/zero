import test from 'node:test';
import assert from 'node:assert/strict';
import { setImmediate } from 'node:timers/promises';
import { backend } from './backend.ts';
import { readPublic } from './network.ts';

const url = new URL('https://docs.test/guide');

test('permanent errors and unsuitable retry hints stop immediately', async (t) => {
  for (const [status, hint] of [
    [403, '1'],
    [503, '3'],
    [429, 'private header']
  ] as const) {
    const request = t.mock.method(
      globalThis,
      'fetch',
      async () => new Response('private body', { status, headers: { 'retry-after': hint } })
    );
    await assert.rejects(backend(url, t.signal, 'SearXNG'), (error: Error) => {
      assert.match(error.message, new RegExp('HTTP ' + status));
      assert.doesNotMatch(error.message, /private/);
      return true;
    });
    assert.equal(request.mock.callCount(), 1);
    request.mock.restore();
  }
});

test('search retries transient errors twice, discarding failed bodies before backoff', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const cancel = t.mock.fn();
  let calls = 0;
  t.mock.method(globalThis, 'fetch', async () => {
    if (++calls === 3) return Response.json({ results: [] });
    return new Response(new ReadableStream({ cancel }), { status: 503 });
  });
  const result = backend(url, t.signal, 'SearXNG').catch((error) => error);
  for (const ms of [200, 400]) {
    await setImmediate();
    assert.equal(cancel.mock.callCount(), calls);
    const before = calls;
    t.mock.timers.tick(ms - 1);
    await setImmediate();
    assert.equal(calls, before);
    t.mock.timers.tick(1);
  }
  assert.deepEqual(await result, { results: [] });
  assert.equal(calls, 3);
});

test('retry delays honor short Retry-After hints and share the original cancellation signal', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout', 'Date'], now: 100000 });
  const cancel = new AbortController();
  const request = t.mock.method(
    globalThis,
    'fetch',
    async () =>
      new Response(null, {
        status: 429,
        headers: { 'retry-after': new Date(Date.now() + 1000).toUTCString() }
      })
  );
  const result = backend(url, cancel.signal, 'SearXNG').catch((error) => error);
  await setImmediate();
  t.mock.timers.tick(999);
  await setImmediate();
  assert.equal(request.mock.callCount(), 1);
  t.mock.timers.tick(1);
  await setImmediate();
  assert.equal(request.mock.callCount(), 2);
  const reason = new Error('Stopped');
  cancel.abort(reason);
  assert.equal(await result, reason);
  t.mock.timers.tick(2000);
  assert.equal(request.mock.callCount(), 2);
});

test('page reads retry a reset using the same checked dispatcher and deadline', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const attempts: (RequestInit & { dispatcher: unknown })[] = [];
  const request = t.mock.method(
    globalThis,
    'fetch',
    async (_url: URL, init: RequestInit & { dispatcher: unknown }) => {
      attempts.push(init);
      if (attempts.length === 1) throw new TypeError('fetch failed', { cause: { code: 'ECONNRESET' } });
      return new Response('Guide');
    }
  );
  const result = readPublic(url.href, t.signal).catch((error) => error);
  await setImmediate();
  t.mock.timers.tick(200);
  assert.equal((await result).body, 'Guide');
  assert.equal(request.mock.callCount(), 2);
  const [first, second] = attempts;
  assert(first.dispatcher);
  assert.equal(second.dispatcher, first.dispatcher);
  assert.equal(second.signal, first.signal);
});

test('persistent failures stop after three attempts and never replay a model request', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const request = t.mock.method(globalThis, 'fetch', async () => new Response('private', { status: 502 }));
  const result = assert.rejects(backend(url, t.signal, 'SearXNG'), /SearXNG returned HTTP 502\.$/);
  await setImmediate();
  t.mock.timers.tick(200);
  await setImmediate();
  t.mock.timers.tick(400);
  await result;
  assert.equal(request.mock.callCount(), 3);
  await assert.rejects(
    backend(url, t.signal, 'Model', { method: 'POST', body: '{}' }),
    /Model returned HTTP 502/
  );
  assert.equal(request.mock.callCount(), 4);
});
