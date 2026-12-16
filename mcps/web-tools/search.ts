import { backend, mapLimit, publicUrl } from './network.ts';
import { singleLine, type Page, type Reader } from './pages.ts';
import {
  maxPageReads,
  parseOptions,
  publicationDate,
  type SearchOptions,
  type Options
} from './search-options.ts';
import { enrich, pageContent, subpageReader } from './search-pages.ts';
import { searchCards } from './search-cards.ts';

export type Source = {
  url: string;
  title: string;
  published?: string;
  author?: string;
  text: string;
  notice?: string;
};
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
  const limit = o.fetchPages ? maxPageReads : o.numResults;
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
    if (!o.allowedResult(url) || sources.has(url.href)) continue;
    const published = publicationDate(string(r.publishedDate || r.published_date).trim());
    if (
      (o.startPublishedDate || o.endPublishedDate) &&
      (!published ||
        (o.startPublishedDate && published < o.startPublishedDate) ||
        (o.endPublishedDate && published > o.endPublishedDate))
    )
      continue;
    const title = singleLine(string(r.title));
    sources.set(url.href, {
      url: url.href,
      title: title && title !== 'N/A' ? title : host,
      text: singleLine(string(r.content)),
      published: singleLine(published),
      author: singleLine(string(r.author))
    });
    if (sources.size === limit) break;
  }
  return [...sources.values()];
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
  async find(tool: string, args: SearchOptions, parent: AbortSignal) {
    const controller = new AbortController();
    try {
      const results = await this.collect(tool, args, AbortSignal.any([parent, controller.signal]));
      parent.throwIfAborted();
      return results;
    } catch (error) {
      controller.abort(error);
      throw error;
    }
  }
  private async collect(tool: string, args: SearchOptions, signal: AbortSignal) {
    signal.throwIfAborted();
    const o = parseOptions(tool, args);
    if (!this.endpoint) throw new Error('Set SEARXNG_URL to the JSON search endpoint');
    if (o.enableSummary && !this.summarize) throw new Error('Set MODEL_URL for generated summaries');
    const queries = new Set([o.query, ...(o.additionalQueries ?? [])]);
    const batches = await mapLimit([...queries], async (query) => {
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
    const matches = new Map<string, Source>();
    const rendered = new Map<string, Promise<string>>();
    let remaining = maxPageReads;
    const read: Reader = (...args) => {
      signal.throwIfAborted();
      remaining--;
      return this.read(...args);
    };
    const readChild = subpageReader(o, read, signal);
    // Reserve room for each batch's subpages. Only attempted reads consume
    // the budget, so a rejected page leaves room for lower-ranked candidates.
    let next = 0;
    while (next < results.length && matches.size < o.numResults && remaining > 0) {
      signal.throwIfAborted();
      const subpages = Math.min(o.subpages ?? 0, remaining - 1);
      const size = Math.min(o.numResults - matches.size, Math.floor(remaining / (1 + subpages)));
      const batch = results.slice(next, next + size);
      next += batch.length;
      // Redirect aliases can finish out of order. Share expensive work by
      // final URL, then select the first source in provider order.
      const content = (page: Page) => {
        let pending = rendered.get(page.url);
        if (!pending) {
          pending = pageContent(page, o, readChild, signal, subpages, this.summarize);
          rendered.set(page.url, pending);
        }
        return pending;
      };
      const enriched = await mapLimit(batch, (s) => enrich(s, o, read, signal, content));
      for (const source of enriched) {
        if (source && !matches.has(source.url)) matches.set(source.url, source);
      }
    }
    return [...matches.values()];
  }
  async cards(tool: string, args: SearchOptions, signal: AbortSignal) {
    const sources = await this.find(tool, args, signal);
    return searchCards(sources, args.contextMaxCharacters ?? 100000);
  }
}
