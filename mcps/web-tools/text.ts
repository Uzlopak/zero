// Zero rejects lone UTF-16 surrogates in JSON. Count code points without
// materializing an array for the entire page.
export function truncate(text: string, limit: number) {
  if (limit <= 0) return '';
  if (text.length <= limit) return text.toWellFormed();
  let end = 0;
  for (const point of text) {
    end += point.length;
    if (--limit === 0) break;
  }
  return text.slice(0, end).toWellFormed();
}
