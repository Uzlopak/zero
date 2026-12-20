#!/usr/bin/env node
// Opt-in local probe; no network destinations other than the loopback fixture.
import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { open, mkdtemp, readFile, rm, stat, statfs } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';
import { createInterface } from 'node:readline';
import { setTimeout as sleep } from 'node:timers/promises';
import { performance } from 'node:perf_hooks';

const usage = 'Usage: node tests/job-load.mjs --binary PATH --output NEW_FILE [--seconds 2..600] [--concurrency 1..4] [--ping-ms 20..10000] [--job-interval-ms 20..10000]';
const args = process.argv.slice(2);
const options = {};
for (let i = 0; i < args.length; i += 2) {
  const key = args[i];
  if (!['--binary', '--output', '--seconds', '--concurrency', '--ping-ms', '--job-interval-ms'].includes(key) || !args[i + 1] || options[key]) throw Error(usage);
  options[key] = args[i + 1];
}
if (!options['--binary'] || !options['--output']) throw Error(usage);
function number(key, fallback, min, max) {
  const raw = options[key] ?? String(fallback);
  if (!/^\d+$/.test(raw)) throw Error(`${key} must be an integer`);
  const value = Number(raw);
  if (!Number.isSafeInteger(value) || value < min || value > max) throw Error(`${key} must be ${min}..${max}`);
  return value;
}
const seconds = number('--seconds', 10, 2, 600);
const concurrency = number('--concurrency', 2, 1, 4);
const pingMs = number('--ping-ms', 100, 20, 10000);
const jobIntervalMs = number('--job-interval-ms', 100, 20, 10000);
const binary = resolve(options['--binary']);
const output = resolve(options['--output']);
const file = await open(output, 'wx', 0o600);
const evidence = { version: 1, started_utc: new Date().toISOString(), binary, parameters: { seconds, concurrency, ping_ms: pingMs, job_interval_ms: jobIntervalMs }, platform: process.platform, model_status: 503, counts: { jobs_started: 0, job_failed: 0, job_completed: 0, job_cancelled: 0, job_running: 0, job_other: 0, tool_errors: 0, jsonrpc_errors: 0, rpc_errors: 0, ping_errors: 0, model_requests: 0, search_requests: 0 }, ping_latency_ms: [], memory_samples: [], database_samples: [], outcome: 'incomplete' };
let directory, child, provider, reader;
const pending = new Map();
let nextId = 1, childExited = false;
const now = () => performance.now();
const elapsed = start => Math.round((now() - start) * 1000) / 1000;
function rejectPending(message) {
  for (const entry of pending.values()) { clearTimeout(entry.timer); entry.reject(Error(message)); }
  pending.clear();
}
function rpc(method, params, timeoutMs = 10000) {
  return new Promise((resolvePromise, reject) => {
    if (!child || childExited || child.stdin.destroyed) return reject(Error('server unavailable'));
    const id = nextId++;
    const timer = setTimeout(() => { pending.delete(id); reject(Error('RPC timeout')); }, timeoutMs);
    pending.set(id, { resolve: resolvePromise, reject, timer });
    const frame = JSON.stringify({ jsonrpc: '2.0', id, method, ...(params === undefined ? {} : { params }) }) + '\n';
    child.stdin.write(frame, error => {
      if (error && pending.has(id)) { clearTimeout(timer); pending.delete(id); reject(Error('stdin write failed')); }
    });
  });
}
async function sample(start) {
  let rssKb = null, pssKb = null;
  try { rssKb = Number((await readFile(`/proc/${child.pid}/status`, 'utf8')).match(/^VmRSS:\s+(\d+)/m)?.[1] ?? NaN); } catch {}
  try { pssKb = Number((await readFile(`/proc/${child.pid}/smaps_rollup`, 'utf8')).match(/^Pss:\s+(\d+)/m)?.[1] ?? NaN); } catch {}
  evidence.memory_samples.push({ elapsed_ms: elapsed(start), rss_kb: Number.isFinite(rssKb) ? rssKb : null, pss_kb: Number.isFinite(pssKb) ? pssKb : null });
  const sizes = {};
  for (const suffix of ['', '-journal', '-wal', '-shm']) {
    try { sizes[suffix || 'main'] = (await stat(join(directory, `jobs.sqlite3${suffix}`))).size; } catch { sizes[suffix || 'main'] = null; }
  }
  evidence.database_samples.push({ elapsed_ms: elapsed(start), bytes: sizes });
}
function stateFrom(response) {
  const result = response?.result;
  if (result?.structuredContent?.status) return result.structuredContent;
  try { return JSON.parse(result?.content?.[0]?.text ?? 'null'); } catch { return null; }
}
function recordState(state) {
  const key = { failed: 'job_failed', completed: 'job_completed', cancelled: 'job_cancelled', running: 'job_running' }[state?.status] ?? 'job_other';
  evidence.counts[key]++;
}
function summary(values) {
  const sorted = [...values].sort((a, b) => a - b);
  const at = p => sorted.length ? sorted[Math.ceil(sorted.length * p) - 1] : null;
  return { count: sorted.length, p50_ms: at(0.5), p95_ms: at(0.95), p99_ms: at(0.99), max_ms: sorted.at(-1) ?? null };
}
let failure;
try {
  const filesystem = await statfs(dirname(output));
  evidence.database_filesystem_type = `0x${filesystem.type.toString(16)}`;
  // Refuse the common RAM-backed Linux filesystems: this probe is for a disk DB.
  if ([0x01021994, 0x858458f6].includes(filesystem.type)) throw Error('Output directory is on tmpfs/ramfs; choose a disk-backed directory');
  directory = await mkdtemp(join(dirname(output), '.zero-job-load-'));
  provider = createServer((request, response) => {
    if (request.url?.startsWith('/model')) evidence.counts.model_requests++;
    else evidence.counts.search_requests++;
    request.resume();
    response.writeHead(503, { 'content-type': 'text/plain', 'connection': 'close' });
    response.end('controlled local failure');
  });
  provider.listen(0, '127.0.0.1');
  await once(provider, 'listening');
  const port = provider.address().port;
  const env = { ...process.env };
  for (const key of Object.keys(env)) if (key.startsWith('WEB_TOOLS_')) delete env[key];
  Object.assign(env, { WEB_TOOLS_DB: join(directory, 'jobs.sqlite3'), WEB_TOOLS_ENABLED: 'agent_tools', MODEL_URL: `http://127.0.0.1:${port}/model`, SEARXNG_URL: `http://127.0.0.1:${port}/search`, MODEL_KEY: '', MODEL_NAME: 'local-probe', HTTP_PROXY: '', HTTPS_PROXY: '', ALL_PROXY: '', NO_PROXY: '127.0.0.1', http_proxy: '', https_proxy: '', all_proxy: '', no_proxy: '127.0.0.1' });
  child = spawn(binary, ['--stdio', '--tools=agent_tools'], { env, stdio: ['pipe', 'pipe', 'ignore'] });
  child.on('error', () => { childExited = true; rejectPending('server spawn failed'); });
  child.on('exit', (code, signal) => { childExited = true; evidence.child_exit = { code, signal }; rejectPending('server exited'); });
  child.stdin.on('error', () => rejectPending('stdin failed'));
  reader = createInterface({ input: child.stdout });
  reader.on('line', line => {
    let message;
    try { message = JSON.parse(line); } catch { evidence.counts.rpc_errors++; return; }
    const entry = pending.get(message.id);
    if (entry) { pending.delete(message.id); clearTimeout(entry.timer); entry.resolve(message); }
  });
  const initialized = await rpc('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'job-load-probe', version: '1' } });
  if (!initialized.result) throw Error('initialization failed');
  child.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
  const start = now(), deadline = start + seconds * 1000;
  await sample(start);
  async function pinger() {
    while (now() < deadline && !childExited) {
      const sent = now();
      try { const reply = await rpc('ping'); if (!reply.result) throw Error('ping failed'); evidence.ping_latency_ms.push(elapsed(sent)); }
      catch { evidence.counts.ping_errors++; }
      await sleep(Math.max(0, Math.min(pingMs, deadline - now())));
    }
  }
  async function worker() {
    while (now() < deadline && !childExited) {
      evidence.counts.jobs_started++;
      try {
        const reply = await rpc('tools/call', { name: 'agent_run', arguments: { query: 'Local test objective', effort: 'minimal' } }, 12000);
        const state = stateFrom(reply);
        if (reply.error) evidence.counts.jsonrpc_errors++;
        if (!state?.status && reply.result?.isError) evidence.counts.tool_errors++;
        recordState(state);
      } catch { evidence.counts.rpc_errors++; }
      await sleep(Math.max(0, Math.min(jobIntervalMs, deadline - now())));
    }
  }
  async function sampler() {
    while (now() < deadline && !childExited) { await sleep(500); await sample(start); }
  }
  await Promise.all([pinger(), sampler(), ...Array.from({ length: concurrency }, worker)]);
  await sample(start);
  evidence.elapsed_ms = elapsed(start);
  evidence.ping_summary = summary(evidence.ping_latency_ms);
  const maximum = key => {
    const values = evidence.memory_samples.map(sample => sample[key]).filter(Number.isFinite);
    return values.length ? Math.max(...values) : null;
  };
  evidence.memory_summary = { peak_rss_kb: maximum('rss_kb'), peak_pss_kb: maximum('pss_kb'), final: evidence.memory_samples.at(-1) ?? null };
  evidence.database_final = evidence.database_samples.at(-1) ?? null;
  if (childExited) throw Error('server exited during load');
  if (evidence.counts.model_requests === 0) throw Error('no model requests reached the local fixture');
  evidence.outcome = 'completed';
} catch (error) {
  failure = error;
  evidence.outcome = 'failed';
  evidence.failure = error.message;
} finally {
  if (child && !childExited) {
    const exited = once(child, 'exit').catch(() => {});
    child.stdin.end();
    await Promise.race([exited, sleep(3000)]);
    if (!childExited) { child.kill('SIGKILL'); await Promise.race([exited, sleep(2000)]); }
  }
  reader?.close();
  if (provider?.listening) { provider.closeAllConnections(); await new Promise(resolveClose => provider.close(resolveClose)); }
  if (directory) await rm(directory, { recursive: true, force: true });
  evidence.finished_utc = new Date().toISOString();
  await file.writeFile(JSON.stringify(evidence, null, 2) + '\n');
  await file.close();
}
if (failure) { console.error(`Job load probe failed: ${failure.message}; evidence: ${output}`); process.exitCode = 1; }
else console.log(`Job load probe completed; evidence: ${output}`);
