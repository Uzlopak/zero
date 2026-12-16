import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';
import { complete } from './synthesis.ts';

const url = 'https://provider.test/api?key=private';
const model = { name: 'fixture', url, key: 'private' };
const search = new Search(url, async () => assert.fail('unexpected read'));

test('provider failures identify the backend and report safe retry hints without replaying calls', async (t) => {
  let retry = '30';
  let status = 429;
  const request = t.mock.method(
    globalThis,
    'fetch',
    async () =>
      new Response('private response body', {
        status,
        headers: { 'retry-after': retry }
      })
  );
  const find = () => search.find('web_search', { query: 'fixture' }, t.signal);
  const generate = () => complete(model, 'report', {}, t.signal);
  await assert.rejects(find(), /SearXNG.*HTTP 429.*30 seconds/);
  status = 503;
  retry = 'Sun, 06 Nov 1994 08:49:37 GMT';
  await assert.rejects(generate(), /Model.*HTTP 503.*06 Nov 1994/);
  retry = 'private header';
  await assert.rejects(generate(), (error: Error) => {
    assert.match(error.message, /Model.*HTTP 503/);
    assert.doesNotMatch(error.message, /private/);
    return true;
  });
  status = 401;
  retry = '10';
  await assert.rejects(find(), (error: Error) => {
    assert.match(error.message, /SearXNG.*HTTP 401/);
    assert.doesNotMatch(error.message, /private|retry/i);
    return true;
  });
  assert.equal(request.mock.callCount(), 4);
});

test('connection and streaming failures keep provider URLs and raw errors out of tool results', async (t) => {
  let connected = false;
  t.mock.method(globalThis, 'fetch', async () => {
    if (!connected) throw new TypeError('connection failed for ' + url);
    return new Response(
      new ReadableStream({
        start(controller) {
          controller.error(new Error('private data'));
        }
      })
    );
  });
  for (connected of [false, true]) {
    await assert.rejects(complete(model, 'report', {}, t.signal), (error: Error) => {
      assert.match(error.message, /Model/);
      assert.doesNotMatch(error.message, /private/);
      return true;
    });
  }
});
