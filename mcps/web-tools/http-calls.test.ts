import test from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { listen, settings } from './service.ts';
import { HttpCalls, withSessionIds } from './http-calls.ts';

test('session detection passes non-JSON requests to the SDK without reading or parsing them', async (t) => {
  const handler = withSessionIds({
    async fetch(request, options) {
      assert.equal(options?.parsedBody, undefined);
      assert.equal(request.bodyUsed, false);
      return new Response(null, { status: 415 });
    }
  });
  for (const body of ['not json', '{"method":"initialize"}']) {
    const request = new Request('http://localhost/mcp', { method: 'POST', body });
    const clone = t.mock.method(request, 'clone');
    const response = await handler.fetch(request);
    assert.equal(response.status, 415);
    assert.equal(clone.mock.callCount(), 0);
    assert.equal(response.headers.get('mcp-session-id'), null);
  }
});

for (const batch of [false, true]) {
  test(
    (batch ? 'batched' : 'ordinary') + ' initialization enables cancellation on a separate HTTP request',
    { timeout: 5000 },
    async (t) => {
      const started = Promise.withResolvers<AbortSignal>();
      const release = Promise.withResolvers<void>();
      const server = listen({ ...settings({}), port: 0 }, async (url, signal) => {
        started.resolve(signal);
        await release.promise;
        return { url, title: 'Guide', text: 'Late result', links: [] };
      });
      t.after(() => {
        release.resolve();
        server.closeAllConnections();
        server.close();
      });
      await once(server, 'listening');
      const address = server.address();
      assert(address && typeof address !== 'string');
      const endpoint = 'http://127.0.0.1:' + address.port + '/mcp';
      const post = (body: unknown, session?: string) =>
        fetch(endpoint, {
          method: 'POST',
          headers: {
            'content-type': 'application/json',
            accept: 'application/json, text/event-stream',
            ...(session && { 'mcp-session-id': session })
          },
          body: JSON.stringify(body)
        });
      const init = {
        jsonrpc: '2.0',
        method: 'initialize',
        id: 1,
        params: {
          protocolVersion: '2025-03-26',
          capabilities: {},
          clientInfo: { name: 'fixture', version: '1' }
        }
      };
      const sent = (message: unknown) => post(batch ? [message] : message);
      const notification = await sent({ ...init, id: undefined });
      await notification.body?.cancel();
      assert.equal(notification.headers.get('mcp-session-id'), null, 'session issued for a notification');
      const response = await sent(init);
      const body = await response.text();
      assert.equal(response.status, 200, body);
      assert.match(body, /"serverInfo"/);
      const session = response.headers.get('mcp-session-id');
      assert(session, 'accepted initialization without a session ID');
      const pending = post(
        {
          jsonrpc: '2.0',
          id: 0,
          method: 'tools/call',
          params: { name: 'web_fetch', arguments: { urls: ['https://docs.test/'] } }
        },
        session
      ).then((r) => r.text());
      const reading = await started.promise;
      const cancel = (requestId: string | number) =>
        post({ jsonrpc: '2.0', method: 'notifications/cancelled', params: { requestId } }, session);
      try {
        assert.equal((await cancel('0')).status, 202);
        assert.equal(reading.aborted, false);
        assert.equal((await cancel(0)).status, 202);
        await t.waitFor(() => assert(reading.aborted), { timeout: 1000 });
      } finally {
        release.resolve();
      }
      const result = await pending;
      assert.match(result, /"isError":true/);
      assert.doesNotMatch(result, /Late result/);
    }
  );
}

test('two HTTP clients can cancel the same request ID independently', { timeout: 8000 }, async (t) => {
  const started = Promise.withResolvers<void>();
  const release = Promise.withResolvers<void>();
  const calls = new Map<string, AbortSignal>();
  const server = listen({ ...settings({}), port: 0 }, async (url, signal) => {
    calls.set(url, signal);
    if (calls.size === 2) started.resolve();
    await release.promise;
    signal.throwIfAborted();
    return { url, title: 'Guide', text: 'Still available', links: [] };
  });
  t.after(() => {
    release.resolve();
    server.closeAllConnections();
    server.close();
  });
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  const endpoint = new URL('http://127.0.0.1:' + address.port + '/mcp');
  async function connect() {
    const client = new Client({ name: 'same-name', version: '1' });
    t.after(() => client.close());
    const transport = new StreamableHTTPClientTransport(endpoint);
    await client.connect(transport);
    await client.listTools();
    return { client, transport };
  }
  const first = await connect();
  const second = await connect();
  assert(first.transport.sessionId);
  assert(second.transport.sessionId);
  assert.notEqual(first.transport.sessionId, second.transport.sessionId);
  const read = (url: string) => ({ name: 'web_fetch', arguments: { urls: [url] } });
  const stop = new AbortController();
  const a = 'https://docs.test/a';
  const b = 'https://docs.test/b';
  const cancelled = assert.rejects(first.client.callTool(read(a), { signal: stop.signal }));
  const other = second.client.callTool(read(b));
  await started.promise;
  stop.abort();
  await cancelled;
  await t.waitFor(() => assert(calls.get(a)?.aborted));
  assert.equal(calls.get(b)?.aborted, false);
  release.resolve();
  assert.match(JSON.stringify((await other).content), /Still available/);
});

test('cancellation scopes distinguish owners and release IDs when a handler exits', () => {
  const calls = new HttpCalls();
  const url = 'http://localhost/mcp';
  assert.equal(calls.scope(new Request(url), 'one'), undefined);
  const request = new Request(url, { headers: { 'mcp-session-id': 'session' } });
  const a = calls.scope(request, 'one')!;
  const b = calls.scope(request, 'two')!;
  using other = b.begin(0);
  {
    using first = a.begin(0);
    using stringId = a.begin('0');
    assert.throws(() => a.begin(0), /Duplicate/);
    a.cancel(0);
    assert(first.signal.aborted);
    assert(!stringId.signal.aborted);
    assert(!other.signal.aborted);
  }
  a.cancel(0);
  using next = a.begin(0);
  assert(!next.signal.aborted);
});

test('closing a sessionless HTTP call still aborts the page read', { timeout: 5000 }, async (t) => {
  const started = Promise.withResolvers<AbortSignal>();
  const server = listen({ ...settings({}), port: 0 }, async (_, signal) => {
    started.resolve(signal);
    await once(signal, 'abort');
    throw signal.reason;
  });
  t.after(() => {
    server.closeAllConnections();
    server.close();
  });
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  const stop = new AbortController();
  const response = fetch('http://127.0.0.1:' + address.port + '/mcp', {
    method: 'POST',
    signal: stop.signal,
    headers: { 'content-type': 'application/json', accept: 'application/json, text/event-stream' },
    body: JSON.stringify({
      jsonrpc: '2.0',
      id: 1,
      method: 'tools/call',
      params: { name: 'web_fetch', arguments: { urls: ['https://docs.test/'] } }
    })
  });
  const result = assert.rejects(
    response.then((r) => r.text()),
    /abort/i
  );
  const reading = await started.promise;
  stop.abort();
  await result;
  await t.waitFor(() => assert(reading.aborted));
});
