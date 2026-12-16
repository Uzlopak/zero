import type { Options } from './search-options.ts';
import { exceedsCharacters, fencedBlocks, truncate, truncateMarkdown, truncateProse } from './text.ts';

// Each distinct term adds one point. Keep the first few entries at each
// score so a late match can win without storing and sorting the whole page.
export function ranked(
  items: Iterable<string>,
  hints: string[],
  limit: number,
  describe?: (item: string) => string
) {
  const terms = new Set(hints.map((hint) => hint.toLowerCase()));
  const scores = Array.from({ length: terms.size + 1 }, (): string[] => []);
  for (const item of items) {
    const lower = (describe ? describe(item) : item).toLowerCase();
    let score = 0;
    for (const term of terms) if (lower.includes(term)) score++;
    if (scores[score].length < limit) scores[score].push(item);
    if (scores[terms.size].length === limit) break;
  }
  return scores.reverse().flat().slice(0, limit);
}

function* sentences(text: string, separator = /(?<=[.!?])\s+|[\r\n]+/g) {
  let start = 0;
  for (const split of text.matchAll(separator)) {
    const sentence = text.slice(start, split.index);
    if (sentence.trim()) yield sentence;
    start = split.index + split[0].length;
  }
  const last = text.slice(start);
  if (last.trim()) yield last;
}

function focusedLine(line: string, terms: string[], limit: number, clip = truncateProse) {
  const prefix = clip(line, limit);
  if (prefix.length === line.length || limit <= 0) return prefix;
  // Match against the original string. Lowercasing can change its length
  // and shift offsets, for example when the line contains a capital İ.
  for (const term of terms) {
    if (exceedsCharacters(term, limit)) continue;
    const match = new RegExp(RegExp.escape(term), 'iu').exec(line);
    if (!match) continue;
    if (match.index + match[0].length <= prefix.length) return prefix;
    const width = [...match[0]].length;
    const spare = limit - width;
    if (spare <= 0) return clip(line.slice(match.index), limit);
    const left = Math.floor((spare - 1) / 2);
    const before = line.slice(Math.max(0, match.index - left * 2), match.index);
    const context = [...before].slice(-left).join('');
    // The address scheme may be in the leading context. Clip the complete
    // window so a match in the hostname cannot leave a clickable prefix.
    const excerpt = clip(line.slice(match.index - context.length), limit - 1);
    if (excerpt.length >= context.length + match[0].length) return '…' + excerpt;
    // If the whole tail fits, shift to it. Otherwise retain just the
    // matched word, subject to the same URL clipping as any other text.
    const suffix = line.slice(match.index);
    if (exceedsCharacters(suffix, limit - 1)) return clip(suffix, width);
    const tail = line.slice(-2 * (limit - 1));
    return '…' + [...tail].slice(1 - limit).join('');
  }
  return prefix;
}

function* candidates(text: string, terms: string[], limit: number) {
  let start = 0;
  for (const { open, close } of fencedBlocks(text)) {
    yield* sentences(text.slice(start, open.index));
    start = close ? close.index + close[0].length : text.length;
    const example = text.slice(open.index, start);
    // Keep an example together when possible. For long blocks, rank whole
    // lines so a match near the end is not lost to a cut at the beginning.
    if (!exceedsCharacters(example, limit)) {
      yield close ? example : example + '\n' + open[1];
    } else {
      const code = text.slice(open.index + open[0].length, close?.index);
      const [best] = ranked(sentences(code, /[\r\n]+/g), terms, 1);
      if (!best) continue;
      const available = limit - open[1].length - 2;
      if (exceedsCharacters(open[0], available - 1)) yield '…';
      else
        yield open[0] +
          '\n' +
          focusedLine(best, terms, available - [...open[0]].length, truncate) +
          '\n' +
          open[1];
    }
  }
  yield* sentences(text.slice(start));
}

// Share the term budget across planned searches and the local objective.
// A lengthy first query should not displace all the later ones.
function evidenceTerms(queries: string[]) {
  const groups = queries.map((query) => query.toLowerCase().split(/\s+/, 20));
  const terms = new Set<string>();
  for (let i = 0; i < 20; i++) {
    for (const group of groups) {
      if (group[i]) terms.add(group[i]);
      if (terms.size === 20) return [...terms];
    }
  }
  return [...terms];
}

export function evidencePassages(text: string, queries: string[], limit: number, count = 30) {
  if (!exceedsCharacters(text, limit)) return text;
  // A word in the path of a clipped link is not evidence for a claim.
  if (/^\s*<?(?:https?:\/\/|www\.)\S+\s*$/i.test(text)) return '';
  const terms = evidenceTerms(queries);
  const selected = ranked(candidates(text, terms, limit), terms, count);
  // With no matching passage, preserve the original context and formatting.
  const best = selected[0]?.toLowerCase();
  if (!best || !terms.some((term) => best.includes(term))) return truncateMarkdown(text, limit, true);
  return joinPassages(selected, terms, limit);
}

export function passages(text: string, o: Options) {
  const limit = o.highlightsMaxCharacters;
  const count = o.highlightsNumSentences ?? 5;
  if (o.research) {
    const queries = [o.query, ...(o.additionalQueries ?? []), o.highlightsQuery ?? ''];
    return evidencePassages(text, queries, limit, count);
  }
  const terms = (o.highlightsQuery?.trim() || o.query).split(/\s+/, 20);
  return joinPassages(ranked(candidates(text, terms, limit), terms, count), terms, limit);
}

function joinPassages(selected: string[], terms: string[], limit: number) {
  let joined = '';
  let previousCode = false;
  for (const passage of selected) {
    const code = /[\r\n]/.test(passage);
    if (joined) joined += previousCode || code ? '\n' : ' ';
    joined += code ? passage : focusedLine(passage, terms, limit);
    previousCode = code;
  }
  return truncateMarkdown(joined, limit, true);
}
