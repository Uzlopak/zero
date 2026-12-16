import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { createServer } from 'node:http';
import { createRequire } from 'node:module';
import { setTimeout as delay } from 'node:timers/promises';
import { listen, settings } from './service.ts';

// Optional monorepo check. The standalone service has no browser dependency.
test(
  'Zero chat discovers tools, honors denials and renders the selected page',
  {
    skip: process.env.ZERO_BROWSER_TEST !== '1',
    timeout: 45000
  },
  async (t) => {
    const { chromium } = createRequire(new URL('../../web-ui/apps/chat/package.json', import.meta.url))(
      'playwright'
    );
    const origin = 'http://127.0.0.1:18548';
    const url = 'http://127.0.0.1:18549/mcp';
    let searches = 0,
      reads = 0;
    const finish = Promise.withResolvers<void>();
    const finishPlanning = Promise.withResolvers<void>();
    t.after(() => finishPlanning.resolve());
    const releaseSearch = Promise.withResolvers<void>();
    let stopped = false;
    t.after(() => releaseSearch.resolve());
    t.after(() => finish.resolve());
    let modelCalls = 0;
    const engine = createServer(async (req, res) => {
      if (req.url === '/model') {
        const planning = ++modelCalls % 2 === 1;
        if (modelCalls === 3) await finishPlanning.promise;
        if (!planning) await finish.promise;
        const result = planning
          ? { queries: ['research'] }
          : { text: 'Research complete [1]', sourceIds: [1] };
        res.end(JSON.stringify({ choices: [{ message: { content: JSON.stringify(result) } }] }));
        return;
      }
      searches++;
      if (searches === 1) {
        res.once('close', () => {
          stopped = true;
        });
        res.write('{"results":[');
        return;
      }
      await releaseSearch.promise;
      res.setHeader('content-type', 'application/json');
      res.end(
        JSON.stringify({
          results: [{ url: 'https://guide.test/page', title: 'Node guide', content: 'Read the guide.' }]
        })
      );
    }).listen(0, '127.0.0.1');
    t.after(() => {
      engine.closeAllConnections();
      engine.close();
    });
    await once(engine, 'listening');
    const addr = engine.address();
    assert(addr && typeof addr !== 'string');
    const mcp = listen(
      settings({
        WEB_TOOLS_ORIGIN: origin,
        WEB_TOOLS_PORT: '18549',
        MODEL_URL: 'http://127.0.0.1:' + addr.port + '/model',
        SEARXNG_URL: 'http://127.0.0.1:' + addr.port + '/search'
      }),
      async (url) => {
        reads++;
        const text = 'Reference version 42'.padEnd(2999, '.') + '😀truncated';
        return { url, title: 'Guide', text, links: [] };
      }
    );
    t.after(() => {
      mcp.closeAllConnections();
      mcp.close();
    });
    await once(mcp, 'listening');
    const server = spawn(
      '../../build/zero',
      ['serve', '--fake', '-c', '16384', '--port', '18548', '--mcp-origin', new URL(url).origin],
      { stdio: 'inherit' }
    );
    t.after(() => {
      server.kill();
    });
    for (let i = 0; i < 80; i++) {
      assert.equal(server.exitCode, null);
      if (
        await fetch(origin + '/health').then(
          (r) => r.ok,
          () => false
        )
      )
        break;
      await delay(50);
    }
    const browser = await chromium.launch({ channel: 'chrome', args: ['--disable-gpu'] });
    t.after(() => browser.close());
    async function chat(url: string) {
      const page = await browser.newPage();
      page.setDefaultTimeout(7000);
      await page.route('https://**/*', (route: { abort: () => Promise<void> }) => route.abort());
      await page.addInitScript((url: string) => {
        if (!localStorage.getItem('LlamaUi.config'))
          localStorage.setItem(
            'LlamaUi.config',
            JSON.stringify({
              enableMcp: true,
              mcpServers: JSON.stringify([{ enabled: true, id: 'web', name: 'Web Tools', url }])
            })
          );
      }, url);
      await page.goto(origin);
      return page;
    }
    let page = await chat(url);
    let expected = ['web_fetch', 'web_search'];
    async function send(name: string, key: string, value: string, repeat = 1) {
      const box = page.getByRole('textbox', { name: 'Type a message...' });
      const call =
        '<tool_call>\n<function=' +
        name +
        '>\n<parameter=' +
        key +
        '>\n' +
        value +
        '\n</parameter>\n</function>\n</tool_call>';
      await box.fill(Array(repeat).fill(call).join('\n'));
      const sent = page.waitForRequest('**/v1/chat/completions');
      await box.press('Enter');
      const tools = (await sent).postDataJSON().tools;
      assert.deepEqual(tools?.map((t: { function: { name: string } }) => t.function.name).sort(), expected);
    }
    async function decide(name: string, blocked = false) {
      await page.getByRole('button', { name, exact: true }).waitFor();
      const next = page.waitForRequest('**/v1/chat/completions');
      await page.getByRole('button', { name, exact: true }).click();
      const req = await next;
      const response = await req.response();
      assert.equal(response.status(), 200);
      await response.finished();
      const rows = req.postDataJSON().messages;
      if (blocked) assert.match(rows.at(-1).content, /Repeated tool call blocked/);
      const last = rows.at(blocked ? -2 : -1);
      assert.equal(last.role, 'tool');
      return last.content;
    }
    await send('web_search', 'query', 'Do not search');
    assert.match(await decide('Deny'), /denied/);
    assert.equal(searches, 0);
    await send('web_search', 'query', 'Node');
    await page.getByRole('button', { name: 'Allow once', exact: true }).click();
    await t.waitFor(() => assert.equal(searches, 1));
    await page.getByRole('button', { name: 'Stop', exact: true }).click();
    await t.waitFor(() => assert(stopped, 'Stop must close the upstream search'));
    await send('web_search', 'query', 'Node');
    const [results] = await Promise.all([
      decide('Allow once'),
      page
        .getByText('Searching web for "Node"', { exact: true })
        .first()
        .waitFor()
        .finally(() => releaseSearch.resolve())
    ]);
    assert.match(results, /Title: Node guide/);
    assert.equal(searches, 2);
    await page.getByText('Searched web for "Node"', { exact: true }).first().click();
    await page.locator('a[href="https://guide.test/page"]').first().waitFor();
    await send('web_fetch', 'urls', '["https://guide.test/page"]');
    await page.getByRole('button', { name: 'Allow once', exact: true }).waitFor();
    assert.equal(reads, 0);
    await page.reload();
    await page.getByRole('button', { name: 'Resume agent' }).click();
    const fetched = await decide('Allow once');
    assert.match(fetched, /Reference version 42/);
    assert.match(fetched, /😀$/);
    assert.equal(reads, 1);
    assert.equal(searches, 2);
    await page.close();

    expected = ['deep_researcher_check', 'deep_researcher_start'];
    page = await chat(url + '?tools=' + expected.join(','));
    await send('deep_researcher_start', 'instructions', 'Research node');
    const job = JSON.parse(await decide('Allow once'));
    assert.equal(job.status, 'running');
    await page.reload();
    await send('deep_researcher_check', 'researchId', job.researchId, 2);
    assert.match(await decide('Allow once', true), /running/);
    finish.resolve();
    await send('deep_researcher_check', 'researchId', job.researchId);
    assert.match(await decide('Allow once'), /Research complete/);
    assert.equal(modelCalls, 2);
    assert.equal(reads, 2);
    assert.equal(searches, 3);
    await page.close();

    expected = ['agent_run', 'agent_run_status'];
    page = await chat(url + '?tools=agent_tools');
    await send('agent_run', 'query', 'Research progress');
    await page.getByRole('button', { name: 'Allow once', exact: true }).click();
    const progress = page.locator('[data-tool-progress]');
    await progress.filter({ hasText: /Research started/ }).waitFor();
    const runId = (await progress.innerText()).match(/agent_run_[\da-f-]+/)?.[0];
    assert(runId);
    await progress.filter({ hasText: /Still working.*Planning/ }).waitFor();
    await page.getByRole('button', { name: 'Stop', exact: true }).click();
    await progress.waitFor({ state: 'detached' });
    await send('agent_run', 'runId', runId);
    const [report] = await Promise.all([
      decide('Allow once'),
      progress
        .filter({ hasText: /resumed.*Planning/ })
        .waitFor()
        .finally(() => finishPlanning.resolve())
    ]);
    assert.equal(JSON.parse(report).id, runId);
    assert.equal(JSON.parse(report).status, 'completed');
    assert.doesNotMatch(report, /Still working|Planning research/);
    await progress.waitFor({ state: 'detached' });
    assert.equal(modelCalls, 4);
    assert.equal(searches, 4);
  }
);
