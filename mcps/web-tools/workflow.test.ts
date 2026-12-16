import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { once } from 'node:events';
import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { StdioClientTransport } from '@modelcontextprotocol/client/stdio';
import { fixtureReader } from './fixture-reader.ts';
import { listen, settings } from './service.ts';
import { Jobs } from './jobs.ts';
import { parseOptions } from './search-options.ts';
import { Search } from './search.ts';

test('limits and unavailable filters fail before dispatch', () => {
  for (const params of [
    { query: ' ' },
    { query: 'x', numResults: 2.5 },
    { query: 'x', startPublishedDate: '2025-02-29' },
    { query: 'x', subpages: 11 },
    { query: 'x', startCrawlDate: '2025-01-01' },
    { query: 'x', includeDomains: ['org/../'] },
    { query: 'x', type: 'lite', subpages: 1 },
    { query: 'x', highlightsPerUrl: 1 },
    { query: 'x', summaryQuery: 'no' }
  ])
    assert.throws(() => parseOptions('web_search_advanced', params));
});

test('one approved research job runs once, scoped by owner, with interruptible waiting', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  const done = Promise.withResolvers<{ text: string }>();
  let runs = 0;
  const id = jobs.start('a', 10000, async () => {
    runs++;
    return done.promise;
  });
  assert.equal(jobs.get('a', id).status, 'running');
  assert.throws(() => jobs.get('b', id), /Unknown/);
  const c = new AbortController();
  const waiting = jobs.wait('a', id, c.signal);
  c.abort();
  await assert.rejects(waiting, /abort/i);
  done.resolve({ text: 'yes' });
  assert.equal((await jobs.wait('a', id, new AbortController().signal)).output?.text, 'yes');
  assert.equal(runs, 1);
});

