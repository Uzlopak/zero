import { integerFunction } from './integer.ts';
import { median, variance, average } from './statistics.ts';
import { CalculationError } from './errors.ts';
import { abs, gcd, componentLimit, Rational } from './rational.ts';

const maxBits = BigInt(componentLimit.toString(2).length);

function exactRoot(x: bigint, degree: bigint): bigint {
  if (degree < 1n) throw new CalculationError('Root degree must be positive', 'domain');
  if (x < 0n) {
    if (degree % 2n === 0n) throw new CalculationError('Even root of a negative number', 'domain');
    return -exactRoot(-x, degree);
  }
  if (x < 2n || degree === 1n) return x;
  const bits = BigInt(x.toString(2).length);
  if (degree === 2n) {
    // Integer Newton iteration converges from above, even for thousand-digit squares.
    let r = 1n << ((bits + 1n) >> 1n);
    for (;;) {
      const next = (r + x / r) >> 1n;
      if (next >= r) break;
      r = next;
    }
    if (r * r === x) return r;
    throw new CalculationError('Root has no exact rational result', 'irrational');
  }
  // For degree >= bits even 2^degree exceeds x. Bound the candidate
  // before exponentiation so work stays proportional to the input size.
  if (degree < bits) {
    let low = 2n,
      high = 1n << ((bits + degree - 1n) / degree);
    while (low <= high) {
      const mid = (low + high) / 2n;
      const raised = mid ** degree;
      if (raised === x) return mid;
      if (raised < x) low = mid + 1n;
      else high = mid - 1n;
    }
  }
  throw new CalculationError('Root has no exact rational result', 'irrational');
}

function root(x: Rational, degree: bigint) {
  return new Rational(exactRoot(x.n, degree), exactRoot(x.d, degree));
}

export function power(base: Rational, exponent: Rational) {
  const magnitude = abs(exponent.n);
  if (magnitude > 10000n) throw new CalculationError('Power exceeds the exponent limit', 'limit');
  if (base.n === 0n && exponent.n <= 0n)
    throw new CalculationError('Zero requires a positive exponent', 'domain');
  const { n, d } = exponent.d === 1n ? base : root(base, exponent.d);
  const largest = abs(n) > d ? abs(n) : d;
  // Reject powers whose lower bound already exceeds the component limit.
  if (BigInt(largest.toString(2).length - 1) * magnitude >= maxBits)
    throw new CalculationError('Power exceeds the result size limit', 'limit');
  return exponent.n < 0n
    ? new Rational(d ** magnitude, n ** magnitude)
    : new Rational(n ** magnitude, d ** magnitude);
}

function combinatorial(n: bigint, k?: bigint) {
  if (n < 0n || n > 10000n) throw new CalculationError('Integer outside range 0 to 10000', 'limit');
  if (k !== undefined && (k < 0n || k > n))
    throw new CalculationError('Use choose(n, k) with 0 <= k <= n', 'domain');
  const count = k === undefined ? n : k < n - k ? k : n - k;
  let value = 1n;
  for (let i = 1n; i <= count; i++) {
    value = k === undefined ? value * i : (value * (n - i + 1n)) / i;
    if (value > componentLimit) throw new CalculationError('Result exceeds the 10^1000 limit', 'limit');
  }
  return new Rational(value);
}

export function applyFunction(name: string, args: Rational[]) {
  const [x, y] = args;
  switch (name) {
    case 'min':
      return args.reduce((a, b) => (a.less(b) ? a : b));
    case 'max':
      return args.reduce((a, b) => (a.less(b) ? b : a));
    case 'sum':
      return args.reduce((a, b) => a.plus(b));
    case 'mean':
    case 'avg':
      return average(args);
    case 'median':
      return median(args);
    case 'variance':
    case 'sampleVariance':
      return variance(args, name === 'sampleVariance');
    case 'stdev':
    case 'sampleStdev':
      return root(variance(args, name === 'sampleStdev'), 2n);
    case 'bitAnd':
    case 'bitOr':
    case 'bitXor':
    case 'bitNot':
    case 'idiv':
    case 'shl':
    case 'shr':
      return integerFunction(name, args);
    case 'sin':
    case 'cos':
    case 'tan':
    case 'asin':
    case 'acos':
    case 'atan':
    case 'ln':
    case 'exp':
    case 'log':
    case 'log2':
    case 'log10':
      throw new CalculationError('Scientific function requires an advanced operation', 'needs_scientific');
    case 'round':
      if (args.length > 2) throw new CalculationError('Expected one or two arguments');
      return x.round(y?.integer() ?? 0n);
    case 'mod':
    case 'root':
    case 'choose':
    case 'gcd':
    case 'lcm': {
      if (args.length !== 2) throw new CalculationError('Expected two arguments');
      if (name === 'root') return root(x, y.integer());
      if (name === 'choose') return combinatorial(x.integer(), y.integer());
      if (name === 'mod') {
        if (y.n === 0n) throw new CalculationError('Division by zero', 'division_by_zero');
        return new Rational((x.n * y.d) % (y.n * x.d), x.d * y.d);
      }
      const a = x.integer(),
        b = y.integer();
      const divisor = gcd(a, b);
      return new Rational(name === 'gcd' || divisor === 0n ? divisor : abs((a / divisor) * b));
    }
  }
  if (args.length !== 1) throw new CalculationError('Expected one function argument');
  switch (name) {
    case 'abs':
      return new Rational(abs(x.n), x.d);
    case 'floor':
      return new Rational(x.n / x.d - (x.n % x.d < 0n ? 1n : 0n));
    case 'ceil':
      return new Rational(x.n / x.d + (x.n % x.d > 0n ? 1n : 0n));
    case 'sqrt':
      return root(x, 2n);
    case 'factorial':
      return combinatorial(x.integer());
    default:
      throw new CalculationError('Unknown function');
  }
}
