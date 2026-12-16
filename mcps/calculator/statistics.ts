import { CalculationError } from './errors.ts';
import { Rational } from './rational.ts';

export function average(values: Rational[]) {
  return values.reduce((a, b) => a.plus(b)).div(new Rational(BigInt(values.length)));
}

export function median(values: Rational[]) {
  const sorted = values.toSorted((a, b) => (a.less(b) ? -1 : b.less(a) ? 1 : 0));
  const mid = Math.floor(values.length / 2);
  return values.length % 2 ? sorted[mid] : average([sorted[mid - 1], sorted[mid]]);
}

export function variance(values: Rational[], sample: boolean) {
  if (sample && values.length < 2)
    throw new CalculationError('Sample statistics require at least two observations', 'domain');
  // Center first so a large common offset is never squared.
  const center = average(values);
  const squared = values.map((value) => {
    const delta = value.minus(center);
    return delta.times(delta);
  });
  return squared.reduce((a, b) => a.plus(b)).div(new Rational(BigInt(values.length - Number(sample))));
}
