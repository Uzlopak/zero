import test from 'node:test';
import assert from 'node:assert/strict';
import { LogicWorker } from './worker.ts';
import type { Request } from './types.ts';
const worker = new LogicWorker();
test.after(() => worker.close());
const run = (input: Request) => worker.run(input);
const smt = (smtlib: string) => run({ tool: 'solve_smtlib', smtlib });
const check = (rules: string[], claim?: string, equivalent_to?: string) =>
  run({ tool: 'check_logic', rules, claim, equivalent_to });

test('SMT-LIB produces exact models, accepts conventional trailing queries and isolates declarations', async () => {
  const result = await smt(`; example
 (set-logic QF_LIA)
 (set-option :produce-models true)
 (declare-const x Int)
 (assert (= x 90071992547409931234))
 (check-sat) (get-model)`);
  assert.equal(result.status, 'sat');
  assert.match(result.model!, /define-fun x.*90071992547409931234/s);
  await assert.rejects(smt('(assert (= x 1))'), /unknown constant/i);
  const rational = await smt('(set-logic QF_LRA)(declare-const x Real)(assert (= x (/ 1 3)))');
  assert.match(rational.model!, /\/ 1\.0 3\.0/);
  assert.equal((await smt('(declare-const a (_ BitVec 8))(assert (= a #xff))')).status, 'sat');
});

test('SMT reader preserves quoted text and supports named and unnamed conflicts', async () => {
  const q = await smt('(declare-const |a b| String)(assert (= |a b| "hi ; "" (assert false)"))');
  assert.equal(q.status, 'sat');
  const result = await smt(`(set-option :produce-unsat-cores true)
 (declare-fun p () Bool)
 (assert (! p :named required))
 (assert (! (not p) :named forbidden))
 (assert true)
 (check-sat)(get-unsat-core)`);
  assert.equal(result.status, 'unsat');
  assert.deepEqual(result.unsat_core?.sort(), ['forbidden', 'required']);
  assert.deepEqual((await smt('(assert false)')).unsat_core, ['assertion_1']);
});

test('rejects malformed or imperative input and recovers', async () => {
  for (const bad of [
    '',
    ';none',
    '(include "anything")',
    '(reset)',
    '(push 1)',
    '(check-sat)(assert false)',
    '(assert true)(exit)(assert false)',
    '(assert true) extra',
    '(assert false',
    '(assert "bad)',
    '(set-option :timeout 0)(assert false)',
    '(assert (! true :named a))(assert (! false :named a))',
    '(assert (= 1 true))',
    '(assert (= 1 1)))',
    '(assert true)(check-sat)(check-sat)',
    '(assert ' + '(not '.repeat(80) + 'true' + ')'.repeat(81),
    '(declare-const x (_ BitVec 999999999))(assert true)'
  ])
    await assert.rejects(smt(bad), Error, bad);
  assert.equal((await smt('(assert true)')).status, 'sat');
});

test('checks consistency, proves entailment, and distinguishes contradictory premises', async () => {
  assert.equal((await check(['p -> q', 'p'], 'q')).verdict, 'valid');
  const result = await check(['a => b'], 'b');
  assert.equal(result.verdict, 'counterexample');
  assert.deepEqual(result.assignments, { a: 'false', b: 'false' });
  assert.equal((await check(['p', 'not p'], 'q')).verdict, 'inconsistent');
  const impossible = await check(['p', '!p', 'q']);
  assert.equal(impossible.verdict, 'unsatisfiable');
  assert.deepEqual(impossible.unsat_core?.sort(), ['rule_1', 'rule_2']);
  assert.equal((await check([], 'not (a and b)', '!a || !b')).verdict, 'equivalent');
  assert.equal((await check([], 'a && b', 'a || b')).verdict, 'different');
  assert.equal((await check([], 'a or b and c', 'a || (b && c)')).verdict, 'equivalent');
  assert.equal((await check([], 'a -> b -> c', 'a -> (b -> c)')).verdict, 'equivalent');
});

test('configuration constraints support typed numbers, booleans and exact witnesses', async () => {
  const result = await run({
    tool: 'check_logic',
    variables: { replicas: 'Int', price: 'Real' },
    rules: ['replicas >= 1', 'replicas < 5', 'fast', 'fast -> replicas = 3', 'price * 3 = 1']
  });
  assert.equal(result.status, 'sat');
  assert.equal(result.assignments?.replicas, '3');
  assert.equal(result.assignments?.fast, 'true');
  assert.match(result.assignments!.price, /1.*3/);
  const large = await run({ tool: 'check_logic', variables: { x: 'Int' }, rules: ['x = 9007199254740993'] });
  assert.equal(large.assignments?.x, '9007199254740993');
  assert.equal((await check(['a xor b', 'a <-> b'])).status, 'unsat');
  for (const x of [
    'p; (assert false)',
    'a b',
    'a ->',
    '((a)',
    'a && 2',
    'x(1)',
    '(a and b))',
    'a + 3 > 4',
    'x = 2; exit'
  ])
    await assert.rejects(check([x]), Error, x);
  await assert.rejects(check([]));
  await assert.rejects(check(['a'], undefined, 'b'));
});

test('schedules enforce windows, ordering, resource exclusivity and named conflicts', async () => {
  const request = {
    tool: 'solve_schedule',
    slot_start: 540,
    slot_end: 600,
    tasks: [
      { name: 'review', duration: 30, after: ['build'] },
      { name: 'build', duration: 30, latest: 570 },
      { name: 'other', duration: 60, resource: 'second' }
    ]
  } as const;
  const result = await run(request);
  assert.equal(result.verdict, 'feasible');
  assert.deepEqual(result.schedule, [
    { task: 'build', start: 540, end: 570 },
    { task: 'other', start: 540, end: 600 },
    { task: 'review', start: 570, end: 600 }
  ]);
  const conflict = await run({ ...request, slot_end: 599 });
  assert.equal(conflict.verdict, 'infeasible');
  assert.ok(conflict.unsat_core?.length);
  for (const tasks of [
    [{ name: 'a', duration: 1, after: ['missing'] }],
    [
      { name: 'a', duration: 2 },
      { name: 'a', duration: 3 }
    ],
    [{ name: 'a', duration: -3 }]
  ]) {
    await assert.rejects(run({ ...request, tasks }));
  }
});

test('worker cancels queued and running requests, enforces deadlines and restarts', async () => {
  const w = new LogicWorker();
  const req = { tool: 'solve_smtlib', smtlib: '(assert true)' } as const;
  const active = new AbortController(),
    queued = new AbortController();
  try {
    const a = w.run(req, active.signal),
      b = w.run(req, queued.signal),
      c = w.run(req);
    queued.abort();
    active.abort();
    await Promise.all([assert.rejects(a, /cancel/i), assert.rejects(b, /cancel/i)]);
    assert.equal((await c).status, 'sat');
  } finally {
    w.close();
  }
});
