import { createInterface } from 'node:readline';
import { performance } from 'node:perf_hooks';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const source = process.env.ZERO_TS_SOURCE;
if (!source) throw new Error('Set ZERO_TS_SOURCE to the TypeScript source directory');
const { extract } = await import(pathToFileURL(resolve(source, 'pages.ts')).href);
for await (const line of createInterface({ input: process.stdin, crlfDelay: Infinity })) {
  const request = JSON.parse(line);
  if (request.ping) {
    process.stdout.write(JSON.stringify({ id: request.id }) + '\n');
    continue;
  }
  const start = performance.now();
  try {
    const page = extract({ url: request.url, type: request.type, body: request.body });
    const elapsed_ms = performance.now() - start;
    process.stdout.write(JSON.stringify({ id: request.id, elapsed_ms, page: {
      title: page.title, text: page.text, author: page.author ?? null,
      published: page.published ?? null, links: page.links,
    } }) + '\n');
  } catch (error) {
    process.stdout.write(JSON.stringify({ id: request.id, elapsed_ms: performance.now() - start, error: String(error.message) }) + '\n');
  }
}
