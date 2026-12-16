import { marked, type Token, type Tokens, type MarkedToken } from 'marked';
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
export function walkProse(
  markdown: string,
  visitLink: (link: Tokens.Link) => void,
  visitText?: (text: string) => void
) {
  const ignored = new Map<string, number>();
  function html(token: Tokens.HTML | Tokens.Tag) {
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
  }

  // Emphasis can split a single citation across several text tokens. Keep
  // their visible text together, but never bridge a cell, block or example.
  let prose = '';
  function flush() {
    if (prose) visitText?.(prose);
    prose = '';
  }
  function walk(tokens: Token[]) {
    // This lexer uses only Marked's built-in token types.
    for (const token of tokens as MarkedToken[]) {
      if (token.type === 'strong' || token.type === 'em') {
        walk(token.tokens);
        continue;
      }
      if (token.type === 'text' && !token.tokens) {
        if (visitText && !ignored.size) prose += decodeHTMLStrict(token.raw);
        continue;
      }
      flush();
      if (token.type === 'html') html(token);
      else if (token.type === 'link') {
        // Explicit destinations contain character references. Bare URLs
        // and autolinks already represent the literal address.
        if (token.raw.startsWith('[')) token.href = decodeHTMLStrict(token.href);
        if (!ignored.size) visitLink(token);
      } else if (token.type === 'table') {
        for (const cell of token.header) block(cell.tokens);
        for (const row of token.rows) for (const cell of row) block(cell.tokens);
      } else if (token.type === 'list') {
        for (const item of token.items) block(item.tokens);
      } else if (token.type !== 'del' && token.type !== 'image' && 'tokens' in token && token.tokens) {
        block(token.tokens);
      }
    }
  }
  function block(tokens: Token[]) {
    walk(tokens);
    flush();
  }
  block(marked.lexer(markdown));
}
