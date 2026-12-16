import { backend } from './backend.ts';
import type { AgentProgress } from './agent-progress.ts';
import { mapLimit } from './network.ts';
import type { Page, Reader } from './pages.ts';
import { maxPageReads, parseOptions, type Options, type SearchOptions } from './search-options.ts';
import { candidates, resultBatch } from './search-results.ts';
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
export type Summarize = (
  page: Pick<Page, 'url' | 'text'>,
  focus: string,
  signal: AbortSignal
) => Promise<string>;

function usable(text: string) {
  const content = text.trim();
  return content !== '' && content !== 'N/A' && content !== '…';
}

const categories: Record<string, string> = {
  company: 'company official',
  publication: 'research paper',
  people: 'professional profile',
  'financial report': 'annual report',
  'personal site': 'personal homepage',
  pdf: 'filetype:pdf',
  github: 'site:github.com'
};

export class Search {
  endpoint?: string;
  read: Reader;
  summarize?: Summarize;
  constructor(endpoint: string | undefined, read: Reader, summarize?: Summarize) {
    this.endpoint = endpoint;
    this.read = read;
    this.summarize = summarize;
  }
  async find(tool: string, args: SearchOptions, parent: AbortSignal, progress?: AgentProgress) {
    const controller = new AbortController();
    try {
      const results = await this.collect(tool, args, AbortSignal.any([parent, controller.signal]), progress);
      parent.throwIfAborted();
      for (const source of results) source.title ||= new URL(source.url).hostname.replace(/\.$/, '');
      return results;
    } catch (error) {
      controller.abort(error);
      throw error;
    }
  }
  private async collect(tool: string, args: SearchOptions, signal: AbortSignal, progress?: AgentProgress) {
    signal.throwIfAborted();
    const o = parseOptions(tool, args);
    if (!this.endpoint) throw new Error('Set SEARXNG_URL to the JSON search endpoint');
    if (o.enableSummary && !this.summarize) throw new Error('Set MODEL_URL for generated summaries');
    const queries = new Set([o.query, ...(o.additionalQueries ?? [])]);
    progress?.update('searching');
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
      const batch = resultBatch(await backend(url, signal, 'SearXNG'));
      progress?.update('query');
      return batch;
    });
    const incomplete = batches.some((batch) => batch.incomplete);
    const rows = candidates(batches, o);
    const results = o.fetchPages && rows.length ? await this.readResults(rows, o, signal, progress) : rows;
    // A provider can return rows even when none survive local source and text filters.
    if (!results.length && incomplete)
      throw new Error('No matching results and some SearXNG engines were unavailable. Try again later.');
    return results;
  }
  private async readResults(results: Source[], o: Options, signal: AbortSignal, progress?: AgentProgress) {
    progress?.update('reading');
    const matches = new Map<string, Source>();
    const rendered = new Map<string, Promise<string>>();
    let remaining = maxPageReads;
    const read: Reader = async (...args) => {
      signal.throwIfAborted();
      remaining--;
      const page = await this.read(...args);
      signal.throwIfAborted();
      if (!usable(page.text)) throw new Error('Page has no usable text');
      progress?.update('page');
      return page;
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
        // A clipped URL or code example can leave only an ellipsis. Keep
        // looking before this result takes a place in the citation list.
        if (!source || !usable(source.text)) continue;
        const prior = matches.get(source.url);
        if (!prior) {
          matches.set(source.url, source);
          progress?.update('source');
        } else if (prior.notice && !source.notice) {
          // A redirect recovered the full page. Keep the original result's
          // position and label, but replace the fallback and its warning.
          matches.set(source.url, {
            ...source,
            title: prior.title || source.title,
            author: source.author || prior.author,
            published: source.published || prior.published
          });
        }
      }
    }
    return [...matches.values()];
  }
  async cards(tool: string, args: SearchOptions, signal: AbortSignal) {
    const sources = await this.find(tool, args, signal);
    return searchCards(sources, args.contextMaxCharacters ?? 100000);
  }
}
