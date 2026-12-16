import TurndownService from 'turndown';
import { prepareTables } from './markdown-tables.ts';
import { gfm } from 'turndown-plugin-gfm';

// The DOM has decoded HTML once. A Markdown reader must not decode a
// literal entity a second time, particularly in a URL query parameter.
function escapeEntities(value: string) {
  return value.replace(/&(?=(?:[a-z][a-z0-9]*|#\d+|#x[\da-f]+);)/gi, '&amp;');
}

class PageMarkdown extends TurndownService {
  override escape(value: string) {
    // Turndown bypasses this hook for inline and fenced code.
    return escapeEntities(super.escape(value)).replaceAll('<', '&lt;');
  }
}

function fencedExample(node: HTMLElement) {
  const code = (node.textContent ?? '').replace(/\n$/, '');
  const hint = node.dataset.language ?? '';
  const language = /^[\w+#.-]+$/.test(hint) ? hint : '';
  let width = 3;
  for (const match of code.matchAll(/^ {0,3}(`{3,})/gm)) {
    width = Math.max(width, match[1].length + 1);
  }
  const fence = '`'.repeat(width);
  return '\n\n' + fence + language + '\n' + code + '\n' + fence + '\n\n';
}

function subOrSuperscript(content: string, node: HTMLElement) {
  if (node.querySelector('a')) return content;
  const superscript = node.tagName === 'SUP';
  const value = node.textContent.trim().replaceAll('−', '-');
  if (/^[0-9+-]+$/.test(value)) {
    const symbols = superscript ? '⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻' : '₀₁₂₃₄₅₆₇₈₉₊₋';
    return value.replace(/./g, (c) => symbols['0123456789+-'.indexOf(c)]);
  }
  return (superscript ? '^(' : '_(') + content + ')';
}

function prepareOrderedList(list: HTMLOListElement) {
  const items = [...list.children].filter((el): el is HTMLLIElement => el.tagName === 'LI');
  const hasNumber = (value: string | null) => /^\s*[+-]?\d/.test(value ?? '');
  const start = list.reversed && !hasNumber(list.getAttribute('start')) ? items.length : list.start;
  // Markdown renderers increment from the first marker, ignoring later
  // overrides and even merging adjacent lists. Spell out exceptional ordinals.
  if (
    !list.reversed &&
    start >= 0 &&
    start + items.length <= 1_000_000_000 &&
    list.previousElementSibling?.tagName !== 'OL' &&
    !items.some((item) => item.hasAttribute('value'))
  ) {
    if (list.hasAttribute('start')) list.start = start;
    return;
  }
  const bullets = list.ownerDocument.createElement('ul');
  let number = start;
  for (const item of items) {
    if (hasNumber(item.getAttribute('value'))) number = item.value;
    const first = [...item.childNodes].find(
      (node) => node.nodeType === 1 || (node.nodeType === 3 && node.textContent?.trim())
    );
    const target = first?.nodeName === 'P' ? (first as Element) : item;
    target.prepend(number + '. ');
    number += list.reversed ? -1 : 1;
  }
  while (list.firstChild) bullets.append(list.firstChild);
  list.replaceWith(bullets);
}

export function markdown(main: HTMLElement) {
  for (const list of main.querySelectorAll('ol')) prepareOrderedList(list);
  prepareTables(main);
  for (const element of main.querySelectorAll('a[href], img[src]')) {
    for (const name of ['href', 'src', 'alt', 'title']) {
      const value = element.getAttribute(name);
      if (value?.includes('&')) element.setAttribute(name, escapeEntities(value));
    }
  }
  return new PageMarkdown({ codeBlockStyle: 'fenced', headingStyle: 'atx' })
    .use(gfm)
    .addRule('taskState', {
      filter: (node) =>
        node.nodeName === 'SPAN' &&
        node.hasAttribute('data-zero-task') &&
        (node.textContent === '☑' || node.textContent === '☐'),
      replacement: (_, node) => (node.textContent === '☑' ? '[x]' : '[ ]')
    })
    .addRule('subOrSuperscript', { filter: ['sup', 'sub'], replacement: subOrSuperscript })
    .addRule('preformatted', {
      filter: 'pre',
      replacement: (_, node) => fencedExample(node)
    })
    .addRule('tableCell', {
      filter: ['td', 'th'],
      replacement(content, node) {
        const value = content
          .trim()
          .replace(/\s*\n\s*/g, ' ')
          .replace(/\|/g, '\\|');
        return (node.previousElementSibling ? ' ' : '| ') + value + ' |';
      }
    })
    .turndown(main)
    .trim();
}
