import { publicUrl } from './network.ts';
import { metadataLabel, singleLine } from './pages.ts';
import { maxPageReads, publicationDate, type Options } from './search-options.ts';
import type { Source } from './search.ts';

type Batch = { results: unknown[]; incomplete: boolean };
const string = (v: unknown) => (typeof v === 'string' ? v : '');

function byline(row: Record<string, unknown>) {
  let names = metadataLabel(row.author);
  if (names || !Array.isArray(row.authors)) return names;
  for (const author of row.authors) {
    const name = metadataLabel(author);
    if (!name) continue;
    names += (names ? ', ' : '') + name;
    if (names.length >= 1024) break; // At least 512 Unicode code points.
  }
  return singleLine(names);
}

function parseLink(value: unknown) {
  if (typeof value !== 'string' || !value) return;
  try {
    return publicUrl(value);
  } catch {
    return;
  }
}

function resultUrl(row: Record<string, unknown>, o: Options) {
  const primary = parseLink(row.url);
  if (primary && o.allowedResult(primary)) return primary;
  if (o.category !== 'pdf') return;
  // SearXNG paper records can name an extensionless PDF beside the abstract.
  const download = parseLink(row.pdf_url);
  if (download && o.allowedHost(download)) return download;
}

export function resultBatch(data: Record<string, unknown>): Batch {
  if (!Array.isArray(data.results)) throw new Error('Expected SearXNG JSON results');
  return {
    results: data.results,
    incomplete: Array.isArray(data.unresponsive_engines) && data.unresponsive_engines.length > 0
  };
}

// Interleave by rank without materializing a second array of provider rows.
function* interleave(batches: Batch[]) {
  const size = Math.max(...batches.map((batch) => batch.results.length));
  if (!size && batches.some((batch) => batch.incomplete))
    throw new Error('Search returned no results and some SearXNG engines were unavailable. Try again later.');
  for (let i = 0; i < size; i++) {
    for (const { results } of batches) if (i < results.length) yield results[i];
  }
}

function complete(source: Source) {
  return source.text && source.title && source.author && source.published;
}

export function candidates(batches: Batch[], o: Options) {
  const sources = new Map<string, Source>();
  const limit = o.fetchPages ? maxPageReads : o.numResults;
  let filled = 0;
  for (const entry of interleave(batches)) {
    if (!entry || typeof entry !== 'object') continue;
    const r = entry as Record<string, unknown>;
    const url = resultUrl(r, o);
    if (!url) continue;
    const prior = sources.get(url.href);
    if (prior ? complete(prior) : sources.size === limit) continue;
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
    // Overlapping queries may return only the title in the first occurrence.
    // Fill gaps from eligible duplicates without changing rank or source IDs.
    const source: Source = prior ?? { url: url.href, title: '', text: '' };
    source.title ||= metadataLabel(r.title);
    source.published ||= published;
    source.author ||= byline(r);
    source.text ||= metadataLabel(r.content);
    if (!prior) sources.set(url.href, source);
    if (complete(source)) filled++;
    if (filled === limit) break;
  }
  return [...sources.values()];
}
