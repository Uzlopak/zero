import { serveStdio } from '@modelcontextprotocol/server/stdio';
import { calculatorServer, listen, settings } from './service.ts';

const args = process.argv.slice(2);
if (args.length === 1 && args[0] === '--stdio') {
  const handler = serveStdio(calculatorServer);
  const stop = () => void handler.close();
  process.once('SIGINT', stop);
  process.once('SIGTERM', stop);
} else if (!args.length) {
  const config = settings(process.env);
  const server = listen(config);
  server.once('listening', () =>
    console.error('Zero Calculator listening at http://127.0.0.1:' + config.port + '/mcp')
  );
  const stop = () => {
    server.close();
    server.closeAllConnections();
  };
  process.once('SIGINT', stop);
  process.once('SIGTERM', stop);
} else {
  console.error('Usage: node main.ts [--stdio]');
  process.exitCode = 1;
}
