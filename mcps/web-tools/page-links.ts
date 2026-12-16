import { proseLabel, walkProse } from './markdown-prose.ts';
import { publicUrl } from './network.ts';
import { truncate } from './text.ts';

const maxLinks = 200;
export function pageLinks(url: string, labels?: Map<string, string>) {
  const origin = new URL(url).origin;
  const links = new Set<string>();
  function resolve(href: string, base: string, follow: boolean, label?: string) {
    try {
      const resolved = new URL(href, base);
      const target = publicUrl(resolved.href);
      // Section anchors matter to readers but do not identify separate pages.
      if (follow && target.origin === origin && target.href !== url && links.size < maxLinks) {
        links.add(target.href);
        if (labels && label) {
          const prior = labels.get(target.href);
          const text = label.trim().replace(/\s+/g, ' ');
          if (text) labels.set(target.href, truncate(prior ? prior + '\n' + text : text, 512));
        }
      }
      return resolved.href;
    } catch {
      return undefined;
    }
  }
  return { links, resolve };
}

export function markdownLinks(url: string, body: string, labels?: Map<string, string>) {
  const { links, resolve } = pageLinks(url, labels);
  walkProse(body, (token) => {
    if (links.size < maxLinks)
      resolve(token.href, url, true, labels && proseLabel(token.tokens, 'navigation'));
  });
  return [...links];
}
