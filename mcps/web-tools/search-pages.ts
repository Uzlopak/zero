import { reason } from './network.ts';
import { shareReads, type Page, type Reader } from './pages.ts';
import { publicationDate, type Options } from './search-options.ts';
import type { Source, Summarize } from './search.ts';
import { truncate, truncateMarkdown } from './text.ts';

function ranked(items: string[], hints?: string[]) {
  if (!hints?.length) return items;
  const terms = new Set(hints.map((hint) => hint.toLowerCase()));
  return items
    .map((s) => {
      const lower = s.toLowerCase();
      let rank = 0;
      for (const term of terms) if (lower.includes(term)) rank++;
      return { s, rank };
    })
    .sort((a, b) => b.rank - a.rank)
    .map((x) => x.s);
}

function passages(text: string, o: Options) {
  const terms = (o.highlightsQuery?.trim() || o.query).split(/\s+/, 20);
  const sentences = text.split(/(?<=[.!?])\s+|\n+/, 1500).filter((s) => s.trim());
  const selected = ranked(sentences, terms)
    .slice(0, o.highlightsNumSentences ?? 5)
    .join(' ');
  return truncate(selected, o.highlightsMaxCharacters);
}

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
    page = await read(src.url, signal, o.livecrawlTimeout, o.allowedHost);
  } catch (error) {
    signal.throwIfAborted();
    if (
      !src.text ||
      o.includeText ||
      o.excludeText ||
      o.enableSummary ||
      o.maxAgeHours !== undefined ||
      o.subpages
    )
      return;
    const limit = o.showText ? o.textMaxCharacters : o.highlightsMaxCharacters;
    const notice = '[Search excerpt only. Page read failed: ' + reason(error) + ']';
    return { ...src, text: truncate(src.text, limit), notice };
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
    const summary = await summarize(page, o.summaryQuery?.trim() || o.query, signal);
    parts.push(truncateMarkdown(summary, 2000, o.showText || !!subpageLimit));
  }
  if (o.showText) parts.push(truncateMarkdown(page.text, o.textMaxCharacters, !!subpageLimit));
  if (subpageLimit) {
    const origin = new URL(page.url).origin;
    const seen = new Set([page.url]);
    for (const link of ranked(page.links, o.subpageTarget)) {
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
