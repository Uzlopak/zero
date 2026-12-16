import { createHash, timingSafeEqual } from 'node:crypto';
import { createServer } from 'node:http';
import {
  createMcpHandler,
  fromJsonSchema,
  McpServer,
  type CallToolResult
} from '@modelcontextprotocol/server';
import { localhostHostValidation, toNodeHandler } from '@modelcontextprotocol/node';
import { evaluate, type Answer, type Request } from './evaluate.ts';
import { describeError } from './errors.ts';
import input from './schemas/calculate.schema.json' with { type: 'json' };
import output from './schemas/calculate.output.schema.json' with { type: 'json' };

const inputSchema = fromJsonSchema<Request>(input);
const outputSchema = fromJsonSchema<Answer>(output);

export function calculatorServer() {
  const server = new McpServer({ name: 'zero-calculator', version: '0.1.0' });
  server.registerTool(
    'calculate',
    {
      description:
        'Calculate with exact integers and fractions by default. Also supports statistics, bases, unit conversion, approximate scientific math, symbolic algebra and calculus.',
      inputSchema,
      outputSchema,
      annotations: { readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false }
    },
    async (input, ctx): Promise<CallToolResult> => {
      try {
        const pending = evaluate(input, ctx.mcpReq.signal);
        const answer = pending instanceof Promise ? await pending : pending;
        const text = answer.exact === false ? '≈ ' + answer.result : answer.result;
        return { content: [{ type: 'text', text }], structuredContent: answer };
      } catch (error) {
        const failure = describeError(error);
        const text = '[' + failure.code + '] ' + failure.message + '. ' + failure.hint;
        return { isError: true, content: [{ type: 'text', text }], structuredContent: failure };
      }
    }
  );
  return server;
}

export function settings(env: NodeJS.ProcessEnv) {
  const port = env.CALCULATOR_PORT?.trim() ?? '3101';
  if (!/^\d+$/.test(port) || Number(port) < 1 || Number(port) > 65535)
    throw new Error('Invalid CALCULATOR_PORT');
  const origin = env.CALCULATOR_ORIGIN ?? 'http://127.0.0.1:8080';
  if (!/^https?:\/\//.test(origin) || URL.parse(origin)?.origin !== origin)
    throw new Error('Invalid CALCULATOR_ORIGIN');
  const token = env.CALCULATOR_TOKEN ?? '';
  if (token && !/^[!-~]+$/.test(token)) throw new Error('Invalid CALCULATOR_TOKEN');
  return { port: Number(port), origin, token };
}

const digest = (token: string) => createHash('sha256').update(token).digest();

export function listen(config: ReturnType<typeof settings>) {
  const hostOK = localhostHostValidation();
  const maxRequestBodySize = 64 * 1024;
  const handler = createMcpHandler(calculatorServer, { maxRequestBodySize });
  const handle = toNodeHandler(handler, { maxRequestBodySize });
  const authorization = config.token ? digest('Bearer ' + config.token) : undefined;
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
        req.headers['access-control-request-headers'] ?? 'content-type, authorization, mcp-protocol-version'
      );
      res.setHeader('Access-Control-Expose-Headers', 'mcp-protocol-version, mcp-session-id');
    }
    if (req.method === 'OPTIONS') return res.writeHead(204).end();
    if (authorization && !timingSafeEqual(authorization, digest(req.headers.authorization ?? '')))
      return res.writeHead(401, { 'WWW-Authenticate': 'Bearer' }).end();
    void handle(req, res).catch(() => {
      if (!res.headersSent) res.writeHead(500);
      res.end();
    });
  });
  server.once('close', () => void handler.close());
  return server.listen(config.port, '127.0.0.1');
}
