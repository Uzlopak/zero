// Convert a code-point limit into a UTF-16 offset without allocating an
// array for the whole page. Most inputs already fit even in UTF-16 units.
function prefixEnd(text: string, limit: number) {
  if (limit <= 0) return 0;
  if (text.length <= limit) return text.length;
  let end = 0;
  for (const point of text) {
    end += point.length;
    if (--limit === 0) break;
  }
  return end;
}

export function exceedsCharacters(text: string, limit: number) {
  return prefixEnd(text, limit) < text.length;
}

export function truncate(text: string, limit: number) {
  // Zero rejects lone UTF-16 surrogates in JSON.
  return text.slice(0, prefixEnd(text, limit)).toWellFormed();
}

export function* fencedBlocks(text: string) {
  if (!text.includes('```') && !text.includes('~~~')) return;
  let open: RegExpExecArray | undefined;
  for (const line of text.matchAll(/^ {0,3}(`{3,}|~{3,})([^\r\n]*)/gm)) {
    const [, marker, info] = line;
    if (!open) {
      if (marker[0] !== '`' || !info.includes('`')) open = line;
    } else if (marker.startsWith(open[1]) && !info.trim()) {
      yield { open, close: line };
      open = undefined;
    }
  }
  if (open) yield { open, close: undefined };
}

// A fence can end implicitly at EOF. When joining documents, reserve an
// explicit closing line so the next page or notice doesn't become code.
export function truncateMarkdown(text: string, limit: number, followed = false) {
  const excerpt = truncate(text, limit);
  if (!followed && excerpt.length === text.length) return excerpt;
  let open: RegExpExecArray | undefined;
  for (const block of fencedBlocks(excerpt)) if (!block.close) open = block.open;
  if (!open) return excerpt;
  const marker = open[1];
  const body = truncate(excerpt, limit - marker.length - 1);
  if (body.length <= open.index + open[0].length + 1) return excerpt.slice(0, open.index) || '…';
  return body.replace(/(?:\r\n?|\n)$/, '') + '\n' + marker;
}
