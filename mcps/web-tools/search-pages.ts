import { evidencePassages, passages, ranked } from './highlights.ts';
import { DestinationError, reason } from './network.ts';
import { shareReads, type Page, type Reader } from './pages.ts';
import { publicationDate, type Options } from './search-options.ts';
import type { Source, Summarize } from './search.ts';
import { truncateProse, truncateMarkdown } from './text.ts';

function matchesText(text: string, o: Options) {
  if (!o.includeText?.length && !o.excludeText?.length) return true;
  const lower = text.toLowerCase();
  return (
    !o.includeText?.some((s) => !lower.includes(s.toLowerCase())) &&
    !o.excludeText?.some((s) => lower.includes(s.toLowerCase()))
  );
}

export async function enrich(
  src: Source,
  o: Options,
  read: Reader,
  signal: AbortSignal,
  content: (page: Page) => Promise<string>
): Promise<Source | undefined> {
  let page: Page;
  try {
    page = await read(src.url, signal, o.livecrawlTimeout, o.allowedHost, !!o.subpageTarget);
  } catch (error) {
    signal.throwIfAborted();
    if (
      error instanceof DestinationError ||
      !src.text ||
      o.includeText ||
      o.excludeText ||
      o.enableSummary ||
      o.maxAgeHours !== undefined ||
      o.subpages
    )
      return;
    const notice = '[Search excerpt only. Page read failed: ' + reason(error) + ']';
    const text = o.showText ? truncateProse(src.text, o.textMaxCharacters) : passages(src.text, o);
    return { ...src, text, notice };
  }
  // The provider's PDF designation applies only to the screened URL.
  if (page.url !== src.url && !o.allowedResult(new URL(page.url))) return;
  if (!matchesText(page.text, o)) return;
  signal.throwIfAborted();
  return {
    ...src,
    url: page.url,
    title: src.title || page.title,
    author: src.author || page.author,
    published: src.published || (page.published && publicationDate(page.published)),
    text: await content(page)
  };
}

export function subpageReader(o: Options, read: Reader, signal: AbortSignal) {
  return shareReads(async (link) => {
    const origin = new URL(link).origin;
    const child = await read(link, signal, o.livecrawlTimeout, (url) => url.origin === origin);
    signal.throwIfAborted();
    if (new URL(child.url).origin !== origin || !matchesText(child.text, o)) return;
    return { url: child.url, text: truncateMarkdown(child.text, o.textMaxCharacters, true) };
  });
}

function targetedLinks(page: Page, origin: string, hints: string[]) {
  // All eligible links share the origin. A hint like "docs" on docs.test
  // should still distinguish a matching path or label from unrelated links.
  const relative = (value: string) => value.replaceAll(origin + '/', '/');
  return ranked(page.links, hints.map(relative), page.links.length, (link) =>
    linkDescription(relative(link), relative(page.linkLabels?.get(link) ?? ''))
  );
}

function linkDescription(path: string, label: string) {
  // Decode only for ranking. Keep the original URL for scope checks and reads.
  let description = path + '\n' + label;
  if (path.includes('%')) {
    try {
      description += '\n' + decodeURIComponent(path);
    } catch {
      // Some valid URLs contain literal percent signs.
    }
  }
  return description;
}

export async function pageContent(
  page: Page,
  o: Options,
  readChild: ReturnType<typeof subpageReader>,
  signal: AbortSignal,
  subpageLimit: number,
  summarize?: Summarize
) {
  const parts: string[] = [];
  if (o.enableHighlights) parts.push(passages(page.text, o));
  if (o.enableSummary && summarize) {
    const focus = o.summaryQuery?.trim() || o.query;
    const text = evidencePassages(page.text, [focus], 12000);
    if (text && text !== '…') {
      const summary = await summarize({ url: page.url, text }, focus, signal);
      parts.push(truncateMarkdown(summary, 2000, o.showText || !!subpageLimit));
    }
  }
  if (o.showText) parts.push(truncateMarkdown(page.text, o.textMaxCharacters, !!subpageLimit));
  if (subpageLimit) {
    const origin = new URL(page.url).origin;
    const seen = new Set([page.url]);
    const links = o.subpageTarget ? targetedLinks(page, origin, o.subpageTarget) : page.links;
    for (const link of links) {
      if (!subpageLimit) break;
      if (seen.has(link) || new URL(link).origin !== origin) continue;
      signal.throwIfAborted();
      subpageLimit--;
      try {
        const child = await readChild(link);
        if (!child || seen.has(child.url)) continue;
        seen.add(child.url);
        parts.push('Subpage: ' + child.url + '\n' + child.text);
      } catch (error) {
        signal.throwIfAborted();
        parts.push('Subpage unavailable: ' + reason(error));
      }
    }
  }
  return parts.join('\n');
}
