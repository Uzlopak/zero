import test from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { fileURLToPath } from 'node:url';
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { StdioClientTransport } from '@modelcontextprotocol/client/stdio';
import { listen, settings } from './service.ts';

async function start(t: test.TestContext) {
  const server = listen({ ...settings({ CALCULATOR_TOKEN: 'test-token' }), port: 0 });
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
  for (const port of ['65536', '0', '1.5', 'x']) assert.throws(() => settings({ CALCULATOR_PORT: port }));
  for (const origin of ['null', '*', 'file:///', 'https://zero.test/chat', 'ftp://test.org'])
    assert.throws(() => settings({ CALCULATOR_ORIGIN: origin }));
  assert.throws(() => settings({ CALCULATOR_TOKEN: 'two words' }));
});

for (const mode of ['http', 'stdio'])
  test(mode + ' exposes one read-only calculator and recovers after errors', async (t) => {
    const client = new Client({ name: 'calculator-test', version: '1' });
    const transport =
      mode === 'stdio'
        ? new StdioClientTransport({
            command: process.execPath,
            args: [fileURLToPath(new URL('./main.ts', import.meta.url)), '--stdio'],
            env: { CALCULATOR_PORT: 'invalid' }
          })
        : new StreamableHTTPClientTransport(await start(t), {
            requestInit: { headers: { authorization: 'Bearer test-token', origin: 'http://127.0.0.1:8080' } }
          });
    t.after(() => client.close());
    await client.connect(transport);
    const { tools } = await client.listTools();
    assert.deepEqual(
      tools.map((t) => t.name),
      ['calculate']
    );
    assert.deepEqual(tools[0].inputSchema.required, ['expression']);
    assert.equal(tools[0].inputSchema.additionalProperties, false);
    assert.equal(tools[0].annotations?.readOnlyHint, true);
    assert.equal(tools[0].annotations?.openWorldHint, false);
    assert.deepEqual(tools[0].outputSchema?.required, ['result']);
    const call = async (args: Record<string, unknown>) => {
      const response = await client.callTool({ name: 'calculate', arguments: args });
      return {
        ...response,
        structuredContent: response.structuredContent as Record<string, unknown> | undefined
      };
    };
    for (const args of [
      {},
      { expression: 42 },
      { expression: '1', angleUnit: 'degrees' },
      { expression: '1', other: 'x' },
      { expression: '1/0' },
      { expression: 'x=1' },
      { expression: 'process.exit()' },
      { expression: '2'.repeat(2049) }
    ]) {
      const rejected = await call(args);
      assert(rejected.isError);
      assert.ok(rejected.content.length);
    }
    const bad = await call({ expression: '10 / (3-3)' });
    assert.match(JSON.stringify(bad.content), /division by zero/i);
    assert.equal(bad.structuredContent?.code, 'division_by_zero');
    assert.ok(bad.structuredContent?.hint);
    const irrational = await call({ expression: 'sqrt(2)' });
    assert.equal(irrational.structuredContent?.code, 'irrational');
    assert.match(String(irrational.structuredContent?.hint), /approximate/);
    const approx = await call({ expression: 'sqrt(2)', operation: 'approximate', precision: 15 });
    assert.deepEqual(approx.structuredContent, { result: '1.4142135623731', precision: 15, exact: false });
    assert.match(JSON.stringify(approx.content), /≈/);
    const converted = await call({ expression: '2^16-1', operation: 'base', toBase: 16 });
    assert.deepEqual(converted.structuredContent, { result: 'FFFF', base: 16, exact: true });
    const unit = await call({ expression: '72', operation: 'convert', fromUnit: 'km/h', toUnit: 'm/s' });
    assert.equal(unit.structuredContent?.result, '20 m/s');
    const invalid = await call({ expression: '1', operation: 'convert', fromUnit: 'm', toUnit: 's' });
    assert.equal(invalid.structuredContent?.code, 'units');
    const solved = await call({ expression: 'x^2=9', operation: 'solve' });
    assert.deepEqual((solved.structuredContent?.solutions as string[]).sort(), ['-3', '3']);
    for (const options of [
      { precision: 101 },
      { operation: 'unknown' },
      { operation: 'approximate', precision: 0 },
      { operation: 'solve', variable: 'ab' },
      { operation: 'base', toBase: 37 }
    ]) {
      assert.ok((await call({ expression: '1', ...options })).isError);
    }
    for (const [expression, expected, fraction] of [
      ['9007199254740993+2', '9007199254740995', '9007199254740995'],
      ['0.1+0.2', '0.3', '3/10'],
      ['1/3 + 1/6', '0.5', '1/2'],
      ['1/3', '1/3', '1/3'],
      ['2^256', String(2n ** 256n), String(2n ** 256n)]
    ]) {
      const reply = await call({ expression });
      assert(!reply.isError);
      assert.deepEqual(reply.content, [{ type: 'text', text: expected }]);
      assert.deepEqual(reply.structuredContent, { result: expected, fraction });
    }
  });
