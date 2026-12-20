// Keep libtest's status lines off the MCP wire. The fixture executable is a
// test-only binary; production never exposes its loopback resolver.
import { spawn } from 'node:child_process';

const binary = process.argv[2];
if (!binary) throw new Error('Pass the fixture libtest executable');
const child = spawn(binary, [
  '--exact', 'fetch::mcp_fixture::fixture_mcp_server', '--ignored', '--nocapture', '--quiet',
], { env: { ...process.env, ZERO_WEB_TEST_FIXTURE_MODE: 'stdio' }, stdio: ['pipe', 'pipe', 'inherit'] });
process.stdin.pipe(child.stdin);
child.stdin.on('error', () => {});
let pending = '';
child.stdout.setEncoding('utf8');
child.stdout.on('data', chunk => {
  pending += chunk;
  let end;
  while ((end = pending.indexOf('\n')) >= 0) {
    const line = pending.slice(0, end);
    pending = pending.slice(end + 1);
    // Rust libtest may print `test name ... ` immediately before a frame.
    let start = line.indexOf('{');
    while (start >= 0) {
      const frame = line.slice(start);
      try {
        if (JSON.parse(frame).jsonrpc === '2.0') process.stdout.write(frame + '\n');
        break;
      } catch {
        start = line.indexOf('{', start + 1);
      }
    }
  }
});
child.on('error', error => { console.error(error.message); process.exitCode = 1; });
child.on('exit', (code, signal) => { process.exitCode = code ?? (signal ? 1 : 0); });
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => child.kill(signal));
