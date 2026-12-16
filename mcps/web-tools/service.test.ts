import test from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Jobs } from './jobs.ts';
import { mkdtempDisposableSync, readFileSync } from 'node:fs';
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { StdioClientTransport } from '@modelcontextprotocol/client/stdio';
import { listen, settings } from './service.ts';
import { selected } from './registry.ts';
import { outputValidator } from './synthesis.ts';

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
  assert.deepEqual(selected('agent_run,agent_tools,agent_run_status', 'agent_tools'), [
    'agent_run',
    'agent_run_status'
  ]);
  assert.throws(() => selected('agent_tools', 'agent_run'), /Disabled/);
  assert.deepEqual(selected('all', 'web_fetch'), ['web_fetch']);
  assert.deepEqual(selected(' all , all, web_fetch ', 'web_fetch'), ['web_fetch']);
  assert.throws(() => selected('all,web_search', 'web_fetch'), /Disabled/);
  assert.throws(() => selected('all,agent_tools', 'agent_run'), /Disabled/);
  assert.throws(() => selected('web_search', 'web_fetch'));
  assert.throws(() => selected('__proto__', 'all'));
});

test('stdio uses the operator allowlist independently of HTTP listener settings', async (t) => {
  const client = new Client({ name: 'stdio-config', version: '1' });
  t.after(() => client.close());
  await client.connect(
    new StdioClientTransport({
      command: process.execPath,
      args: ['main.ts', '--stdio', '--tools=all'],
      env: {
        WEB_TOOLS_ENABLED: ' web_fetch, agent_tools, web_fetch ',
        WEB_TOOLS_PORT: 'disabled',
        WEB_TOOLS_ORIGIN: 'invalid',
        WEB_TOOLS_TOKEN: 'invalid token'
      }
    })
  );
  assert.deepEqual(
    (await client.listTools()).tools.map((tool) => tool.name),
    ['web_fetch', 'agent_run', 'agent_run_status']
  );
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
      const origin = 'http://localhost:8080';
      const challenge = await fetch(url, { method: 'POST', headers: { origin } });
      assert.equal(challenge.status, 401);
      assert.equal(challenge.headers.get('www-authenticate'), 'Bearer');
      assert.equal(challenge.headers.get('access-control-allow-origin'), origin);
      for (const [authorization, status] of [
        ['Bearer wrong', 401],
        ['Bearer secret', 415]
      ] as const) {
        const response = await fetch(url, {
          method: 'POST',
          headers: {
            origin,
            authorization,
            'content-type': 'text/plain',
            accept: 'application/json, text/event-stream'
          },
          body: 'not json'
        });
        assert.equal(response.status, status);
        assert.equal(response.headers.get('access-control-allow-origin'), origin);
        assert.equal(response.headers.get('mcp-session-id'), null);
        assert.doesNotMatch(await response.text(), /wrong|secret|not json/);
      }
      const malformed = await fetch(url, {
        method: 'POST',
        headers: {
          origin,
          authorization: 'Bearer secret',
          'content-type': 'application/json',
          accept: 'application/json, text/event-stream'
        },
        body: '{'
      });
      assert.equal(malformed.status, 400);
      assert.equal(malformed.headers.get('access-control-allow-origin'), origin);
      assert.equal(
        (await fetch(url, { method: 'OPTIONS', headers: { origin: 'https://other.org' } })).status,
        403
      );
      const preflight = await fetch(url, { method: 'OPTIONS', headers: { origin: 'http://localhost:8080' } });
      assert.equal(preflight.status, 204);
      assert.match(preflight.headers.get('access-control-expose-headers') ?? '', /mcp-session-id/i);
      for (const [selection, expected] of [
        ['agent_tools', 200],
        ['invalid', 400]
      ] as const) {
        const response = await fetch(new URL('?tools=' + selection, url), {
          method: 'POST',
          headers: {
            origin,
            authorization: 'Bearer secret',
            'content-type': 'application/json',
            accept: 'application/json, text/event-stream'
          },
          body: JSON.stringify({ jsonrpc: '2.0', id: 2, method: 'tools/list' })
        });
        assert.equal(response.status, expected);
        assert.equal(response.headers.get('access-control-allow-origin'), origin);
        assert.equal(response.headers.get('mcp-session-id'), null);
        await response.body?.cancel();
      }
      assert.equal(preflight.headers.get('access-control-allow-origin'), 'http://localhost:8080');
      await client.connect(
        new StreamableHTTPClientTransport(url, {
          requestInit: { headers: { Authorization: 'Bearer secret' } }
        })
      );
    }
    const { tools } = await client.listTools();
    assert.equal(tools.length, 13);
    const prompts = (await client.listPrompts()).prompts;
    assert.deepEqual(prompts.map((p) => p.name).sort(), ['agent_research_help', 'web_search_help']);
    assert.equal(prompts.find((p) => p.name === 'agent_research_help')?.arguments?.[0]?.name, 'task');
    const help = await client.getPrompt({ name: 'web_search_help' });
    assert.match(JSON.stringify(help.messages), /search the web/i);
    const list = (await client.listResources()).resources;
    assert.deepEqual(list.map((r) => r.name).sort(), [
      'agent_research_guide',
      'agent_schema_templates',
      'tools_list'
    ]);
    const guide = (await client.readResource({ uri: 'zero://agent/skill' })).contents[0];
    assert.equal(guide.mimeType, 'text/markdown');
    assert('text' in guide);
    assert.match(guide.text, /agent_run_status/);
    const generic = await client.getPrompt({ name: 'agent_research_help' });
    assert.match(JSON.stringify(generic.messages[0]), /research objective/);
    const prompt = await client.getPrompt({
      name: 'agent_research_help',
      arguments: { task: 'Compare languages' }
    });
    assert.match(JSON.stringify(prompt.messages[0]), /Compare languages/);
    assert.deepEqual(prompt.messages[1].content, { type: 'resource', resource: guide });
    const templates = (await client.readResource({ uri: 'zero://agent/schema-templates' })).contents[0];
    assert.equal(templates.mimeType, 'application/json');
    assert('text' in templates);
    const schemas = Object.values(JSON.parse(templates.text) as Record<string, Record<string, unknown>>);
    assert(schemas.length >= 2);
    for (const schema of schemas) assert(outputValidator(schema));
    for (const tool of tools) {
      const expected = JSON.parse(
        readFileSync(new URL('./schemas/' + tool.name + '.schema.json', import.meta.url), 'utf8')
      );
      assert.deepEqual(tool.inputSchema, expected);
      const createsJob = ['agent_run', 'deep_researcher_start'].includes(tool.name);
      const localLookup = ['agent_run_status', 'deep_researcher_check'].includes(tool.name);
      assert.deepEqual(
        tool.annotations,
        {
          readOnlyHint: !createsJob,
          destructiveHint: false,
          idempotentHint: !createsJob && tool.name !== 'deep_search',
          openWorldHint: !localLookup
        },
        tool.name
      );
      if (tool.name === 'agent_run') {
        assert.match(tool.description ?? '', /resume.*runId/i);
        assert.match(tool.description ?? '', /interrupt.*continues/i);
      }
      // Check what an agent can discover even if a checked-in schema changes.
      const fields = Object.entries(tool.inputSchema.properties ?? {});
      assert(fields.length > 0, tool.name);
      for (const [name, field] of fields) {
        assert(
          field && typeof field === 'object' && 'type' in field && typeof field.type === 'string',
          tool.name + '.' + name
        );
      }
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
  assert.deepEqual(
    (await c.listPrompts()).prompts.map((p) => p.name),
    ['web_search_help']
  );
  const prompt = await c.getPrompt({ name: 'web_search_help' });
  assert.match(JSON.stringify(prompt.messages), /web_fetch/);
  assert.doesNotMatch(JSON.stringify(prompt.messages), /web_search|agent_run/);
  assert.deepEqual(
    (await c.listResources()).resources.map((r) => r.name),
    ['tools_list']
  );
  const catalog = (await c.readResource({ uri: 'zero://tools/list' })).contents[0];
  assert.equal(catalog.mimeType, 'application/json');
  assert('text' in catalog);
  const entries = JSON.parse(catalog.text) as { id: string; enabled: boolean }[];
  assert.deepEqual(
    entries.filter((e) => e.enabled).map((e) => e.id),
    ['web_fetch']
  );
  assert(entries.some((e) => e.id === 'agent_run' && !e.enabled));
  await assert.rejects(c.getPrompt({ name: 'agent_research_help' }));
  await assert.rejects(c.readResource({ uri: 'zero://agent/skill' }));
});

