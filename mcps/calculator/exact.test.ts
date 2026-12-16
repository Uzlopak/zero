import test from 'node:test';
import assert from 'node:assert/strict';
import { calculate } from './calculate.ts';
import { convertBase } from './base.ts';

test('population and sample statistics preserve exact fractions', () => {
  for (const [input, fraction] of [
    ['median(3,10,2,1)', '5/2'],
    ['median(4,-2,1)', '1'],
    ['mean(1,2,4)', '7/3'],
    ['variance(1,2,3)', '2/3'],
    ['sampleVariance(1,2,3)', '1'],
    ['stdev(2,4,4,4,5,5,7,9)', '2'],
    ['sampleStdev(2,4,6)', '2'],
    ['variance(10^300+1, 10^300+2)', '1/4'],
    ['variance(1/3,2/3)', '1/36'],
    ['variance(1)', '0'],
    ['median(3,1/3,-1)', '1/3']
  ])
    assert.equal(calculate(input).fraction, fraction, input);
  for (const s of ['sampleVariance(1)', 'sampleStdev(1)', 'stdev(1,2,3)']) assert.throws(() => calculate(s));
});

test('signed integer division, bit operations and base conversion', () => {
  for (const [input, result] of [
    ['idiv(-7,3)', '-2'],
    ['19//4*3', '12'],
    ['bitAnd(13,7)', '5'],
    ['bitOr(8,3)', '11'],
    ['bitXor(12,10)', '6'],
    ['bitNot(-2)', '1'],
    ['shl(1,128)', String(1n << 128n)],
    ['shr(-9,2)', '-3']
  ])
    assert.equal(calculate(input).result, result, input);
  assert.equal(convertBase('2^64-1', undefined, 16).result, 'FFFFFFFFFFFFFFFF');
  assert.equal(convertBase('-FF', 16, 2).result, '-11111111');
  assert.equal(convertBase('zz', 36, 10).result, '1295');
  for (const s of ['2//0', 'idiv(1/2,1)', 'shr(1,-1)', 'bitNot(1,2)', 'bitOr(1,1.1)', 'shl(0,10^500)'])
    assert.throws(() => calculate(s));
  for (const s of ['1.2', '2', 'Z', '0b11', '+', '']) assert.throws(() => convertBase(s, 2, 10));
  assert.throws(() => convertBase('1/2', undefined, 10));
});

test('seeded fractions agree with cross multiplication and round-trip through bases 2–36', () => {
  let seed = 127;
  const next = () => {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    return BigInt(seed) + 1n;
  };
  for (let i = 0; i < 350; i++) {
    const a = next() - next(),
      b = next(),
      c = next() - next(),
      d = next();
    const base = 2 + (i % 35);
    const n = a * b * c;
    assert.equal(convertBase(n.toString(base), base, 10).result, String(n));
    for (const [op, p, q] of [
      ['+', a * d + c * b, b * d],
      ['-', a * d - c * b, b * d],
      ['*', a * c, b * d],
      ['/', a * d, b * c]
    ] as const) {
      const { fraction } = calculate('(' + a + '/' + b + ')' + op + '(' + c + '/' + d + ')');
      const [x, y = '1'] = fraction.split('/');
      assert.ok(BigInt(y) > 0n);
      assert.equal(BigInt(x) * q, p * BigInt(y));
      assert.equal(calculate('gcd(' + x + ',' + y + ')').result, '1');
    }
  }
});

// Cross-check the overlapping grammar with LabP2/ExactMCP tests/expression.rs
// and the rational and power cases from toRustCalcMCP tests/integration.rs.
test('compatible precedence, exactness and malformed input cases from other MCPs', () => {
  for (const [input, expected] of [
    ['2+3*4', '14'],
    ['(2+3)*4', '20'],
    ['2^3^2', '512'],
    ['-2^2', '-4'],
    ['(-2)^2', '4'],
    ['2^-2', '0.25'],
    ['8/4/2', '1'],
    ['2 - -3', '5'],
    ['1e-2 + .5', '0.51'],
    ['sqrt(4)', '2'],
    ['abs(-7)', '7'],
    ['1/3*3', '1'],
    ['2^100', '1267650600228229401496703205376'],
    ['(9/4)^(3/2)', '3.375'],
    ['2**3', '8']
  ])
    assert.equal(calculate(input).result, expected, input);
  for (const input of ['2(3)', '1;2', 'sqrt(2,3)', 'x=2', '1e', 'sin()', 'env(HOME)', 'π', 'read("file")'])
    assert.throws(() => calculate(input));
});

test('integer square roots distinguish consecutive squares and nearby nonsquares', () => {
  for (const n of [2n, 3n, 4n, 5n, 13n, 32n, 127n, 129n, 2n ** 100n, 10n ** 499n + 1n]) {
    const square = n * n;
    assert.equal(calculate('sqrt(' + square + ')').result, String(n));
    for (const other of [square - 1n, square + 1n])
      assert.throws(() => calculate('sqrt(' + other + ')'), /rational/);
  }
});
