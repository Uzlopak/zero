import test from 'node:test';
import assert from 'node:assert/strict';
import { LogicWorker } from './worker.ts';
import { smt } from './smt.ts';

test('truth tables independently check entailment, witnesses and equivalence', async (t) => {
  const solver = new LogicWorker();
  t.after(() => solver.close());
  const table = Array.from({ length: 8 }, (_, n) => ({ a: !!(n & 1), b: !!(n & 2), c: !!(n & 4) }));
  type Row = (typeof table)[number];
  const forms: [string, (r: Row) => boolean][] = [
    ['a -> b -> c', ({ a, b, c }) => !a || !b || c],
    ['!a || !b || c', ({ a, b, c }) => !a || !b || c],
    ['a and b or c', ({ a, b, c }) => (a && b) || c],
    ['(a xor b) <-> c', ({ a, b, c }) => (a !== b) === c],
    ['a xor (b and c)', ({ a, b, c }) => a !== (b && c)],
    ['a or not a', () => true],
    ['b and !b', () => false]
  ];
  for (const [claim, left] of forms) {
    for (const [other, right] of forms) {
      const answer = await solver.run({ tool: 'check_logic', claim, equivalent_to: other });
      const different = table.some((row) => left(row) !== right(row));
      assert.equal(answer.verdict, different ? 'different' : 'equivalent', claim + ' vs ' + other);
      if (different) {
        const row = table.find((row) =>
          Object.entries(answer.assignments!).every(([name, x]) => String(row[name as keyof Row]) === x)
        );
        assert.ok(row);
        assert.notEqual(left(row), right(row));
      }
    }
    const answer = await solver.run({ tool: 'check_logic', rules: ['a', 'b'], claim });
    assert.equal(answer.verdict, table.filter((r) => r.a && r.b).every(left) ? 'valid' : 'counterexample');
  }
});

test('rejects unsafe widths, excessive nesting and session control commands before reaching Z3', () => {
  for (const s of [
    '(assert true)(pop)',
    '(assert true)(echo "bad")',
    '(assert true)(set-option :produce-proofs true)',
    '(declare-const x (_ BitVec 4097))(assert true)',
    '(assert (= (_ bv0 5000) (_ bv1 5000)))',
    '(assert true)(check-sat)(get-model)(get-model)',
    '(assert true)'.repeat(513),
    '(assert ' + '(not '.repeat(65) + 'false' + ')'.repeat(66)
  ])
    assert.throws(() => smt(s), Error, s.slice(0, 55));
});

test('timeouts return unknown and queued work continues after enforced worker termination', async (t) => {
  const solver = new LogicWorker(0);
  t.after(() => solver.close());
  const timeout = solver.run({ tool: 'check_logic', claim: 'p', timeout_ms: 1 });
  const after = solver.run({ tool: 'check_logic', claim: 'p or not p' });
  assert.deepEqual(await timeout, { status: 'unknown', verdict: 'unknown', reason: 'timeout' });
  assert.equal((await after).verdict, 'valid');
  const result = await solver.run({
    tool: 'solve_schedule',
    slot_start: 0,
    slot_end: 32,
    tasks: Array.from({ length: 32 }, (_, i) => ({ name: 'task' + i, duration: 1 })),
    timeout_ms: 1
  });
  assert.equal(result.verdict, 'unknown');
  assert.equal(result.reason, 'timeout');
  await assert.rejects(solver.run({ tool: 'check_logic', claim: 'a', timeout_ms: 0 }), /timeout_ms/);
});

test('oversubscribed and closed queues settle every request', async () => {
  const solver = new LogicWorker();
  const req = { tool: 'check_logic', claim: 'p' } as const;
  const pending = Array.from({ length: 9 }, () => solver.run(req));
  await assert.rejects(solver.run(req), /busy/);
  solver.close();
  const settled = await Promise.allSettled(pending);
  assert.ok(settled.every((r) => r.status === 'rejected' && r.reason.code === 'cancelled'));
});

test('integer schedules honor dependent tasks on separate resources and reject cycles', async (t) => {
  const w = new LogicWorker();
  t.after(() => w.close());
  const solve = (after: string[]) =>
    w.run({
      tool: 'solve_schedule',
      slot_start: 0,
      slot_end: 20,
      tasks: [
        { name: 'a', duration: 10, after, resource: 'R1' },
        { name: 'b', duration: 10, after: ['a'], resource: 'R2' }
      ]
    });
  assert.deepEqual((await solve([])).schedule, [
    { task: 'a', start: 0, end: 10 },
    { task: 'b', start: 10, end: 20 }
  ]);
  const conflict = await solve(['b']);
  assert.equal(conflict.verdict, 'infeasible');
  assert.ok(conflict.unsat_core?.some((rule) => rule.startsWith('before')));
});
