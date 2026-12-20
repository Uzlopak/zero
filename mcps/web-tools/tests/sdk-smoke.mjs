// Optional interoperability smoke test using the JavaScript MCP SDK.
import { createRequire } from 'node:module';
import { resolve } from 'node:path';
import { pathToFileURL, fileURLToPath } from 'node:url';
import { createServer } from 'node:http';
import { createServer as createTcpServer } from 'node:net';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import assert from 'node:assert/strict';

const packageRoot = process.env.MCP_CLIENT_PACKAGE_ROOT ?? fileURLToPath(new URL('../', import.meta.url));
const require = createRequire(resolve(packageRoot, 'package.json'));
const load = async name => import(pathToFileURL(require.resolve(name)).href);
const { Client, StreamableHTTPClientTransport } = await load('@modelcontextprotocol/client');
const { StdioClientTransport } = await load('@modelcontextprotocol/client/stdio');
const binary = process.argv[2];
assert(binary, 'Pass the path to the Web Tools binary');
const modes = process.env.MCP_TEST_TRANSPORTS?.split(',') ?? ['stdio', 'http'];
assert(modes.length > 0 && modes.every(mode => mode === 'stdio' || mode === 'http'), 'MCP_TEST_TRANSPORTS must list stdio and/or http');

const backend = createServer(async (req, res) => {
  res.setHeader('content-type', 'application/json');
  if (req.url.startsWith('/search')) {
    res.end(JSON.stringify({ results: [{ url: 'https://example.invalid/evidence', title: 'Fixture evidence', content: 'Observed fixture' }] }));
    return;
  }
  let body = '';
  for await (const chunk of req) body += chunk;
  const request = JSON.parse(body);
  const content = request.messages[0].content.includes('queries')
    ? { queries: ['topic'] }
    : { text: 'A finding [1].', sourceIds: [1] };
  res.end(JSON.stringify({ choices: [{ message: { content: JSON.stringify(content) } }] }));
});
backend.listen(0, '127.0.0.1');
await once(backend, 'listening');
const backendPort = backend.address().port;
const env = {
  ...process.env,
  WEB_TOOLS_DB: ':memory:',
  SEARXNG_URL: `http://127.0.0.1:${backendPort}/search`,
  MODEL_URL: `http://127.0.0.1:${backendPort}/model`,
  MODEL_KEY: '',
  WEB_TOOLS_USER_AGENT: '',
  WEB_TOOLS_ENABLED: 'all',
  WEB_TOOLS_TOKEN: 'fixture-token',
};
const reserve = createTcpServer();
reserve.listen(0, '127.0.0.1');
await once(reserve, 'listening');
const port = reserve.address().port;
await new Promise(done => reserve.close(done));

let server;
try {
  for (const mode of modes) {
    const client = new Client({ name: 'rust-sdk-smoke', version: '1' });
    if (mode === 'stdio') {
      await client.connect(new StdioClientTransport({ command: binary, args: ['--tools=all'], env }));
    } else {
      server = spawn(binary, ['--http'], { env: { ...env, WEB_TOOLS_PORT: String(port) }, stdio: 'ignore' });
      for (let attempt = 0; attempt < 100; attempt++) {
        try { await fetch(`http://127.0.0.1:${port}/mcp`); break; }
        catch { await new Promise(done => setTimeout(done, 20)); }
      }
      await client.connect(new StreamableHTTPClientTransport(
        new URL(`http://127.0.0.1:${port}/mcp?tools=all`),
        { requestInit: { headers: { authorization: 'Bearer fixture-token' } } },
      ));
    }
    const list = await client.listTools();
    assert.equal(list.tools.length, 13, mode);
    const search = await client.callTool({ name: 'web_search', arguments: { query: 'topic' } });
    assert(!search.isError, JSON.stringify(search));
    assert(JSON.stringify(search).includes('Fixture evidence'));
    for (const [name, args] of [
      ['web_search_advanced', { query: 'topic', type: 'fast' }],
      ['get_code_context', { query: 'topic' }],
      ['company_research', { companyName: 'Example' }],
      ['people_search', { query: 'example' }],
      ['linkedin_search', { query: 'example' }],
    ]) {
      const result = await client.callTool({ name, arguments: args });
      assert(!result.isError, `${name}: ${JSON.stringify(result)}`);
    }
    for (const name of ['web_fetch', 'crawling']) {
      const privateFetch = await client.callTool({ name, arguments: { urls: ['http://127.0.0.1/secret'] } });
      assert(privateFetch.isError);
    }
    const deep = await client.callTool({ name: 'deep_search', arguments: { objective: 'topic' } });
    assert(!deep.isError, JSON.stringify(deep));
    const research = await client.callTool({ name: 'agent_run', arguments: { query: 'topic' } });
    assert(!research.isError, JSON.stringify(research));
    assert.equal(research.structuredContent?.status, 'completed');
    assert.equal(research.structuredContent?.output?.text, 'A finding [1].');
    const status = await client.callTool({ name: 'agent_run_status', arguments: { runId: research.structuredContent.id } });
    assert.equal(status.structuredContent?.status, 'completed');
    const started = await client.callTool({ name: 'deep_researcher_start', arguments: { instructions: 'topic' } });
    assert(!started.isError, JSON.stringify(started));
    const researchId = JSON.parse(started.content[0].text).researchId;
    assert(researchId);
    const checked = await client.callTool({ name: 'deep_researcher_check', arguments: { researchId } });
    assert(!checked.isError, JSON.stringify(checked));
    await client.close();
    console.log(`${mode}: all 13 tools invoked; search, private-URL rejection, research and polling passed`);
    if (server) { server.kill('SIGINT'); await once(server, 'exit'); server = undefined; }
  }
} finally {
  if (server) server.kill('SIGKILL');
  backend.closeAllConnections();
  backend.close();
}
