import { marked } from 'marked';
import type { Source } from './search.ts';

function citationGroup(group: string, declared: Set<number>, cited: Set<number>) {
  for (const part of group.split(/[,;]/)) {
    const range = /^\s*(\d+)(?:\s*[-–—]\s*(\d+))?\s*$/.exec(part);
    if (!range) throw new Error('Malformed citation in report');
    const first = Number(range[1]);
    const last = Number(range[2] ?? range[1]);
    if (last < first || !declared.has(last)) throw new Error('Invalid citation range in report');
    for (let id = first; id <= last; id++) {
      if (!declared.has(id)) throw new Error('Unknown citation in report');
      cited.add(id);
    }
  }
}

export function grounding(text: string, ids: unknown, sources: Source[]) {
  if (
    !Array.isArray(ids) ||
    !ids.length ||
    ids.some((i) => !Number.isInteger(i) || i < 1 || i > sources.length)
  )
    throw new Error('Missing or invalid source IDs');
  const declared = new Set<number>(ids);
  const cited = new Set<number>();
  // Inspect Markdown without rendering it. Only prose and numbered source
  // links can establish evidence, never array indexes in code or image labels.
  marked.walkTokens(marked.lexer(text), (token) => {
    if (token.type === 'text' && !token.tokens) {
      for (const [, group] of token.raw.matchAll(/\[([\d\s,;–—-]+)\]/g)) {
        if (/\d/.test(group)) citationGroup(group, declared, cited);
      }
    } else if (token.type === 'link' || token.type === 'image') {
      token.tokens = [];
      if (token.type !== 'link' || !/^[\d\s,;–—-]+$/.test(token.text) || !/\d/.test(token.text)) return;
      if (!/^\s*\d+\s*$/.test(token.text)) throw new Error('A citation link must identify one source');
      const id = Number(token.text);
      const link = URL.parse(token.href);
      if (link) link.hash = '';
      if (!declared.has(id) || link?.href !== sources[id - 1].url)
        throw new Error('Numbered citation link does not match the source URL');
      cited.add(id);
    }
  });
  if (!cited.size) throw new Error('Missing citation in report');
  return [...cited].map((id) => ({
    id,
    url: sources[id - 1].url,
    title: sources[id - 1].title
  }));
}
