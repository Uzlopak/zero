// Test-only page reader. The callback records reads in the parent test process
// even when MCP itself runs in the stdio child.
import { backend } from './backend.ts';
import { stdio, toolSettings } from './service.ts';
import type { Reader } from './pages.ts';

export function fixtureReader(base: string): Reader {
  return async (url, signal) => {
    const callback = new URL('/read', base);
    callback.searchParams.set('url', url);
    await backend(callback, signal);
    return {
      url,
      title: 'Page',
      text:
        url === 'https://docs.test/long'
          ? 'Contents. '.repeat(1300) + 'The orbital period is 42 days.'
          : 'Material about the runtime. Useful evidence.',
      links: ['https://docs.test/other', 'https://docs.test/target']
    };
  };
}

if (import.meta.main) {
  const base = 'http://127.0.0.1:' + Number(process.argv[2]);
  stdio(
    toolSettings({
      SEARXNG_URL: base + '/search',
      MODEL_URL: base + '/v1/chat/completions',
      MODEL_KEY: process.env.MODEL_KEY
    }),
    'all',
    fixtureReader(base)
  );
}
