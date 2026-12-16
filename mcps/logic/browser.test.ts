import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { listen, settings } from './service.ts';

test(
  'Zero chat sends approved constraints to the logic solver and returns a proof to the model',
  { skip: process.env.ZERO_BROWSER_TEST !== '1', timeout: 30000 },
  async (t) => {
    const { chromium } = createRequire(new URL('../../web-ui/apps/chat/package.json', import.meta.url))(
      'playwright'
    );
    const origin = 'http://127.0.0.1:18551';
    const mcp = listen({ ...settings({ LOGIC_ORIGIN: origin }), port: 0 });
    t.after(() => {
      mcp.close();
      mcp.closeAllConnections();
    });
    await once(mcp, 'listening');
    const addr = mcp.address();
    assert(addr && typeof addr !== 'string');
    const endpoint = 'http://127.0.0.1:' + addr.port;
    const zero = spawn(
      fileURLToPath(new URL('../../build/zero', import.meta.url)),
      ['serve', '--fake', '-c', '8192', '--port', '18551', '--mcp-origin', endpoint],
      { stdio: 'inherit' }
    );
    t.after(() => {
      zero.kill();
    });
    await t.waitFor(
      async () => {
        assert.equal(zero.exitCode, null);
        assert((await fetch(origin + '/health')).ok);
      },
      { timeout: 5000 }
    );
    const browser = await chromium.launch({ channel: 'chrome', args: ['--disable-gpu'] });
    t.after(() => browser.close());
    const page = await browser.newPage();
    page.setDefaultTimeout(8000);
    await page.route('https://**/*', (route: { abort: () => Promise<void> }) => route.abort());
    await page.addInitScript((url: string) => {
      localStorage.setItem(
        'LlamaUi.config',
        JSON.stringify({
          enableMcp: true,
          mcpServers: JSON.stringify([{ enabled: true, id: 'logic', name: 'Logic', url }])
        })
      );
    }, endpoint + '/mcp');
    await page.goto(origin);
    const box = page.getByRole('textbox', { name: 'Type a message...' });
    await box.fill(
      '<tool_call>\n<function=check_logic>\n<parameter=rules>\n["p -> q","p"]\n</parameter>\n<parameter=claim>\nq\n</parameter>\n</function>\n</tool_call>'
    );
    const sent = page.waitForRequest('**/v1/chat/completions');
    await box.press('Enter');
    const tools = (await sent).postDataJSON().tools;
    assert.equal(tools.length, 3);
    const followup = page.waitForRequest('**/v1/chat/completions');
    await page.getByRole('button', { name: 'Allow once', exact: true }).click();
    const result = (await followup).postDataJSON().messages.at(-1);
    assert.equal(result.role, 'tool');
    assert.equal(JSON.parse(result.content).verdict, 'valid');
  }
);
