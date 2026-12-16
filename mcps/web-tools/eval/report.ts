import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { analyze, summary } from './score.ts';
import type { Grades, Run, Trial } from './types.ts';

export const digest = (data: string) => createHash('sha256').update(data).digest('hex');

export function save(dir: string, run: Run) {
  mkdirSync(dir, { recursive: true, mode: 0o700 });
  const write = (name: string, body: string) =>
    writeFileSync(join(dir, name), body, { flag: 'wx', mode: 0o600 });
  const raw = JSON.stringify(run, null, 2) + '\n';
  write('run.json', raw);
  const tasks = Object.fromEntries(
    run.trials.map((t) => [
      t.task.id,
      {
        prompt: t.task.prompt,
        rubric: t.task.rubric,
        notes: '',
        ...(run.mode === 'search'
          ? { hits: ranked(t).map((hit) => ({ ...hit, relevant: null, authoritative: null })) }
          : {
              success: null,
              claims: t.claims.map((c) => ({
                text: c.text,
                evidence: c.citations,
                supported: null,
                citations: c.citations.map(() => null)
              }))
            })
      }
    ])
  );
  write('review.json', JSON.stringify({ digest: digest(raw), tasks }, null, 2) + '\n');
  write('summary.json', JSON.stringify(report(dir), null, 2) + '\n');
}

const ranked = (trial: Trial) => trial.calls[0]?.results?.slice(0, 5) ?? [];
type Rating = { url: string; relevant: boolean; authoritative: boolean };

function reviews(dir: string, raw: string, run: Run) {
  const review = JSON.parse(readFileSync(join(dir, 'review.json'), 'utf8'));
  if (
    review?.digest !== digest(raw) ||
    !review.tasks ||
    Object.keys(review.tasks).length !== run.trials.length
  )
    throw new Error('Review does not match run. Check review.json.');
  const grades: Grades = {};
  const ratings: Record<string, Rating[]> = {};
  for (const trial of run.trials) {
    const id = trial.task.id;
    const row = review.tasks[id];
    if (run.mode === 'search') {
      const results = ranked(trial);
      const hits: Rating[] = row?.hits;
      if (
        !Array.isArray(hits) ||
        hits.length !== results.length ||
        hits.some((h, i) => h?.url !== results[i].url)
      )
        throw new Error('Invalid search review for ' + id);
      if (hits.length && hits.every((h) => h.relevant === null && h.authoritative === null)) continue;
      if (hits.some((h) => typeof h.relevant !== 'boolean' || typeof h.authoritative !== 'boolean'))
        throw new Error('Incomplete search review for ' + id);
      ratings[id] = hits;
      continue;
    }
    if (!row || !Array.isArray(row.claims)) throw new Error('Missing review for ' + id);
    if (row.success !== null) grades[id] = row;
  }
  return { grades, ratings };
}

export function report(dir: string) {
  const raw = readFileSync(join(dir, 'run.json'), 'utf8');
  const run: Run = JSON.parse(raw);
  if (run.version !== 1 || !run.trials?.length) throw new Error('Invalid run');
  const searchOnly = run.mode === 'search';
  const { grades, ratings } = reviews(dir, raw, run);
  const measure = (rows: Trial[]) => {
    const scored = rows.filter((t) => ratings[t.task.id]);
    const hits = scored.flatMap((t) => ratings[t.task.id]);
    const denominator = 5 * scored.length;
    return {
      ...summary(rows, grades, searchOnly),
      rankedReviews: scored.length,
      precisionAt5: denominator ? hits.filter((h) => h.relevant).length / denominator : null,
      authoritativeAt5: denominator
        ? hits.filter((h) => h.relevant && h.authoritative).length / denominator
        : null
    };
  };
  const { trials, ...metadata } = run;
  const groups = Object.groupBy(trials, (t) => t.task.group);
  return {
    ...metadata,
    metrics: measure(trials),
    groups: Object.fromEntries(Object.entries(groups).map(([group, rows]) => [group, measure(rows!)])),
    tasks: trials.map((t) => ({
      id: t.task.id,
      ms: t.ms,
      calls: t.calls.length,
      turns: t.turns,
      error: t.error,
      ...analyze(t),
      success: grades[t.task.id]?.success,
      rankedReview: !!ratings[t.task.id]
    }))
  };
}

type Report = ReturnType<typeof report>;
export function compare(before: Report, after: Report) {
  const ids = (r: Report) =>
    r.tasks
      .map((t) => t.id)
      .sort()
      .join(',');
  if (
    before.mode !== after.mode ||
    before.suite !== after.suite ||
    ids(before) !== ids(after) ||
    before.date !== after.date
  )
    throw new Error('Comparison requires matching mode, suite, task IDs and evaluation date');
  const reviewed = (r: Report) =>
    r.tasks
      .filter((t) => t.success !== undefined || t.rankedReview)
      .map((t) => t.id)
      .sort()
      .join(',');
  if (reviewed(before) !== reviewed(after)) throw new Error('Reviewed task IDs must match');
  const changes: Record<string, number | null> = {};
  for (const key of Object.keys(before.metrics) as (keyof Report['metrics'])[]) {
    const a = before.metrics[key],
      b = after.metrics[key];
    changes[key] = a === null || b === null ? null : b - a;
  }
  return changes;
}
