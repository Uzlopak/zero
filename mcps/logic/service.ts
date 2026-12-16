import { createHash, timingSafeEqual } from 'node:crypto';
import { createServer } from 'node:http';
import {
  createMcpHandler,
  fromJsonSchema,
  McpServer,
  type CallToolResult
} from '@modelcontextprotocol/server';
import { localhostHostValidation, toNodeHandler } from '@modelcontextprotocol/node';
import { describe } from './errors.ts';
import { LogicWorker } from './worker.ts';
import type { Request, Answer } from './types.ts';
import logic from './schemas/check_logic.schema.json' with { type: 'json' };
import schedule from './schemas/solve_schedule.schema.json' with { type: 'json' };
import smt from './schemas/solve_smtlib.schema.json' with { type: 'json' };
import output from './schemas/result.output.schema.json' with { type: 'json' };

const solver = new LogicWorker();
const outputSchema = fromJsonSchema<Answer>(output);
const tools = [
  {
    name: 'check_logic',
    schema: logic,
    description:
      'Check rules for consistency, prove a claim or compare two claims. Returns witnesses, counterexamples or conflicting rule numbers. Supply rules or claim.'
  },
  {
    name: 'solve_schedule',
    schema: schedule,
    description:
      'Find a feasible schedule with start and finish windows, dependencies and shared resources. Reports conflicting constraints when infeasible.'
  },
  {
    name: 'solve_smtlib',
    schema: smt,
    description:
      'Solve one local Z3 SMT-LIB 2 problem. Returns a model, conflicting assertion labels or unknown. Use for puzzles and general constraints.'
  }
].map(({ name, schema, description }) => ({
  name,
  description,
  inputSchema: fromJsonSchema<Record<string, unknown>>(schema)
}));

export function logicServer() {
  const server = new McpServer({ name: 'zero-logic', version: '0.1.0' });
  for (const { name, description, inputSchema } of tools) {
    server.registerTool(
      name,
      {
        description,
        inputSchema,
        outputSchema,
        annotations: {
          readOnlyHint: true,
          destructiveHint: false,
          idempotentHint: true,
          openWorldHint: false
        }
      },
      async (args, ctx): Promise<CallToolResult> => {
        try {
          const answer = await solver.run({ ...args, tool: name } as Request, ctx.mcpReq.signal);
          return { content: [{ type: 'text', text: JSON.stringify(answer) }], structuredContent: answer };
        } catch (error) {
          const failure = describe(error);
          return {
            isError: true,
            content: [{ type: 'text', text: JSON.stringify(failure) }],
            structuredContent: failure
          };
        }
      }
    );
  }
  return server;
}
export function settings(env: NodeJS.ProcessEnv) {
  const port = env.LOGIC_PORT?.trim() ?? '3102';
  if (!/^\d+$/.test(port) || Number(port) < 1 || Number(port) > 65535) throw new Error('Invalid LOGIC_PORT');
  const origin = env.LOGIC_ORIGIN ?? 'http://127.0.0.1:8080';
  if (!/^https?:\/\//.test(origin) || URL.parse(origin)?.origin !== origin)
    throw new Error('Invalid LOGIC_ORIGIN');
  const token = env.LOGIC_TOKEN ?? '';
  if (token && !/^[!-~]+$/.test(token)) throw new Error('Invalid LOGIC_TOKEN');
  return { port: Number(port), origin, token };
}

const digest = (token: string) => createHash('sha256').update(token).digest();

export function listen(config: ReturnType<typeof settings>) {
  const hostOK = localhostHostValidation();
  const maxRequestBodySize = 64 * 1024;
  const handler = createMcpHandler(logicServer, { maxRequestBodySize });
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
