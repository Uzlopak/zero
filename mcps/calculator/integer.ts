import { CalculationError } from './errors.ts';
import { Rational } from './rational.ts';

export function integerFunction(name: string, args: Rational[]) {
  if (args.length !== (name === 'bitNot' ? 1 : 2))
    throw new CalculationError('Wrong number of integer arguments');
  const a = args[0].integer(),
    b = args[1]?.integer();
  switch (name) {
    case 'idiv':
      if (b === 0n) throw new CalculationError('Division by zero', 'division_by_zero');
      return new Rational(a / b);
    case 'bitAnd':
      return new Rational(a & b);
    case 'bitOr':
      return new Rational(a | b);
    case 'bitXor':
      return new Rational(a ^ b);
    case 'bitNot':
      return new Rational(~a);
    case 'shl':
    case 'shr':
      if (b < 0n || b > 3322n) throw new CalculationError('Shift count outside range 0 to 3322', 'limit');
      return new Rational(name === 'shl' ? a << b : a >> b);
    default:
      throw new CalculationError('Unknown integer function');
  }
}
