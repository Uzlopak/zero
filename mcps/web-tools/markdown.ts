import TurndownService from 'turndown';
import { gfm } from 'turndown-plugin-gfm';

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

// GFM needs one heading row. An implicit header following a caption or
// colgroup is otherwise missed, causing the plugin to emit raw HTML.
function prepareTable(table: HTMLTableElement) {
  const doc = table.ownerDocument;
  if (table.caption) {
    const caption = doc.createElement('p');
    caption.append(...table.caption.childNodes);
    table.before(caption);
    table.deleteCaption();
  }
  const row = table.rows[0];
  if (!row) {
    table.remove();
    return;
  }
  const head = table.createTHead();
  if (!head.rows.length) {
    if ([...row.cells].every((cell) => cell.tagName === 'TH')) head.append(row);
    else {
      const header = head.insertRow();
      for (const _ of row.cells) header.append(doc.createElement('th'));
    }
  } else if (head.rows.length > 1) {
    const extra = doc.createElement('tbody');
    extra.append(...[...head.rows].slice(1));
    head.after(extra);
  }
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

export function markdown(main: HTMLElement) {
  for (const table of main.querySelectorAll('table')) prepareTable(table);
  return new TurndownService({ codeBlockStyle: 'fenced', headingStyle: 'atx' })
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
