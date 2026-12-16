import test from 'node:test';
import assert from 'node:assert/strict';
import { calculate as evaluate } from './calculate.ts';

const calculate = (expression: string) => evaluate(expression).result;

test('decimal inputs, scientific notation, large integers and repeating decimals', () => {
  for (const [expression, expected] of [
    ['0.1 + 0.2', '0.3'],
    ['.25 * 1.2e+3 + 5E-1', '300.5'],
    ['9007199254740993 + 2', '9007199254740995'],
    ['(1/3) * 3', '1'],
    ['1/3', '1/3'],
    ['-0', '0'],
    ['1.25e-50 * 2', '0.' + '0'.repeat(49) + '25']
  ])
    assert.equal(calculate(expression), expected, expression);
});

test('operator precedence, grouping and right-associative powers', () => {
  for (const [expression, expected] of [
    [' 2 + 3 * (4 - 1) ', '11'],
    ['8 / 4 / 2', '1'],
    ['5 - -2', '7'],
    ['2 ^ 3 ** 2', '512'],
    ['-2^2', '-4'],
    ['(-2)^2', '4'],
    ['2^-3', '0.125'],
    ['250 * 15%', '37.5'],
    ['80 * (1 + 7.5%)', '86'],
    ['mod(17, 5)', '2']
  ])
    assert.equal(calculate(expression), expected, expression);
});

test('exact roots, aggregation and rounding', () => {
  for (const [expression, expected] of [
    ['sqrt(3^2 + 4^2)', '5'],
    ['sqrt(4/9)', '2/3'],
    ['root(-8,3)', '-2'],
    ['(8/27)^(-2/3)', '2.25'],
    ['min(3, -5, 1) + max(1,2)', '-3'],
    ['sum(1, 2, avg(2, 4))', '6'],
    ['abs(-3) + ceil(0.5) + floor(-1.5)', '2'],
    ['round(-1.235, 2)', '-1.24'],
    ['round(2.5)', '3']
  ])
    assert.equal(calculate(expression), expected, expression);
});

test('fractions are always reduced, with a positive denominator', () => {
  assert.deepEqual(evaluate('1/3 + 1/6'), { result: '0.5', fraction: '1/2' });
  assert.deepEqual(evaluate('2/-6'), { result: '-1/3', fraction: '-1/3' });
  assert.deepEqual(evaluate('0.1+0.2'), { result: '0.3', fraction: '3/10' });
  assert.deepEqual(evaluate('0/-5'), { result: '0', fraction: '0' });
  assert.equal(calculate('mod(-7/3, 1/2)'), '-1/3');
  assert.equal(calculate('round(-1/6, 5)'), '-0.16667');
});

test('integer arithmetic stays exact across very large intermediates', () => {
  assert.equal(calculate('10^900 + 1 - 10^900'), '1');
  assert.equal(calculate('2^1024'), String(2n ** 1024n));
  assert.equal(calculate('1/7 + 1/11 - 18/77'), '0');
  assert.equal(calculate('sqrt((10^400 + 1)^2)'), String(10n ** 400n + 1n));
  assert.equal(calculate('9'.repeat(180) + '+1'), '1' + '0'.repeat(180));
  assert.equal(calculate('floor(10^500 - 1/3)'), '9'.repeat(500));
  assert.equal(calculate('ceil(-10^500 + 1/3)'), '-' + '9'.repeat(500));
  assert.equal(calculate('min(1/7,1/6,1/5)'), '1/7');
  assert.equal(calculate('avg(2/3, 1/3, 1)'), '2/3');
});

test('integer functions use exact operands', () => {
  assert.equal(calculate('gcd(-48,18)'), '6');
  assert.equal(calculate('lcm(21,6)'), '42');
  assert.equal(calculate('lcm(0,0)'), '0');
  assert.equal(calculate('factorial(100)/factorial(99)'), '100');
  assert.equal(calculate('choose(100,50)'), '100891344545564193334812497256');
  for (const input of [
    'factorial(-1)',
    'factorial(0.5)',
    'gcd(2, 1.1)',
    'lcm(2)',
    'choose(4,5)',
    'choose(-1,0)',
    'root(8,0)',
    'root(8,2.5)'
  ])
    assert.throws(() => calculate(input), Error, input);
});

test('irrational results fail explicitly', () => {
  for (const input of ['sqrt(2)', '(2/3)^(1/2)', 'root(9,3)'])
    assert.throws(() => calculate(input), /rational|exact/i, input);
});

test('invalid arithmetic never returns an infinite, complex or NaN result', () => {
  for (const input of ['1/0', 'mod(3,0)', 'sqrt(-1)', 'ln(0)', 'log10(-2)', '(-2)^0.5', '0^-1', '0^0'])
    assert.throws(() => calculate(input), Error, input);
});

test('rejects malformed or executable input, unknown names and invalid arity', () => {
  for (const input of [
    '',
    ' ',
    '1 +',
    '(2',
    '2)',
    '3 4',
    '3pi',
    '1e',
    '1e+',
    '1.2.3',
    '2%3',
    '0xff',
    'NaN',
    'Infinity',
    'process.exit()',
    'globalThis',
    'constructor(1)',
    'toString(2)',
    '__proto__',
    'Math.random()',
    '2;3',
    'x=4',
    '[2]',
    '1/*comment*/2',
    'sqrt()',
    'sqrt(1,2)',
    'min()',
    'max(1,)',
    'sum(,1)',
    'round(1,0.5)',
    'round(2,-1)',
    'round(1,51)'
  ])
    assert.throws(() => calculate(input), Error, input);
});

test('bounds input size, work, nesting, magnitude and exponentiation', () => {
  for (const input of [
    '1'.repeat(2049),
    '('.repeat(40) + '1' + ')'.repeat(40),
    '-'.repeat(60) + '1',
    '1+'.repeat(300) + '1',
    '9^9^9',
    '10^1001',
    '1e-1001',
    '1e9999999999999999999999',
    '1e-9999999999999999999999',
    '(10^999)^9999',
    '1/(10^1000)/10',
    'factorial(100000)',
    'choose(999999999,2)',
    '1^999999999999'
  ])
    assert.throws(() => calculate(input), /limit|range|large|long|nest/i, input);
  assert.equal(calculate('6*7'), '42');
});
