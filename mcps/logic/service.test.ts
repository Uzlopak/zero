import test from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { fileURLToPath } from 'node:url';
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { StdioClientTransport } from '@modelcontextprotocol/client/stdio';
import { listen, settings } from './service.ts';

async function start(t: test.TestContext) {
  const server = listen({ ...settings({ LOGIC_TOKEN: 'test-token' }), port: 0 });
  t.after(() => {
    server.close();
    server.closeAllConnections();
  });
  await once(server, 'listening');
  const address = server.address();
  assert(address && typeof address !== 'string');
  return new URL('http://127.0.0.1:' + address.port + '/mcp');
}

test('loopback HTTP restricts origins, bearer token, path and request size', async (t) => {
  const url = await start(t);
  const origin = 'http://127.0.0.1:8080';
  const preflight = await fetch(url, {
    method: 'OPTIONS',
    headers: { origin, 'access-control-request-headers': 'authorization,content-type' }
  });
  assert.equal(preflight.status, 204);
  assert.equal(preflight.headers.get('access-control-allow-origin'), origin);
  assert.match(preflight.headers.get('access-control-allow-headers') ?? '', /authorization/i);
  assert.equal((await fetch(url, { headers: { origin: 'https://other.example' } })).status, 403);
  assert.equal((await fetch(new URL('/other', url))).status, 404);
  const denied = await fetch(url, { headers: { origin, authorization: 'Bearer invalid' } });
  assert.equal(denied.status, 401);
  assert.equal(denied.headers.get('access-control-allow-origin'), origin);
  assert.equal(denied.headers.get('www-authenticate'), 'Bearer');
  const large = await fetch(url, {
    method: 'POST',
    headers: { origin, authorization: 'Bearer test-token', 'content-type': 'application/json' },
    body: 'x'.repeat(70000)
  });
  assert.equal(large.status, 413);
});

test('rejects invalid HTTP configuration', () => {
  for (const port of ['65536', '0', '1.5', 'x']) assert.throws(() => settings({ LOGIC_PORT: port }));
  for (const origin of ['null', '*', 'file:///', 'https://zero.test/chat', 'ftp://test.org'])
    assert.throws(() => settings({ LOGIC_ORIGIN: origin }));
  assert.throws(() => settings({ LOGIC_TOKEN: 'two words' }));
});

for (const mode of ['http', 'stdio'])
  test(mode + ' exposes all tools, checks schemas and recovers from syntax errors', async (t) => {
    const client = new Client({ name: 'logic-test', version: '1' });
    const transport =
      mode === 'stdio'
        ? new StdioClientTransport({
            command: process.execPath,
            args: [fileURLToPath(new URL('./main.ts', import.meta.url)), '--stdio'],
            env: { LOGIC_PORT: 'invalid' }
          })
        : new StreamableHTTPClientTransport(await start(t), {
            requestInit: { headers: { authorization: 'Bearer test-token', origin: 'http://127.0.0.1:8080' } }
          });
    t.after(() => client.close());
    await client.connect(transport);
    const { tools } = await client.listTools();
    assert.deepEqual(tools.map((t) => t.name).sort(), ['check_logic', 'solve_schedule', 'solve_smtlib']);
    for (const tool of tools) {
      assert.equal(tool.annotations?.readOnlyHint, true);
      assert.equal(tool.annotations?.openWorldHint, false);
      assert.equal(tool.inputSchema.additionalProperties, false);
      assert.deepEqual(tool.outputSchema?.required, ['status', 'verdict']);
    }
    const call = async (name: string, args: Record<string, unknown>) => {
      const response = await client.callTool({ name, arguments: args });
      const data = response.structuredContent as Record<string, unknown> | undefined;
      if (!response.isError) {
        assert.ok(data);
        assert.deepEqual(response.content, [{ type: 'text', text: JSON.stringify(data) }]);
      }
      return { data, error: response.isError };
    };
    for (const args of [
      {},
      { smtlib: '' },
      { smtlib: '(assert true)', timeout_ms: 0 },
      { smtlib: '(assert true)', timeout_ms: 30001 },
      { smtlib: '(assert true)', extra: 'x' },
      { smtlib: 'x'.repeat(32769) }
    ])
      assert.ok((await call('solve_smtlib', args)).error);
    const bad = await call('solve_smtlib', { smtlib: '(assert unknown_name)' });
    assert.ok(bad.error);
    assert.equal(bad.data?.code, 'syntax');
    assert.ok(bad.data?.hint);
    const sat = await call('solve_smtlib', { smtlib: '(declare-const x Int)(assert (= x 7))(check-sat)' });
    assert.equal(sat.data?.status, 'sat');
    assert.match(String(sat.data?.model), /define-fun x.*7/s);
    const unsat = await call('solve_smtlib', { smtlib: '(assert (! false :named conflict))' });
    assert.deepEqual(unsat.data?.unsat_core, ['conflict']);
    assert.ok((await call('check_logic', { rules: ['p'], variables: { p: 'Invalid' } })).error);
    assert.ok((await call('check_logic', { rules: ['p'], tool: 'solve_smtlib' })).error);
    const proof = await call('check_logic', { rules: ['p -> q', 'p'], claim: 'q' });
    assert.equal(proof.data?.verdict, 'valid');
    const config = await call('check_logic', { variables: { n: 'Int' }, rules: ['n = 7'] });
    assert.deepEqual(config.data?.assignments, { n: '7' });
    const schedule = await call('solve_schedule', {
      slot_start: 0,
      slot_end: 2,
      tasks: [{ name: 'a', duration: 2 }]
    });
    assert.deepEqual(schedule.data?.schedule, [{ task: 'a', start: 0, end: 2 }]);
    for (const tasks of [[], [{ name: 'a', duration: 0 }], [{ name: 'a', duration: 1, ignored: true }]])
      assert.ok((await call('solve_schedule', { slot_start: 0, slot_end: 2, tasks })).error);
  });
