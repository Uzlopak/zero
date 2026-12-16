import { createServer } from 'node:http';
import { errorMonitor } from 'node:events';
import { createHash, timingSafeEqual } from 'node:crypto';
import { createMcpHandler } from '@modelcontextprotocol/server';
import { serveStdio, StdioServerTransport } from '@modelcontextprotocol/server/stdio';
import { localhostHostValidation, toNodeHandler } from '@modelcontextprotocol/node';
import { Jobs } from './jobs.ts';
import { HttpCalls, withSessionIds } from './http-calls.ts';
import { registry, selected } from './registry.ts';
import { pageReader, type Reader } from './pages.ts';

const userAgentHeader = 'x-zero-user-agent';
const validUserAgent = /^[\x20-\x7e]{0,1024}$/;

function endpoint(name: string, value?: string) {
  if (!value) return;
  const url = URL.parse(value);
  if (
    !url ||
    !['http:', 'https:'].includes(url.protocol) ||
    url.username ||
    url.password ||
    url.href.includes('#')
  )
    throw new Error(name + ' requires an HTTP(S) URL without credentials or fragments');
  return url.href;
}

function bearer(name: string, value?: string) {
  // Header construction errors can include the entire rejected value.
  if (value && !/^[!-~]+$/.test(value))
    throw new Error('Invalid ' + name + '. Use a printable ASCII token without whitespace.');
  return value;
}

export function toolSettings(env: NodeJS.ProcessEnv) {
  const enabled = env.WEB_TOOLS_ENABLED ?? 'all';
  selected('all', enabled);
  const userAgent = env.WEB_TOOLS_USER_AGENT ?? '';
  if (!validUserAgent.test(userAgent)) throw new Error('Invalid WEB_TOOLS_USER_AGENT');
  const url = endpoint('MODEL_URL', env.MODEL_URL);
  return {
    enabled,
    userAgent: userAgent.trim() || undefined,
    db: env.WEB_TOOLS_DB ?? ':memory:',
    endpoint: endpoint('SEARXNG_URL', env.SEARXNG_URL),
    model: url ? { url, name: env.MODEL_NAME || 'qwen4', key: bearer('MODEL_KEY', env.MODEL_KEY) } : undefined
  };
}

export function settings(env: NodeJS.ProcessEnv) {
  const rawPort = env.WEB_TOOLS_PORT?.trim() ?? '3100';
  const port = Number(rawPort);
  if (!/^\d+$/.test(rawPort) || port < 1 || port > 65535) throw new Error('Invalid WEB_TOOLS_PORT');
  const origin = env.WEB_TOOLS_ORIGIN ?? 'http://127.0.0.1:8080';
  if (URL.parse(origin)?.origin !== origin || !/^https?:/.test(origin))
    throw new Error('Invalid WEB_TOOLS_ORIGIN');
  return {
    ...toolSettings(env),
    port,
    origin,
    token: bearer('WEB_TOOLS_TOKEN', env.WEB_TOOLS_TOKEN) ?? ''
  };
}
type Config = ReturnType<typeof settings>;
const digest = (s: string) => createHash('sha256').update(s).digest();

export function listen(config: Config, read?: Reader) {
  const jobs = new Jobs(config.db);
  const hostOK = localhostHostValidation();
  const maxRequestBodySize = 256 * 1024;
  const calls = new HttpCalls();
  const handler = createMcpHandler(
    ({ requestInfo, era }) => {
      const url = new URL(requestInfo!.url);
      const tools = selected(url.searchParams.get('tools') ?? undefined, config.enabled);
      const owner = digest(
        'http:' + config.token + ':' + (requestInfo!.headers.get('origin') ?? '')
      ).toString('hex');
      const scope = era === 'legacy' ? calls.scope(requestInfo!, owner) : undefined;
      const reader = read ?? pageReader(requestInfo!.headers.get(userAgentHeader) || config.userAgent);
      return registry(tools, owner, jobs, reader, config.endpoint, config.model, requestInfo!.signal, scope);
    },
    { maxRequestBodySize }
  );
  const handle = toNodeHandler(withSessionIds(handler), { maxRequestBodySize });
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
  const release = () => {
    jobs.close();
    void handler.close();
  };
  // A bind failure emits error without close. Keep the error visible to the caller.
  server.once(errorMonitor, release);
  server.once('listening', () => server.off(errorMonitor, release));
  server.once('close', release);
  return server.listen(config.port, '127.0.0.1');
}

export function stdio(
  config: ReturnType<typeof toolSettings>,
  selection?: string,
  read: Reader = pageReader(config.userAgent)
) {
  const tools = selected(selection, config.enabled);
  const jobs = new Jobs(config.db);
  const transport = new StdioServerTransport();
  const handle = serveStdio(() => registry(tools, 'stdio', jobs, read, config.endpoint, config.model), {
    transport
  });
  // The SDK can close the wire on a failed write while stdin remains open.
  // Keep the SDK's own teardown and stop retained work on every terminal path.
  const onclose = transport.onclose;
  transport.onclose = () => {
    try {
      onclose?.();
    } finally {
      jobs.close();
    }
  };
  return () => {
    jobs.close();
    void handle.close();
  };
}
