import { JSDOM, VirtualConsole } from 'jsdom';
import { Readability } from '@mozilla/readability';
import TurndownService from 'turndown';
import { gfm } from 'turndown-plugin-gfm';
import { count, mapLimit, publicUrl, readPublic, reason, type DocumentBody } from './network.ts';
import { truncate } from './text.ts';

export type Page = {
  url: string;
  title: string;
  text: string;
  links: string[];
  author?: string;
  published?: string;
};
export type Reader = (
  url: string,
  signal: AbortSignal,
  timeout?: number,
  allowed?: (url: URL) => boolean
) => Promise<Page>;
export const readPage: Reader = async (url, signal, timeout, allowed) =>
  extract(await readPublic(url, signal, timeout, allowed));
export const singleLine = (text: string) => truncate(text.replace(/\s+/g, ' ').trim(), 512);
const noContent = 'No readable content. This page may require JavaScript.';

function cleanDocument(doc: Document) {
  doc
    .querySelectorAll(
      'script,style,noscript,iframe,object,embed,canvas,svg,form,nav,footer,template,[hidden],[aria-hidden="true" i],base'
    )
    .forEach((n) => n.remove());
  for (const node of doc.querySelectorAll('[style]')) {
    // jsdom does not expose a CSS declaration on every MathML element.
    let style: CSSStyleDeclaration;
    if (node instanceof doc.defaultView!.HTMLElement) style = node.style;
    else {
      style = doc.createElement('span').style;
      style.cssText = node.getAttribute('style')!;
    }
    if (
      style.display === 'none' ||
      style.visibility === 'hidden' ||
      style.visibility === 'collapse' ||
      style.contentVisibility === 'hidden'
    )
      node.remove();
  }
  if (!doc.body) throw new Error(noContent);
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

export function extract({ url, body, type }: DocumentBody): Page {
  if (!['text/plain', 'text/markdown', 'text/html', 'application/xhtml+xml'].includes(type))
    throw new Error('Unsupported content type: ' + type);
  if (!body.trim()) throw new Error('Page has no readable text');
  if (['text/markdown', 'text/plain'].includes(type))
    return { url, title: new URL(url).hostname, text: body, links: [] };
  const dom = new JSDOM(body, { url, virtualConsole: new VirtualConsole() });
  try {
    const doc = dom.window.document;
    if (doc.getElementsByTagName('*').length > 30000) throw new Error('HTML element limit exceeded');
    const base = doc.baseURI;
    const origin = new URL(url).origin;
    const published = doc.querySelector('meta[property="article:published_time"]')?.getAttribute('content');
    const byline = doc.querySelector('meta[name=author]')?.getAttribute('content');
    cleanDocument(doc);
    const links = new Set<string>();
    for (const el of doc.querySelectorAll<HTMLAnchorElement | HTMLImageElement>('a[href],img[src]')) {
      const attr = el.tagName === 'A' ? 'href' : 'src';
      try {
        const resolved = new URL(el.getAttribute(attr)!, base);
        const target = publicUrl(resolved.href);
        // Section anchors matter to readers but do not identify separate pages.
        el.setAttribute(attr, resolved.href);
        if (attr === 'href' && target.origin === origin && target.href !== url && links.size < 200)
          links.add(target.href);
      } catch {
        el.removeAttribute(attr);
      }
    }
    // Readability strips syntax classes. Preserve only the language hint and
    // explicit line breaks needed for Markdown examples.
    for (const pre of doc.querySelectorAll('pre')) {
      const classes = [pre.querySelector('code')?.className, pre.className, pre.parentElement?.className];
      const hint = /(?:^|\s)(?:language-|lang-|highlight-source-)([\w+#.-]+)(?=\s|$)/.exec(classes.join(' '));
      if (hint) pre.dataset.language = hint[1];
      for (const br of pre.querySelectorAll('br')) br.replaceWith('\n');
    }
    const parsed = new Readability(doc.cloneNode(true) as Document, {
      serializer: (node) => node as HTMLElement
    }).parse();
    const main = parsed?.content ?? doc.querySelector('main,article') ?? doc.body;
    for (const table of main.querySelectorAll('table')) prepareTable(table);
    const text = new TurndownService({ codeBlockStyle: 'fenced', headingStyle: 'atx' })
      .use(gfm)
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
    if (!text) throw new Error(noContent);
    return {
      url,
      title: singleLine(parsed?.title || doc.title || new URL(url).hostname),
      text,
      links: [...links],
      author: singleLine(parsed?.byline || byline || '') || undefined,
      published: singleLine(parsed?.publishedTime || published || '') || undefined
    };
  } finally {
    dom.window.close();
  }
}

export async function fetchPages(
  args: { urls: string[]; maxCharacters?: number },
  read: Reader,
  signal: AbortSignal
) {
  count(args.urls.length, 1, 10, 'urls.length');
  const limit = count(args.maxCharacters, 3000, 50000, 'maxCharacters');
  if (limit * args.urls.length > 100000) throw new Error('Batch exceeds 100000 characters');
  const pages = await mapLimit(args.urls, async (raw, index) => {
    signal.throwIfAborted();
    try {
      const page = await read(publicUrl(raw).href, signal);
      const lines = ['# ' + page.title, 'URL: ' + page.url];
      if (page.published) lines.push('Published: ' + page.published);
      if (page.author) lines.push('Author: ' + page.author);
      return { ok: true, text: [...lines, '', truncate(page.text, limit)].join('\n') };
    } catch (error) {
      signal.throwIfAborted();
      return { ok: false, text: 'Error fetching URL ' + (index + 1) + ': ' + reason(error) };
    }
  });
  return { text: pages.map((p) => p.text).join('\n\n'), isError: pages.every((p) => !p.ok) };
}
