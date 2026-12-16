import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';
import { complete } from './synthesis.ts';

const url = 'https://provider.test/api?key=private';
const model = { name: 'fixture', url, key: 'private' };
const search = new Search(url, async () => assert.fail('unexpected read'));

test('a provider error in a successful HTTP response cannot masquerade as an empty or usable search', async (t) => {
  let response: unknown;
  const provider = t.mock.method(globalThis, 'fetch', async () => Response.json(response));
  const reads = t.mock.fn(async (url: string) => ({ url, text: 'Article', title: 'Guide', links: [] }));
  const reader = new Search(url, reads);
  const find = () => reader.cards('web_search_advanced', { query: 'guide' }, t.signal);
  for (const results of [[], [{ url: 'https://docs.test/' }]]) {
    response = { error: 'private configuration details', results };
    await assert.rejects(find(), (error: Error) => {
      assert.match(error.message, /SearXNG.*error/i);
      assert.doesNotMatch(error.message, /private|configuration details/);
      return true;
    });
  }
  assert.equal(reads.mock.callCount(), 0);
  assert.equal(provider.mock.callCount(), 2);
  response = { error: null, results: [] };
  assert.equal(await find(), 'No search results found.');
});

test('conflicting completion fields cannot hide truncation, refusal or another answer', async (t) => {
  const content = JSON.stringify('{"text":"usable-looking answer"}');
  const message = '{"role":"assistant","content":' + content + '}';
  let body = '';
  t.mock.method(globalThis, 'fetch', async () => new Response(body));
  for (const choice of [
    '{"finish_reason":"length","finish_reason":"stop","message":' + message + '}',
    '{"message":{"refusal":"private","refus\\u0061l":null,"content":' + content + '}}',
    '{"message":{"content":"private","content":' + content + '}}'
  ]) {
    body = '{"choices":[' + choice + ']}';
    await assert.rejects(complete(model, 'report', {}, t.signal), (error: Error) => {
      assert.match(error.message, /duplicate|invalid JSON/i);
      assert.doesNotMatch(error.message, /private|usable-looking/);
      return true;
    });
  }
  // Provider accounting is not part of the model's structured answer.
  body = '{"usage":{"cost":0.100000000000000001},"choices":[{"message":' + message + '}]}';
  assert.deepEqual(await complete(model, 'report', {}, t.signal), { text: 'usable-looking answer' });
});

test('model replies must be assistant answers without provider errors or pending tools', async (t) => {
  const content = '{"text":"usable-looking answer"}';
  let response: unknown;
  t.mock.method(globalThis, 'fetch', async () => Response.json(response));
  for (const message of [
    { role: 'user', content },
    { role: 'tool', content },
    { role: 'assistant', content, tool_calls: { name: 'private' } }
  ]) {
    response = { choices: [{ message }] };
    await assert.rejects(complete(model, 'report', {}, t.signal), /incomplete/);
  }
  const choices = [{ message: { role: 'assistant', content, tool_calls: [] } }];
  response = { error: { message: 'private billing details' }, choices };
  await assert.rejects(complete(model, 'report', {}, t.signal), (error: Error) => {
    assert.match(error.message, /Model.*error/);
    assert.doesNotMatch(error.message, /private/);
    return true;
  });
  response = { error: null, choices };
  assert.deepEqual(await complete(model, 'report', {}, t.signal), { text: 'usable-looking answer' });
});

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
