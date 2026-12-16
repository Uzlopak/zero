import { marked, type Token } from 'marked';
import { decodeHTMLStrict } from 'entities';

// Only text and emphasis can form a numbered label. Do not silently drop
// images, code or other tokens and mistake the remaining digits for an ID.
export function proseLabel(tokens: Token[] | undefined): string | undefined {
  if (!tokens) return;
  let text = '';
  for (const token of tokens) {
    if (token.type === 'text') text += decodeHTMLStrict(token.raw);
    else if (token.type === 'strong' || token.type === 'em') {
      const inner = proseLabel(token.tokens);
      if (inner === undefined) return;
      text += inner;
    } else return;
  }
  return text;
}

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
    if (token.type === 'link') {
      // Marked leaves character references in explicit Markdown destinations.
      // Autolinks and bare URLs already represent the literal address.
      if (token.raw.startsWith('[')) token.href = decodeHTMLStrict(token.href);
      if (!ignored.size) visit(token);
      // A link is a single reference. Its label cannot supply a second citation.
      token.tokens = [];
    } else if (!ignored.size && token.type === 'text' && !token.tokens) visit(token);
  });
}
