import { JSDOM, VirtualConsole } from 'jsdom';
import { Readability } from '@mozilla/readability';
import { markdown } from './markdown.ts';
import { markdownLinks, pageLinks } from './page-links.ts';
import { count, mapLimit, publicUrl, readPublic, reason, type DocumentBody } from './network.ts';
import { truncateProse, truncateMarkdown } from './text.ts';

export type Page = {
  url: string;
  title: string;
  text: string;
  links: string[];
  linkLabels?: ReadonlyMap<string, string>;
  author?: string;
  published?: string;
};
export type Reader = (
  url: string,
  signal: AbortSignal,
  timeout?: number,
  allowed?: (url: URL) => boolean,
  collectLabels?: boolean
) => Promise<Page>;
export function pageReader(userAgent?: string): Reader {
  return async (url, signal, timeout, allowed, collectLabels) =>
    extract(await readPublic(url, signal, timeout, allowed, userAgent), collectLabels);
}
export const readPage = pageReader();
export const singleLine = (text: string) => truncateProse(text.replace(/\s+/g, ' ').trim(), 512);
export function metadataLabel(value: unknown) {
  const text = typeof value === 'string' ? singleLine(value) : '';
  return text === 'N/A' ? '' : text;
}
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
  // Readability drops input controls. Keep only the visible task state, with
  // a text marker so that an otherwise empty status cell survives extraction.
  for (const box of doc.querySelectorAll<HTMLInputElement>('input[type="checkbox" i]')) {
    if (!box.closest('li,td,th')) continue;
    const marker = doc.createElement('span');
    marker.dataset.zeroTask = '';
    marker.textContent = box.checked ? '☑' : '☐';
    box.replaceWith(marker, ' ');
  }
}

export function extract({ url, body, type }: DocumentBody, collectLabels = false): Page {
  if (!['text/plain', 'text/markdown', 'text/html', 'application/xhtml+xml'].includes(type))
    throw new Error('Unsupported content type: ' + type);
  if (!body.trim()) throw new Error('Page has no readable text');
  const linkLabels = collectLabels ? new Map<string, string>() : undefined;
  if (type === 'text/markdown' || type === 'text/plain') {
    let links: string[] | undefined;
    return {
      url,
      title: new URL(url).hostname,
      text: body,
      linkLabels,
      // Only a search requesting subpages needs to parse Markdown links.
      get links() {
        return (links ??= type === 'text/markdown' ? markdownLinks(url, body, linkLabels) : []);
      }
    };
  }
  const dom = new JSDOM(body, { url, virtualConsole: new VirtualConsole() });
  try {
    const doc = dom.window.document;
    if (doc.getElementsByTagName('*').length > 30000) throw new Error('HTML element limit exceeded');
    const base = doc.baseURI;
    const published = doc.querySelector('meta[property="article:published_time"]')?.getAttribute('content');
    const byline = doc.querySelector('meta[name=author]')?.getAttribute('content');
    cleanDocument(doc);
    const { links, resolve } = pageLinks(url, linkLabels);
    for (const el of doc.querySelectorAll<HTMLAnchorElement | HTMLImageElement>('a[href],img[src]')) {
      const attr = el.tagName === 'A' ? 'href' : 'src';
      const follow = attr === 'href' && !el.closest('pre,code,kbd,samp,del,s,strike');
      const target = resolve(
        el.getAttribute(attr)!,
        base,
        follow,
        collectLabels && follow ? el.textContent : undefined
      );
      if (target) el.setAttribute(attr, target);
      else el.removeAttribute(attr);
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
    const text = markdown(main);
    if (!text) throw new Error(noContent);
    return {
      url,
      title: metadataLabel(parsed?.title) || metadataLabel(doc.title) || new URL(url).hostname,
      text,
      links: [...links],
      linkLabels,
      author: metadataLabel(parsed?.byline) || metadataLabel(byline) || undefined,
      published: metadataLabel(parsed?.publishedTime) || metadataLabel(published) || undefined
    };
  } finally {
    dom.window.close();
  }
}

// Keep the formatted result, including failures, for just one tool call.
export function shareReads<T>(load: (url: string) => Promise<T>) {
  const reads = new Map<string, Promise<T>>();
  return (url: string) => {
    let pending = reads.get(url);
    if (!pending) {
      pending = load(url);
      reads.set(url, pending);
    }
    return pending;
  };
}

export async function fetchPages(
  args: { urls: string[]; maxCharacters?: number },
  read: Reader,
  signal: AbortSignal
) {
  count(args.urls.length, 1, 10, 'urls.length');
  const limit = count(args.maxCharacters, 3000, 50000, 'maxCharacters');
  if (limit * args.urls.length > 100000) throw new Error('Batch exceeds 100000 characters');
  const render = shareReads(async (url) => {
    const page = await read(url, signal);
    signal.throwIfAborted();
    const lines = ['# ' + page.title, 'URL: ' + page.url];
    if (page.published) lines.push('Published: ' + page.published);
    if (page.author) lines.push('Author: ' + page.author);
    return [...lines, '', truncateMarkdown(page.text, limit, args.urls.length > 1)].join('\n');
  });
  const pages = await mapLimit(args.urls, async (raw, index) => {
    signal.throwIfAborted();
    try {
      const text = await render(publicUrl(raw).href);
      signal.throwIfAborted();
      return { ok: true, text };
    } catch (error) {
      signal.throwIfAborted();
      return { ok: false, text: 'Error fetching URL ' + (index + 1) + ': ' + reason(error) };
    }
  });
  return { text: pages.map((p) => p.text).join('\n\n'), isError: pages.every((p) => !p.ok) };
}
