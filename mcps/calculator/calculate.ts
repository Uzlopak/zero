import { power, applyFunction } from './math.ts';
import { CalculationError } from './errors.ts';
import { Rational } from './rational.ts';

import { parseExpression, type Arithmetic } from './parser.ts';

const hundred = new Rational(100n);
export const arithmetic: Arithmetic<Rational> = {
  literal: Rational.literal,
  symbol(name) {
    if (['pi', 'π', 'e'].includes(name))
      throw new CalculationError('Constant requires a symbolic or approximate operation', 'irrational');
    throw new CalculationError('Expected a number or function');
  },
  negate: (x) => x.negated(),
  percent: (x) => x.div(hundred),
  call: applyFunction,
  binary(op, left, right) {
    switch (op) {
      case '+':
        return left.plus(right);
      case '-':
        return left.minus(right);
      case '*':
        return left.times(right);
      case '/':
        return left.div(right);
      case '//':
        return applyFunction('idiv', [left, right]);
      case '^':
        return power(left, right);
      default:
        throw new CalculationError('Unknown operator');
    }
  }
};
export function evaluateRational(expression: string) {
  return parseExpression(expression, arithmetic);
}
export function calculate(expression: string) {
  return evaluateRational(expression).format();
}
