import { CalculationError } from './errors.ts';
import { componentLimit } from './rational.ts';
import { evaluateRational } from './calculate.ts';
export function convertBase(expression: string, fromBase: number | undefined, toBase: number) {
  for (const base of [fromBase ?? 10, toBase])
    if (!Number.isInteger(base) || base < 2 || base > 36)
      throw new CalculationError('Use bases from 2 to 36');
  let value = 0n;
  if (fromBase === undefined) value = evaluateRational(expression).integer();
  else {
    const input = expression.trim();
    if (input.length > 2048 || !/^[-+]?[a-zA-Z0-9]+$/.test(input))
      throw new CalculationError('Expected signed integer digits');
    for (const digit of input.replace(/^[-+]/, '').toLowerCase()) {
      const n = '0123456789abcdefghijklmnopqrstuvwxyz'.indexOf(digit);
      if (n >= fromBase) throw new CalculationError('Invalid digit for the input base');
      value = value * BigInt(fromBase) + BigInt(n);
      if (value > componentLimit) throw new CalculationError('Integer exceeds the 10^1000 limit', 'limit');
    }
    if (input.startsWith('-')) value = -value;
  }
  return { result: value.toString(toBase).toUpperCase(), base: toBase, exact: true };
}
