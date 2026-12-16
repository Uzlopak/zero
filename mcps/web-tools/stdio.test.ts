import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { mkdtempDisposableSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { createInterface } from 'node:readline';
import { DatabaseSync } from 'node:sqlite';

for (const shutdown of ['stdin EOF', 'broken stdout', 'SIGTERM']) {
  test(
    shutdown + ' cancels retained work before the stdio process exits',
    { timeout: 8000 },
    async (t) => {
      using dir = mkdtempDisposableSync(join(tmpdir(), 'web-tools-'));
      const db = join(dir.path, 'jobs.sqlite');
      const started = Promise.withResolvers<void>();
      const provider = createServer((req, res) => {
        req.resume();
        res.write('{"choices":[');
        started.resolve();
      }).listen(0, '127.0.0.1');
      t.after(() => {
        provider.closeAllConnections();
        provider.close();
      });
      await once(provider, 'listening');
      const address = provider.address();
      assert(address && typeof address !== 'string');
      const endpoint = 'http://127.0.0.1:' + address.port;
      const child = spawn(process.execPath, ['main.ts', '--stdio', '--tools=deep_researcher_start'], {
        env: { WEB_TOOLS_DB: db, MODEL_URL: endpoint, SEARXNG_URL: endpoint }
      });
      const exited = once(child, 'exit');
      t.after(async () => {
        if (child.exitCode === null && !child.signalCode) child.kill();
        await exited;
      });
      const lines = createInterface({ input: child.stdout });
      const reply = once(lines, 'line');
      const request = {
        jsonrpc: '2.0',
        id: 1,
        method: 'tools/call',
        params: { name: 'deep_researcher_start', arguments: { instructions: 'Research this' } }
      };
      child.stdin.write(JSON.stringify(request) + '\n');
      const [line] = await reply;
      const result = JSON.parse(line).result;
      const { researchId } = JSON.parse(result.content[0].text);
      assert.match(researchId, /^agent_run_/);
      await started.promise;
      if (shutdown === 'stdin EOF') child.stdin.end();
      else if (shutdown === 'SIGTERM') child.kill();
      else {
        child.stdout.destroy();
        // A broken output pipe is detected on the next reply.
        child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: 2, method: 'ping' }) + '\n');
      }
      assert.deepEqual(await exited, [0, null]);
      using saved = new DatabaseSync(db, { readOnly: true });
      const row = saved.prepare('SELECT state FROM jobs WHERE id=?').get(researchId);
      assert.equal(JSON.parse(String(row?.state)).status, 'cancelled');
    }
  );
}
