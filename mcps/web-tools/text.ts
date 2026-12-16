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

// A renderer can turn the prefix of a cut URL into a working link to a
// different page, even inside an unfinished Markdown link or image.
function trimCutAddress(text: string, excerpt: string) {
  const end = excerpt.length;
  if (end === text.length || /[\s<>"`]/.test(text[end])) return excerpt;
  if (!/https?:\/\/|www\./i.test(excerpt)) return excerpt;
  let start = end;
  while (start && !/[\s<>"`]/.test(excerpt[start - 1])) start--;
  const link = excerpt.lastIndexOf('](');
  if (link >= start) start = link + 2;
  const offset = excerpt.slice(start).search(/https?:\/\/|www\./i);
  if (offset < 0) return excerpt;
  start += offset;
  if (link >= 0 && start === link + 2) {
    let depth = 1;
    for (let i = start; i < end; i++) {
      if (excerpt[i] === '\\') i++;
      else if (excerpt[i] === '(') depth++;
      else if (excerpt[i] === ')' && --depth === 0) return excerpt;
    }
    start--;
  } else if (excerpt[start - 1] === '<') start--;
  else if (/^[.,!?:;]+(?:\s|$)/.test(text.slice(end))) return excerpt;
  return excerpt.slice(0, start) + '…';
}

export function truncateProse(text: string, limit: number) {
  return trimCutAddress(text, truncate(text, limit));
}

// A fence can end implicitly at EOF. When joining documents, reserve an
// explicit closing line so the next page or notice doesn't become code.
export function truncateMarkdown(text: string, limit: number, followed = false) {
  const excerpt = truncate(text, limit);
  if (!followed && excerpt.length === text.length) return excerpt;
  let open: RegExpExecArray | undefined;
  for (const block of fencedBlocks(excerpt)) if (!block.close) open = block.open;
  if (!open) return trimCutAddress(text, excerpt);
  const marker = open[1];
  const body = truncate(excerpt, limit - marker.length - 1);
  if (body.length <= open.index + open[0].length + 1) return excerpt.slice(0, open.index) || '…';
  return body.replace(/(?:\r\n?|\n)$/, '') + '\n' + marker;
}
