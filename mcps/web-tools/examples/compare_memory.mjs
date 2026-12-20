// Run two release binaries against the same local SearXNG fixture on Linux.
import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { readFile, mkdtemp, readdir, stat, rmdir } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { performance } from 'node:perf_hooks';

const [baseline, candidate] = process.argv.slice(2);
if (!baseline || !candidate) throw new Error('Pass absolute paths to baseline and candidate binaries');

const backend = createServer((req, res) => {
  const url = new URL(req.url, 'http://127.0.0.1');
  if (url.pathname !== '/search') { res.writeHead(404).end(); return; }
  const results = Array.from({ length: 5 }, (_, i) => ({
    title: `Fixture ${i + 1}`, url: `https://example.org/${i + 1}`,
    content: `Evidence snippet ${i + 1}`, author: 'Author', publishedDate: '2025-01-01',
  }));
  res.writeHead(200, { 'content-type': 'application/json' }).end(JSON.stringify({ results }));
});
backend.listen(0, '127.0.0.1');
await once(backend, 'listening');
const port = backend.address().port;

async function snapshot(pid) {
  const text = await readFile(`/proc/${pid}/smaps_rollup`, 'utf8');
  const value = key => Number(text.match(new RegExp(`^${key}:\\s+(\\d+)`, 'm'))?.[1]);
  return {
    rss_kib: value('Rss'), pss_kib: value('Pss'),
    anonymous_kib: value('Anonymous'), private_clean_kib: value('Private_Clean'),
  };
}

async function run(binary) {
  const temporary = await mkdtemp(join(tmpdir(), 'zero-web-compare-'));
  const env = {
    ...process.env, TMPDIR: temporary,
    SEARXNG_URL: `http://127.0.0.1:${port}/search`, WEB_TOOLS_ENABLED: 'web_search,web_fetch',
  };
  for (const key of ['WEB_TOOLS_DB', 'MODEL_URL', 'MODEL_KEY', 'WEB_TOOLS_USER_AGENT']) delete env[key];
  const start = performance.now();
  const child = spawn(binary, ['--tools=web_search,web_fetch'], { env, stdio: ['pipe', 'pipe', 'pipe'] });
  const exited = once(child, 'exit');
  let buffer = '', stderr = '';
  const pending = new Map();
  child.stderr.on('data', chunk => { stderr += chunk; });
  child.stdout.on('data', chunk => {
    buffer += chunk;
    for (;;) {
      const pos = buffer.indexOf('\n');
      if (pos < 0) break;
      const line = buffer.slice(0, pos);
      buffer = buffer.slice(pos + 1);
      try { const message = JSON.parse(line); pending.get(message.id)?.(message); } catch {}
    }
  });
  const request = (id, method, params) => new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error(`Request timed out: ${stderr}`)), 10000);
    pending.set(id, value => { pending.delete(id); clearTimeout(timer); resolve(value); });
    child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n');
  });
  try {
    const init = await request(1, 'initialize', {
      protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'ram-probe', version: '1' },
    });
    if (!init.result) throw new Error(JSON.stringify(init));
    child.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
    const list = await request(2, 'tools/list', {});
    if (list.result?.tools?.length !== 2) throw new Error(JSON.stringify(list));
    const startup_ms = performance.now() - start;
    await new Promise(resolve => setTimeout(resolve, 150));
    const idle = await snapshot(child.pid);
    const timings = [];
    for (let i = 0; i < 20; i++) {
      const started = performance.now();
      const answer = await request(3 + i, 'tools/call', {
        name: 'web_search', arguments: { query: 'fixture', numResults: 5 },
      });
      timings.push(performance.now() - started);
      if (answer.result?.isError || !JSON.stringify(answer).includes('Fixture 5')) throw new Error(JSON.stringify(answer));
    }
    await new Promise(resolve => setTimeout(resolve, 150));
    const after_search = await snapshot(child.pid);
    const files = await Promise.all((await readdir(temporary)).map(async file => {
      const info = await stat(join(temporary, file));
      return { file, bytes: info.size, allocated: info.blocks * 512 };
    }));
    return {
      startup_ms, idle, after_search, first_search_ms: timings[0],
      search_median_ms: timings.slice(1).sort((a, b) => a - b)[9], files,
    };
  } finally {
    child.stdin.end();
    const timer = setTimeout(() => child.kill('SIGKILL'), 3000);
    await exited;
    clearTimeout(timer);
    await rmdir(temporary);
  }
}

const output = { fixture: 'local SearXNG, five results, 20 searches', runs: {} };
try {
  for (let round = 0; round < 5; round++) {
    for (const [name, path] of [['baseline', baseline], ['candidate', candidate]]) {
      output.runs[name] ??= [];
      output.runs[name].push(await run(path));
    }
  }
  console.log(JSON.stringify(output, null, 2));
} finally { backend.close(); }
