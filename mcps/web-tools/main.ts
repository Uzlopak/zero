import { listen, settings, stdio, toolSettings } from './service.ts';

const args = process.argv.slice(2);
const useStdio = args.includes('--stdio');
const selection = args.find((a) => a.startsWith('--tools='));
if (args.some((a) => a !== '--stdio' && a !== selection) || (!useStdio && selection)) {
  console.error('Usage: node main.ts [--stdio [--tools=all|name,...]]');
  process.exitCode = 1;
} else {
  if (useStdio) {
    const stop = stdio(toolSettings(process.env), selection?.slice(8));
    process.once('SIGTERM', stop);
    process.once('SIGINT', stop);
  } else {
    const config = settings(process.env);
    const server = listen(config);
    server.once('listening', () =>
      console.error('Zero Web Tools listening at http://127.0.0.1:' + config.port + '/mcp')
    );
    const stop = () => {
      server.close();
      server.closeAllConnections();
    };
    process.once('SIGTERM', stop);
    process.once('SIGINT', stop);
  }
}
