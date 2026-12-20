// Offline comparison of production stdio servers and production extractors.
import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { mkdtemp, readFile, readdir, rm, stat, writeFile } from 'node:fs/promises';
import { homedir, tmpdir } from 'node:os';
import { join, resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { performance } from 'node:perf_hooks';
import { cpus, release as kernelRelease } from 'node:os';

const dir = dirname(fileURLToPath(import.meta.url));
const [tsArg, rustArg, extractorArg, dnsArg, outputArg] = process.argv.slice(2);
if (!tsArg || !rustArg || !extractorArg || !dnsArg || !outputArg) {
  throw new Error('Usage: node compare.mjs TYPESCRIPT_SOURCE RUST_SERVER RUST_EXTRACTOR OFFLINE_DNS_SO OUTPUT_JSON');
}
const ts = resolve(tsArg), rust = resolve(rustArg), extractor = resolve(extractorArg), dns = resolve(dnsArg), output = resolve(outputArg);
const rounds = Number(process.env.ZERO_BENCH_ROUNDS ?? '3');
if (!Number.isInteger(rounds) || rounds < 1 || rounds > 10) throw new Error('ZERO_BENCH_ROUNDS must be an integer from 1 to 10');
const coordinated = process.env.ZERO_BENCH_COORDINATED === '1';
const sources = Array.from({ length: 3 }, (_, i) => ({
  title: `Fixture ${i + 1}`, url: `https://page-${i + 1}.invalid/article`,
  content: `Evidence excerpt ${i + 1} explains the fixture.`,
  publishedDate: '2025-01-02', author: `Author ${i + 1}`,
}));
let searchRequests = 0, modelRequests = 0;
const backend = createServer(async (req, res) => {
  res.setHeader('content-type', 'application/json');
  if (req.url.startsWith('/search')) {
    searchRequests++;
    res.end(JSON.stringify({ results: sources }));
    return;
  }
  if (req.url !== '/model') { res.writeHead(404).end(); return; }
  modelRequests++;
  let body = '';
  for await (const chunk of req) body += chunk;
  const request = JSON.parse(body);
  const content = request.messages[0].content.includes('queries')
    ? { queries: ['fixture'] }
    : { text: 'The fixture is supported [1].', sourceIds: [1] };
  res.end(JSON.stringify({ choices: [{ message: { content: JSON.stringify(content) } }] }));
});
backend.listen(0, '127.0.0.1');
await once(backend, 'listening');
const port = backend.address().port;

function safeEnv(extra) {
  return { PATH: process.env.PATH ?? '/usr/bin:/bin', LANG: 'C.UTF-8', ...extra, LD_PRELOAD: dns };
}
async function snapshot(pid) {
  const [smaps, status] = await Promise.all([
    readFile(`/proc/${pid}/smaps_rollup`, 'utf8'), readFile(`/proc/${pid}/status`, 'utf8'),
  ]);
  const value = (text, key) => Number(text.match(new RegExp(`^${key}:\\s+(\\d+)`, 'm'))?.[1]);
  return { rss_kib: value(smaps, 'Rss'), pss_kib: value(smaps, 'Pss'), anonymous_kib: value(smaps, 'Anonymous'), peak_rss_kib: value(status, 'VmHWM') };
}
const settle = () => new Promise(resolve => setTimeout(resolve, 150));
function sampleWhileActive(pid) {
  let busy = false, stopped = false, pending = Promise.resolve();
  const samples = [];
  const timer = setInterval(() => {
    if (busy || stopped) return;
    busy = true;
    pending = snapshot(pid).then(value => samples.push(value)).catch(() => {}).finally(() => { busy = false; });
  }, 25);
  return async () => {
    stopped = true;
    clearInterval(timer);
    await pending;
    return { interval_ms: 25, count: samples.length,
      max_rss_kib: samples.length ? Math.max(...samples.map(s => s.rss_kib)) : null,
      max_pss_kib: samples.length ? Math.max(...samples.map(s => s.pss_kib)) : null };
  };
}
function processClient(command, args, env) {
  const child = spawn(command, args, { env, stdio: ['pipe', 'pipe', 'pipe'] });
  let buffer = '', stderr = '', serial = 0, dead;
  const pending = new Map();
  const exited = new Promise(resolve => child.once('exit', (code, signal) => {
    dead = { code, signal };
    for (const p of pending.values()) { clearTimeout(p.timer); p.reject(new Error(`child exited before reply: ${code}/${signal}; stderr: ${stderr}`)); }
    pending.clear();
    resolve();
  }));
  child.stderr.on('data', chunk => { if (stderr.length < 4096) stderr += chunk; });
  child.stdout.on('data', chunk => {
    buffer += chunk;
    for (;;) {
      const end = buffer.indexOf('\n');
      if (end < 0) break;
      const line = buffer.slice(0, end); buffer = buffer.slice(end + 1);
      let value;
      try { value = JSON.parse(line); } catch { continue; }
      const p = pending.get(value.id);
      if (p) { pending.delete(value.id); clearTimeout(p.timer); p.resolve(value); }
    }
  });
  function request(method, params, timeoutMs = 30000) {
    if (dead) throw new Error(`child exited: ${dead.code}/${dead.signal}`);
    const id = ++serial;
    const data = method ? { jsonrpc: '2.0', id, method, params } : { id, ...params };
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => { pending.delete(id); reject(new Error('benchmark request timed out')); }, timeoutMs);
      pending.set(id, { resolve, reject, timer });
      child.stdin.write(JSON.stringify(data) + '\n');
    });
  }
  async function close() {
    child.stdin.end();
    const timer = setTimeout(() => child.kill('SIGKILL'), 5000);
    await exited; clearTimeout(timer);
  }
  return { child, request, close };
}
function text(result) {
  if (result.error || result.result?.isError) throw new Error(`MCP call failed: ${JSON.stringify(result.error ?? result.result)}`);
  return result.result?.content?.[0]?.text;
}
async function mcpRun(kind) {
  const temporary = await mkdtemp(join(tmpdir(), 'zero-mcp-bench-'));
  // The coordinator intentionally rejects tmpfs and group-writable parents.
  // The user's home is a local, non-group-writable ancestor on this host.
  let coordinator = null;
  try {
    if (kind === 'rust_coordinated')
      coordinator = await mkdtemp(join(process.env.ZERO_BENCH_COORD_BASE ?? homedir(), '.zero-mcp-bench-coordinator-'));
  } catch (error) {
    await rm(temporary, { recursive: true, force: true });
    throw error;
  }
  const env = safeEnv({ WEB_TOOLS_DB: join(temporary, 'jobs.sqlite'), WEB_TOOLS_ENABLED: 'all',
    MODEL_URL: `http://127.0.0.1:${port}/model`, MODEL_NAME: 'fixture', SEARXNG_URL: `http://127.0.0.1:${port}/search` });
  if (kind === 'rust_coordinated') {
    env.WEB_TOOLS_COORD_DB = join(coordinator, 'coordinator.sqlite');
    env.WEB_TOOLS_COORD_GROUP = 'benchmark';
    const policy = { capacity: 10000, refill_ms: 1000, max_wait_ms: 0 };
    env.WEB_TOOLS_RATE_LIMITS = JSON.stringify({
      search: { scope: 'search', ...policy }, model: { scope: 'model', ...policy }, page: policy,
    });
  }
  for (const key of ['WEB_TOOLS_USER_AGENT', 'MODEL_KEY', 'WEB_TOOLS_TOKEN']) delete env[key];
  const command = kind === 'typescript' ? process.execPath : rust;
  const args = kind === 'typescript' ? [join(ts, 'main.ts'), '--stdio', '--tools=all'] : ['--stdio', '--tools=all'];
  const started = performance.now();
  const proc = processClient(command, args, env);
  try {
    const init = await proc.request('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'benchmark', version: '1' } });
    if (!init.result) throw new Error(`initialize failed: ${JSON.stringify(init.error)}`);
    proc.child.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
    const listed = await proc.request('tools/list', {});
    if (listed.result?.tools?.length !== 13) throw new Error('Unexpected tool count');
    const startup_ms = performance.now() - started;
    await settle(); const idle = await snapshot(proc.child.pid);
    const searches = [], searchTexts = [];
    const stopSearchSamples = sampleWhileActive(proc.child.pid);
    for (let i = 0; i < 10; i++) {
      const start = performance.now();
      const result = await proc.request('tools/call', { name: 'web_search', arguments: { query: 'fixture', numResults: 3 } });
      searches.push(performance.now() - start); searchTexts.push(text(result));
    }
    const active_search = await stopSearchSamples();
    await settle(); const after_search = await snapshot(proc.child.pid);
    const research = [], states = [];
    const stopResearchSamples = sampleWhileActive(proc.child.pid);
    for (let i = 0; i < 3; i++) {
      const start = performance.now();
      const result = await proc.request('tools/call', { name: 'agent_run', arguments: { query: 'fixture', effort: 'minimal' } });
      research.push(performance.now() - start);
      const body = text(result);
      const state = result.result.structuredContent ?? JSON.parse(body);
      if (state.status !== 'completed') throw new Error(`research did not complete: ${state.status}`);
      states.push({ text: state.output?.text, citations: state.output?.grounding?.map(r => r.url) });
    }
    const active_research = await stopResearchSamples();
    await settle(); const after_research = await snapshot(proc.child.pid);
    const files = [];
    for (const [label, directory] of [['jobs', temporary], ['coordinator', coordinator]]) {
      if (!directory) continue;
      for (const name of await readdir(directory)) {
        const file = await stat(join(directory, name));
        files.push({ name: `${label}/${name}`, bytes: file.size, allocated_bytes: file.blocks * 512 });
      }
    }
    return { startup_ms, idle, active_search, after_search, active_research, after_research, files, search_ms: searches, research_ms: research,
      search_first: searchTexts[0], search_consistent: searchTexts.every(t => t === searchTexts[0]), research_states: states };
  } finally {
    await proc.close();
    await rm(temporary, { recursive: true, force: true });
    if (coordinator) await rm(coordinator, { recursive: true, force: true });
  }
}
async function loadFixtures() {
  const root = resolve(dir, '../tests/fixtures/html');
  const names = (await readdir(root)).filter(n => n.endsWith('.html')).sort();
  const decode = bytes => new TextDecoder('utf-8', { fatal: true }).decode(bytes);
  const fixtures = await Promise.all(names.map(async name => ({ name, url: 'https://docs.test/guide', body: decode(await readFile(join(root, name))) })));
  const paragraph = 'Fixture evidence explains a documented behavior, with stable words and punctuation. ';
  fixtures.push({ name: 'synthetic-article-1000', url: 'https://docs.test/guide', body: `<title>Synthetic article</title><article><h1>Overview</h1>${Array.from({ length: 1000 }, (_, i) => `<p>Section ${i}. ${paragraph.repeat(2)}</p>`).join('')}</article>` });
  fixtures.push({ name: 'synthetic-table-4000', url: 'https://docs.test/guide', body: `<title>Synthetic table</title><article><h1>Table</h1><table><tr><th>Label</th><th>Value</th></tr>${Array.from({ length: 4000 }, (_, i) => `<tr><td>Item ${i}</td><td>Value ${i}</td></tr>`).join('')}</table></article>` });
  if (process.env.ZERO_BENCH_LIVE_DIR) {
    for (const [name, url] of [
      ['rust-book.html', 'https://doc.rust-lang.org/book/ch01-01-installation.html'],
      ['sqlite-when.html', 'https://www.sqlite.org/whentouse.html'],
      ['mdn-promise.html', 'https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise/resolve'],
    ]) fixtures.push({ name: `captured-${name}`, url, body: decode(await readFile(join(process.env.ZERO_BENCH_LIVE_DIR, name))) });
  }
  return fixtures;
}
async function extractionRun(kind, fixtures) {
  const env = safeEnv({ ZERO_TS_SOURCE: ts });
  const command = kind === 'typescript' ? process.execPath : extractor;
  const args = kind === 'typescript' ? [join(dir, 'extract-typescript.mjs')] : [];
  const proc = processClient(command, args, env);
  try {
    await proc.request(null, { ping: true });
    await settle(); const idle = await snapshot(proc.child.pid);
    // Both programs have loaded their modules; first-call latency includes
    // remaining lazy initialization on each process.
    const results = [];
    const stopSamples = sampleWhileActive(proc.child.pid);
    for (const fixture of fixtures) {
      const start = performance.now();
      const result = await proc.request(null, { url: fixture.url, type: 'text/html', body: fixture.body });
      results.push({ name: fixture.name, elapsed_ms: result.elapsed_ms, wall_ms: performance.now() - start, page: result.page, error: result.error });
    }
    const active = await stopSamples();
    await settle(); const memory = await snapshot(proc.child.pid);
    return { results, idle, active, memory };
  } finally { await proc.close(); }
}
function normalized(s) { return s?.replace(/\s+/gu, ' ').trim(); }
function tokenOverlap(reference, candidate) {
  const counts = text => {
    const result = new Map();
    for (const token of text.toLowerCase().match(/[\p{L}\p{N}]+/gu) ?? [])
      result.set(token, (result.get(token) ?? 0) + 1);
    return result;
  };
  const a = counts(reference), b = counts(candidate);
  let referenceCount = 0, candidateCount = 0, common = 0;
  for (const [token, count] of a) { referenceCount += count; common += Math.min(count, b.get(token) ?? 0); }
  for (const count of b.values()) candidateCount += count;
  return { token_recall_against_ts: referenceCount ? common / referenceCount : 1,
    token_precision_against_ts: candidateCount ? common / candidateCount : 1 };
}
function extractionQuality(a, b) {
  return a.map((left, i) => {
    const right = b[i];
    const bothError = !!left.error && !!right.error;
    return { name: left.name, both_error: bothError, same_error: bothError && left.error === right.error, same_success: !!left.page === !!right.page,
      markdown_exact: !!left.page && !!right.page && left.page.text === right.page.text,
      whitespace_normalized: !!left.page && !!right.page && normalized(left.page.text) === normalized(right.page.text),
      metadata_exact: !!left.page && !!right.page && JSON.stringify([left.page.title, left.page.author, left.page.published, left.page.links]) === JSON.stringify([right.page.title, right.page.author, right.page.published, right.page.links]),
      typescript_text_chars: left.page ? [...left.page.text].length : null,
      rust_text_chars: right.page ? [...right.page.text].length : null,
      typescript_links: left.page?.links.length ?? null, rust_links: right.page?.links.length ?? null,
      ...(left.page && right.page ? tokenOverlap(left.page.text, right.page.text) : {}),
    };
  });
}
const data = { date_utc: new Date().toISOString(), node: process.version, kernel: kernelRelease(), cpu: cpus()[0]?.model,
  fixture: 'local SearXNG and deterministic model; external DNS denied; extraction uses saved HTML and synthetic inputs',
  settings: { rounds, search_calls: 10, retained_research_calls: 3, sqlite: 'temporary on-disk files', cpu: 'caller affinity', dns: 'LD_PRELOAD blocks all non-loopback DNS',
    coordinated: coordinated ? 'Rust only: search/model/page buckets, capacity 10000, refill 1000 ms, no wait; unthrottled' : 'disabled' },
  mcp: { typescript: [], rust: [] }, extraction: { typescript: [], rust: [] }, quality: [] };
if (coordinated) data.mcp.rust_coordinated = [];
try {
  const fixtures = await loadFixtures();
  data.extraction_inputs = fixtures.map(f => ({ name: f.name, url: f.url, bytes: Buffer.byteLength(f.body) }));
  for (let i = 0; i < rounds; i++) {
    // Alternating order minimizes systematic warm-cache bias.
    const order = i % 2 ? ['rust', 'typescript'] : ['typescript', 'rust'];
    for (const kind of order) data.mcp[kind].push(await mcpRun(kind));
    if (coordinated) data.mcp.rust_coordinated.push(await mcpRun('rust_coordinated'));
    const runs = {};
    for (const kind of order) { runs[kind] = await extractionRun(kind, fixtures); data.extraction[kind].push(runs[kind]); }
    data.quality.push(extractionQuality(runs.typescript.results, runs.rust.results));
  }
  data.provider_calls = { search: searchRequests, model: modelRequests };
  data.mcp_quality = data.mcp.typescript.map((left, i) => {
    const right = data.mcp.rust[i];
    const urls = value => [...value.matchAll(/^URL: ([^\r\n]+)$/gm)].map(match => match[1]);
    const expected = sources.map(source => source.url);
    const validSearch = value => JSON.stringify(urls(value)) === JSON.stringify(expected);
    const expectedResearch = { text: 'The fixture is supported [1].', citations: [sources[0].url] };
    return {
      typescript_search_matches_fixture: validSearch(left.search_first),
      rust_search_matches_fixture: validSearch(right.search_first),
      search_text_exact: left.search_first === right.search_first,
      typescript_research_matches_fixture: left.research_states.every(s => JSON.stringify(s) === JSON.stringify(expectedResearch)),
      rust_research_matches_fixture: right.research_states.every(s => JSON.stringify(s) === JSON.stringify(expectedResearch)),
      research_evidence_equal: JSON.stringify(left.research_states) === JSON.stringify(right.research_states),
    };
  });
  if (coordinated) data.coordinator_quality = data.mcp.rust_coordinated.map((run, i) => ({
    search_text_matches_uncoordinated: run.search_first === data.mcp.rust[i].search_first,
    research_evidence_matches_uncoordinated: JSON.stringify(run.research_states) === JSON.stringify(data.mcp.rust[i].research_states),
  }));
  for (const kind of ['typescript', 'rust']) for (const round of data.extraction[kind])
    for (const result of round.results) { delete result.page; delete result.error; }
  await writeFile(output, JSON.stringify(data, null, 2) + '\n');
  console.log(`Wrote ${output}`);
} finally { backend.close(); }
