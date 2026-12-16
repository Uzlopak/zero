import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempDisposableSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { Client } from '@modelcontextprotocol/client';
import { StdioClientTransport } from '@modelcontextprotocol/client/stdio';
import { Jobs } from './jobs.ts';

test('stdio preserves cancelled runs and sends text-only errors before a run ID exists', async () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const db = join(dir.path, 'jobs.sqlite');
  const jobs = new Jobs(db);
  const runId = jobs.start('stdio', 60000, async () => new Promise(() => {}));
  jobs.close();

  const client = new Client({ name: 'recovery', version: '1' });
  try {
    await client.connect(
      new StdioClientTransport({
        command: process.execPath,
        args: ['main.ts', '--stdio', '--tools=all'],
        env: { WEB_TOOLS_ENABLED: 'agent_tools', WEB_TOOLS_DB: db }
      })
    );
    const { tools } = await client.listTools();
    assert.deepEqual(
      tools.map((tool) => tool.name),
      ['agent_run', 'agent_run_status']
    );
    for (const { name } of tools) {
      const result = await client.callTool({ name, arguments: { runId } });
      assert(!result.isError);
      assert.deepEqual(result.structuredContent, {
        id: runId,
        status: 'cancelled',
        success: false,
        outputReady: false,
        error: { message: 'Service closed' }
      });
      assert.deepEqual(result.content, [{ type: 'text', text: JSON.stringify(result.structuredContent) }]);
    }
    for (const args of [
      { query: 'No backend configured' },
      { runId: 'agent_run_unknown' },
      { runId, query: 'Do not restart' },
      { query: 'Invalid preset', effort: 'invalid' },
      { query: 'Empty provider', dataSources: [{ provider: '' }] }
    ]) {
      const result = await client.callTool({ name: 'agent_run', arguments: args });
      assert.equal(result.isError, true);
      assert.equal(result.structuredContent, undefined);
      assert.equal(result.content[0]?.type, 'text');
    }
  } finally {
    await client.close();
  }
});
