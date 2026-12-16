import { CalculationError } from './errors.ts';

export function abs(x: bigint) {
  return x < 0n ? -x : x;
}

export function gcd(a: bigint, b: bigint) {
  while (b !== 0n) [a, b] = [b, a % b];
  return abs(a);
}

export const componentLimit = 10n ** 1000n;

export class Rational {
  readonly n: bigint;
  readonly d: bigint;

  constructor(n: bigint, d = 1n) {
    if (d === 0n) throw new CalculationError('Division by zero', 'division_by_zero');
    if (d === 1n) {
      if (abs(n) > componentLimit) throw new CalculationError('Integer exceeds the 10^1000 limit', 'limit');
      this.n = n;
      this.d = 1n;
      return;
    }
    const factor = d < 0n ? -gcd(n, d) : gcd(n, d);
    this.n = n / factor;
    this.d = d / factor;
    if (abs(this.n) > componentLimit || this.d > componentLimit)
      throw new CalculationError('Numerator or denominator exceeds the 10^1000 limit', 'limit');
  }

  static literal(token: string) {
    const marker = token.search(/[eE]/);
    const dot = token.indexOf('.');
    if (marker < 0 && dot < 0) return new Rational(BigInt(token));
    const shift = marker < 0 ? 0n : BigInt(token.slice(marker + 1));
    if (abs(shift) > 1000n) throw new CalculationError('Literal exponent outside supported range', 'limit');
    const mantissa = marker < 0 ? token : token.slice(0, marker);
    const digits = BigInt(dot < 0 ? mantissa : mantissa.slice(0, dot) + mantissa.slice(dot + 1));
    const scale = BigInt(dot < 0 ? 0 : mantissa.length - dot - 1) - shift;
    return scale < 0n ? new Rational(digits * 10n ** -scale) : new Rational(digits, 10n ** scale);
  }

  integer() {
    if (this.d !== 1n) throw new CalculationError('Expected an integer', 'domain');
    return this.n;
  }

  negated() {
    return new Rational(-this.n, this.d);
  }
  plus(y: Rational) {
    return new Rational(this.n * y.d + y.n * this.d, this.d * y.d);
  }
  minus(y: Rational) {
    return this.plus(y.negated());
  }
  times(y: Rational) {
    return new Rational(this.n * y.n, this.d * y.d);
  }
  div(y: Rational) {
    return new Rational(this.n * y.d, this.d * y.n);
  }
  less(y: Rational) {
    return this.n * y.d < y.n * this.d;
  }

  round(places: bigint) {
    if (places < 0n || places > 50n)
      throw new CalculationError('Use round(value, places) with 0 to 50 decimal places');
    const scale = 10n ** places;
    const magnitude = (abs(this.n) * scale * 2n + this.d) / (this.d * 2n);
    return new Rational(this.n < 0n ? -magnitude : magnitude, scale);
  }

  format() {
    if (this.d === 1n) return { result: String(this.n), fraction: String(this.n) };
    const fraction = this.n + '/' + this.d;
    // A reduced fraction terminates in base ten iff its denominator has
    // no prime factors other than 2 and 5.
    let rest = this.d;
    let twos = 0,
      fives = 0;
    while (rest % 2n === 0n) {
      rest /= 2n;
      twos++;
    }
    while (rest % 5n === 0n) {
      rest /= 5n;
      fives++;
    }
    if (rest !== 1n) return { result: fraction, fraction };
    const places = Math.max(twos, fives);
    const digits = String((abs(this.n) * 10n ** BigInt(places)) / this.d).padStart(places + 1, '0');
    const sign = this.n < 0n ? '-' : '';
    return { result: sign + digits.slice(0, -places) + '.' + digits.slice(-places), fraction };
  }
}
