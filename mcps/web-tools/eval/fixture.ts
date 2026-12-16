import { createServer } from 'node:http';
import { once } from 'node:events';
import { extract, type Reader } from '../pages.ts';
import type { Task, Tool } from './types.ts';

const question = 'What is the fictional observatory schedule?';
const query = 'fictional observatory opening';
const url = 'https://observatory.test/schedule';
const quote = 'The observatory opens on Tuesdays at noon.';
export const examples: Task[] = ([undefined, 'web_search', 'web_fetch'] as const).map((fault) => ({
  id: fault ? 'recover-' + fault.replace('_', '-') : 'normal',
  group: 'smoke',
  query,
  prompt: question,
  targets: ['observatory.test'],
  rubric: 'Verify the opening day and time.',
  fault
}));

const read: Reader = async (target) => {
  if (target !== url) throw new Error('Unknown fixture URL');
  return extract({
    url,
    type: 'text/html',
    body: '<title>Observatory</title><article><p>' + quote + '</p></article>'
  });
};

// Both endpoints are scripted loopback services. No user endpoints, model
// credentials or public document reader are used for the smoke run.
export async function fixture() {
  const server = createServer(async (req, res) => {
    res.setHeader('content-type', 'application/json');
    if (req.url?.startsWith('/search?')) {
      res.end(
        JSON.stringify({ results: [{ url, title: 'Observatory hours', content: 'See the schedule.' }] })
      );
      return;
    }
    let body = '';
    for await (const part of req) body += part;
    const { messages, tools } = JSON.parse(body);
    if (tools.length !== 2 || req.headers.authorization) return res.writeHead(400).end();
    const results = messages
      .filter((m: { role: string }) => m.role === 'tool')
      .map((m: { content: string }) => JSON.parse(m.content));
    const action = (name: Tool, args: object) => ({
      role: 'assistant',
      content: null,
      tool_calls: [
        {
          id: 'call_' + messages.length,
          type: 'function',
          function: { name, arguments: JSON.stringify(args) }
        }
      ]
    });
    const message = !results.some((r: { results?: unknown }) => r.results)
      ? action('web_search', { query })
      : !results.some((r: { source?: number }) => r.source)
        ? action('web_fetch', { urls: [url] })
        : {
            role: 'assistant',
            content: JSON.stringify({ claims: [{ text: quote, citations: [{ source: 1, quote }] }] })
          };
    res.end(
      JSON.stringify({
        choices: [{ message, finish_reason: 'tool_calls' in message ? 'tool_calls' : 'stop' }]
      })
    );
  });
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  const addr = server.address();
  if (!addr || typeof addr === 'string') throw new Error('Missing fixture port');
  const base = 'http://127.0.0.1:' + addr.port;
  return {
    endpoint: base + '/search',
    model: { name: 'scripted', url: base + '/model' },
    read,
    [Symbol.dispose]() {
      server.close();
      server.closeAllConnections();
    }
  };
}
