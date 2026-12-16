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

test('cutting a web address cannot create a clickable link to a different page', () => {
  const address = 'https://docs.test/release/v2?tab=changes';
  for (const [text, expected] of [
    ['Read [Release](' + address + ') today', 'Read [Release]…'],
    ['View ![chart](' + address + ') today', 'View ![chart]…'],
    ['Get <' + address + '> now', 'Get …'],
    ['Visit ' + address + ' now', 'Visit …'],
    [address, '…']
  ]) {
    const limit = text.indexOf('/v2') + 2;
    const excerpt = truncateMarkdown(text, limit);
    assert.equal(excerpt, expected);
    assert.doesNotMatch(marked.parse(excerpt, { async: false }), /href=|src=/);
    assert([...excerpt].length <= limit);
  }
  const link = '[Release](' + address + ')';
  assert.equal(truncateMarkdown(link + '. Next.', link.length), link);
  assert.equal(truncateMarkdown(address + ' next', address.length), address);
  const example = '```\n' + address + '\n```';
  assert.match(truncateMarkdown(example, 30), /https:\/\/docs.test/);
});

test('the combined search budget cannot turn a subpage URL into a different address', () => {
  const text = 'Some details\nSubpage: ' + other + 'docs/latest\nDocument';
  const base = { url, title: 'Guide', text };
  const cards = searchCards([base], 1000);
  const clipped = searchCards([base], cards.indexOf('latest') + 2);
  assert(!clipped.includes(other), clipped);
  assert(clipped.includes('Some details'));
});

test('search snippet limits and fallback notices do not preserve half of an address', async (t) => {
  const address = 'https://docs.test/download/v1';
  const content = 'See ' + address + ' for details';
  let lead = '';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ results: [{ url, content: lead + content }] })
  );
  const search = new Search('https://search.test/', async () => {
    throw new Error('offline');
  });
  const [fallback] = await search.find(
    'web_search_advanced',
    { query: 'x', textMaxCharacters: 26 },
    t.signal
  );
  assert.equal(fallback.text, 'See …');
  lead = 'a'.repeat(486);
  const [snippet] = await search.find('web_search', { query: 'x' }, t.signal);
  assert.equal(snippet.text, lead + 'See …');
  const live = new Search('https://search.test/', async (url) => ({
    url,
    text: content,
    title: 'Guide',
    links: []
  }));
  const [passage] = await live.find(
    'web_search_advanced',
    { query: 'see', enableHighlights: true, highlightsMaxCharacters: 26 },
    t.signal
  );
  assert.equal(passage.text, 'See …');
});

test('cutting immediately before sentence punctuation preserves a complete bare URL', () => {
  const page = 'https://docs.test/api?v=1';
  const sentence = 'Read ' + page;
  for (const tail of ['. More', ', then', '! Next', '?', ': notes', '; then', '...\nNext']) {
    const original = marked.parse(sentence + tail, { async: false });
    assert(original.includes('href="' + page + '"'));
    assert.equal(truncateMarkdown(sentence + tail, sentence.length), sentence, tail);
  }
  for (const tail of ['.json', '?next=details', ',more', ':version', ';part=2', '!important']) {
    assert.equal(truncateMarkdown(sentence + tail, sentence.length), 'Read …', tail);
  }
  const link = '[API](' + page;
  assert.equal(truncateMarkdown(link + '. "More")', link.length), '[API]…');
});
