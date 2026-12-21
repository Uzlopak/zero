import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { dirname, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const requireFromWebTools = createRequire(resolve(root, 'web-tools/package.json'));
const load = name => import(pathToFileURL(requireFromWebTools.resolve(name)).href);
const { Client } = await load('@modelcontextprotocol/client');
const { StdioClientTransport } = await load('@modelcontextprotocol/client/stdio');
const client = new Client({ name: 'calculator-sdk-test', version: '1' });
const transport = new StdioClientTransport({
  command: resolve(process.env.CALCULATOR_BINARY ?? resolve(root, 'calculator/target/debug/zero-calculator')),
  env: { CALCULATOR_PORT: 'invalid' }
});

try {
  await client.connect(transport);
  const { tools } = await client.listTools();
  assert.deepEqual(tools.map(tool => tool.name), ['calculate']);
  const call = args => client.callTool({ name: 'calculate', arguments: args });
  assert.deepEqual((await call({ expression: '0.1+0.2' })).structuredContent, { result: '0.3', fraction: '3/10' });
  assert.deepEqual((await call({ expression: 'FF', operation: 'base', fromBase: 16, toBase: 10 })).structuredContent,
    { result: '255', base: 10, exact: true });
  assert.equal((await call({ expression: '(x+1)^2', operation: 'differentiate' })).structuredContent.result, '2*x + 2');
  assert.deepEqual((await call({ expression: '3*y+1=0', operation: 'solve', variable: 'y' })).structuredContent,
    { result: 'y = -1/3', solutions: ['-1/3'] });
  assert.deepEqual((await call({ expression: 'x^2-9=0', operation: 'solve' })).structuredContent,
    { result: 'x = -3 or x = 3', solutions: ['-3', '3'] });
  assert.equal((await call({ expression: 'x^2-1', operation: 'factor' })).structuredContent.result, '(x - 1)*(x + 1)');
  assert.equal((await call({ expression: 'sin(x)', operation: 'differentiate' })).structuredContent.result, 'cos(x)');
  assert.equal((await call({ expression: 'sin(x)', operation: 'integrate' })).structuredContent.result, '-cos(x) + C');
  assert.equal((await call({ expression: 'sqrt(2)', operation: 'simplify' })).structuredContent.result, 'sqrt(2)');
  assert.deepEqual((await call({ expression: '32', operation: 'convert', fromUnit: 'degF', toUnit: 'degC' })).structuredContent,
    { result: '0 degC', fraction: '0', exact: true });
  const divideByZero = await call({ expression: '1/0' });
  assert.equal(divideByZero.structuredContent.code, 'division_by_zero');
  assert.match(divideByZero.structuredContent.hint, /nonzero/);
  const irrational = await call({ expression: 'sqrt(2)' });
  assert.equal(irrational.structuredContent.code, 'irrational');
  assert.match(irrational.structuredContent.hint, /approximate/);
  const approximate = await call({ expression: 'sqrt(2)', operation: 'approximate', precision: 12 });
  assert.deepEqual(approximate.structuredContent, { result: '1.41421356237', exact: false, precision: 12 });
  assert.equal(approximate.content[0].text, '≈ 1.41421356237');
  for (const args of [{}, { expression: '1/0' }, { expression: 'x/x', operation: 'expand' },
    { expression: '1', operation: 'base' }, { expression: '1', unexpected: true }]) {
    assert.equal((await call(args)).isError, true);
  }
  assert.equal((await call({ expression: '6*7' })).structuredContent.result, '42');
  assert.equal((await call({ expression: '' })).structuredContent.code, 'invalid_expression');
  assert.equal((await call({ expression: '1'.repeat(2049) })).structuredContent.code, 'limit');
  console.log('Node MCP SDK stdio compatibility passed');
} finally {
  await client.close();
}
