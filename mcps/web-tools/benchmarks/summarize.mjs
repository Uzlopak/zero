import { readFile } from 'node:fs/promises';

const path = process.argv[2];
if (!path) throw new Error('Usage: node summarize.mjs RESULTS_JSON');
const result = JSON.parse(await readFile(path, 'utf8'));
function median(values) {
  const sorted = values.slice().sort((a, b) => a - b);
  const i = Math.floor(sorted.length / 2);
  return sorted.length % 2 ? sorted[i] : (sorted[i - 1] + sorted[i]) / 2;
}
function mib(values) { return Number((median(values) / 1024).toFixed(2)); }
function millis(values) { return Number(median(values).toFixed(2)); }
function maxSample(runs, phase, key) {
  const samples = runs.map(run => run[phase][key]).filter(Number.isFinite);
  return samples.length ? mib(samples) : null;
}
const summary = { date_utc: result.date_utc, cpu: result.cpu, node: result.node, kernel: result.kernel,
  rounds: result.settings.rounds, mcp: {}, extraction: {}, quality: {}, provider_calls: result.provider_calls };
for (const kind of ['typescript', 'rust', ...(result.mcp.rust_coordinated ? ['rust_coordinated'] : [])]) {
  const runs = result.mcp[kind];
  summary.mcp[kind] = {
    startup_ms: millis(runs.map(r => r.startup_ms)),
    search_first_ms: millis(runs.map(r => r.search_ms[0])),
    search_later_ms: millis(runs.map(r => median(r.search_ms.slice(1)))),
    research_ms: millis(runs.map(r => median(r.research_ms))),
    idle_rss_mib: mib(runs.map(r => r.idle.rss_kib)), idle_pss_mib: mib(runs.map(r => r.idle.pss_kib)),
    after_search_rss_mib: mib(runs.map(r => r.after_search.rss_kib)), after_search_pss_mib: mib(runs.map(r => r.after_search.pss_kib)),
    after_research_rss_mib: mib(runs.map(r => r.after_research.rss_kib)), after_research_pss_mib: mib(runs.map(r => r.after_research.pss_kib)),
    peak_rss_mib: mib(runs.map(r => r.after_research.peak_rss_kib)),
    active_search_max_pss_mib: maxSample(runs, 'active_search', 'max_pss_kib'),
    active_research_max_pss_mib: maxSample(runs, 'active_research', 'max_pss_kib'),
    active_sample_counts: runs.map(r => ({ search: r.active_search.count, research: r.active_research.count })),
    temporary_database_bytes: runs.map(r => r.files),
  };
  if (kind === 'rust_coordinated') continue;
  const extraction = result.extraction[kind];
  const elapsed = name => extraction.map(r => r.results.find(v => v.name === name).elapsed_ms);
  summary.extraction[kind] = {
    idle_rss_mib: mib(extraction.map(r => r.idle.rss_kib)), idle_pss_mib: mib(extraction.map(r => r.idle.pss_kib)),
    after_rss_mib: mib(extraction.map(r => r.memory.rss_kib)), after_pss_mib: mib(extraction.map(r => r.memory.pss_kib)),
    peak_rss_mib: mib(extraction.map(r => r.memory.peak_rss_kib)), active_max_pss_mib: maxSample(extraction, 'active', 'max_pss_kib'),
    active_sample_counts: extraction.map(r => r.active.count),
    article_ms: millis(elapsed('synthetic-article-1000')), table_ms: millis(elapsed('synthetic-table-4000')),
    all_fixtures_elapsed_ms: millis(extraction.map(r => r.results.reduce((n, fixture) => n + fixture.elapsed_ms, 0))),
  };
}
const quality = result.quality[0];
summary.quality = { fixtures: quality.length,
  same_outcome: quality.filter(q => q.same_success).length,
  successful_both: quality.filter(q => q.same_success && !q.both_error).length,
  both_error: quality.filter(q => q.both_error).length,
  same_error: quality.filter(q => q.same_error).length,
  exact_markdown: quality.filter(q => q.markdown_exact).length,
  whitespace_normalized_markdown: quality.filter(q => q.whitespace_normalized).length,
  exact_metadata: quality.filter(q => q.metadata_exact).length,
  markdown_differences: quality.filter(q => !q.markdown_exact && !q.both_error).map(q => q.name),
  metadata_differences: quality.filter(q => !q.metadata_exact && !q.both_error).map(q => q.name),
  captured_pages: quality.filter(q => q.name.startsWith('captured-')),
  rounds_consistent: result.quality.every(q => JSON.stringify(q) === JSON.stringify(quality)),
  mcp_rounds: result.mcp_quality,
  coordinator_rounds: result.coordinator_quality ?? null,
};
console.log(JSON.stringify(summary, null, 2));
