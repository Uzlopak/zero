import { backend, mapLimit, publicUrl, reason } from './network.ts';
import { singleLine, type Page, type Reader } from './pages.ts';
import { parseOptions, validDate, type SearchOptions, type Options } from './search-options.ts';

export type Source = { url: string; title: string; published?: string; author?: string; text: string };
export type Summarize = (page: Page, focus: string, signal: AbortSignal) => Promise<string>;
const string = (v: unknown) => (typeof v === 'string' ? v : '');
const categories: Record<string, string> = {
  company: 'company official',
  publication: 'research paper',
  people: 'professional profile',
  'financial report': 'annual report',
  'personal site': 'personal homepage',
  pdf: 'filetype:pdf',
  github: 'site:github.com'
};

function candidates(results: unknown[], o: Options) {
  const sources = new Map<string, Source>();
  for (const entry of results) {
    if (!entry || typeof entry !== 'object') continue;
    const r = entry as Record<string, unknown>;
    let url: URL;
    try {
      url = publicUrl(string(r.url));
    } catch {
      continue;
    }
    const host = url.hostname.replace(/\.$/, '');
    if (!o.allowed(host) || sources.has(url.href)) continue;
    if (o.category === 'pdf' && !/\.pdf$/i.test(url.pathname)) continue;
    const published = string(r.publishedDate || r.published_date).slice(0, 10);
    if (
      (o.startPublishedDate || o.endPublishedDate) &&
      (!validDate(published) ||
        (o.startPublishedDate && published < o.startPublishedDate) ||
        (o.endPublishedDate && published > o.endPublishedDate))
    )
      continue;
    sources.set(url.href, {
      url: url.href,
      title: singleLine(string(r.title)) || host,
      text: singleLine(string(r.content)),
      published: singleLine(published),
      author: singleLine(string(r.author))
    });
  }
  return [...sources.values()].slice(0, o.numResults);
}

function passages(text: string, o: Options) {
  const terms = (o.highlightsQuery || o.query).toLowerCase().split(/\s+/).slice(0, 20);
  const score = (s: string) => terms.reduce((n, t) => n + Number(s.toLowerCase().includes(t)), 0);
  return text
    .split(/(?<=[.!?])\s+|\n+/)
    .slice(0, 1500)
    .map((s) => ({ s, rank: score(s) }))
    .sort((a, b) => b.rank - a.rank)
    .slice(0, o.highlightsNumSentences ?? 5)
    .map((x) => x.s)
    .join(' ')
    .slice(0, o.highlightsMaxCharacters);
}

async function enrich(src: Source, o: Options, read: Reader, signal: AbortSignal, summarize?: Summarize) {
  let page: Page;
  try {
    page = await read(src.url, signal, o.livecrawlTimeout, (url) =>
      o.allowed(url.hostname.replace(/\.$/, ''))
    );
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
    return { ...src, text: src.text + '\n[Search excerpt only. Page read failed: ' + reason(error) + ']' };
  }
  if (!o.allowed(new URL(page.url).hostname)) return;
  const lower = page.text.toLowerCase();
  if (
    o.includeText?.some((s) => !lower.includes(s.toLowerCase())) ||
    o.excludeText?.some((s) => lower.includes(s.toLowerCase()))
  )
    return;
  const parts: string[] = [];
  if (o.enableHighlights) parts.push(passages(page.text, o));
  if (o.enableSummary && summarize) parts.push(await summarize(page, o.summaryQuery || o.query, signal));
  if (o.showText) parts.push(page.text.slice(0, o.textMaxCharacters));
  if (o.subpages) {
    const score = (s: string) =>
      o.subpageTarget?.filter((t) => s.toLowerCase().includes(t.toLowerCase())).length ?? 0;
    const links = page.links.toSorted((a, b) => score(b) - score(a)).slice(0, o.subpages);
    for (const link of links) {
      try {
        const child = await read(
          link,
          signal,
          o.livecrawlTimeout,
          (url) => url.origin === new URL(page.url).origin
        );
        if (new URL(child.url).origin === new URL(page.url).origin)
          parts.push('Subpage: ' + child.url + '\n' + child.text.slice(0, o.textMaxCharacters));
      } catch (error) {
        signal.throwIfAborted();
        parts.push('Subpage unavailable: ' + reason(error));
      }
    }
  }
  return {
    ...src,
    url: page.url,
    author: src.author || page.author,
    published: src.published || page.published?.slice(0, 10),
    text: parts.join('\n')
  };
}

export class Search {
  endpoint?: string;
  read: Reader;
  summarize?: Summarize;
  constructor(endpoint: string | undefined, read: Reader, summarize?: Summarize) {
    this.endpoint = endpoint;
    this.read = read;
    this.summarize = summarize;
  }
  async find(tool: string, args: SearchOptions, signal: AbortSignal) {
    const o = parseOptions(tool, args);
    if (!this.endpoint) throw new Error('Set SEARXNG_URL to the JSON search endpoint');
    if (o.enableSummary && !this.summarize) throw new Error('Set MODEL_URL for generated summaries');
    const batches = await mapLimit([o.query, ...(o.additionalQueries ?? [])], async (query) => {
      const url = new URL(this.endpoint!);
      const params = url.searchParams;
      params.set('q', [query, categories[o.category ?? '']].filter(Boolean).join(' '));
      params.set('format', 'json');
      if (o.category === 'news') params.set('categories', 'news');
      if (o.userLocation)
        params.set(
          'language',
          new Intl.Locale('und-' + o.userLocation)
            .maximize()
            .baseName.split('-')
            .filter((x) => x.length !== 4)
            .join('-')
        );
      if (o.moderation !== undefined) params.set('safesearch', o.moderation ? '2' : '0');
      const data = await backend(url, signal);
      if (!Array.isArray(data.results)) throw new Error('Expected SearXNG JSON results');
      return data.results;
    });
    const combined: unknown[] = [];
    for (let i = 0; i < Math.max(...batches.map((b) => b.length)); i++)
      for (const batch of batches) if (i < batch.length) combined.push(batch[i]);
    const results = candidates(combined, o);
    if (!o.fetchPages) return results;
    const enriched = await mapLimit(results, (s) => enrich(s, o, this.read, signal, this.summarize));
    return enriched.filter((s): s is Source => !!s);
  }
  async cards(tool: string, args: SearchOptions, signal: AbortSignal) {
    const sources = await this.find(tool, args, signal);
    return (
      sources
        .map((s) =>
          [
            'Title: ' + s.title,
            'URL: ' + s.url,
            'Published: ' + (s.published || 'N/A'),
            'Author: ' + (s.author || 'N/A'),
            'Highlights:',
            s.text.replace(/^\s*---\s*$/gm, '—')
          ].join('\n')
        )
        .join('\n\n---\n\n')
        .slice(0, args.contextMaxCharacters ?? 100000) || 'No search results found.'
    );
  }
}
