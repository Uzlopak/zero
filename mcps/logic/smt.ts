import { LogicError } from './errors.ts';
import { problem } from './types.ts';

type Form = string | Form[];
// Read complete S-expressions so a string, comment or quoted symbol cannot
// introduce a second command or hide one from the command allowlist.
function read(source: string) {
  if (source.length > 32768) throw new LogicError('SMT-LIB input exceeds 32768 characters', 'limit');
  const pattern = /\s+|;[^\r\n]*|[()]|"(?:[^"\\]|"")*"|\|[^|\\]*\||[^\s();"|\\]+/y;
  const stack: Form[][] = [[]];
  let count = 0;
  while (pattern.lastIndex < source.length) {
    const token = pattern.exec(source)?.[0];
    if (!token || /[\x00-\x08\x0b\x0c\x0e-\x1f]/.test(token))
      throw new LogicError('Invalid or unterminated SMT-LIB token', 'syntax');
    if (token.startsWith(';') || !token.trim()) continue;
    if (++count > 12000 || stack.length > 65)
      throw new LogicError('Too many tokens or nesting exceeds 64 levels', 'limit');
    if (token === '(') stack.push([]);
    else if (token === ')') {
      if (stack.length === 1) throw new LogicError('Unexpected closing parenthesis', 'syntax');
      const group = stack.pop()!;
      stack.at(-1)!.push(group);
    } else stack.at(-1)!.push(token);
  }
  if (stack.length !== 1) throw new LogicError('Unclosed parenthesis', 'syntax');
  return stack[0];
}

function render(form: Form): string {
  if (typeof form === 'string') {
    if ((form.startsWith('#b') && form.length > 4098) || (form.startsWith('#x') && form.length > 1026))
      throw new LogicError('Bit vector literal exceeds 4096 bits', 'limit');
    return form;
  }
  if (form[0] === '!')
    throw new LogicError('Only outer :named assertion annotations are supported', 'unsupported');
  // Widths appear on literals, sorts and indexed operators. Check all
  // numeric indices before letting the WASM engine construct the term.
  if (form[0] === '_') {
    for (const index of form.slice(2)) {
      if (typeof index === 'string' && /^\d+$/.test(index) && Number(index) > 4096)
        throw new LogicError('SMT-LIB numeric index exceeds 4096', 'limit');
    }
  }
  return '(' + form.map(render).join(' ') + ')';
}

export function smt(source: string) {
  const p = problem();
  const labels = new Set<string>();
  let checked = false,
    query = false;
  for (const form of read(source)) {
    if (!Array.isArray(form) || typeof form[0] !== 'string')
      throw new LogicError('Expected an SMT-LIB command', 'syntax');
    const [head, arg] = form;
    if (head === 'check-sat' && !checked && form.length === 1) {
      checked = true;
      continue;
    }
    if ((head === 'get-model' || head === 'get-unsat-core') && checked && !query && form.length === 1) {
      query = true;
      continue;
    }
    if (checked) throw new LogicError('Only one query is supported', 'unsupported');
    if (
      head === 'set-option' &&
      (arg === ':produce-unsat-cores' || arg === ':produce-models') &&
      form[2] === 'true' &&
      form.length === 3
    )
      continue;
    if (
      head === 'set-logic' &&
      form.length === 2 &&
      typeof arg === 'string' &&
      /^[A-Z_0-9]+$/.test(arg) &&
      !p.declarations.length &&
      !p.assertions.length
    ) {
      p.declarations.push(render(form));
      continue;
    }
    if (['declare-const', 'declare-fun', 'declare-sort', 'define-fun', 'define-sort'].includes(head)) {
      if (p.assertions.length) throw new LogicError('Place declarations before assertions', 'syntax');
      if (p.declarations.length >= 256) throw new LogicError('Too many declarations', 'limit');
      p.declarations.push(render(form));
      continue;
    }
    if (head !== 'assert' || form.length !== 2)
      throw new LogicError('Unsupported command or malformed assertion', 'unsupported');
    if (p.assertions.length >= 512) throw new LogicError('Too many assertions', 'limit');
    let label = 'assertion_' + (p.assertions.length + 1),
      term = arg;
    if (Array.isArray(arg) && arg[0] === '!') {
      if (
        arg.length !== 4 ||
        arg[2] !== ':named' ||
        typeof arg[3] !== 'string' ||
        !/^[A-Za-z_][A-Za-z0-9_.-]{0,79}$/.test(arg[3])
      )
        throw new LogicError('Use (! expression :named unique_label)', 'syntax');
      label = arg[3];
      term = arg[1];
    }
    if (labels.has(label)) throw new LogicError('Duplicate assertion label');
    labels.add(label);
    p.assertions.push({ label, term: render(term) });
  }
  if (!p.assertions.length) throw new LogicError('Provide at least one assertion');
  return p;
}
