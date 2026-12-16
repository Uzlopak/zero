import { CalculationError } from './errors.ts';
function tokenize(expression: string) {
  if (expression.length > 2048)
    throw new CalculationError('Expression exceeds the 2048 character limit', 'limit');
  const pattern =
    /\s+|(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?|[a-zA-Z][a-zA-Z0-9]*|π|\*\*|\/\/|[()+\-*/^%,]/y;
  const tokens: string[] = [];
  while (pattern.lastIndex < expression.length) {
    const position = pattern.lastIndex;
    const token = pattern.exec(expression)?.[0];
    if (!token) throw new CalculationError('Unexpected character at position ' + (position + 1));
    if (!token.trim()) continue;
    if (tokens.length >= 256) throw new CalculationError('Expression exceeds the 256 token limit', 'limit');
    tokens.push(token === '**' ? '^' : token);
  }
  return tokens;
}

export interface Arithmetic<T> {
  literal: (token: string) => T;
  symbol: (name: string) => T;
  call: (name: string, args: T[]) => T;
  negate: (x: T) => T;
  percent: (x: T) => T;
  binary: (op: string, left: T, right: T) => T;
}
export function parseExpression<T>(expression: string, arithmetic: Arithmetic<T>): T {
  const tokens = tokenize(expression);
  let index = 0;
  function take(symbol: string) {
    if (tokens[index] !== symbol) return false;
    index++;
    return true;
  }
  function close() {
    if (!take(')')) throw new CalculationError('Expected closing parenthesis at token ' + (index + 1));
  }
  function primary(depth: number): T {
    if (take('-')) return arithmetic.negate(parse(3, depth + 1));
    if (take('+')) return parse(3, depth + 1);
    if (take('(')) {
      const value = parse(0, depth + 1);
      close();
      return value;
    }
    const token = tokens[index++];
    if (!token) throw new CalculationError('Expected a number or function');
    if (/^[.0-9]/.test(token)) return arithmetic.literal(token);
    if (!/^[a-zπ]/.test(token)) throw new CalculationError('Expected a number or function at token ' + index);
    if (!take('(')) return arithmetic.symbol(token);
    const args = [parse(0, depth + 1)];
    while (take(',')) args.push(parse(0, depth + 1));
    close();
    return arithmetic.call(token, args);
  }

  // Powers bind more tightly than a leading sign. Keeping the same minimum
  // precedence on the right makes 2^3^2 evaluate as 2^(3^2).
  function parse(minimum: number, depth: number): T {
    if (depth > 32) throw new CalculationError('Expression nesting limit exceeded', 'limit');
    let value = primary(depth);
    if (take('%')) value = arithmetic.percent(value);
    for (;;) {
      const op = tokens[index];
      const precedence =
        op === '+' || op === '-' ? 1 : op === '*' || op === '/' || op === '//' ? 2 : op === '^' ? 3 : -1;
      if (precedence < minimum) return value;
      index++;
      const right = parse(op === '^' ? precedence : precedence + 1, depth + 1);
      value = arithmetic.binary(op, value, right);
    }
  }

  const result = parse(0, 0);
  if (index !== tokens.length) throw new CalculationError('Expected an operator at token ' + (index + 1));
  return result;
}
