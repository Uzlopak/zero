import type { Source } from './search.ts';
import { fencedBlocks, truncate, truncateMarkdown } from './text.ts';

function escapeSeparators(text: string) {
  if (!text.includes('---')) return text;
  const prose = (part: string) => part.replace(/^[^\S\r\n]*---[^\S\r\n]*$/gm, '—');
  let result = '';
  let start = 0;
  for (const { open, close } of fencedBlocks(text)) {
    result += prose(text.slice(start, open.index));
    start = close ? close.index + close[0].length : text.length;
    result += text.slice(open.index, start);
  }
  return result + prose(text.slice(start));
}

export function searchCards(sources: Source[], limit: number) {
  if (!sources.length) return truncate('No search results found.', limit);
  let result = '';
  for (const source of sources) {
    // Zero turns even a partial URL into a clickable link. Keep each header
    // intact and spend any remaining space on the last card's highlights.
    const header =
      (result ? '\n\n---\n\n' : '') +
      [
        'Title: ' + source.title,
        'URL: ' + source.url,
        'Published: ' + (source.published || 'N/A'),
        'Author: ' + (source.author || 'N/A'),
        'Highlights:',
        ''
      ].join('\n');
    const size = [...header].length;
    if (size > limit) {
      if (!result) throw new Error('contextMaxCharacters needs at least ' + size + ' for the first result');
      break;
    }
    limit -= size;
    result += header;
    // Reserve room for provenance before truncating a failed read's snippet.
    let notice = '';
    if (source.notice) {
      notice = '\n' + source.notice;
      let reserved = [...notice].length;
      if (reserved >= limit) {
        notice = '\n[Search excerpt only]';
        reserved = notice.length;
      }
      if (reserved >= limit) break;
      limit -= reserved;
    }
    const body = escapeSeparators(source.text);
    // Close even the last example so a client can identify literal separators.
    const excerpt = truncateMarkdown(body, limit, true);
    result += excerpt + notice;
    if (excerpt.length < body.length) break;
    limit -= [...excerpt].length;
    if (!limit) break;
  }
  return result;
}
