import { publicUrl } from './network.ts';
import { singleLine } from './pages.ts';
import { maxPageReads, publicationDate, type Options } from './search-options.ts';
import type { Source } from './search.ts';

type Batch = { results: unknown[]; incomplete: boolean };
const string = (v: unknown) => (typeof v === 'string' ? v : '');

function label(value: unknown) {
  const text = singleLine(string(value));
  return text === 'N/A' ? '' : text;
}

function byline(row: Record<string, unknown>) {
  let names = label(row.author);
  if (names || !Array.isArray(row.authors)) return names;
  for (const author of row.authors) {
    const name = label(author);
    if (!name) continue;
    names += (names ? ', ' : '') + name;
    if (names.length >= 1024) break; // At least 512 Unicode code points.
  }
  return singleLine(names);
}

export function resultBatch(data: Record<string, unknown>): Batch {
  if (!Array.isArray(data.results)) throw new Error('Expected SearXNG JSON results');
  return {
    results: data.results,
    incomplete: Array.isArray(data.unresponsive_engines) && data.unresponsive_engines.length > 0
  };
}

// Interleave by rank only until the caller has enough distinct matches.
function* interleave(batches: Batch[]) {
  const size = Math.max(...batches.map((batch) => batch.results.length));
  if (!size && batches.some((batch) => batch.incomplete))
    throw new Error('Search returned no results and some SearXNG engines were unavailable. Try again later.');
  for (let i = 0; i < size; i++) {
    for (const { results } of batches) if (i < results.length) yield results[i];
  }
}

export function candidates(batches: Batch[], o: Options) {
  const sources = new Map<string, Source>();
  const limit = o.fetchPages ? maxPageReads : o.numResults;
  for (const entry of interleave(batches)) {
    if (!entry || typeof entry !== 'object') continue;
    const r = entry as Record<string, unknown>;
    let url: URL;
    try {
      url = publicUrl(string(r.url));
    } catch {
      continue;
    }
    if (!o.allowedResult(url) || sources.has(url.href)) continue;
    const published =
      publicationDate(string(r.publishedDate).trim()) ||
      publicationDate(string(r.published_date).trim()) ||
      publicationDate(string(r.pubdate).trim());
    if (
      (o.startPublishedDate || o.endPublishedDate) &&
      (!published ||
        (o.startPublishedDate && published < o.startPublishedDate) ||
        (o.endPublishedDate && published > o.endPublishedDate))
    )
      continue;
    sources.set(url.href, {
      url: url.href,
      title: label(r.title),
      text: singleLine(string(r.content)),
      published,
      author: byline(r)
    });
    if (sources.size === limit) break;
  }
  return [...sources.values()];
}
