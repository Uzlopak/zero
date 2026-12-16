import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempDisposableSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { save, report, compare } from './report.ts';
import { tasks } from './tasks.ts';
import type { Run } from './types.ts';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const run: Run = {
  version: 1,
  mode: 'agent',
  node: '26',
  suite: 'fixture',
  label: 'run',
  date: '2026-01-01',
  started: 'start',
  trials: [{ task: tasks[0], calls: [], claims: [{ text: 'Example', citations: [] }], turns: 1, ms: 17 }]
};

test('local report validates the review against its run and avoids overwrites', () => {
  using tmp = mkdtempDisposableSync(join(tmpdir(), 'zero-eval-'));
  const dir = join(tmp.path, 'run');
  save(dir, run);
  assert.throws(() => save(dir, run));
  const path = join(dir, 'review.json');
  const review = JSON.parse(readFileSync(path, 'utf8'));
  assert.equal(report(dir).metrics.taskSuccess, null);
  review.tasks[tasks[0].id].success = false;
  assert.throws(() => reportAfter(), /review/i);
  function reportAfter() {
    writeFileSync(path, JSON.stringify(review));
    return report(dir);
  }
  review.tasks[tasks[0].id].claims[0].supported = false;
  assert.equal(reportAfter().metrics.hallucinationRate, 1);
  review.digest = 'wrong';
  assert.throws(() => reportAfter(), /review/i);
});

test('search review scores relevance separately from official host matches and penalizes empty ranks', () => {
  using tmp = mkdtempDisposableSync(join(tmpdir(), 'zero-eval-'));
  const dir = join(tmp.path, 'search');
  const hit = { url: 'https://nodejs.org/', title: 'Homepage', snippet: 'Home' };
  save(dir, {
    ...run,
    mode: 'search',
    trials: [
      {
        ...run.trials[0],
        claims: [],
        calls: [
          {
            name: 'web_search',
            input: 'node',
            ms: 1,
            results: [hit, { ...hit, url: 'https://example.test/' }]
          }
        ]
      }
    ]
  });
  const path = join(dir, 'review.json');
  const review = JSON.parse(readFileSync(path, 'utf8'));
  assert.equal(report(dir).metrics.precisionAt5, null);
  const [first, second] = review.tasks[tasks[0].id].hits;
  first.relevant = false;
  first.authoritative = true;
  second.relevant = true;
  second.authoritative = false;
  writeFileSync(path, JSON.stringify(review));
  const { metrics } = report(dir);
  assert.equal(metrics.hitAt5, 1);
  assert.equal(metrics.precisionAt5, 0.2);
  assert.equal(metrics.authoritativeAt5, 0);
  assert.equal(metrics.taskSuccess, null);
});

test('comparison refuses different task sets, modes and suite revisions', () => {
  using tmp = mkdtempDisposableSync(join(tmpdir(), 'zero-eval-'));
  function create(name: string, patch: Partial<Run> = {}) {
    const dir = join(tmp.path, name);
    save(dir, { ...run, ...patch });
    return report(dir);
  }
  const original = create('original');
  assert.equal(compare(original, create('copy')).completion, 0);
  assert.throws(() => compare(original, create('other', { mode: 'search' })), /match/);
  assert.throws(() => compare(original, create('changed', { suite: 'new' })), /match/);
  assert.throws(
    () => compare(original, create('different', { trials: [{ ...run.trials[0], task: tasks[1] }] })),
    /match/
  );
});

test('smoke mode ignores real endpoints and keys and exercises both recovery paths', () => {
  using tmp = mkdtempDisposableSync(join(tmpdir(), 'zero-eval-'));
  const dir = join(tmp.path, 'smoke');
  const cli = fileURLToPath(new URL('./main.ts', import.meta.url));
  function launch(...args: string[]) {
    return spawnSync(process.execPath, [cli, ...args], {
      encoding: 'utf8',
      timeout: 15000,
      env: { ...process.env, MODEL_URL: 'invalid', SEARXNG_URL: 'invalid', MODEL_KEY: 'private-key' }
    });
  }
  const result = launch('smoke', '--out', dir);
  assert.equal(result.status, 0, result.stderr);
  const saved = readFileSync(join(dir, 'run.json'), 'utf8');
  assert(!saved.includes('private-key'));
  const data = report(dir);
  assert.equal(data.metrics.tasks, 3);
  assert.equal(data.metrics.injected, 2);
  assert.equal(data.metrics.recoveryRate, 1);
  assert.equal(data.metrics.evidencePass, 1);
  assert.equal(launch('report', dir).status, 0);
  assert.equal(launch('agent', '--task', 'invalid').status, 1);
  assert.equal(launch('smoke', '--out', dir).status, 1);
});
