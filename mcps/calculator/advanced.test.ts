import test from 'node:test';
import assert from 'node:assert/strict';
import { evaluate, type Request } from './evaluate.ts';
import { CortexWorker } from './worker.ts';

const advanced = (expression: string, options: Partial<Request> = {}) =>
  Promise.resolve().then(() => evaluate({ expression, operation: 'approximate', ...options }));

test('exact calls stay synchronous, ordinary roots never silently approximate', () => {
  assert.deepEqual(evaluate({ expression: '1/3+1/6' }), { result: '0.5', fraction: '1/2' });
  assert.throws(() => evaluate({ expression: 'sqrt(2)' }), /rational/);
  assert.throws(() => evaluate({ expression: 'sin(1)' }));
});

test('precision, constants and cancellation with exact subexpressions', async () => {
  const sqrt = await advanced('sqrt(2)', { precision: 50 });
  assert.equal(sqrt.result, '1.4142135623730950488016887242096980785696718753769');
  assert.equal(sqrt.exact, false);
  assert.equal(sqrt.precision, 50);
  assert.equal((await advanced('pi', { precision: 25 })).result, '3.141592653589793238462643');
  assert.equal((await advanced('π', { precision: 6 })).result, '3.14159');
  assert.equal((await advanced('1/3', { precision: 8 })).result, '0.33333333');
  assert.equal((await advanced('10^900 + 1 - 10^900 + sqrt(2)', { precision: 10 })).result, '2.414213562');
  assert.equal((await advanced('stdev(1,2,3)', { precision: 10 })).result, '0.8164965809');
  assert.equal((await advanced('sampleStdev(1,2)', { precision: 10 })).result, '0.7071067812');
});

test('real trig, degrees, log bases, exponential and roots', async () => {
  for (const [x, y] of [
    ['sin(pi/2)', '1'],
    ['cos(π)', '-1'],
    ['tan(0)', '0'],
    ['ln(e)', '1'],
    ['log(8,2)', '3'],
    ['log10(100)', '2'],
    ['log2(16)', '4'],
    ['exp(0)', '1'],
    ['root(-8,3)', '-2'],
    ['2^(1/2)', '1.41421356237']
  ])
    assert.equal((await advanced(x, { precision: 12 })).result, y, x);
  assert.equal((await advanced('sin(30)', { angleUnit: 'degrees' })).result, '0.5');
  assert.equal((await advanced('asin(1)', { angleUnit: 'degrees' })).result, '90');
});

test('symbolic operations, equations and calculus', async () => {
  const expr = (expression: string, operation: Request['operation'], variable?: string) =>
    advanced(expression, { operation, variable });
  assert.equal((await expr('2*x+3*x', 'simplify')).result, '5x');
  assert.equal((await expr('sqrt(2)', 'simplify')).result, 'sqrt(2)');
  assert.match((await expr('(x+1)^2', 'expand')).result, /x\^2.*2x.*1/);
  assert.match((await expr('x^2-1', 'factor')).result, /x - 1.*x \+ 1/);
  assert.deepEqual((await expr('y^2=9', 'solve', 'y')).solutions?.sort(), ['-3', '3']);
  assert.equal((await expr('x^3', 'differentiate')).result, '3x^2');
  assert.match((await expr('x^2', 'integrate')).result, /1\/3.*x\^3|x\^3 \/ 3/);
});

test('Cortex handles simple, compound and affine units', async () => {
  const convert = (expression: string, fromUnit: string, toUnit: string) =>
    advanced(expression, { operation: 'convert', fromUnit, toUnit });
  assert.equal((await convert('72', 'km/h', 'm/s')).result, '20 m/s');
  assert.equal((await convert('32', 'degF', 'degC')).result, '0 degC');
  assert.equal((await convert('1', 'in', 'cm')).result, '2.54 cm');
  assert.equal((await convert('1/3', 'm', 'cm')).result, '100/3 cm');
  assert.equal((await convert('9007199254740993', 'm', 'cm')).result, '900719925474099300 cm');
  assert.equal((await convert('1', 'm', 'ft')).exact, false);
  await assert.rejects(convert('1', 'm', 's'));
  await assert.rejects(convert('1', 'fake', 'fake'));
  await assert.rejects(convert('1', 'cm', 'm;exit'));
});