for (const mode of ['http', 'stdio'])
  test(mode + ' all tools with local search and model fixtures', async (t) => {
    const queries: URL[] = [];
    const reads: string[] = [];
    const stopSearch = new AbortController();
    const credentials: { path: string; auth?: string; cookie?: string }[] = [];
    let searchClosed = false;
    let modelCalls = 0;
    let modelFailure = 0;
    let summaryInput: { focus: string; text: string } | undefined;
    let planningGate: Promise<void> | undefined;
    let answer = 'A fact [1]';
    const backend = createServer(async (req, res) => {
      res.setHeader('content-type', 'application/json');
      const url = new URL(req.url!, 'http://fixture');
      credentials.push({ path: url.pathname, auth: req.headers.authorization, cookie: req.headers.cookie });
      if (url.pathname === '/read') {
        reads.push(url.searchParams.get('url')!);
        res.end('{}');
        return;
      }
      if (url.pathname === '/search') {
        queries.push(url);
        const query = url.searchParams.get('q');
        if (query === 'long guide') {
          res.end(JSON.stringify({ results: [{ url: 'https://docs.test/long' }] }));
          return;
        }
        if (query === 'limited') {
          res.writeHead(429, { 'retry-after': '5' }).end('private response body');
          return;
        }
        if (query === 'empty' || query === 'unavailable' || query === 'filtered outage') {
          const failures = query === 'empty' ? [] : [['private engine name', 'timeout']];
          const results = query === 'filtered outage' ? [{ url: 'https://outside.test/' }] : [];
          res.end(JSON.stringify({ results, unresponsive_engines: failures }));
          return;
        }
        if (url.searchParams.get('q') === 'cancel this search') {
          res.once('close', () => {
            searchClosed = true;
          });
          res.write('{"results":[');
          stopSearch.abort();
          return;
        }
        res.end(
          JSON.stringify({
            results: [
              {
                url: 'https://docs.test/page#anchor',
                title: 'Reference',
                content: 'Reference excerpt',
                publishedDate: '2025-10-10'
              },
              { url: 'https://docs.test/page', title: 'Duplicate', content: 'dup' },
              { url: 'https://github.com/org/project', title: 'Code', content: 'Code excerpt' },
              { url: 'https://www.linkedin.com/in/user', title: 'Profile', content: 'Person' },
              { url: 'http://127.0.0.1', title: 'Local', content: 'unsafe' }
            ]
          })
        );
      } else {
        modelCalls++;
        let body = '';
        for await (const chunk of req) body += chunk;
        if (modelFailure) {
          res.writeHead(modelFailure).end('private account details');
          return;
        }
        const request = JSON.parse(body);
        if (request.messages[0].content.includes('Summarize the page'))
          summaryInput = JSON.parse(request.messages[1].content);
        if (planningGate) await planningGate;
        const content = request.messages[0].content.includes('queries')
          ? { queries: ['further reading'] }
          : { text: answer, sourceIds: [1], structured: { value: 42 } };
        res.end(JSON.stringify({ choices: [{ message: { content: JSON.stringify(content) } }] }));
      }
    });
    backend.listen(0, '127.0.0.1');
    t.after(() => {
      backend.closeAllConnections();
      backend.close();
    });
    await once(backend, 'listening');
    const addr = backend.address();
    assert(addr && typeof addr !== 'string');
    const base = 'http://127.0.0.1:' + addr.port;
    const client = new Client({ name: 'workflow', version: '1' });
    t.after(() => client.close());
    if (mode === 'stdio') {
      await client.connect(
        new StdioClientTransport({
          command: process.execPath,
          args: ['fixture-reader.ts', String(addr.port)],
          env: { MODEL_KEY: 'model-fixture' }
        })
      );
    } else {
      const server = listen(
        {
          ...settings({
            SEARXNG_URL: base + '/search',
            MODEL_URL: base + '/v1/chat/completions',
            MODEL_KEY: 'model-fixture',
            WEB_TOOLS_TOKEN: 'mcp-fixture'
          }),
          port: 0
        },
        fixtureReader(base)
      );
      t.after(() => {
        server.closeAllConnections();
        server.close();
      });
      await once(server, 'listening');
      const address = server.address();
      assert(address && typeof address !== 'string');
      await client.connect(
        new StreamableHTTPClientTransport(new URL('http://127.0.0.1:' + address.port + '/mcp?tools=all'), {
          requestInit: { headers: { authorization: 'Bearer mcp-fixture', cookie: 'local=fixture' } }
        })
      );
    }
    await client.listTools();
    async function call(name: string, args: Record<string, unknown>, fail = false) {
      const r = await client.callTool({ name, arguments: args });
      const item = r.content[0];
      assert(item.type === 'text');
      assert.equal(!!r.isError, fail, item.text);
      if (r.structuredContent) assert.equal(item.text, JSON.stringify(r.structuredContent));
      if (name.startsWith('agent_run') && item.text.startsWith('{')) assert(r.structuredContent);
      return item.text;
    }
    await call('agent_run', { query: 'x', budget: { maxCostDollars: 1 } }, true);
    await call('agent_run', { query: 'x', dataSources: [{ provider: 'private' }] }, true);
    for (const args of [
      { runId: 'wrong' },
      { query: 'x', previousRunId: 'wrong' },
      { query: 'x', dataSources: [{}] },
      { query: 'x', dataSources: [{ provider: '' }] },
      { query: 'x', effort: 'turbo' },
      { query: 'x', budget: { maxDurationSeconds: 600.5 } },
      { query: 'x', budget: { maxCostDollars: '5' } }
    ]) {
      const result = await client.callTool({ name: 'agent_run', arguments: args });
      assert.equal(result.isError, true);
      assert.equal(result.structuredContent, undefined);
      assert.match(JSON.stringify(result.content), /invalid|validation/i);
    }
    await call('deep_search', { objective: 'x', outputSchema: { $ref: 'https://untrusted.test' } }, true);
    await call('web_search_advanced', { query: 'x', numResults: 2.5 }, true);
    for (const type of [null, '', 'FAST', ' lite', 'neural', 'keyword', 'deep', 'deep-lite']) {
      await call('web_search_advanced', { query: 'x', type }, true);
    }
    await call('web_search', { query: 'x', type: 'lite' }, true);
    const url = 'https://docs.test/page';
    for (const name of ['web_fetch', 'crawling']) {
      for (const urls of [url, JSON.stringify([url]), { url }, JSON.stringify({ url })])
        assert.match(await call(name, { urls }, true), /invalid|validation/i);
    }
    for (const [name, args] of [
      ['web_search', { query: 42 }],
      ['web_search', { query: true }],
      ['web_search', { query: 'x', numResults: '2' }],
      ['web_search_advanced', { query: 'x', enableSummary: 'true' }],
      ['web_fetch', { urls: [url], maxCharacters: '3000' }]
    ] as const) {
      assert.match(await call(name, args, true), /invalid|validation/i);
    }
    for (const [name, args] of [
      ['web_search', { query: 'term\ud800' }],
      ['web_fetch', { urls: ['https://docs.test/\udc00'] }],
      ['agent_run', { query: 'x', input: { data: [{ ['\ud800']: 'private' }] } }],
      ['deep_search', { objective: 'x', outputSchema: { const: ['\udc00'] } }]
    ] as const) {
      const message = await call(name, args, true);
      assert.match(message, /Unicode/);
      assert.doesNotMatch(message, /private/);
    }
    for (const extra of [{ query: 'new' }, { effort: 'low' }, { budget: { maxDurationSeconds: 30 } }]) {
      assert.match(await call('agent_run', { runId: 'agent_run_test', ...extra }, true), /only runId/);
    }
    assert.equal(modelCalls, 0);
    assert.equal(queries.length, 0);
    assert.equal(reads.length, 0);
    await assert.rejects(
      client.callTool(
        { name: 'web_search', arguments: { query: 'cancel this search' } },
        { signal: stopSearch.signal, timeout: 5000 }
      )
    );
    assert(stopSearch.signal.aborted);
    await t.waitFor(() => assert(searchClosed, 'cancelled provider connection is still open'), {
      timeout: 2000
    });
    assert.equal(await call('web_search', { query: 'empty' }), 'No search results found.');
    const limited = await call('web_search', { query: 'limited' }, true);
    assert.match(limited, /SearXNG.*HTTP 429.*5 seconds/);
    assert.doesNotMatch(limited, /private/);
    const incomplete = await call('web_search', { query: 'unavailable' }, true);
    assert.match(incomplete, /engines were unavailable/);
    assert.doesNotMatch(incomplete, /private engine name/);
    const filtered = await call(
      'web_search_advanced',
      {
        query: 'filtered outage',
        includeDomains: ['docs.test']
      },
      true
    );
    assert.match(filtered, /engines were unavailable/);
    assert.doesNotMatch(filtered, /private engine name|outside\.test/);
    await call('web_search', { query: 'category:news Node releases' });
    assert.equal(queries.at(-1)?.searchParams.get('categories'), 'news');
    assert.equal(queries.at(-1)?.searchParams.get('q'), 'Node releases');
    for (const type of ['fast', 'instant', 'lite']) {
      const card = await call('web_search_advanced', { query: 'Node', type, numResults: 1 });
      assert.match(card, /Reference excerpt/);
      assert.doesNotMatch(card, /Code excerpt/);
    }
    const basic = await call('web_search', { query: 'Node' });
    assert.match(
      basic,
      /Title: Reference\nURL: https:\/\/docs.test\/page\nPublished: 2025-10-10\nAuthor: N\/A\nHighlights:\nReference excerpt/
    );
    assert.doesNotMatch(basic, /Duplicate|127.0.0.1/);
    assert.equal(reads.length, 0);
    for (const name of ['web_fetch', 'crawling']) {
      const page = 'https://docs.test/page';
      const before: number = reads.length;
      const mixed = await call(name, { urls: [page + '#intro', 'invalid', page + '#end'] });
      assert.match(mixed, /Useful evidence[\s\S]*Error fetching URL 2[\s\S]*Useful evidence/);
      assert.deepEqual(reads.slice(before), [page]);
      assert.match(await call(name, { urls: ['invalid', 'invalid'] }, true), /Error fetching URL 2/);
    }
    const beforeAuto = reads.length;
    const options = { query: 'Node', numResults: 1 };
    const implicit = await call('web_search_advanced', options);
    const explicit = await call('web_search_advanced', { ...options, type: 'auto' });
    assert.equal(explicit, implicit);
    assert.match(explicit, /Useful evidence/);
    assert.deepEqual(reads.slice(beforeAuto), [url, url]);
    const advanced = await call('web_search_advanced', {
      query: 'Node',
      includeDomains: ['docs.test'],
      excludeDomains: ['unrelated.test'],
      startPublishedDate: '2025-01-01',
      includeText: ['runtime'],
      additionalQueries: ['JS'],
      subpages: 1,
      subpageTarget: ['target'],
      enableHighlights: true,
      highlightsQuery: 'Useful',
      moderation: true,
      userLocation: 'DE'
    });
    assert.match(advanced, /Useful evidence/);
    assert.doesNotMatch(advanced, /Code excerpt|Profile/);
    assert(reads.includes('https://docs.test/target'));
    assert.equal(queries.at(-1)?.searchParams.get('safesearch'), '2');
    assert.match(
      await call('web_search_advanced', { query: 'Node', enableSummary: true, numResults: 1 }),
      /A fact/
    );
    await call('web_search_advanced', {
      query: 'long guide',
      enableSummary: true,
      summaryQuery: 'orbital period'
    });
    assert.equal(summaryInput?.focus, 'orbital period');
    assert(summaryInput.text.includes('42 days'), 'model missed late summary evidence');
    assert([...summaryInput.text].length <= 12000);
    assert.match(await call('linkedin_search', { query: 'Name' }), /linkedin.com/);
    assert.match(await call('company_research', { companyName: 'Acme' }), /Reference/);
    assert.match(await call('people_search', { query: 'Name' }), /Profile/);
    assert.match(await call('get_code_context', { query: 'API' }), /github.com/);
    const outputSchema = { type: 'object', properties: { value: { type: 'integer' } }, required: ['value'] };
    assert.match(await call('deep_search', { objective: 'research', outputSchema }), /"value":42/);
    const multilingual = { objective: '𐐀'.repeat(1000), systemPrompt: '😀'.repeat(32000), outputSchema };
    assert.match(await call('deep_search', multilingual), /"value":42/);
    const updates: { progress: number; total?: number; message?: string }[] = [];
    const created = await client.callTool(
      { name: 'agent_run', arguments: { query: 'private objective', outputSchema } },
      {
        onprogress(event) {
          updates.push(event);
        }
      }
    );
    assert(!created.isError);
    assert(created.content[0].type === 'text');
    const run = JSON.parse(created.content[0].text);
    assert.deepEqual(created.structuredContent, run);
    assert.deepEqual(
      updates.map((event) => event.progress),
      updates.map((_, i) => i)
    );
    assert(updates.every((event) => event.total === undefined && (event.message?.length ?? 0) <= 200));
    const messages = updates.map((event) => event.message).join('\n');
    assert(messages.includes(run.id));
    assert.match(
      messages,
      /Planning[\s\S]*Searching[\s\S]*Reading pages[\s\S]*Writing.*1 search, 3 pages, 3 sources/
    );
    assert.doesNotMatch(messages, /private objective|further reading|docs\.test|Useful evidence|A fact/);
    const id = run.id;
    const final = JSON.parse(await call('agent_run', { runId: id }));
    assert.equal(final.status, 'completed', JSON.stringify(final));
    assert.equal(final.output.structured.value, 42);
    const n = queries.length;
    assert.equal(JSON.parse(await call('agent_run_status', { runId: id })).id, id);
    assert.equal(queries.length, n);
    // Until the first response arrives, progress is the client's only way
    // to recover an interrupted create without starting a second job.
    const gate = Promise.withResolvers<void>();
    planningGate = gate.promise;
    const startCalls = modelCalls;
    const controller = new AbortController();
    let runId: string | undefined;
    let started: { progress: number; total?: number; message?: string } | undefined;
    try {
      await assert.rejects(
        client.callTool(
          { name: 'agent_run', arguments: { query: 'interrupt me' } },
          {
            signal: controller.signal,
            timeout: 2000,
            onprogress(event) {
              started = event;
              runId = event.message?.match(/agent_run_[\da-f-]+/)?.[0];
              controller.abort();
            }
          }
        )
      );
      assert(runId, 'missing ID before the initial wait');
      assert.equal(started?.progress, 0);
      assert.equal(started.total, undefined);
      assert.match(started.message ?? '', /started.*runId/);
      assert((started.message ?? '').length <= 200);
      const state = JSON.parse(await call('agent_run_status', { runId }));
      assert.equal(state.status, 'running');
      assert.equal(state.id, runId);
      const resumed: typeof updates = [];
      const result = await client.callTool(
        { name: 'agent_run', arguments: { runId } },
        {
          onprogress(event) {
            resumed.push(event);
            gate.resolve();
          }
        }
      );
      assert.equal(resumed[0]?.progress, 0);
      assert.match(resumed[0].message ?? '', /resumed.*Planning/);
      assert(resumed[0].message?.includes(runId));
      assert.match(resumed.at(-1)?.message ?? '', /Writing report/);
      assert.partialDeepStrictEqual(result.structuredContent, { id: runId, status: 'completed' });
    } finally {
      planningGate = undefined;
      gate.resolve();
    }
    assert.equal(modelCalls, startCalls + 2);
    assert.equal(queries.length, n + 1);
    const job = JSON.parse(await call('deep_researcher_start', { instructions: 'another' }));
    await call('agent_run', { runId: job.researchId });
    assert.match(await call('deep_researcher_check', { researchId: job.researchId }), /A fact/);
    await call('deep_search', { objective: 'research', outputSchema: { type: 'string' } }, true);
    answer = 'Made up [999]';
    await call('deep_search', { objective: 'research' }, true);
    const failed = JSON.parse(await call('agent_run', { query: 'research' }, true));
    assert.equal(failed.status, 'failed');
    assert.equal(failed.success, false);
    assert.equal(failed.outputReady, false);
    assert.match(failed.error.message, /citation/);
    const beforePoll = [modelCalls, queries.length, reads.length];
    for (const name of ['agent_run', 'agent_run_status']) {
      assert.deepEqual(JSON.parse(await call(name, { runId: failed.id }, true)), failed);
    }
    const checked = JSON.parse(await call('deep_researcher_check', { researchId: failed.id }, true));
    assert.equal(checked.status, 'failed');
    assert.deepEqual([modelCalls, queries.length, reads.length], beforePoll);
    for (modelFailure of [402, 503]) {
      const before: number = modelCalls;
      const args = { query: 'private objective' };
      const error = JSON.parse(await call('agent_run', args, true));
      assert.equal(error.status, 'failed');
      assert.match(error.id, /^agent_run_/);
      assert.match(error.error.message, new RegExp('Model.*HTTP ' + modelFailure));
      assert.doesNotMatch(JSON.stringify(error), /private|model-fixture|mcp-fixture/);
      assert.deepEqual(JSON.parse(await call('agent_run', { runId: error.id }, true)), error);
      assert.equal(modelCalls, before + 1);
    }
    for (const { path, auth, cookie } of credentials) {
      assert.equal(auth, path === '/v1/chat/completions' ? 'Bearer model-fixture' : undefined, path);
      assert.equal(cookie, undefined, path);
    }
  });

test('unreadable results without excerpts cannot ground research', async (t) => {
  const search = new Search('https://search.test', async () => {
    throw new Error('No content');
  });
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ results: [{ url: 'https://empty.test/' }] })
  );
  assert.deepEqual(await search.find('web_search_advanced', { query: 'x' }, t.signal), []);
});

test('publication filters require a valid calendar date', async (t) => {
  const search = new Search('https://search.test', async () => {
    throw new Error('No content');
  });
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: [{ url: 'https://empty.test/', publishedDate: '2025-02-29', content: 'invalid date' }]
    })
  );
  assert.deepEqual(
    await search.find(
      'web_search_advanced',
      { query: 'x', type: 'lite', startPublishedDate: '2025-01-01' },
      t.signal
    ),
    []
  );
});
