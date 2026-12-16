import test from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { readFileSync } from 'node:fs';
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { StdioClientTransport } from '@modelcontextprotocol/client/stdio';
import { listen, settings } from './service.ts';
import { selected } from './registry.ts';

test('page user agents must be a single printable header value', () => {
  for (const value of ['Bad\r\nX-Extra: value', 'a\0b', 'x'.repeat(1025)])
    assert.throws(() => settings({ WEB_TOOLS_USER_AGENT: value }), /WEB_TOOLS_USER_AGENT/);
  assert.equal(settings({ WEB_TOOLS_USER_AGENT: '   ' }).userAgent, undefined);
});

test('page reads use the per-request user agent or server default across redirects', async (t) => {
  const server = listen({ ...settings({ WEB_TOOLS_USER_AGENT: ' Reader/1 ' }), port: 0 });
  t.after(() => {
    server.closeAllConnections();
    server.close();
  });
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  const url = new URL('http://127.0.0.1:' + address.port + '/mcp');
  const agents: (string | null)[] = [];
  const localFetch = globalThis.fetch;
  t.mock.method(globalThis, 'fetch', async (input: URL | Request | string, init?: RequestInit) => {
    if (input instanceof URL && input.hostname === 'guide.test') {
      const headers = new Headers(init?.headers);
      agents.push(headers.get('user-agent'));
      assert.equal(headers.has('authorization'), false);
      assert.equal(headers.has('x-zero-user-agent'), false);
      return input.pathname === '/' ? Response.redirect('https://guide.test/next') : new Response('OK');
    }
    return localFetch(input, init);
  });
  for (const agent of ['Browser/2 (test)', '']) {
    const client = new Client({ name: 'fixture', version: '1' });
    t.after(() => client.close());
    const headers: Record<string, string> = { Authorization: 'Bearer private', 'User-Agent': 'MCP/1' };
    if (agent) headers['X-Zero-User-Agent'] = agent;
    await client.connect(new StreamableHTTPClientTransport(url, { requestInit: { headers } }));
    const result = await client.callTool({ name: 'web_fetch', arguments: { urls: ['https://guide.test'] } });
    assert.equal(result.isError, false);
  }
  assert.deepEqual(agents, ['Browser/2 (test)', 'Browser/2 (test)', 'Reader/1', 'Reader/1']);
  const invalid = await fetch(url, { headers: { 'X-Zero-User-Agent': 'x'.repeat(1025) } });
  assert.equal(invalid.status, 400);
});

test('selection is deterministic, closed and bounded by the operator', () => {
  assert.deepEqual(selected(undefined, 'all'), ['web_search', 'web_fetch']);
  assert.deepEqual(selected('web_fetch,web_search,web_fetch', 'all'), ['web_search', 'web_fetch']);
  assert.deepEqual(selected('agent_tools', 'all'), ['agent_run', 'agent_run_status']);
  assert.deepEqual(selected('all', 'web_fetch'), ['web_fetch']);
  assert.throws(() => selected('web_search', 'web_fetch'));
  assert.throws(() => selected('__proto__', 'all'));
});

for (const mode of ['http', 'stdio'])
  test(mode + ' discovery and rejected calls on all tools', async (t) => {
    const client = new Client({ name: 'check', version: '1' });
    t.after(() => client.close());
    if (mode === 'stdio') {
      await client.connect(
        new StdioClientTransport({
          command: process.execPath,
          args: ['main.ts', '--stdio', '--tools=all'],
          env: { WEB_TOOLS_DB: ':memory:' }
        })
      );
    } else {
      const server = listen({ ...settings({}), port: 0, token: 'secret', origin: 'http://localhost:8080' });
      t.after(() => {
        server.closeAllConnections();
        server.close();
      });
      await once(server, 'listening');
      const address = server.address();
      assert(address && typeof address !== 'string');
      const url = new URL('http://127.0.0.1:' + address.port + '/mcp?tools=all');
      assert.equal((await fetch(url, { method: 'POST' })).status, 401);
      assert.equal(
        (await fetch(url, { method: 'OPTIONS', headers: { origin: 'https://other.org' } })).status,
        403
      );
      const preflight = await fetch(url, { method: 'OPTIONS', headers: { origin: 'http://localhost:8080' } });
      assert.equal(preflight.status, 204);
      assert.equal(preflight.headers.get('access-control-allow-origin'), 'http://localhost:8080');
      await client.connect(
        new StreamableHTTPClientTransport(url, {
          requestInit: { headers: { Authorization: 'Bearer secret' } }
        })
      );
    }
    const { tools } = await client.listTools();
    assert.equal(tools.length, 13);
    for (const tool of tools) {
      const expected = JSON.parse(
        readFileSync(new URL('./schemas/' + tool.name + '.schema.json', import.meta.url), 'utf8')
      );
      assert.deepEqual(tool.inputSchema, expected);
      if (tool.name === 'agent_run' || tool.name === 'agent_run_status') {
        const output = new URL('./schemas/agent_run.output.schema.json', import.meta.url);
        assert.deepEqual(tool.outputSchema, JSON.parse(readFileSync(output, 'utf8')));
      }
      const result = await client.callTool({ name: tool.name, arguments: {} });
      assert.equal(result.isError, true, tool.name);
    }
    await assert.rejects(client.callTool({ name: 'missing', arguments: {} }), /not found/i);
    const bad = await client.callTool({ name: 'web_fetch', arguments: { urls: ['http://127.1'] } });
    assert.equal(bad.isError, true);
    const missing = await client.callTool({ name: 'web_search', arguments: { query: 'node' } });
    assert.match(JSON.stringify(missing.content), /SEARXNG/);
  });

test('the HTTP adapter enforces the selection and validates legacy discovery', async (t) => {
  const server = listen({ ...settings({ WEB_TOOLS_ENABLED: 'web_fetch' }), port: 0 });
  t.after(() => {
    server.closeAllConnections();
    server.close();
  });
  await once(server, 'listening');
  const addr = server.address();
  assert(addr && typeof addr !== 'string');
  const url = new URL('http://127.0.0.1:' + addr.port + '/mcp');
  assert.equal((await fetch(url + '?tools=agent_tools')).status, 400);
  const res = await fetch(url, {
    method: 'POST',
    headers: { 'content-type': 'application/json', accept: 'application/json, text/event-stream' },
    body: JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'tools/list' })
  });
  assert.equal(res.status, 200);
  assert.match(await res.text(), /"name":"web_fetch"/);
  const c = new Client({ name: 'fixture', version: '1' });
  t.after(() => c.close());
  await c.connect(new StreamableHTTPClientTransport(url));
  assert.deepEqual(
    (await c.listTools()).tools.map((x) => x.name),
    ['web_fetch']
  );
  await assert.rejects(c.callTool({ name: 'web_search', arguments: { query: 'denied' } }), /not found/i);
});
