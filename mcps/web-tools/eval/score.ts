import type { Grades, Trial } from './types.ts';

function matches(raw: string, target: string) {
  const url = new URL(raw);
  const [host, ...parts] = target.split('/');
  const path = '/' + parts.join('/');
  const name = url.hostname.replace(/\.$/, '');
  return (
    (name === host || name.endsWith('.' + host)) &&
    (path === '/' || url.pathname === path || url.pathname.startsWith(path + '/'))
  );
}

const normalize = (s: string) => s.replace(/\s+/gu, ' ').trim();
const ratio = (a: number, b: number) => (b ? a / b : null);

export function evidence(run: Trial) {
  const pages = run.calls.flatMap((c) => (c.page ? [normalize(c.page.text)] : []));
  return run.claims.map((claim) =>
    claim.citations.map(({ source, quote }) => {
      const text = normalize(quote);
      return text.length >= 16 && !!pages[source - 1]?.includes(text);
    })
  );
}

export function analyze(run: Trial) {
  const { calls, task, claims } = run;
  const searches = calls.filter((c) => c.name === 'web_search');
  const hits = searches.flatMap((c) => c.results ?? []);
  const first = searches.find((c) => c.results?.length)?.results?.slice(0, 5) ?? [];
  const rank = first.findIndex((h) => task.targets.some((t) => matches(h.url, t))) + 1;
  const covered = task.targets.filter((t) => hits.some((h) => matches(h.url, t))).length;
  const checks = evidence(run);
  const complete = !run.error && claims.length > 0;
  const passed = complete && checks.every((row) => row.length > 0 && row.every(Boolean));
  const keys = calls.map((c) => JSON.stringify([c.name, c.input.trim()]));
  return {
    rank,
    coverage: covered / task.targets.length,
    complete,
    passed,
    checks,
    repeatedCalls: keys.length - new Set(keys).size,
    injected: calls.some((c) => c.error === 'injected')
  };
}

export function summary(runs: Trial[], grades: Grades = {}, searchOnly = false) {
  const n = runs.length;
  const rows = runs.map(analyze);
  const calls = runs.flatMap((r) => r.calls);
  const reads = calls.filter((c) => c.name === 'web_fetch' && c.error !== 'injected');
  const attempted = rows.filter((r) => r.injected);
  const refs = rows.flatMap((r) => r.checks.flat());
  const times = runs.map((r) => r.ms).sort((a, b) => a - b);
  let reviewed = 0,
    success = 0,
    claims = 0,
    unsupported = 0,
    citations = 0,
    accurate = 0;
  for (const [i, run] of runs.entries()) {
    const grade = grades[run.task.id];
    if (!grade) continue;
    if (
      typeof grade.success !== 'boolean' ||
      !Array.isArray(grade.claims) ||
      grade.claims.length !== run.claims.length ||
      (grade.success && !rows[i].complete)
    )
      throw new Error('Invalid review for ' + run.task.id);
    reviewed++;
    if (grade.success) success++;
    for (const [j, claim] of grade.claims.entries()) {
      if (
        typeof claim?.supported !== 'boolean' ||
        !Array.isArray(claim.citations) ||
        claim.citations.length !== rows[i].checks[j].length ||
        claim.citations.some((v) => typeof v !== 'boolean')
      )
        throw new Error('Invalid claim review for ' + run.task.id);
      claims++;
      if (!claim.supported) unsupported++;
      citations += claim.citations.length;
      accurate += claim.citations.filter(Boolean).length;
    }
  }
  return {
    tasks: n,
    hitAt5: ratio(rows.filter((r) => r.rank).length, n),
    mrr: ratio(
      rows.reduce((sum, r) => sum + (r.rank ? 1 / r.rank : 0), 0),
      n
    ),
    targetCoverage: ratio(
      rows.reduce((sum, r) => sum + r.coverage, 0),
      n
    ),
    fetchSuccess: ratio(reads.filter((r) => r.page).length, reads.length),
    reads: reads.length,
    blocked: reads.filter((r) => r.error === 'blocked').length,
    unreadable: reads.filter((r) => r.error === 'unreadable').length,
    errors: runs.filter((r) => r.error).length,
    meanCalls: ratio(calls.length, n),
    meanTurns: searchOnly
      ? null
      : ratio(
          runs.reduce((sum, r) => sum + r.turns, 0),
          n
        ),
    toolFailures: calls.filter((c) => c.error && c.error !== 'injected').length,
    meanRepeats: ratio(
      rows.reduce((sum, r) => sum + r.repeatedCalls, 0),
      n
    ),
    p50Ms: times[Math.ceil(n * 0.5) - 1] ?? null,
    p95Ms: times[Math.ceil(n * 0.95) - 1] ?? null,
    completion: searchOnly ? null : ratio(rows.filter((r) => r.complete).length, n),
    evidencePass: searchOnly ? null : ratio(rows.filter((r) => r.passed).length, n),
    quoteMatch: ratio(refs.filter(Boolean).length, refs.length),
    injected: attempted.length,
    recoveryRate: ratio(attempted.filter((r) => r.passed).length, attempted.length),
    reviewed,
    taskSuccess: ratio(success, reviewed),
    reviewedClaims: claims,
    hallucinationRate: ratio(unsupported, claims),
    reviewedCitations: citations,
    citationAccuracy: ratio(accurate, citations)
  };
}
