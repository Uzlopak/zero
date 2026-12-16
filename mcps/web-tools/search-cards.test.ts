import test from 'node:test';
import assert from 'node:assert/strict';
import { searchCards } from './search-cards.ts';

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

test('a context limit closes a Markdown fence without cutting through its delimiters', () => {
  const text = 'Intro\n~~~~js\nfirst\n~~~\nlast line\n~~~~';
  const cards = (budget: number) =>
    searchCards([{ ...source, text }], header.length + budget).slice(header.length);
  assert.equal(cards(100), text);
  assert.equal(cards(15), 'Intro\n');
  assert.equal(cards(27), 'Intro\n~~~~js\nfirst\n~~~\n~~~~');
  assert.equal(cards(10), 'Intro\n');
});
