import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempDisposableSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import { Client } from '@modelcontextprotocol/client';
import { StdioClientTransport } from '@modelcontextprotocol/client/stdio';
import { Jobs } from './jobs.ts';

test('stdio preserves terminal states and sends text-only errors before a run ID exists', async () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
  const db = join(dir.path, 'jobs.sqlite');
  const jobs = new Jobs(db);
  const runId = jobs.start('stdio', 60000, async () => new Promise(() => {}));
  jobs.close();
  const completed = {
    id: 'agent_run_saved',
    status: 'completed',
    success: true,
    outputReady: true,
    output: { text: null, structured: { value: 42 }, files: [{ name: 'results.csv' }] },
    stopReason: null
  };
  {
    using saved = new DatabaseSync(db);
    const insert = saved.prepare('INSERT INTO jobs VALUES (?, ?, ?, ?)');
    for (const state of [
      completed,
      { ...completed, id: 'agent_run_null', output: null },
      { ...completed, id: 'agent_run_broken', output: { text: ['private data'] } }
    ]) {
      insert.run(state.id, 'stdio', Date.now() + 60000, JSON.stringify(state));
    }
  }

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
    for (const { name, outputSchema } of tools) {
      const nullableString = { anyOf: [{ type: 'string' }, { type: 'null' }] };
      assert.partialDeepStrictEqual(outputSchema, {
        properties: {
          stopReason: nullableString,
          output: {
            anyOf: [{ type: 'object', properties: { text: nullableString } }, { type: 'null' }]
          }
        }
      });
      for (const expected of [completed, { ...completed, id: 'agent_run_null', output: null }]) {
        const reply = await client.callTool({ name, arguments: { runId: expected.id } });
        assert(!reply.isError);
        assert.deepEqual(reply.structuredContent, expected);
        assert.deepEqual(reply.content, [{ type: 'text', text: JSON.stringify(expected) }]);
      }
      const broken = await client.callTool({ name, arguments: { runId: 'agent_run_broken' } });
      assert.equal(broken.isError, true);
      assert.deepEqual(broken.structuredContent, {
        id: 'agent_run_broken',
        status: 'failed',
        success: false,
        outputReady: false,
        error: { message: 'Could not read research result' }
      });
      assert.doesNotMatch(JSON.stringify(broken), /private data/);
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
