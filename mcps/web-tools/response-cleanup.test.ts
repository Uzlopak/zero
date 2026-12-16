import test from 'node:test';
import assert from 'node:assert/strict';
import { readPublic, boundedText } from './network.ts';
import { backend } from './backend.ts';

const url = 'https://docs.test/guide';

test('a failed response body cannot replace the HTTP status, content type or redirect', async (t) => {
  let init: ResponseInit = { status: 404 };
  const fetch = t.mock.method(globalThis, 'fetch', async (request: URL) => {
    if (request.pathname === '/final') return new Response('Arrived');
    const stream = new ReadableStream({
      start(controller) {
        controller.error(new Error('socket terminated'));
      }
    });
    return new Response(stream, init);
  });
  await assert.rejects(readPublic(url, t.signal), /HTTP 404/);
  init = { headers: { 'content-type': 'application/pdf' } };
  await assert.rejects(readPublic(url, t.signal), /Unsupported content type: application\/pdf/);
  init = { status: 302, headers: { location: '/final' } };
  assert.equal((await readPublic(url, t.signal)).body, 'Arrived');
  assert.equal(fetch.mock.callCount(), 4);
});

test('backend diagnostics do not wait for a discarded stream to finish cancelling', async (t) => {
  const cleanup = Promise.withResolvers<void>();
  const cancel = t.mock.fn(() => cleanup.promise);
  t.mock.method(
    globalThis,
    'fetch',
    async () =>
      new Response(new ReadableStream({ cancel }), {
        status: 429,
        headers: { 'retry-after': '5' }
      })
  );
  const outcome = backend(new URL(url), t.signal, 'Model').catch((error: Error) => error.message);
  try {
    const message = await Promise.race([outcome, new Promise((resolve) => setImmediate(resolve, 'pending'))]);
    assert.equal(cancel.mock.callCount(), 1);
    assert.equal(message, 'Model returned HTTP 429. Retry after 5 seconds.');
  } finally {
    cleanup.resolve();
    await outcome;
  }
});

test('a byte limit releases the reader even if the source cannot finish cancelling', async () => {
  const cleanup = Promise.withResolvers<void>();
  const stream = new ReadableStream({
    start(controller) {
      controller.enqueue(Uint8Array.of(1, 2));
    },
    cancel() {
      return cleanup.promise;
    }
  });
  const result = boundedText(new Response(stream), 1).catch((error: Error) => error.message);
  try {
    const message = await Promise.race([result, new Promise((resolve) => setImmediate(resolve, 'pending'))]);
    assert.equal(message, 'Response exceeds byte limit of 1');
    assert.equal(stream.locked, false);
  } finally {
    cleanup.resolve();
    await result;
  }
});

test('a partial response is never presented as a complete page or provider result', async (t) => {
  const request = t.mock.method(globalThis, 'fetch', async () => {
    const body = '{"results":[]}';
    return new Response(body, {
      status: 206,
      headers: { 'content-type': 'text/plain', 'content-range': 'bytes 10-23/40' }
    });
  });
  await assert.rejects(readPublic(url, t.signal), /HTTP 206.*partial/i);
  for (const provider of ['SearXNG', 'Model'] as const) {
    await assert.rejects(
      backend(new URL(url), t.signal, provider),
      new RegExp(provider + '.*HTTP 206.*partial', 'i')
    );
  }
  assert.equal(request.mock.callCount(), 3);
});
