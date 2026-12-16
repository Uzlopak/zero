import { createServer } from 'node:http';
import { createHash, timingSafeEqual } from 'node:crypto';
import { createMcpHandler } from '@modelcontextprotocol/server';
import { serveStdio } from '@modelcontextprotocol/server/stdio';
import { localhostHostValidation, toNodeHandler } from '@modelcontextprotocol/node';
import { Jobs } from './jobs.ts';
import { registry, selected } from './registry.ts';
import { pageReader, type Reader } from './pages.ts';

const userAgentHeader = 'x-zero-user-agent';
const validUserAgent = /^[\x20-\x7e]{0,1024}$/;

function endpoint(value?: string) {
  if (!value) return;
  const url = new URL(value);
  if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password || url.hash)
    throw new Error('Use an HTTP(S) backend URL without credentials or fragments');
  return url.href;
}

export function settings(env: NodeJS.ProcessEnv) {
  const port = Number(env.WEB_TOOLS_PORT ?? 3100);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('Invalid WEB_TOOLS_PORT');
  const origin = env.WEB_TOOLS_ORIGIN ?? 'http://127.0.0.1:8080';
  if (new URL(origin).origin !== origin || !/^https?:/.test(origin))
    throw new Error('Invalid WEB_TOOLS_ORIGIN');
  const enabled = env.WEB_TOOLS_ENABLED ?? 'all';
  selected('all', enabled);
  const userAgent = env.WEB_TOOLS_USER_AGENT ?? '';
  if (!validUserAgent.test(userAgent)) throw new Error('Invalid WEB_TOOLS_USER_AGENT');
  const url = endpoint(env.MODEL_URL);
  return {
    port,
    origin,
    enabled,
    userAgent: userAgent.trim() || undefined,
    token: env.WEB_TOOLS_TOKEN ?? '',
    db: env.WEB_TOOLS_DB ?? ':memory:',
    endpoint: endpoint(env.SEARXNG_URL),
    model: url ? { url, name: env.MODEL_NAME || 'qwen4', key: env.MODEL_KEY } : undefined
  };
}
type Config = ReturnType<typeof settings>;
const digest = (s: string) => createHash('sha256').update(s).digest();

export function listen(config: Config, read?: Reader) {
  const jobs = new Jobs(config.db);
  const hostOK = localhostHostValidation();
  const maxRequestBodySize = 256 * 1024;
  const handler = createMcpHandler(
    ({ requestInfo }) => {
      const url = new URL(requestInfo!.url);
      const tools = selected(url.searchParams.get('tools') ?? undefined, config.enabled);
      const owner = digest(
        'http:' + config.token + ':' + (requestInfo!.headers.get('origin') ?? '')
      ).toString('hex');
      const reader = read ?? pageReader(requestInfo!.headers.get(userAgentHeader) || config.userAgent);
      return registry(tools, owner, jobs, reader, config.endpoint, config.model, requestInfo!.signal);
    },
    { maxRequestBodySize }
  );
  const handle = toNodeHandler(handler, { maxRequestBodySize });
  const server = createServer((req, res) => {
    if (!hostOK(req, res)) return;
    if (req.url?.split('?')[0] !== '/mcp') return res.writeHead(404).end();
    const origin = req.headers.origin;
    if (origin !== undefined) {
      if (origin !== config.origin) return res.writeHead(403).end();
      res.setHeader('Access-Control-Allow-Origin', origin);
      res.setHeader('Vary', 'Origin');
      res.setHeader('Access-Control-Allow-Methods', 'POST, GET, OPTIONS, DELETE');
      res.setHeader(
        'Access-Control-Allow-Headers',
        req.headers['access-control-request-headers'] || 'content-type, authorization, mcp-protocol-version'
      );
      res.setHeader('Access-Control-Expose-Headers', 'mcp-protocol-version, mcp-session-id');
    }
    if (req.method === 'OPTIONS') return res.writeHead(204).end();
    if (
      config.token &&
      !timingSafeEqual(digest(req.headers.authorization ?? ''), digest('Bearer ' + config.token))
    )
      return res.writeHead(401, { 'WWW-Authenticate': 'Bearer' }).end();
    const agent = req.headers[userAgentHeader] ?? '';
    if (typeof agent !== 'string' || !validUserAgent.test(agent))
      return res.writeHead(400).end('Invalid X-Zero-User-Agent');
    try {
      const params = new URL(req.url, 'http://localhost').searchParams;
      if (params.getAll('tools').length > 1) throw new Error('Duplicate selection');
      selected(params.get('tools') ?? undefined, config.enabled);
    } catch {
      return res.writeHead(400).end('Invalid tool selection');
    }
    void handle(req, res).catch(() => {
      if (!res.headersSent) res.writeHead(500);
      res.end();
    });
  });
  server.once('close', () => {
    jobs.close();
    void handler.close();
  });
  return server.listen(config.port, '127.0.0.1');
}

export function stdio(config: Config, selection?: string, read: Reader = pageReader(config.userAgent)) {
  const tools = selected(selection, config.enabled);
  const jobs = new Jobs(config.db);
  const handle = serveStdio(() => registry(tools, 'stdio', jobs, read, config.endpoint, config.model));
  process.stdin.once('end', () => jobs.close());
  return () => {
    jobs.close();
    void handle.close();
  };
}
