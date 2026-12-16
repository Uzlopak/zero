import { marked, type Token } from 'marked';

// Marked separates inline HTML tags from their contents. An example can
// contain apparent citations and links that are not part of the prose.
export function walkProse(markdown: string, visit: (token: Token) => void) {
  const ignored = new Map<string, number>();
  marked.walkTokens(marked.lexer(markdown), (token) => {
    if (token.type === 'html') {
      // A standalone closing tag can be tokenized as its own HTML block.
      if (token.block && !/^ *<[^<>]+>\s*$/.test(token.raw)) return;
      const match = /^ *<(\/?)(a|code|kbd|pre|samp|script|style|textarea|del|s|strike)(?=[\s/>])/i.exec(
        token.raw
      );
      if (!match) return;
      const name = match[2].toLowerCase();
      const depth = (ignored.get(name) ?? 0) + (match[1] ? -1 : 1);
      if (depth > 0) ignored.set(name, depth);
      else ignored.delete(name);
      return;
    }
    if (token.type === 'image' || token.type === 'del') {
      token.tokens = [];
      return;
    }
    if (!ignored.size && (token.type === 'link' || (token.type === 'text' && !token.tokens))) visit(token);
    // A link is a single reference. Its label cannot supply a second citation.
    if (token.type === 'link') token.tokens = [];
  });
}
