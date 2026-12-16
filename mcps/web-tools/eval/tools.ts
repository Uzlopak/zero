import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { Jobs } from '../jobs.ts';
import { readPage, type Reader } from '../pages.ts';
import { publicUrl } from '../network.ts';
import { registry } from '../registry.ts';
import type { Call, Hit, Tool } from './types.ts';

function hits(text: string): Hit[] {
  if (text === 'No search results found.') return [];
  return text.split('\n\n---\n\n').map((card) => {
    const row = /^Title: (.*)\nURL: (.+)\nPublished: (.*)\nAuthor: .*\nHighlights:\n([\s\S]*)$/.exec(card);
    if (!row) throw new Error('Unrecognized search card');
    const [, title, url, date, snippet] = row;
    return { title, url: publicUrl(url).href, snippet, ...(date !== 'N/A' && { published: date }) };
  });
}

function failure(text: string): Call['error'] {
  if (/HTTP (401|403|429|451)\b/.test(text)) return 'blocked';
  if (/no readable content|unsupported content type/i.test(text)) return 'unreadable';
  if (/timed? ?out|timeout/i.test(text)) return 'timeout';
  return 'tool error';
}

// Use the actual MCP handlers, schemas and result formatting without listening
// on a port. A run cannot discover any other tools or use a saved job database.
export async function openTools(endpoint: string, read: Reader = readPage) {
  const jobs = new Jobs(':memory:');
  const server = registry(['web_search', 'web_fetch'], 'evaluation', jobs, read, endpoint);
  const client = new Client({ name: 'zero-eval', version: '1' });
  const [a, b] = InMemoryTransport.createLinkedPair();
  const close = async () => {
    try {
      await client.close();
    } finally {
      jobs.close();
      await server.close();
    }
  };
  try {
    await server.connect(a);
    await client.connect(b);
    const definitions = (await client.listTools()).tools.map(({ name, description, inputSchema }) => ({
      type: 'function',
      function: { name, description, parameters: inputSchema }
    }));
    return {
      definitions,
      async invoke(name: Tool, input: string, signal: AbortSignal): Promise<Partial<Call>> {
        const args =
          name === 'web_search' ? { query: input, numResults: 5 } : { urls: [input], maxCharacters: 3000 };
        const result = await client.callTool({ name, arguments: args }, { signal });
        const item = result.content[0];
        if (item?.type !== 'text') throw new Error('Expected tool text');
        if (result.isError) return { error: failure(item.text) };
        if (name === 'web_search') {
          const results = hits(item.text);
          return results.length ? { results } : { error: 'empty' };
        }
        const match = /^# .*\nURL: (.+)\n(?:Published: .*\n)?(?:Author: .*\n)?\n([\s\S]+)$/.exec(item.text);
        if (!match) return { error: 'unreadable' };
        return { page: { url: publicUrl(match[1]).href, text: match[2] } };
      },
      [Symbol.asyncDispose]: close
    };
  } catch (error) {
    await close();
    throw error;
  }
}
export type Tools = Awaited<ReturnType<typeof openTools>>;
