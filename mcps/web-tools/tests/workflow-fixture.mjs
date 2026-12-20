// Deterministic all-tools MCP workflow against test-only libtest servers.
// The fixture's loopback resolver is unavailable in production binaries.
import assert from 'node:assert/strict';
import { createServer as createHttpServer } from 'node:http';
import { createServer as createHttpsServer } from 'node:https';
import { createServer as createTcpServer } from 'node:net';
import { readFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { setTimeout as delay } from 'node:timers/promises';

const root = fileURLToPath(new URL('../../../', import.meta.url));
const packageRoot = process.env.MCP_CLIENT_PACKAGE_ROOT ?? resolve(root, 'mcps/web-tools');
const require = createRequire(resolve(packageRoot, 'package.json'));
const load = async name => import(pathToFileURL(require.resolve(name)).href);
const { Client, StreamableHTTPClientTransport } = await load('@modelcontextprotocol/client');
const { StdioClientTransport } = await load('@modelcontextprotocol/client/stdio');
assert(process.argv[2], 'Pass the libtest executable containing fetch::mcp_fixture::fixture_mcp_server');
const fixtureBinary = resolve(process.argv[2]);
const proxy = resolve(root, 'mcps/web-tools/tests/fixture-stdio-proxy.mjs');
const tlsRoot = resolve(root, 'mcps/web-tools/tests/fixtures/tls');
const cert = await readFile(resolve(tlsRoot, 'server.pem'));
const key = await readFile(resolve(tlsRoot, 'server-key.pem'));

const pageReads = [];
const providerCalls = [];
const summaries = [];
let modelFailure = 0;
let modelAnswer = 'A fact [1]';
let planningGate;
let phaseGates;
function deferred() {
  let release;
  const promise = new Promise(resolve => { release = resolve; });
  return { promise, release };
}
const pages = createHttpsServer({ cert, key }, async (req, res) => {
  pageReads.push({ path: req.url, auth: req.headers.authorization, cookie: req.headers.cookie });
  if (req.url === '/missing') { res.writeHead(404).end('private missing page'); return; }
  if (req.url === '/long') {
    const body = 'Context. '.repeat(1200) + 'The orbital period is 42 days.';
    res.writeHead(200, { 'content-type': 'text/plain' }).end(body); return;
  }
  if (req.url === '/target') {
    res.writeHead(200, { 'content-type': 'text/markdown' }).end('Target documentation for the runtime.'); return;
  }
  if (req.url === '/unicode') {
    res.writeHead(200, { 'content-type': 'text/plain' }).end('a😀b'); return;
  }
  if (req.url === '/page') {
    if (phaseGates) await phaseGates.page.promise;
    res.writeHead(200, { 'content-type': 'text/html' }).end('<title>Page title</title><meta name="author" content="Ada"><main><p>Useful evidence about the runtime. Install the library safely.</p><a href="/target">Target documentation</a></main>'); return;
  }
  res.writeHead(404).end();
});
pages.listen(0, '127.0.0.1');
await once(pages, 'listening');
const pagePort = pages.address().port;

const backend = createHttpServer(async (req, res) => {
  const url = new URL(req.url, 'http://fixture');
  providerCalls.push({ path: url.pathname, query: url.searchParams.toString(), auth: req.headers.authorization, cookie: req.headers.cookie });
  res.setHeader('content-type', 'application/json');
  if (url.pathname === '/search') {
    const query = url.searchParams.get('q');
    if (query === 'limited') { res.writeHead(429, { 'retry-after': '5' }).end('private search body'); return; }
    if (query === 'empty') { res.end(JSON.stringify({ results: [] })); return; }
    if (query === 'unavailable') { res.end(JSON.stringify({ results: [], unresponsive_engines: [['private engine', 'timeout']] })); return; }
    if (query === 'filtered outage') { res.end(JSON.stringify({ results: [{ url: 'https://outside.test/' }], unresponsive_engines: [['private engine', 'timeout']] })); return; }
    if (query === 'phase workflow' && phaseGates) await phaseGates.search.promise;
    if (query.includes('site:linkedin.com/in')) {
      res.end(JSON.stringify({ results: [{ url: 'https://www.linkedin.com/in/user', title: 'Profile', content: 'Person excerpt' }] })); return;
    }
    if (query === 'long guide') {
      res.end(JSON.stringify({ results: [{ url: 'https://public.test/long', title: 'Long guide', content: 'Long excerpt' }] })); return;
    }
    res.end(JSON.stringify({ results: [
      { url: 'https://public.test/page#anchor', title: 'Reference', content: 'Reference excerpt', publishedDate: '2025-10-10' },
      { url: 'https://public.test/page', title: 'Duplicate', content: 'duplicate excerpt' },
      { url: 'http://127.0.0.1/secret', title: 'Private', content: 'must not appear' },
    ] }));
    return;
  }
  if (url.pathname !== '/model') { res.writeHead(404).end(); return; }
  let raw = '';
  for await (const chunk of req) raw += chunk;
  if (modelFailure) { res.writeHead(modelFailure).end('private model body'); return; }
  const request = JSON.parse(raw);
  const task = request.messages[0].content;
  const input = JSON.parse(request.messages[1].content);
  let content;
  if (task.includes('Summarize the page')) {
    summaries.push(input);
    content = { text: 'Focused summary of the orbital period.' };
  } else if (task.includes('queries')) {
    if (planningGate) await planningGate.promise;
    content = { queries: [phaseGates ? 'phase workflow' : 'further reading'] };
  } else {
    if (phaseGates) await phaseGates.writing.promise;
    content = { text: modelAnswer, sourceIds: [1], structured: { value: 42 } };
  }
  res.end(JSON.stringify({ choices: [{ message: { content: JSON.stringify(content) } }] }));
});
backend.listen(0, '127.0.0.1');
await once(backend, 'listening');
const backendPort = backend.address().port;

async function freePort() {
  const socket = createTcpServer();
  socket.listen(0, '127.0.0.1');
  await once(socket, 'listening');
  const port = socket.address().port;
  await new Promise(done => socket.close(done));
  return port;
}
async function stopFixture(child) {
  if (!child || child.exitCode !== null || child.signalCode !== null) return;
  const exited = once(child, 'exit');
  const timer = setTimeout(() => child.kill('SIGKILL'), 3000);
  child.kill('SIGINT');
  try { await exited; } finally { clearTimeout(timer); }
}
const env = { ...process.env,
  ZERO_WEB_TEST_PAGE_PORT: String(pagePort), WEB_TOOLS_DB: ':memory:', WEB_TOOLS_ENABLED: 'all',
  WEB_TOOLS_ORIGIN: 'http://127.0.0.1:8080', WEB_TOOLS_TOKEN: 'mcp-fixture', WEB_TOOLS_USER_AGENT: '',
  SEARXNG_URL: `http://127.0.0.1:${backendPort}/search`, MODEL_URL: `http://127.0.0.1:${backendPort}/model`, MODEL_KEY: 'model-fixture',
};
for (const name of ['WEB_TOOLS_COORD_DB', 'WEB_TOOLS_COORD_GROUP', 'WEB_TOOLS_RATE_LIMITS']) delete env[name];

const used = new Set();
const schema = { type: 'object', properties: { value: { type: 'integer' } }, required: ['value'] };
let server;
try {
  for (const mode of ['stdio', 'http']) {
    const client = new Client({ name: `fixture-${mode}`, version: '1' });
    if (mode === 'stdio') {
      await client.connect(new StdioClientTransport({ command: process.execPath, args: [proxy, fixtureBinary], env }));
    } else {
      const port = await freePort();
      server = spawn(fixtureBinary, ['--exact', 'fetch::mcp_fixture::fixture_mcp_server', '--ignored', '--nocapture', '--quiet'], {
        env: { ...env, ZERO_WEB_TEST_FIXTURE_MODE: 'http', WEB_TOOLS_PORT: String(port) }, stdio: 'ignore',
      });
      let ready = false;
      for (let i = 0; i < 150; i++) {
        assert.equal(server.exitCode, null, 'HTTP fixture exited during startup');
        try { if ((await fetch(`http://127.0.0.1:${port}/mcp`, { method: 'OPTIONS' })).status === 204) { ready = true; break; } } catch {}
        await delay(50);
      }
      assert(ready, 'HTTP fixture did not become ready');
      await client.connect(new StreamableHTTPClientTransport(new URL(`http://127.0.0.1:${port}/mcp?tools=all`), {
        requestInit: { headers: { authorization: 'Bearer mcp-fixture', cookie: 'local=fixture' } },
      }));
    }
    try {
      const list = await client.listTools();
      assert.equal(list.tools.length, 13, mode);
      const call = async (name, args, fails = false, options) => {
        used.add(name);
        const result = await client.callTool({ name, arguments: args }, options);
        const text = result.content?.find(item => item.type === 'text')?.text;
        assert.equal(typeof text, 'string', `${mode}/${name}: no text`);
        assert.equal(!!result.isError, fails, `${mode}/${name}: ${text}`);
        if (result.structuredContent) assert.deepEqual(JSON.parse(text), result.structuredContent);
        return { result, text };
      };

      const beforeInvalid = [providerCalls.length, pageReads.length];
      for (const [name, args] of [
        ['web_search', { query: 42 }], ['web_search', { query: 'x', numResults: '2' }],
        ['web_search_advanced', { query: 'x', numResults: 2.5 }],
        ['web_search_advanced', { query: 'x', type: 'lite', subpages: 1 }],
        ['web_fetch', { urls: 'https://public.test/page' }],
        ['agent_run', { query: 'x', dataSources: [{ provider: 'private' }] }],
        ['deep_search', { objective: 'x', outputSchema: { $ref: 'https://untrusted.test/' } }],
      ]) await call(name, args, true);
      assert.deepEqual([providerCalls.length, pageReads.length], beforeInvalid, `${mode}: invalid input dispatched work`);

      assert.equal((await call('web_search', { query: 'empty' })).text, 'No search results found.');
      const limited = (await call('web_search', { query: 'limited' }, true)).text;
      assert.match(limited, /SearXNG.*429.*5 seconds/i); assert.doesNotMatch(limited, /private/);
      const unavailable = (await call('web_search', { query: 'unavailable' }, true)).text;
      assert.match(unavailable, /engines were unavailable/i); assert.doesNotMatch(unavailable, /private engine/);
      const filtered = (await call('web_search_advanced', {
        query: 'filtered outage', includeDomains: ['public.test'],
      }, true)).text;
      assert.match(filtered, /engines were unavailable/i);
      assert.doesNotMatch(filtered, /private engine|outside\.test/);
      const basic = (await call('web_search', { query: 'category:news Node releases' })).text;
      assert.match(basic, /Title: Reference\nURL: https:\/\/public\.test\/page\nPublished: 2025-10-10/);
      assert.doesNotMatch(basic, /Duplicate|127\.0\.0\.1/);
      const news = providerCalls.filter(c => c.path === '/search').at(-1);
      assert.equal(new URLSearchParams(news.query).get('categories'), 'news');
      assert.equal(new URLSearchParams(news.query).get('q'), 'Node releases');
      for (const type of ['fast', 'instant', 'lite']) {
        const card = (await call('web_search_advanced', { query: 'Node', type, numResults: 1 })).text;
        assert.match(card, /Reference excerpt/);
      }

      for (const name of ['web_fetch', 'crawling']) {
        const before = pageReads.length;
        const mixed = (await call(name, { urls: ['https://public.test/page#one', 'http://127.0.0.1/secret', 'https://public.test/page#two'] })).text;
        assert.match(mixed, /Useful evidence[\s\S]*Error fetching URL 2[\s\S]*Useful evidence/);
        assert.deepEqual(pageReads.slice(before).map(r => r.path), ['/page']);
        await call(name, { urls: ['http://127.0.0.1/secret'] }, true);
      }
      const unicode = (await call('web_fetch', { urls: ['https://public.test/unicode'], maxCharacters: 2 })).text;
      assert.match(unicode, /a😀$/); assert.doesNotMatch(unicode, /a😀b/);
      const beforeAuto = pageReads.length;
      const implicit = (await call('web_search_advanced', { query: 'Node', numResults: 1 })).text;
      const explicit = (await call('web_search_advanced', { query: 'Node', numResults: 1, type: 'auto' })).text;
      assert.equal(explicit, implicit);
      assert.match(explicit, /Useful evidence/);
      assert.deepEqual(pageReads.slice(beforeAuto).map(r => r.path), ['/page', '/page']);
      const beforeAdvanced = pageReads.length;
      const advanced = (await call('web_search_advanced', {
        query: 'Node', numResults: 1, includeDomains: ['public.test'], startPublishedDate: '2025-01-01',
        includeText: ['runtime'], additionalQueries: ['JS'], subpages: 1, subpageTarget: ['target'],
        enableHighlights: true, highlightsQuery: 'Useful', moderation: true, userLocation: 'DE',
      })).text;
      assert.match(advanced, /Useful evidence/); assert.match(advanced, /Target documentation/);
      assert.deepEqual(pageReads.slice(beforeAdvanced).map(r => r.path), ['/page', '/target']);
      const advancedQueries = providerCalls.filter(c => c.path === '/search').slice(-2).map(c => new URLSearchParams(c.query));
      assert.deepEqual(advancedQueries.map(q => q.get('q')), ['Node', 'JS']);
      assert(advancedQueries.every(q => q.get('safesearch') === '2' && q.get('language') === 'de-DE'));

      const summary = (await call('web_search_advanced', { query: 'long guide', enableSummary: true, summaryQuery: 'orbital period', numResults: 1 })).text;
      assert.match(summary, /Focused summary/);
      assert.equal(summaries.at(-1)?.focus, 'orbital period');
      assert.match(summaries.at(-1)?.text ?? '', /42 days/);
      assert([...summaries.at(-1).text].length <= 12000);
      assert.match((await call('company_research', { companyName: 'Acme', numResults: 1 })).text, /Reference/);
      assert.match((await call('people_search', { query: 'Name', numResults: 1 })).text, /Reference/);
      assert.match((await call('linkedin_search', { query: 'Name', numResults: 1 })).text, /linkedin\.com\/in\/user/);
      assert.match((await call('get_code_context', { query: 'API', numResults: 1 })).text, /Useful evidence/);

      const deep = await call('deep_search', { objective: 'research', search_queries: ['Node'], outputSchema: schema, numResults: 1 });
      assert.match(deep.text, /"value":42/);
      const multilingual = await call('deep_search', {
        objective: '𐐀'.repeat(1000), systemPrompt: '😀'.repeat(32000), outputSchema: schema,
      });
      assert.match(multilingual.text, /"value":42/);
      const progress = [];
      const run = await call('agent_run', { query: 'private objective', outputSchema: schema }, false, { onprogress: event => progress.push(event) });
      assert.equal(run.result.structuredContent?.status, 'completed');
      assert.equal(run.result.structuredContent?.output?.structured?.value, 42);
      assert(progress.length > 0, `${mode}: missing progress`);
      assert.deepEqual(progress.map(p => p.progress), progress.map((_, i) => i));
      assert(progress.every(p => p.total === undefined && (p.message?.length ?? 0) <= 200));
      assert.doesNotMatch(JSON.stringify(progress), /private objective|model-fixture|mcp-fixture/);
      const id = run.result.structuredContent.id;
      assert.match(progress[0].message ?? '', /started.*runId/i);
      assert((progress[0].message ?? '').includes(id));
      assert.equal((await call('agent_run_status', { runId: id })).result.structuredContent?.id, id);

      // Hold each local provider phase until its progress milestone is observed.
      // This verifies the actual transport sequence without relying on workload
      // speed or expecting intermediate watch snapshots that were superseded.
      planningGate = deferred();
      phaseGates = { search: deferred(), page: deferred(), writing: deferred() };
      const phases = [];
      try {
        const phased = await call('agent_run', { query: 'phased progress' }, false, {
          timeout: 15000,
          onprogress(event) {
            phases.push(event);
            const message = event.message ?? '';
            if (/Planning/i.test(message)) planningGate.release();
            if (/Searching/i.test(message)) phaseGates.search.release();
            if (/Reading pages/i.test(message)) phaseGates.page.release();
            if (/Writing/i.test(message)) phaseGates.writing.release();
          },
        });
        assert.equal(phased.result.structuredContent?.status, 'completed');
        const messages = phases.map(p => p.message).join('\n');
        assert.match(messages, /started.*Planning[\s\S]*Searching[\s\S]*Reading pages[\s\S]*Writing/i);
        assert.match(messages, /Writing.*1 search.*1 page.*1 source/i);
        assert.deepEqual(phases.map(p => p.progress), phases.map((_, i) => i));
        assert.doesNotMatch(messages, /phased progress|public\.test|Useful evidence/);
      } finally {
        planningGate.release(); planningGate = undefined;
        phaseGates.search.release(); phaseGates.page.release(); phaseGates.writing.release();
        phaseGates = undefined;
      }

      // Cancel only the initial waiter after it receives the run ID; resuming
      // must finish the same job without replaying planning or search.
      planningGate = deferred();
      const stop = new AbortController();
      const started = [];
      let interruptedId;
      const beforeInterrupted = {
        model: providerCalls.filter(c => c.path === '/model').length,
        search: providerCalls.filter(c => c.path === '/search').length,
      };
      try {
        await assert.rejects(client.callTool({ name: 'agent_run', arguments: { query: 'interrupt me' } }, {
          signal: stop.signal,
          timeout: 5000,
          onprogress(event) {
            started.push(event);
            interruptedId = event.message?.match(/agent_run_[\da-f-]+/)?.[0];
            if (interruptedId) stop.abort();
          },
        }));
        assert(interruptedId, `${mode}: initial progress did not expose a run ID`);
        assert.equal(started[0].progress, 0);
        assert.equal(started[0].total, undefined);
        assert.match(started[0].message ?? '', /started.*runId/i);
        const running = (await call('agent_run_status', { runId: interruptedId })).result.structuredContent;
        assert.equal(running?.id, interruptedId); assert.equal(running?.status, 'running');
        const resumedProgress = [];
        const resumed = await call('agent_run', { runId: interruptedId }, false, {
          timeout: 10000,
          onprogress(event) { resumedProgress.push(event); planningGate.release(); },
        });
        assert.equal(resumed.result.structuredContent?.id, interruptedId);
        assert.equal(resumed.result.structuredContent?.status, 'completed');
        assert.equal(resumedProgress[0]?.progress, 0);
        assert.match(resumedProgress[0]?.message ?? '', /resumed.*Planning/i);
        assert((resumedProgress[0]?.message ?? '').includes(interruptedId));
        assert.equal(providerCalls.filter(c => c.path === '/model').length, beforeInterrupted.model + 2);
        assert.equal(providerCalls.filter(c => c.path === '/search').length, beforeInterrupted.search + 1);
      } finally {
        planningGate.release();
        planningGate = undefined;
      }

      const job = JSON.parse((await call('deep_researcher_start', { instructions: 'another' })).text);
      assert(job.researchId);
      await call('agent_run', { runId: job.researchId });
      assert.match((await call('deep_researcher_check', { researchId: job.researchId })).text, /A fact/);

      await call('deep_search', { objective: 'research', outputSchema: { type: 'string' } }, true);
      modelAnswer = 'Made up [999]';
      try {
        const invalidCitation = (await call('deep_search', { objective: 'research' }, true)).text;
        assert.match(invalidCitation, /citation/i);
        const failed = JSON.parse((await call('agent_run', { query: 'research' }, true)).text);
        assert.equal(failed.status, 'failed'); assert.equal(failed.success, false); assert.equal(failed.outputReady, false);
        assert.match(failed.error?.message ?? '', /citation/i);
        const beforePoll = [providerCalls.length, pageReads.length];
        for (const name of ['agent_run', 'agent_run_status']) {
          assert.deepEqual(JSON.parse((await call(name, { runId: failed.id }, true)).text), failed);
        }
        assert.equal(JSON.parse((await call('deep_researcher_check', { researchId: failed.id }, true)).text).status, 'failed');
        assert.deepEqual([providerCalls.length, pageReads.length], beforePoll);
      } finally { modelAnswer = 'A fact [1]'; }
      modelFailure = 503;
      const beforeFailure = providerCalls.filter(c => c.path === '/model').length;
      try {
        const failure = (await call('agent_run', { query: 'private objective' }, true)).text;
        assert.match(failure, /Model.*503/); assert.doesNotMatch(failure, /private|model-fixture|mcp-fixture/);
        const failed = JSON.parse(failure);
        assert.equal(failed.status, 'failed'); assert.equal(failed.success, false); assert.equal(failed.outputReady, false);
        assert.match(failed.id, /^agent_run_/);
        assert.deepEqual(JSON.parse((await call('agent_run', { runId: failed.id }, true)).text), failed);
        assert.deepEqual(JSON.parse((await call('agent_run_status', { runId: failed.id }, true)).text), failed);
        assert.equal(providerCalls.filter(c => c.path === '/model').length, beforeFailure + 1);
      } finally { modelFailure = 0; }
      console.log(`${mode}: deterministic local fixture exercised all tools, validation, extraction, summaries and research`);
    } finally {
      await client.close();
      if (server) { await stopFixture(server); server = undefined; }
    }
  }
  assert.equal(used.size, 13, `all tools must be invoked: ${[...used]}`);
  for (const request of providerCalls) {
    assert.equal(request.auth, request.path === '/model' ? 'Bearer model-fixture' : undefined, request.path);
    assert.equal(request.cookie, undefined, request.path);
  }
  for (const request of pageReads) {
    assert.equal(request.auth, undefined, request.path);
    assert.equal(request.cookie, undefined, request.path);
  }
} finally {
  if (server && server.exitCode === null) server.kill('SIGKILL');
  backend.closeAllConnections(); backend.close();
  pages.closeAllConnections(); pages.close();
}
