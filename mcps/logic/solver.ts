import { init, type Bool, type Model, type Solver } from 'z3-solver';
import { LogicError } from './errors.ts';
import { logic } from './logic.ts';
import { schedule, timeline } from './schedule.ts';
import { smt } from './smt.ts';
import type { Request, Answer, Problem } from './types.ts';

// Strict SMT-LIB rejects silent Boolean-to-integer conversions. Keep the
// solver's diagnostic and success messages off the stdio MCP transport.
const api = await init({ print: () => {}, printErr: () => {} });
api.setParam('smtlib2_compliant', 'true');
const ctx = new api.Context('logic');

function assignments(model: Model<'logic'>, p: Problem) {
  const values: Record<string, string> = Object.create(null);
  for (const [name, sort] of p.variables) {
    const x = ctx[sort].const(name);
    values[name] = model.eval(x, true).sexpr();
  }
  return values;
}

// Track only on an UNSAT retry. SAT models are then free of bookkeeping
// symbols, and assertions are matched by position rather than formula text.
async function conflicts(terms: Bool<'logic'>[], labels: string[], deadline: number) {
  const remaining = Math.floor(deadline - performance.now());
  if (remaining <= 0) return undefined;
  const solver = new ctx.Solver();
  try {
    solver.set('timeout', remaining);
    const names = new Map<number, string>();
    terms.forEach((term, i) => {
      const key = ctx.Bool.fresh('zero');
      names.set(key.id(), labels[i]);
      solver.addAndTrack(term, key);
    });
    if ((await solver.check()) !== 'unsat') return undefined;
    return [...solver.unsatCore()].map((k) => names.get(k.id())!);
  } finally {
    solver.release();
  }
}

function parse(p: Problem) {
  const parser = new ctx.Solver();
  try {
    const terms = p.assertions.map((a) => a.term);
    if (p.challenge) terms.push(p.challenge);
    parser.fromString([...p.declarations, ...terms.map((s) => '(assert ' + s + ')')].join('\n'));
    const parsed = [...parser.assertions()];
    if (parsed.length !== terms.length) throw new LogicError('Unexpected number of assertions', 'syntax');
    return parsed;
  } catch (error) {
    if (error instanceof LogicError) throw error;
    const message =
      error instanceof Error
        ? error.message
            .replace(/^success\s*$/gm, '')
            .trim()
            .slice(0, 320)
        : 'Invalid constraint';
    throw new LogicError(message, 'syntax');
  } finally {
    parser.release();
  }
}

async function check(solver: Solver<'logic'>, deadline: number) {
  const remaining = Math.floor(deadline - performance.now());
  if (remaining <= 0) return 'timeout';
  solver.set('timeout', remaining);
  return solver.check();
}

function unknown(solver: Solver<'logic'>, status: 'unknown' | 'timeout'): Answer {
  return {
    status: 'unknown',
    verdict: 'unknown',
    reason: status === 'timeout' ? 'timeout' : solver.reasonUnknown() || 'unknown'
  };
}

export async function solve(input: Request): Promise<Answer> {
  const deadline = performance.now() + (input.timeout_ms ?? 5000);
  const p =
    input.tool === 'check_logic'
      ? logic(input)
      : input.tool === 'solve_schedule'
        ? schedule(input)
        : smt(input.smtlib);
  const terms = parse(p);
  const labels = p.assertions.map((a) => a.label);
  const solver = new ctx.Solver();
  try {
    const challenge = p.challenge ? terms.pop() : undefined;
    const equivalent = input.tool === 'check_logic' && input.equivalent_to !== undefined;
    const scheduling = input.tool === 'solve_schedule';
    solver.add(...terms);
    if (challenge) {
      if (terms.length) {
        const status = await check(solver, deadline);
        if (status === 'unknown' || status === 'timeout') return unknown(solver, status);
        if (status === 'unsat')
          return { status, verdict: 'inconsistent', unsat_core: await conflicts(terms, labels, deadline) };
      }
      solver.add(challenge);
      terms.push(challenge);
      labels.push(equivalent ? 'difference' : 'negated_claim');
    }
    const status = await check(solver, deadline);
    if (status === 'unknown' || status === 'timeout') return unknown(solver, status);
    if (status === 'unsat') {
      const verdict = challenge
        ? equivalent
          ? 'equivalent'
          : 'valid'
        : scheduling
          ? 'infeasible'
          : 'unsatisfiable';
      return { status, verdict, unsat_core: await conflicts(terms, labels, deadline) };
    }
    const model = solver.model();
    try {
      if (input.tool === 'solve_smtlib') return { status, verdict: 'satisfiable', model: model.toString() };
      const values = assignments(model, p);
      if (scheduling) return { status, verdict: 'feasible', schedule: timeline(input, values) };
      return {
        status,
        verdict: challenge ? (equivalent ? 'different' : 'counterexample') : 'satisfiable',
        assignments: values
      };
    } finally {
      model.release();
    }
  } finally {
    solver.release();
  }
}
