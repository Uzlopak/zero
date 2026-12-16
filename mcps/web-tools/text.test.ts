import test from 'node:test';
import assert from 'node:assert/strict';
import { marked } from 'marked';
import { fetchPages } from './pages.ts';
import { searchCards } from './search-cards.ts';
import { Search } from './search.ts';
import { truncateMarkdown } from './text.ts';

const url = 'https://docs.test/';
const other = 'https://next.test/';

test('a document that leaves a fence open at EOF cannot absorb the next fetched page', async (t) => {
  const code = '~~~ts\nconst label = "😀";';
  const read = async (address: string) => ({
    url: address,
    title: address === url ? 'First' : 'Next',
    text: address === url ? code : 'Second page',
    links: []
  });
  const single = await fetchPages({ urls: [url] }, read, t.signal);
  assert(single.text.endsWith(code));
  for (const maxCharacters of [100, 24]) {
    const batch = await fetchPages({ urls: [url, other], maxCharacters }, read, t.signal);
    const html = marked.parse(batch.text, { async: false });
    assert.match(html, /<\/code><\/pre>\s*<h1>Next<\/h1>/);
    assert([...batch.text.split('\n\n')[1]].length <= maxCharacters);
  }
});

test('open source fences cannot turn later source cards or excerpt notices into code', () => {
  const text = '```js\nexample()';
  const source = { url, title: 'Guide', text };
  const cards = searchCards([source, { url: other, title: 'Next', text: 'Proof' }], 1000);
  assert.match(cards, /example\(\)\n```\n\n---\n\nTitle: Next/);
  const notice = '[Search excerpt only]';
  assert(searchCards([{ ...source, notice }], 1000).endsWith('```\n' + notice));
});

test('search closes the summary, primary page and each child before the next section', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => Response.json({ results: [{ url }] }));
  const search = new Search(
    'https://search.test/',
    async (address) => ({
      url: address,
      title: 'Guide',
      text: '~~~ts\n' + new URL(address).pathname,
      links: [url + 'one', url + 'two']
    }),
    async () => '```\nSummary'
  );
  const [hit] = await search.find(
    'web_search_advanced',
    { query: 'x', enableSummary: true, textMaxCharacters: 100, subpages: 2, numResults: 1 },
    t.signal
  );
  const html = marked.parse(hit.text, { async: false });
  assert.equal((html.match(/<pre>/g) ?? []).length, 4, html);
  assert.equal((html.match(/<p>Subpage:/g) ?? []).length, 2, html);
});

test('truncated balanced fences retain their original marker and stay within the character limit', () => {
  const text = 'Before\n~~~~js\n😀 start\n~~~\nmore\n~~~~';
  assert.equal(truncateMarkdown(text, 100), text);
  const excerpt = truncateMarkdown(text, 29);
  assert.equal(excerpt, 'Before\n~~~~js\n😀 start\n~~\n~~~~');
  assert.equal([...excerpt].length, 29);
});
