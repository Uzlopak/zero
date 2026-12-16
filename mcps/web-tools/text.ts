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
