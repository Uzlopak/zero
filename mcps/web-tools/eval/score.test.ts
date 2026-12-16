import test from 'node:test';
import assert from 'node:assert/strict';
import { tasks } from './tasks.ts';
import { analyze, evidence, summary } from './score.ts';
import type { Trial } from './types.ts';

const task = {
  id: 'compare',
  group: 'comparison',
  prompt: 'Compare A and B.',
  query: 'A B',
  targets: ['a.test/docs', 'b.test'],
  rubric: 'Explain each option.'
};
const urls = [
  'https://a.test.evil.test/docs',
  'https://a.test/docs-old',
  'https://a.test/docs/start',
  'https://b.test/'
];
const quote = 'A carefully documented factual detail.';
const run: Trial = {
  task,
  calls: [
    {
      name: 'web_search',
      input: 'A B',
      ms: 3,
      results: urls.map((url) => ({ url, title: 'Example', snippet: 'Excerpt' }))
    },
    { name: 'web_fetch', input: urls[2], ms: 3, page: { url: urls[2], text: quote } },
    { name: 'web_fetch', input: urls[3], ms: 3, page: { url: urls[3], text: quote } }
  ],
  claims: [
    { text: 'A', citations: [{ source: 1, quote }] },
    { text: 'B', citations: [{ source: 2, quote }] }
  ],
  ms: 100,
  turns: 4
};

test('the task manifest covers six balanced groups with stable IDs and review criteria', () => {
  assert.equal(tasks.length, 36);
  assert.equal(new Set(tasks.map((t) => t.id)).size, 36);
  assert.equal(new Set(tasks.map((t) => t.prompt)).size, 36);
  const groups = Object.groupBy(tasks, (t) => t.group);
  assert.equal(Object.keys(groups).length, 6);
  for (const group of Object.values(groups)) assert.equal(group?.length, 6);
  for (const t of tasks) {
    assert(t.query && t.targets.length && t.rubric && /^[a-z0-9-]+$/.test(t.id));
    assert.equal(!!t.fault, t.group === 'recovery');
  }
});

test('ranking checks host and path boundaries and keeps unreviewed rates unknown', () => {
  const metrics = summary([run]);
  assert.equal(metrics.mrr, 1 / 3);
  assert.equal(metrics.hitAt5, 1);
  assert.equal(metrics.targetCoverage, 1);
  assert.equal(metrics.taskSuccess, null);
  assert.equal(metrics.hallucinationRate, null);
  assert.equal(metrics.citationAccuracy, null);
  assert.equal(metrics.recoveryRate, null);
  assert.equal(metrics.evidencePass, 1);
  assert.equal(metrics.p95Ms, 100);
});

test('quotes must occur in the cited body and each claimed source counts separately', () => {
  const bad = {
    ...run,
    claims: [
      {
        text: 'A',
        citations: [
          { source: 1, quote: 'A  carefully\ndocumented factual detail.' },
          { source: 2, quote: 'Invented evidence here.' },
          { source: 99, quote }
        ]
      }
    ]
  };
  assert.deepEqual(evidence(bad), [[true, false, false]]);
  assert.equal(summary([bad]).quoteMatch, 1 / 3);
  assert.equal(summary([bad]).evidencePass, 0);
  assert.equal(summary([{ ...run, claims: [] }]).evidencePass, 0);
  assert.equal(summary([{ ...run, claims: [{ text: 'Missing', citations: [] }] }]).evidencePass, 0);
});

test('reviewed claims determine accuracy and unsupported-claim rate independently of excerpts', () => {
  const grades = {
    compare: {
      success: false,
      claims: [
        { supported: true, citations: [true] },
        { supported: false, citations: [false] }
      ]
    }
  };
  const result = summary([run], grades);
  assert.equal(result.taskSuccess, 0);
  assert.equal(result.hallucinationRate, 0.5);
  assert.equal(result.citationAccuracy, 0.5);
  assert.equal(result.reviewed, 1);
  assert.throws(() => summary([run], { compare: { ...grades.compare, claims: [] } }), /review/i);
});

test('failed tasks stay in denominators and recovery requires a completed answer after a fault', () => {
  const failure: Trial = {
    ...run,
    task: { ...task, id: 'failure' },
    calls: [{ name: 'web_search', input: 'q', ms: 1, error: 'injected' }],
    claims: [],
    error: 'timeout',
    ms: 300
  };
  const recovered = { ...run, calls: [...failure.calls, ...run.calls] };
  const result = summary([recovered, failure]);
  assert.equal(result.hitAt5, 0.5);
  assert.equal(result.recoveryRate, 0.5);
  assert.equal(result.meanCalls, 2.5);
  assert.equal(result.meanTurns, 4);
  assert.equal(result.toolFailures, 0);
  assert.equal(result.completion, 0.5);
  assert.equal(result.p95Ms, 300);
  assert.equal(analyze(recovered).repeatedCalls, 0);
  assert.equal(summary([]).hitAt5, null);
});