test('rejects invalid domains, unexpected options and unsafe expressions, then recovers', async () => {
  for (const s of [
    'sin()',
    'foo(1)',
    'tan(pi/2)',
    'sqrt(-1)',
    'ln(0)',
    '1/0',
    'log(5,1)',
    '0^0',
    'x+2',
    '10^10000000',
    'process.exit()',
    '1;2',
    'constructor(3)',
    'f(x)=3',
    'asin(2)',
    '1e9999',
    '('.repeat(40) + '2' + ')'.repeat(40)
  ])
    await assert.rejects(advanced(s), Error, s);
  for (const opts of [
    { precision: 0 },
    { precision: 101 },
    { operation: 'base' },
    { operation: 'evaluate', precision: 3 },
    { operation: 'convert' },
    { operation: 'solve', variable: 'sin' },
    { operation: 'expand', toUnit: 'm' }
  ] as Partial<Request>[])
    await assert.rejects(advanced('2', opts));
  assert.equal((await advanced('sqrt(25)')).result, '5');
});

test('worker enforces timeout, releases pending jobs and can restart', async () => {
  const worker = new CortexWorker(1);
  await assert.rejects(worker.run({ operation: 'approximate', expression: 'pi' }), /timed out/i);
  assert.equal((await worker.run({ operation: 'approximate', expression: '2+2' }, 10000)).result, '4');
  worker.close();
});

test('queued cancellation and worker restart preserve unrelated calls and leave exact math available', async (t) => {
  const worker = new CortexWorker();
  t.after(() => worker.close());
  const running = new AbortController(),
    queued = new AbortController();
  const request = { operation: 'approximate', expression: 'sqrt(2)', precision: 6 } as const;
  const first = worker.run(request, undefined, running.signal);
  const second = worker.run(request, undefined, queued.signal);
  const next = worker.run(request);
  assert.deepEqual(evaluate({ expression: '3*7' }), { result: '21', fraction: '21' });
  queued.abort();
  running.abort();
  await Promise.all([assert.rejects(first, /cancelled/i), assert.rejects(second, /cancelled/i)]);
  assert.equal((await next).result, '1.41421');
});

test('high precision and bounds for advanced requests', async () => {
  assert.equal(
    (await advanced('pi', { precision: 100 })).result,
    '3.141592653589793238462643383279502884197169399375105820974944592307816406286208998628034825342117068'
  );
  assert.equal((await advanced('1e-50', { precision: 30 })).result, '1e-50');
  assert.equal((await advanced('sin(pi/3)', { precision: 30 })).result, '0.866025403784438646763723170753');
  assert.equal((await advanced('tan(45)', { angleUnit: 'degrees' })).result, '1');
  for (const s of ['sin(10^500)', 'exp(10^500)', 'root(2,10^500)', 'pi^100000', 'pi/0']) {
    await assert.rejects(advanced(s), Error, s);
  }
  await assert.rejects(advanced('y=1=2', { operation: 'solve' }));
  await assert.rejects(advanced('x+1;2', { operation: 'simplify' }));
});

test('can evaluate the scientific identities in ExactMCP with an explicit operation', async () => {
  for (const [x, y] of [
    ['exp(0)', '1'],
    ['ln(1)', '0'],
    ['sin(0)', '0'],
    ['cos(0)', '1'],
    ['tan(0)', '0']
  ])
    assert.equal((await advanced(x)).result, y);
});

test('busy worker limits pending requests and releases jobs on shutdown', async () => {
  const worker = new CortexWorker();
  const input = { operation: 'approximate', expression: '1/3' } as const;
  const jobs = Array.from({ length: 9 }, () => worker.run(input));
  await assert.rejects(worker.run(input), /busy/);
  worker.close();
  const responses = await Promise.allSettled(jobs);
  assert.ok(responses.every((r) => r.status === 'rejected' && r.reason.code === 'cancelled'));
});
