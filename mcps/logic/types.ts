export type Sort = 'Bool' | 'Int' | 'Real';
export type Task = {
  name: string;
  duration: number;
  earliest?: number;
  latest?: number;
  resource?: string;
  after?: readonly string[];
};
export type Logic = {
  tool: 'check_logic';
  rules?: readonly string[];
  claim?: string;
  equivalent_to?: string;
  variables?: Record<string, Sort>;
};
export type Schedule = {
  tool: 'solve_schedule';
  tasks: readonly Task[];
  slot_start: number;
  slot_end: number;
};
export type Request = (Logic | Schedule | { tool: 'solve_smtlib'; smtlib: string }) & { timeout_ms?: number };
export type Answer = {
  status: 'sat' | 'unsat' | 'unknown';
  verdict:
    | 'satisfiable'
    | 'unsatisfiable'
    | 'inconsistent'
    | 'valid'
    | 'counterexample'
    | 'equivalent'
    | 'different'
    | 'feasible'
    | 'infeasible'
    | 'unknown';
  assignments?: Record<string, string>;
  model?: string;
  unsat_core?: string[];
  schedule?: { task: string; start: number; end: number }[];
  reason?: string;
};

export interface Problem {
  declarations: string[];
  assertions: { term: string; label: string }[];
  variables: Map<string, Sort>;
  // A claim is checked by searching for a falsifying assignment.
  challenge?: string;
}

export function problem(): Problem {
  return { declarations: [], assertions: [], variables: new Map() };
}
export function declare(p: Problem, name: string, sort: Sort) {
  p.variables.set(name, sort);
  p.declarations.push('(declare-const ' + name + ' ' + sort + ')');
}
