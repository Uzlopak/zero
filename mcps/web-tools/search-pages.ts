import { reason } from './network.ts';
import type { Page, Reader } from './pages.ts';
import { publicationDate, type Options } from './search-options.ts';
import type { Source, Summarize } from './search.ts';
import { truncate } from './text.ts';

function passages(text: string, o: Options) {
  const terms = new Set((o.highlightsQuery?.trim() || o.query).toLowerCase().split(/\s+/, 20));
  const selected = text
    .split(/(?<=[.!?])\s+|\n+/, 1500)
    .filter((s) => s.trim())
    .map((s) => {
      const lower = s.toLowerCase();
      let rank = 0;
      for (const term of terms) if (lower.includes(term)) rank++;
      return { s, rank };
    })
    .sort((a, b) => b.rank - a.rank)
    .slice(0, o.highlightsNumSentences ?? 5)
    .map((x) => x.s)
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
  if (!o.allowedResult(new URL(page.url)) || !matchesText(page.text, o)) return;
  signal.throwIfAborted();
  return {
    ...src,
    url: page.url,
    author: src.author || page.author,
    published: src.published || (page.published && publicationDate(page.published)),
    text: await content(page)
  };
}

export async function pageContent(
  page: Page,
  o: Options,
  read: Reader,
  signal: AbortSignal,
  subpageLimit: number,
  summarize?: Summarize
) {
  const parts: string[] = [];
  if (o.enableHighlights) parts.push(passages(page.text, o));
  if (o.enableSummary && summarize)
    parts.push(await summarize(page, o.summaryQuery?.trim() || o.query, signal));
  if (o.showText) parts.push(truncate(page.text, o.textMaxCharacters));
  if (subpageLimit) {
    const score = (s: string) =>
      o.subpageTarget?.filter((t) => s.toLowerCase().includes(t.toLowerCase())).length ?? 0;
    const links = page.links.toSorted((a, b) => score(b) - score(a)).slice(0, subpageLimit);
    for (const link of links) {
      signal.throwIfAborted();
      try {
        const child = await read(
          link,
          signal,
          o.livecrawlTimeout,
          (url) => url.origin === new URL(page.url).origin
        );
        if (new URL(child.url).origin === new URL(page.url).origin && matchesText(child.text, o))
          parts.push('Subpage: ' + child.url + '\n' + truncate(child.text, o.textMaxCharacters));
      } catch (error) {
        signal.throwIfAborted();
        parts.push('Subpage unavailable: ' + reason(error));
      }
    }
  }
  return parts.join('\n');
}
