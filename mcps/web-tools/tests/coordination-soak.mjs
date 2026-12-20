#!/usr/bin/env node
// Linux-only, local loopback coordination exercise; does not contact a provider.
import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { mkdtemp, mkdir, readFile, readdir, stat, statfs, writeFile } from 'node:fs/promises';
import { homedir } from 'node:os';
import { join, resolve } from 'node:path';
import { performance } from 'node:perf_hooks';
import { createInterface } from 'node:readline';

function number(name, fallback, min, max) {
  const raw = process.env[name] ?? String(fallback);
  if (!/^\d+$/.test(raw) || +raw < min || +raw > max) throw Error(`Invalid ${name}`);
  return +raw;
}
const options = {
  seconds: number('SOAK_SECONDS', 30, 2, 3600),
  processes: number('SOAK_PROCESSES', 3, 3, 32),
  capacity: number('SOAK_CAPACITY', 3, 1, 10000),
  refillMs: number('SOAK_REFILL_MS', 1000, 1, 3600000),
  intervalMs: number('SOAK_INTERVAL_MS', 100, 10, 60000),
  sampleMs: number('SOAK_SAMPLE_MS', 1000, 100, 60000),
  ping: number('SOAK_PING', 0, 0, 1) === 1,
  resultBytes: number('SOAK_RESULT_BYTES', 0, 0, 1572864),
};
const binary = resolve(process.env.SOAK_BINARY ?? 'mcps/web-tools/target/debug/zero-web-tools');
const base = resolve(process.env.SOAK_BASE ?? homedir());
const children = new Set();
const sockets = new Set();
const counters = { calls: 0, admitted: 0, denied: 0, errors: 0, attempts: 0, restarts: 0 };
const samples = [];
const pingSamples = [];
const pingStats = { count: 0, errors: 0, totalMs: 0, maxMs: 0 };
let stopping = false;
let server;
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => {
  stopping = true;
  process.exitCode = signal === 'SIGINT' ? 130 : 143;
  for (const child of children) child.kill('SIGKILL');
});

