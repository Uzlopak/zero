import { LogicError } from './errors.ts';
import { declare, problem, type Schedule } from './types.ts';

function time(n: number) {
  if (!Number.isSafeInteger(n) || n < 0 || n > 1_000_000_000)
    throw new LogicError('Times must be integers from 0 to 1000000000');
  return n;
}

export function schedule(input: Schedule) {
  const { tasks, slot_start, slot_end } = input;
  if (!tasks.length || tasks.length > 32 || time(slot_start) >= time(slot_end))
    throw new LogicError('Supply 1 to 32 tasks and a positive scheduling window');
  const ids = new Map(tasks.map((task, i) => [task.name, i]));
  if (ids.size !== tasks.length) throw new LogicError('Task names must be unique');
  const p = problem();
  // Only generated symbols enter SMT. Human names stay in the response.
  const end = (i: number) => '(+ t' + i + ' ' + time(tasks[i].duration) + ')';
  const before = (i: number, j: number) => '(<= ' + end(i) + ' t' + j + ')';
  tasks.forEach((task, i) => {
    if (!task.name.trim() || !time(task.duration) || task.resource?.trim() === '')
      throw new LogicError('Use nonempty names and positive durations');
    declare(p, 't' + i, 'Int');
    const start = Math.max(slot_start, time(task.earliest ?? slot_start));
    const stop = Math.min(slot_end, time(task.latest ?? slot_end));
    p.assertions.push({
      label: 'window: ' + task.name,
      term: '(and (>= t' + i + ' ' + start + ') (<= ' + end(i) + ' ' + stop + '))'
    });
    for (const name of task.after ?? []) {
      const j = ids.get(name);
      if (j === undefined || i === j) throw new LogicError('Expected a different existing predecessor task');
      p.assertions.push({ label: 'before: ' + name + ' / ' + task.name, term: before(j, i) });
    }
    for (let j = 0; j < i; j++) {
      if ((task.resource ?? 'default') !== (tasks[j].resource ?? 'default')) continue;
      p.assertions.push({
        label: 'exclusive: ' + tasks[j].name + ' / ' + task.name,
        term: '(or ' + before(j, i) + ' ' + before(i, j) + ')'
      });
    }
  });
  return p;
}

export function timeline(input: Schedule, values: Record<string, string>) {
  return input.tasks
    .map(({ name, duration }, i) => {
      const start = Number(values['t' + i]);
      if (!Number.isSafeInteger(start)) throw new LogicError('Invalid start time from solver', 'engine');
      return { task: name, start, end: start + duration };
    })
    .sort((a, b) => a.start - b.start || a.end - b.end);
}
