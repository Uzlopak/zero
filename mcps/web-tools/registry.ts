import { readFileSync } from 'node:fs';
import {
  McpServer,
  fromJsonSchema,
  type CallToolResult,
  type ServerContext
} from '@modelcontextprotocol/server';
import { fetchPages, type Reader } from './pages.ts';
import { Search } from './search.ts';
import { Jobs } from './jobs.ts';
import { registerHelp } from './help.ts';
import { agentOutput } from './agent-output.ts';
import type { HttpCalls } from './http-calls.ts';
import { research } from './research.ts';
import { complete, type Model, type Json } from './synthesis.ts';
import { reason } from './network.ts';
import { exceedsCharacters } from './text.ts';

const description = {
  web_search: 'Search the public web for up to 10 sources by default. Returns links and excerpts.',
  web_fetch: 'Read public URLs as Markdown. Default 3000 characters per page. No browser scripts or login.',
  web_search_advanced:
    'Search with filters, page reads, passages, optional summaries and same-site subpages. One approval can read multiple URLs.',
  crawling:
    'Read a batch of public URLs as Markdown. Default 3000 characters per page. No browser scripts or login.',
  get_code_context: 'Find public technical documentation and code with source links. May read several pages.',
  company_research: 'Find public company sources and reports.',
  people_search: 'Search publicly indexed professional profiles.',
  linkedin_search: 'Find publicly indexed LinkedIn profiles.',
  deep_search:
    'Research an objective and return a cited report. Runs multiple searches and reads and calls the configured model.',
  agent_run:
    'Start research with query. Resume with runId alone. If the wait is interrupted, research continues. Repeating a query creates a new job. One approval can trigger multiple searches, reads and model calls.',
  agent_run_status: 'Get the current state and available output of a research run.',
  deep_researcher_start:
    'Start a retained job with multiple searches, page reads and model calls. Returns a researchId.',
  deep_researcher_check: 'Look up an existing research report by researchId.'
};
type Name = keyof typeof description;
const names = Object.keys(description) as Name[];
function expand(value: string, all: Iterable<Name> = names) {
  const wanted = new Set<Name>();
  for (const name of value.split(',').map((s) => s.trim())) {
    if (name === 'all') {
      for (const n of all) wanted.add(n);
    } else if (name === 'agent_tools') {
      wanted.add('agent_run');
      wanted.add('agent_run_status');
    } else if (Object.hasOwn(description, name)) wanted.add(name as Name);
    else throw new Error('Unknown tool selection');
  }
  return wanted;
}
export function selected(value: string | undefined, enabled: string): Name[] {
  const allowed = expand(enabled);
  const wanted = expand(value ?? 'web_search,web_fetch', allowed);
  if (value !== undefined && [...wanted].some((n) => !allowed.has(n))) throw new Error('Disabled tool');
  return names.filter((n) => wanted.has(n) && allowed.has(n));
}

function schema(name: string) {
  const contract = JSON.parse(
    readFileSync(new URL('./schemas/' + name + '.schema.json', import.meta.url), 'utf8')
  );
  return fromJsonSchema<Json>(contract);
}
const inputs = new Map(names.map((name) => [name, schema(name)]));
const text = (value: string, isError = false): CallToolResult => ({
  content: [{ type: 'text', text: value }],
  isError
});

function validateArguments(args: Json) {
  // URL and JSON serialization can silently replace lone surrogates and
  // non-finite numbers, including values inside free-form research rows.
  const serialized = JSON.stringify(args, (key, value) => {
    if (!key.isWellFormed() || (typeof value === 'string' && !value.isWellFormed()))
      throw new Error('Tool arguments must contain valid Unicode');
    if (typeof value === 'number' && !Number.isFinite(value))
      throw new Error('Tool argument numbers must be finite');
    return value;
  });
  if (exceedsCharacters(serialized, 65536)) throw new Error('Tool arguments exceed 65536 characters');
}

export function registry(
  tools: Name[],
  owner: string,
  jobs: Jobs,
  read: Reader,
  endpoint?: string,
  model?: Model,
  disconnect?: AbortSignal,
  calls?: ReturnType<HttpCalls['scope']>
) {
  const server = new McpServer({ name: 'zero-web-tools', version: '0.1.0' });
  registerHelp(server, tools, description);
  if (calls)
    server.server.setNotificationHandler('notifications/cancelled', ({ params }) => {
      if (params.requestId !== undefined) calls.cancel(params.requestId);
    });
  const search = new Search(
    endpoint,
    read,
    model
      ? async (page, focus, signal) => {
          const answer = await complete(
            model,
            'Summarize the page in JSON as {"text":"summary"}.',
            { focus, text: page.text },
            signal
          );
          if (typeof answer.text !== 'string' || !answer.text.trim()) throw new Error('Invalid summary');
          return answer.text;
        }
      : undefined
  );
  for (const name of tools) {
    const structured = name === 'agent_run' || name === 'agent_run_status';
    const createsJob = name === 'agent_run' || name === 'deep_researcher_start';
    const invoke = async (args: Json, ctx: ServerContext): Promise<CallToolResult> => {
      const signals = [ctx.mcpReq.signal, AbortSignal.timeout(name === 'deep_search' ? 120000 : 45000)];
      if (disconnect) signals.push(disconnect);
      try {
        using call = calls?.begin(ctx.mcpReq.id);
        if (call) signals.push(call.signal);
        const signal = AbortSignal.any(signals);
        signal.throwIfAborted();
        validateArguments(args);
        if (name === 'web_fetch' || name === 'crawling') {
          const result = await fetchPages(args as { urls: string[]; maxCharacters?: number }, read, signal);
          return text(result.text, result.isError);
        }
        if (structured || name.startsWith('deep_')) {
          const progressToken = ctx.mcpReq._meta?.progressToken;
          const notify =
            progressToken === undefined
              ? undefined
              : (progress: number, message: string) =>
                  ctx.mcpReq.notify({
                    method: 'notifications/progress',
                    params: { progressToken, progress, message }
                  });
          const result = await research(name, args, owner, jobs, search, model, signal, notify);
          return {
            ...text(JSON.stringify(result), 'status' in result && result.status === 'failed'),
            ...(structured ? { structuredContent: { ...result } } : {})
          };
        }
        const options = {
          ...args,
          query: String(name === 'company_research' ? args.companyName : args.query)
        };
        return text(await search.cards(name, options, signal));
      } catch (error) {
        return text(reason(error), true);
      }
    };
    server.registerTool(
      name,
      {
        description: description[name],
        annotations: {
          readOnlyHint: !createsJob,
          destructiveHint: false,
          idempotentHint: !createsJob && name !== 'deep_search',
          openWorldHint: name !== 'agent_run_status' && name !== 'deep_researcher_check'
        },
        inputSchema: inputs.get(name)!,
        outputSchema: structured ? agentOutput : undefined
      },
      invoke
    );
  }
  return server;
}
