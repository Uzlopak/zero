import { LogicError } from './errors.ts';
import { declare, problem, type Logic, type Problem, type Sort } from './types.ts';

const operators = new Map<string, [number, string]>([
  ['<->', [1, '=']],
  ['<=>', [1, '=']],
  ['->', [2, '=>']],
  ['=>', [2, '=>']],
  ['or', [3, 'or']],
  ['||', [3, 'or']],
  ['xor', [4, 'xor']],
  ['and', [5, 'and']],
  ['&&', [5, 'and']],
  ['=', [6, '=']],
  ['==', [6, '=']],
  ['!=', [6, 'distinct']],
  ['<', [6, '<']],
  ['>', [6, '>']],
  ['<=', [6, '<=']],
  ['>=', [6, '>=']],
  ['+', [7, '+']],
  ['-', [7, '-']],
  ['*', [8, '*']]
]);
const identifier = /^[a-zA-Z_][a-zA-Z_0-9]{0,63}$/;
function validName(name: string) {
  return identifier.test(name) && !['true', 'false', 'not', 'and', 'or', 'xor', '_'].includes(name);
}

type Term = { text: string; sort: Sort };
function combine([precedence, op]: [number, string], a: Term, b: Term): Term {
  const bool = a.sort === 'Bool';
  if (
    bool !== (b.sort === 'Bool') ||
    (precedence < 6 && !bool) ||
    (bool && !['=', 'distinct'].includes(op) && precedence >= 6)
  )
    throw new LogicError(
      'Invalid operands for ' + op + '. Declare numeric variables as Int or Real',
      'syntax'
    );
  const real = a.sort === 'Real' || b.sort === 'Real';
  const coerce = (x: Term) => (real && x.sort === 'Int' ? '(to_real ' + x.text + ')' : x.text);
  return {
    text: '(' + op + ' ' + coerce(a) + ' ' + coerce(b) + ')',
    sort: precedence <= 6 ? 'Bool' : real ? 'Real' : 'Int'
  };
}

function term(source: string, p: Problem) {
  if (!source.trim() || source.length > 1024)
    throw new LogicError('Expected an expression of 1 to 1024 characters');
  const pattern = /\s+|<=>|<->|=>|->|&&|\|\||<=|>=|==|!=|[()+*!<>=-]|[A-Za-z_][A-Za-z_0-9]*|\d+(?:\.\d+)?/y;
  const tokens: string[] = [];
  while (pattern.lastIndex < source.length) {
    const pos = pattern.lastIndex;
    const token = pattern.exec(source)?.[0];
    if (!token) throw new LogicError('Unexpected character at position ' + (pos + 1), 'syntax');
    if (token.trim()) tokens.push(token);
    if (tokens.length > 256) throw new LogicError('Expression exceeds 256 tokens', 'limit');
  }
  let index = 0;
  function parse(min: number, depth: number): Term {
    if (depth > 32) throw new LogicError('Expression nesting exceeds 32 levels', 'limit');
    const token = tokens[index++];
    let left: Term;
    if (!token) throw new LogicError('Expected an operand', 'syntax');
    if (token === '(') {
      left = parse(0, depth + 1);
      if (tokens[index++] !== ')') throw new LogicError('Expected closing parenthesis', 'syntax');
    } else if (token === '!' || token === 'not' || token === '-') {
      const arg = parse(9, depth + 1);
      if ((token === '-') === (arg.sort === 'Bool'))
        throw new LogicError('Invalid operand for ' + token, 'syntax');
      left = { text: '(' + (token === '-' ? '-' : 'not') + ' ' + arg.text + ')', sort: arg.sort };
    } else if (token === 'true' || token === 'false') left = { text: token, sort: 'Bool' };
    else if (/^\d/.test(token)) left = { text: token, sort: token.includes('.') ? 'Real' : 'Int' };
    else if (validName(token)) {
      if (!p.variables.has(token)) declare(p, token, 'Bool');
      if (p.variables.size > 128) throw new LogicError('More than 128 variables', 'limit');
      left = { text: '|' + token + '|', sort: p.variables.get(token)! };
    } else throw new LogicError('Expected a variable, literal or parenthesis', 'syntax');
    for (;;) {
      const op = operators.get(tokens[index]);
      if (!op || op[0] < min) return left;
      index++;
      const right = parse(op[1] === '=>' ? op[0] : op[0] + 1, depth + 1);
      left = combine(op, left, right);
    }
  }
  const result = parse(0, 0);
  if (index !== tokens.length) throw new LogicError('Expected an operator at token ' + (index + 1), 'syntax');
  if (result.sort !== 'Bool') throw new LogicError('Each rule and claim must be Boolean', 'syntax');
  return result.text;
}

export function logic(input: Logic) {
  const { rules = [], claim, equivalent_to: other } = input;
  if (!rules.length && claim === undefined) throw new LogicError('Supply rules or a claim');
  if (other !== undefined && claim === undefined) throw new LogicError('equivalent_to needs a claim');
  const p = problem();
  for (const [name, sort] of Object.entries(input.variables ?? {})) {
    if (!validName(name) || !['Bool', 'Int', 'Real'].includes(sort))
      throw new LogicError('Invalid variable name or sort');
    declare(p, name, sort as Sort);
  }
  if (rules.length > 128 || p.variables.size > 128)
    throw new LogicError('At most 128 rules and variables', 'limit');
  p.assertions = rules.map((source, i) => ({ term: term(source, p), label: 'rule_' + (i + 1) }));
  if (claim !== undefined) {
    const lhs = term(claim, p);
    p.challenge = other === undefined ? '(not ' + lhs + ')' : '(distinct ' + lhs + ' ' + term(other, p) + ')';
  }
  return p;
}