test('a failed HTTP bind releases the research database for a retry', async (t) => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const config = settings({});
  const server = listen({ ...config, port: 0 });
  t.after(() => server.close());
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  const db = join(dir.path, 'jobs.sqlite');
  const second = listen({ ...config, port: address.port, db });
  const [error] = await once(second, 'error');
  assert.equal(error.code, 'EADDRINUSE');
  new Jobs(db).close();
});

test('reject a non-finite value in a free-form input row before it can become JSON null', async (t) => {
  const server = listen({ ...settings({}), port: 0 });
  t.after(() => server.close());
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  const response = await fetch('http://127.0.0.1:' + address.port + '/mcp?tools=agent_tools', {
    method: 'POST',
    headers: { 'content-type': 'application/json', accept: 'application/json, text/event-stream' },
    body: '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"test","input":{"data":[{"score":1e400}]}}}}'
  });
  const result = await response.text();
  assert.match(result, /"isError":true/);
  assert.match(result, /finite/);
  assert.doesNotMatch(result, /MODEL_URL/);
});

test('standalone crawling discovery does not direct the agent to a disabled web_fetch tool', async (t) => {
  const server = listen({ ...settings({ WEB_TOOLS_ENABLED: 'crawling' }), port: 0 });
  t.after(() => server.close());
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  const client = new Client({ name: 'fixture', version: '1' });
  t.after(() => client.close());
  const url = new URL('http://127.0.0.1:' + address.port + '/mcp?tools=crawling');
  await client.connect(new StreamableHTTPClientTransport(url));
  const { tools } = await client.listTools();
  assert.deepEqual(
    tools.map((tool) => tool.name),
    ['crawling']
  );
  assert.doesNotMatch(tools[0].description ?? '', /web_fetch/);
  assert.match(tools[0].description ?? '', /Markdown/);
});
