import { marked } from 'marked';
import { publicUrl } from './network.ts';

const maxLinks = 200;
export function pageLinks(url: string) {
  const origin = new URL(url).origin;
  const links = new Set<string>();
  function resolve(href: string, base: string, follow: boolean) {
    try {
      const resolved = new URL(href, base);
      const target = publicUrl(resolved.href);
      // Section anchors matter to readers but do not identify separate pages.
      if (follow && target.origin === origin && target.href !== url && links.size < maxLinks)
        links.add(target.href);
      return resolved.href;
    } catch {
      return undefined;
    }
  }
  return { links, resolve };
}

export function markdownLinks(url: string, body: string) {
  const { links, resolve } = pageLinks(url);
  marked.walkTokens(marked.lexer(body), (token) => {
    if (token.type === 'image') token.tokens = [];
    if (token.type === 'link' && links.size < maxLinks) resolve(token.href, url, true);
  });
  return [...links];
}
