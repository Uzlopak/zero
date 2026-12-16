import type { Source } from './search.ts';
import { truncate } from './text.ts';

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
    const body = source.text.replace(/^\s*---\s*$/gm, '—') + (source.notice ? '\n' + source.notice : '');
    const excerpt = truncate(body, limit);
    result += header + excerpt;
    if (excerpt.length < body.length) break;
    limit -= [...excerpt].length;
    if (!limit) break;
  }
  return result;
}
