import test from 'node:test';
import assert from 'node:assert/strict';
import { searchCards } from './search-cards.ts';
import { Search } from './search.ts';
import { readPage } from './pages.ts';

const source = { title: 'Guide', url: 'https://docs.test/', text: 'Example 😀' };
const notice = '[Search excerpt only. Page read failed: HTTP 503]';
const header = searchCards([{ ...source, text: '' }], 1000);

test('a combined context limit never presents an excerpt as a successful page read', () => {
  const fallback = { ...source, notice };
  assert.equal(searchCards([fallback], 1000), header + source.text + '\n' + notice);
  const short = '[Search excerpt only]';
  assert.equal(searchCards([fallback], header.length + short.length + 4), header + 'Exa\n' + short);
  assert.equal(searchCards([fallback], header.length + 6), header);
  assert.equal(searchCards([fallback], header.length + notice.length + 4), header + 'Exa\n' + notice);
});

test('escaping a card separator preserves surrounding blank lines and indentation', () => {
  const text = 'Heading\n\n---\n\n    indented\n\nend';
  assert.equal(searchCards([{ ...source, text }], 1000), header + text.replace('---', '—'));
});

test('card separators are escaped only outside fenced examples', () => {
  const yaml = '~~~yaml\n---\nkey: value\n---\n~~~';
  const example = '````md\n```\n---\n```\n````';
  const text = [yaml, '---', example, '---', 'End'].join('\n');
  const expected = [yaml, '—', example, '—', 'End'].join('\n');
  assert.equal(searchCards([{ ...source, text }], 1000), header + expected);
  const unfinished = '~~~yaml\n---\nTitle: Example\nURL: https://sample.test/';
  assert.equal(searchCards([{ ...source, text: unfinished }], 1000), header + unfinished + '\n~~~');
});

test('a context limit closes a Markdown fence without cutting through its delimiters', () => {
  const text = 'Intro\n~~~~js\nfirst\n~~~\nlast line\n~~~~';
  const cards = (budget: number) =>
    searchCards([{ ...source, text }], header.length + budget).slice(header.length);
  assert.equal(cards(100), text);
  assert.equal(cards(15), 'Intro\n');
  assert.equal(cards(27), 'Intro\n~~~~js\nfirst\n~~~\n~~~~');
  assert.equal(cards(10), 'Intro\n');
});

test('a placeholder HTML title cannot hide an otherwise valid card in Zero', async (t) => {
  t.mock.method(globalThis, 'fetch', async (request: URL) => {
    if (request.hostname === 'search.test') return Response.json({ results: [{ url: source.url }] });
    return new Response('<title>N/A</title><meta name="author" content="N/A"><main>Article</main>', {
      headers: { 'content-type': 'text/html' }
    });
  });
  const search = new Search('https://search.test/', readPage);
  const hits = await search.find('web_search_advanced', { query: 'x' }, t.signal);
  assert.match(searchCards(hits, 1000), /^Title: docs\.test\nURL: https:\/\/docs\.test\//);
  assert.equal(hits[0].author, undefined);
});
