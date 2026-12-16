import type { Options } from './search-options.ts';
import { truncate } from './text.ts';

// Each distinct term adds one point. Keep the first few entries at each
// score so a late match can win without storing and sorting the whole page.
export function ranked(items: Iterable<string>, hints: string[], limit: number) {
  const terms = new Set(hints.map((hint) => hint.toLowerCase()));
  const scores = Array.from({ length: terms.size + 1 }, (): string[] => []);
  for (const item of items) {
    const lower = item.toLowerCase();
    let score = 0;
    for (const term of terms) if (lower.includes(term)) score++;
    if (scores[score].length < limit) scores[score].push(item);
    if (scores[terms.size].length === limit) break;
  }
  return scores.reverse().flat().slice(0, limit);
}

function* sentences(text: string) {
  let start = 0;
  for (const split of text.matchAll(/(?<=[.!?])\s+|[\r\n]+/g)) {
    const sentence = text.slice(start, split.index);
    if (sentence.trim()) yield sentence;
    start = split.index + split[0].length;
  }
  const last = text.slice(start);
  if (last.trim()) yield last;
}

export function passages(text: string, o: Options) {
  const terms = (o.highlightsQuery?.trim() || o.query).split(/\s+/, 20);
  const selected = ranked(sentences(text), terms, o.highlightsNumSentences ?? 5);
  return truncate(selected.join(' '), o.highlightsMaxCharacters);
}
