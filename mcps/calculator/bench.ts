import { once } from 'node:events';
import assert from 'node:assert/strict';
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { calculate } from './calculate.ts';
import { listen, settings } from './service.ts';

function median(values: number[]) {
  return values.sort((a, b) => a - b)[Math.floor(values.length / 2)];
}

function arithmetic(expression: string, expected: string) {
  assert.equal(calculate(expression).result, expected);
  const sample = (n: number) => {
    let bytes = 0;
    const start = performance.now();
    for (let i = 0; i < n; i++) bytes += calculate(expression).result.length;
    const elapsed = performance.now() - start;
    assert.equal(bytes, n * expected.length);
    return (elapsed * 1000) / n;
  };
  const count = expected.length > 200 ? 12 : 5000;
  sample(count * 4);
  return median(Array.from({ length: 9 }, () => sample(count)));
}

async function roundtrip() {
  const server = listen({ ...settings({}), port: 0 });
  const client = new Client({ name: 'calculator-bench', version: '1' });
  try {
    await once(server, 'listening');
    const address = server.address();
    assert(address && typeof address !== 'string');
    const url = new URL('http://127.0.0.1:' + address.port + '/mcp');
    await client.connect(new StreamableHTTPClientTransport(url));
    const times: number[] = [];
    for (let i = 0; i < 260; i++) {
      const start = performance.now();
      const reply = await client.callTool({ name: 'calculate', arguments: { expression: '1/3+1/6' } });
      const us = (performance.now() - start) * 1000;
      assert.deepEqual(reply.structuredContent, { result: '0.5', fraction: '1/2' });
      if (i >= 60) times.push(us);
    }
    return median(times);
  } finally {
    await client.close();
    server.close();
    server.closeAllConnections();
  }
}

const cases = [
  ['1+2', '3'],
  ['1/3+1/6', '0.5'],
  ['10^900 + 1 - 10^900', '1'],
  ['round(250*(1+7.5%),2)', '268.75'],
  ['sqrt(4/9)', '2/3'],
  ['sqrt((10^400+1)^2)', String(10n ** 400n + 1n)]
];
const microseconds: Record<string, number> = {};
for (const [expression, expected] of cases)
  microseconds[expression] = Number(arithmetic(expression, expected).toFixed(3));
microseconds.http = Number((await roundtrip()).toFixed(2));
console.log(JSON.stringify({ microseconds }));