class Participant {
  constructor(db, endpoint, jobsDb) {
    const env = {
      PATH: process.env.PATH ?? '/usr/bin:/bin', HOME: homedir(),
      WEB_TOOLS_ENABLED: 'web_search', WEB_TOOLS_DB: jobsDb,
      WEB_TOOLS_COORD_DB: db, WEB_TOOLS_COORD_GROUP: 'soak',
      WEB_TOOLS_RATE_LIMITS: JSON.stringify({ search: { scope: 'local-fixture', capacity: options.capacity, refill_ms: options.refillMs, max_wait_ms: 0 } }),
      SEARXNG_URL: endpoint,
    };
    this.child = spawn(binary, ['--stdio', '--tools=web_search'], { env, stdio: ['pipe', 'pipe', 'ignore'] });
    children.add(this.child);
    this.pending = new Map();
    this.nextId = 1;
    this.child.on('error', () => this.fail());
    this.child.on('exit', () => { children.delete(this.child); this.fail(); });
    this.child.stdin.on('error', () => this.fail());
    createInterface({ input: this.child.stdout }).on('line', line => {
      let message;
      try { message = JSON.parse(line); } catch { this.fail(); return; }
      const pending = this.pending.get(message.id);
      if (pending) { this.pending.delete(message.id); clearTimeout(pending.timer); pending.resolve(message); }
    });
  }
  fail() {
    for (const pending of this.pending.values()) { clearTimeout(pending.timer); pending.reject(Error('participant failed')); }
    this.pending.clear();
  }
  send(method, params) {
    return new Promise((resolve, reject) => {
      const id = this.nextId++;
      const timer = setTimeout(() => { this.pending.delete(id); reject(Error('participant response timed out')); }, 10000);
      this.pending.set(id, { resolve, reject, timer });
      this.child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n');
    });
  }
  async init() {
    const reply = await this.send('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'local-soak', version: '1' } });
    if (!reply.result) throw Error('participant initialization failed');
    this.child.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
  }
  async stop() {
    if (this.child.exitCode !== null || this.child.signalCode !== null) return;
    const exited = new Promise(resolve => this.child.once('exit', resolve));
    this.child.kill('SIGKILL');
    await exited;
  }
}

async function sample(db) {
  const processes = [];
  for (const child of children) {
    try {
      const text = await readFile(`/proc/${child.pid}/smaps_rollup`, 'utf8');
      const read = key => Number(text.match(new RegExp(`^${key}:\\s+(\\d+) kB`, 'm'))?.[1] ?? 0);
      processes.push({ pid: child.pid, rssKiB: read('Rss'), pssKiB: read('Pss') });
    } catch { /* process exited during sampling */ }
  }
  const files = [];
  for (const name of await readdir(db)) {
    try { files.push({ name, bytes: (await stat(join(db, name))).size }); } catch { /* raced with SQLite */ }
  }
  samples.push({ elapsedMs: Math.round(performance.now() - start), processes, files });
}
let start = performance.now();
let workspace;
try {
  if (process.platform !== 'linux') throw Error('Linux is required');
  await mkdir(base, { recursive: true });
  const fsType = Number((await statfs(base)).type);
  if ([0x01021994, 0x6969].includes(fsType)) throw Error('SOAK_BASE must be on local disk, not tmpfs or NFS');
  workspace = await mkdtemp(join(base, '.web-tools-soak-'));
  const db = join(workspace, 'coordination.sqlite');
  const bodyPrefix = '{"results":[{"url":"https://example.org/","title":"Local fixture"}],"padding":"';
  const bodySuffix = '"}';
  const body = bodyPrefix + 'x'.repeat(Math.max(0, options.resultBytes - bodyPrefix.length - bodySuffix.length)) + bodySuffix;
  server = createServer((req, res) => {
    counters.attempts++;
    req.resume();
    res.writeHead(200, { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(body), Connection: 'close' });
    res.end(body);
  });
  server.on('connection', socket => { sockets.add(socket); socket.on('close', () => sockets.delete(socket)); });
  await new Promise((resolve, reject) => { server.once('error', reject); server.listen(0, '127.0.0.1', resolve); });
  const endpoint = `http://127.0.0.1:${server.address().port}/search`;
  const boundStart = performance.now();
  const wallStart = Date.now();
  const participants = Array.from({ length: options.processes }, (_, index) => new Participant(db, endpoint, join(workspace, `jobs-${index}.sqlite`)));
  await Promise.all(participants.map(p => p.init()));
  start = performance.now();
  const deadline = start + options.seconds * 1000;
  const sampler = (async () => {
    let next = 0;
    while (!stopping) {
      if (performance.now() >= next) { await sample(workspace); next = performance.now() + options.sampleMs; }
      await sleep(Math.min(500, Math.max(0, next - performance.now())));
    }
  })();
  await Promise.all(participants.map(async (original, index) => {
    let participant = original;
    let restarted = false;
    while (performance.now() < deadline && !stopping) {
      if (index === 0 && !restarted && performance.now() >= start + options.seconds * 500) {
        await participant.stop();
        participant = new Participant(db, endpoint, join(workspace, `jobs-${index}.sqlite`));
        participants[index] = participant;
        await participant.init();
        counters.restarts++;
        restarted = true;
      }
      counters.calls++;
      try {
        const search = participant.send('tools/call', { name: 'web_search', arguments: { query: 'local fixture' } });
        const ping = options.ping ? (async () => {
          const begin = performance.now();
          try {
            const reply = await participant.send('ping', {});
            if (!reply.result || reply.error) throw Error('ping failed');
            const latency = performance.now() - begin;
            pingStats.count++;
            pingStats.totalMs += latency;
            pingStats.maxMs = Math.max(pingStats.maxMs, latency);
            if (pingSamples.length < 10000) pingSamples.push({ elapsedMs: Math.round(begin - start), latencyMs: +latency.toFixed(3) });
          } catch { pingStats.errors++; }
        })() : Promise.resolve();
        const [reply] = await Promise.all([search, ping]);
        if (reply.result && reply.result.isError !== true) counters.admitted++;
        else if (/shared request-rate permit/i.test(JSON.stringify(reply))) counters.denied++;
        else counters.errors++;
      } catch { counters.errors++; break; }
      await sleep(Math.max(0, Math.min(options.intervalMs, deadline - performance.now())));
    }
  }));
  stopping = true;
  await sampler;
  const elapsedMs = performance.now() - start;
  const wallElapsedMs = Date.now() - wallStart;
  // Include initialization, shutdown skew, clock rounding and an extra refill.
  const boundWindowMs = Math.max(performance.now() - boundStart, wallElapsedMs) + 100;
  const upperBound = options.capacity + Math.ceil(boundWindowMs / options.refillMs) + 1;
  await Promise.all(participants.map(p => p.stop()));
  await sample(workspace);
  const pingSummary = { count: pingStats.count, errors: pingStats.errors, meanMs: pingStats.count ? +(pingStats.totalMs / pingStats.count).toFixed(3) : null, maxMs: pingStats.count ? +pingStats.maxMs.toFixed(3) : null, retainedSamples: pingSamples.length };
  const report = { options, resultBytes: Buffer.byteLength(body), elapsedMs: Math.round(elapsedMs), boundWindowMs: Math.ceil(boundWindowMs), upperBound, ...counters, ping: pingSummary, pingSamples, samples, note: 'RSS/PSS are sampled; SQLite journal files can disappear at shutdown.' };
  await writeFile(join(workspace, 'report.json'), JSON.stringify(report, null, 2) + '\n', { mode: 0o600 });
  console.log(JSON.stringify({ workspace, resultBytes: report.resultBytes, elapsedMs: report.elapsedMs, boundWindowMs: report.boundWindowMs, upperBound, ...counters, ping: pingSummary }, null, 2));
  if (counters.attempts > upperBound || counters.attempts !== counters.admitted || counters.errors || pingStats.errors || (options.ping && pingStats.count !== counters.calls) || counters.restarts !== 1 || counters.calls !== counters.admitted + counters.denied + counters.errors) process.exitCode = 1;
} catch (error) {
  console.error(`Soak failed: ${error.message}`);
  process.exitCode = 1;
} finally {
  stopping = true;
  for (const child of children) child.kill('SIGKILL');
  for (const socket of sockets) socket.destroy();
  if (server) await new Promise(resolve => server.close(resolve));
}
