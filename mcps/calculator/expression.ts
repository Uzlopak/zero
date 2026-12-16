import type { MathJsonExpression as Expr } from '@cortex-js/compute-engine/math-json';
import { arithmetic } from './calculate.ts';
import { parseExpression } from './parser.ts';
import { CalculationError } from './errors.ts';
import { Rational, abs } from './rational.ts';
import { variance } from './statistics.ts';
import type { Request } from './evaluate.ts';

type Value = Rational | Expr;
export function asJson(value: Value): Expr {
  if (!(value instanceof Rational)) return value;
  const n = { num: String(value.n) };
  return value.d === 1n ? n : ['Rational', n, { num: String(value.d) }];
}
const trig = new Map([
  ['sin', 'Sin'],
  ['cos', 'Cos'],
  ['tan', 'Tan'],
  ['asin', 'Arcsin'],
  ['acos', 'Arccos'],
  ['atan', 'Arctan']
]);
const unary = new Map([
  ['sqrt', 'Sqrt'],
  ['ln', 'Ln'],
  ['log10', 'Log'],
  ['exp', 'Exp'],
  ['abs', 'Abs'],
  ['floor', 'Floor'],
  ['ceil', 'Ceil']
]);
const operators = new Map([
  ['+', 'Add'],
  ['-', 'Subtract'],
  ['*', 'Multiply'],
  ['/', 'Divide'],
  ['^', 'Power']
]);

function exactOrRoot(fn: () => Rational, fallback: () => Expr) {
  try {
    return fn();
  } catch (error) {
    if (error instanceof CalculationError && error.code === 'irrational') return fallback();
    throw error;
  }
}

function call(name: string, args: Value[], degrees: boolean): Value {
  const [x, y] = args;
  if (args.length === 1) {
    const head = trig.get(name);
    if (head) {
      // Argument reduction must leave enough significant digits for trig.
      if (x instanceof Rational && abs(x.n) > 10n ** 12n * x.d)
        throw new CalculationError('Angle exceeds the supported range', 'limit');
      const angle = asJson(x);
      if (!degrees) return [head, angle];
      const scale: Expr = ['Divide', 'Pi', 180];
      return name.startsWith('a') ? ['Divide', [head, angle], scale] : [head, ['Multiply', angle, scale]];
    }
    if (name === 'log2') return ['Log', asJson(x), 2];
    if (name === 'log') return ['Log', asJson(x)];
  }
  if (name === 'exp' && x instanceof Rational && abs(x.n) > 2400n * x.d)
    throw new CalculationError('Exponential argument exceeds the supported range', 'limit');
  if (name === 'log' && args.length === 2) return ['Log', asJson(x), asJson(y)];
  if (['ln', 'exp', 'log10'].includes(name) && args.length === 1) return [unary.get(name)!, asJson(x)];
  if (args.every((arg) => arg instanceof Rational)) {
    return exactOrRoot(
      () => arithmetic.call(name, args),
      () => {
        if (name === 'root' && y instanceof Rational && y.n > 10000n)
          throw new CalculationError('Root degree exceeds the supported range', 'limit');
        if (name === 'stdev' || name === 'sampleStdev')
          return ['Sqrt', asJson(variance(args, name === 'sampleStdev'))];
        return name === 'sqrt' ? ['Sqrt', asJson(x)] : ['Root', asJson(x), asJson(y)];
      }
    );
  }
  if (name === 'root' && args.length === 2 && y instanceof Rational && y.integer() > 0n && y.n <= 10000n)
    return ['Root', asJson(x), asJson(y)];
  const head = unary.get(name);
  if (head && args.length === 1) return [head, asJson(x)];
  throw new CalculationError('Unknown function, unsupported operands or wrong argument count');
}

// Fold rational subexpressions before crossing into Cortex. Only known MathJSON
// heads are constructed here. No user source is passed to the Cortex parser.
export function expression(source: string, input: Request): Expr {
  return asJson(
    parseExpression<Value>(source, {
      literal: Rational.literal,
      symbol(name) {
        if (name === 'pi' || name === 'π') return 'Pi';
        if (name === 'e') return 'ExponentialE';
        if (input.operation !== 'approximate' && /^[a-z]$/.test(name)) return name;
        throw new CalculationError('Expected a number, constant or single-letter variable');
      },
      negate: (x) => (x instanceof Rational ? x.negated() : ['Negate', asJson(x)]),
      percent: (x) => (x instanceof Rational ? arithmetic.percent(x) : ['Divide', asJson(x), 100]),
      call: (name, args) => call(name, args, input.angleUnit === 'degrees'),
      binary(op, left, right) {
        const fallback = (): Expr => {
          const head = operators.get(op);
          if (!head) throw new CalculationError('Integer division needs exact integers');
          if (op === '^' && right instanceof Rational && abs(right.n) > 10000n)
            throw new CalculationError('Power exceeds the exponent limit', 'limit');
          if (op === '/' && right instanceof Rational && !right.n)
            throw new CalculationError('Division by zero', 'division_by_zero');
          return [head, asJson(left), asJson(right)];
        };
        return left instanceof Rational && right instanceof Rational
          ? exactOrRoot(() => arithmetic.binary(op, left, right), fallback)
          : fallback();
      }
    })
  );
}
