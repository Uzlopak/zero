#!/usr/bin/env node
// Explicit opt-in only: either a local mock or the operator-provided endpoint.
import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { open, readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { createInterface } from 'node:readline';
import { setTimeout as sleep } from 'node:timers/promises';
import { performance } from 'node:perf_hooks';

const usage = 'Usage: node tests/search-eval.mjs --binary PATH --corpus PATH --output NEW_FILE [--mock] [--interval-ms 0..10000] [--timeout-seconds 1..120]; live mode requires SEARCH_EVAL_SEARXNG_URL';
const options = {};
for (let i = 2; i < process.argv.length; i++) {
  const key = process.argv[i];
  if (key === '--mock' && !options[key]) { options[key] = true; continue; }
  if (!['--binary', '--corpus', '--output', '--interval-ms', '--timeout-seconds'].includes(key) || !process.argv[i + 1] || options[key]) throw Error(usage);
  options[key] = process.argv[++i];
}
if (!options['--binary'] || !options['--corpus'] || !options['--output']) throw Error(usage);
function number(key, fallback, min, max) {
  const raw = options[key] ?? String(fallback);
  if (!/^\d+$/.test(raw)) throw Error('Invalid numeric option');
  const value = Number(raw);
  if (!Number.isSafeInteger(value) || value < min || value > max) throw Error('Numeric option is outside allowed bounds');
  return value;
}
const interval = number('--interval-ms', 1000, 0, 10000);
const timeout = number('--timeout-seconds', 60, 1, 120) * 1000;
let corpus;
try { corpus = JSON.parse(await readFile(resolve(options['--corpus']), 'utf8')); } catch { throw Error('Cannot read corpus JSON'); }
if (!Array.isArray(corpus?.queries) || corpus.queries.length < 1 || corpus.queries.length > 50) throw Error('Corpus must have 1–50 queries');
for (const item of corpus.queries) {
  if (typeof item?.query !== 'string' || item.query.trim().length === 0 || item.query.length > 1000 || !Array.isArray(item.expected_domains) || item.expected_domains.length < 1 || item.expected_domains.length > 10 || item.expected_domains.some(domain => typeof domain !== 'string' || domain.length > 253 || !/^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/i.test(domain))) throw Error('Invalid corpus entry');
}
let endpoint = process.env.SEARCH_EVAL_SEARXNG_URL;
if (!options['--mock']) {
  try { const url = new URL(endpoint); if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password || url.hash) throw Error(); }
  catch { throw Error('Set SEARCH_EVAL_SEARXNG_URL to an HTTP(S) endpoint without userinfo or fragment'); }
}
const output = resolve(options['--output']);
const file = await open(output, 'wx', 0o600);
const evidence = { version: 1, started_utc: new Date().toISOString(), mode: options['--mock'] ? 'local_mock' : 'operator_endpoint', settings: { query_count: corpus.queries.length, interval_ms: interval, timeout_ms: timeout }, results: [], outcome: 'incomplete' };
let child, reader, provider, childExited = false, nextId = 1, failure;
const pending = new Map();
function failPending() {
  for (const entry of pending.values()) { clearTimeout(entry.timer); entry.reject(Error('transport')); }
  pending.clear();
}
function rpc(method, params, timeoutMs) {
  return new Promise((resolvePromise, reject) => {
    if (!child || childExited || child.stdin.destroyed) return reject(Error('transport'));
    const id = nextId++;
    const timer = setTimeout(() => { pending.delete(id); reject(Error('timeout')); }, timeoutMs);
    pending.set(id, { resolve: resolvePromise, reject, timer });
    child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n', error => {
      if (error && pending.has(id)) { clearTimeout(timer); pending.delete(id); reject(Error('transport')); }
    });
  });
}
function ranks(content, expected) {
  const domains = [];
  for (const card of content.split('\n\n---\n\n')) {
    const match = card.match(/^Title: [^\n]*\nURL: (https?:\/\/[^\s]+)\n/);
    if (match) { try { domains.push(new URL(match[1]).hostname.toLowerCase()); } catch {} }
  }
  return { result_count: domains.length, expected_domain_ranks: expected.map(expectedDomain => {
    const wanted = expectedDomain.toLowerCase();
    const index = domains.findIndex(domain => domain === wanted || domain.endsWith(`.${wanted}`));
    return index < 0 ? null : index + 1;
  }) };
}
try {
  if (options['--mock']) {
    provider = createServer((request, response) => {
      const query = new URL(request.url, 'http://127.0.0.1').searchParams.get('q');
      const item = corpus.queries.find(entry => entry.query === query);
      request.resume();
      response.writeHead(200, { 'content-type': 'application/json', connection: 'close' });
      response.end(JSON.stringify({ results: (item?.expected_domains ?? []).map(domain => ({ url: `https://${domain}/fixture`, title: 'Mock result', content: 'Local fixture' })) }));
    });
    provider.listen(0, '127.0.0.1');
    await once(provider, 'listening');
    endpoint = `http://127.0.0.1:${provider.address().port}/search`;
  }
  const env = { ...process.env };
  for (const key of Object.keys(env)) if (key.startsWith('WEB_TOOLS_')) delete env[key];
  delete env.MODEL_URL; delete env.MODEL_KEY; delete env.MODEL_NAME; delete env.SEARCH_EVAL_SEARXNG_URL;
  Object.assign(env, { WEB_TOOLS_DB: ':memory:', WEB_TOOLS_ENABLED: 'web_search', SEARXNG_URL: endpoint });
  if (options['--mock']) Object.assign(env, { HTTP_PROXY: '', HTTPS_PROXY: '', ALL_PROXY: '', NO_PROXY: '127.0.0.1', http_proxy: '', https_proxy: '', all_proxy: '', no_proxy: '127.0.0.1' });
  child = spawn(resolve(options['--binary']), ['--stdio'], { env, stdio: ['pipe', 'pipe', 'ignore'] });
  child.on('error', () => { childExited = true; failPending(); });
  child.on('exit', () => { childExited = true; failPending(); });
  child.stdin.on('error', failPending);
  reader = createInterface({ input: child.stdout });
  reader.on('line', line => {
    let message;
    try { message = JSON.parse(line); } catch { return; }
    const entry = pending.get(message.id);
    if (entry) { pending.delete(message.id); clearTimeout(entry.timer); entry.resolve(message); }
  });
  const init = await rpc('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'search-evaluation', version: '1' } }, 10000);
  if (!init.result) throw Error('initialization failed');
  child.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
  for (let index = 0; index < corpus.queries.length; index++) {
    const item = corpus.queries[index], start = performance.now();
    let record = { query_index: index + 1, outcome: 'transport_error', latency_ms: null, result_count: null, provider_http_status: null, expected_domain_ranks: item.expected_domains.map(() => null) };
    try {
      const reply = await rpc('tools/call', { name: 'web_search', arguments: { query: item.query, numResults: 10 } }, timeout);
      const result = reply.result;
      if (reply.error || result?.isError || typeof result?.content?.[0]?.text !== 'string') {
        record.outcome = 'provider_or_tool_error';
        const status = result?.content?.[0]?.text?.match(/^SearXNG returned HTTP (206|[45]\d\d)(?:[. (]|$)/)?.[1];
        if (status) record.provider_http_status = Number(status);
      }
      else {
        const scored = ranks(result.content[0].text, item.expected_domains);
        Object.assign(record, scored, { outcome: scored.result_count ? 'results' : 'empty' });
      }
    } catch (error) {
      record.outcome = error.message === 'timeout' ? 'timeout' : 'transport_error';
    }
    record.latency_ms = Math.round((performance.now() - start) * 1000) / 1000;
    evidence.results.push(record);
    // Do not continue while a timed-out request could still be active.
    if (['timeout', 'transport_error'].includes(record.outcome)) break;
    if (index + 1 < corpus.queries.length) await sleep(interval);
  }
  evidence.outcome = evidence.results.length === corpus.queries.length && !evidence.results.some(result => ['timeout', 'transport_error'].includes(result.outcome)) ? 'completed' : 'incomplete';
} catch {
  failure = true;
  evidence.outcome = 'failed';
  evidence.failure = 'setup or transport failed';
} finally {
  if (child && !childExited) {
    const exited = once(child, 'exit').catch(() => {});
    child.stdin.end();
    await Promise.race([exited, sleep(3000)]);
    if (!childExited) { child.kill('SIGKILL'); await Promise.race([exited, sleep(2000)]); }
  }
  reader?.close();
  if (provider?.listening) { provider.closeAllConnections(); await new Promise(resolveClose => provider.close(resolveClose)); }
  evidence.finished_utc = new Date().toISOString();
  await file.writeFile(JSON.stringify(evidence, null, 2) + '\n');
  await file.close();
}
if (failure) { console.error('Search evaluation failed; inspect the evidence file.'); process.exitCode = 1; }
else console.log(`Search evaluation ${evidence.outcome}; evidence file saved.`);
