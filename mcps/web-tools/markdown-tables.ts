// GFM needs one heading row. An implicit header following a caption or
// colgroup is otherwise missed, causing the plugin to emit raw HTML.
function prepareTable(table: HTMLTableElement) {
  const doc = table.ownerDocument;
  if (table.caption) {
    const caption = doc.createElement('p');
    caption.append(...table.caption.childNodes);
    table.before(caption);
    table.deleteCaption();
  }
  const row = table.rows[0];
  if (!row) {
    table.remove();
    return;
  }
  const head = table.createTHead();
  if (!head.rows.length) {
    if ([...row.cells].every((cell) => cell.tagName === 'TH')) head.append(row);
    else head.insertRow();
  } else if (head.rows.length > 1) {
    const extra = doc.createElement('tbody');
    extra.append(...[...head.rows].slice(1));
    head.after(extra);
  }
  // Markdown readers discard fields to the right of a narrow header.
  const header = head.rows[0];
  const width = [...table.rows].reduce((max, row) => Math.max(max, row.cells.length), 0);
  for (let i = header.cells.length; i < width; i++) header.append(doc.createElement('th'));
}

export function prepareTables(main: HTMLElement) {
  // Cap generated cells across the entire page. If a table would exceed
  // the allowance, keep its original cells in compact form.
  let budget = 30000;
  for (const table of main.querySelectorAll('table')) {
    budget -= expandSpans(table, budget);
    prepareTable(table);
  }
}

// GFM has no spanning cells. Reserve the covered positions with empty
// cells so later data stays under the right headings, without copying text.
function expandSpans(table: HTMLTableElement, budget: number) {
  if (!table.querySelector('[rowspan], [colspan]')) return 0;
  const additions: { cell: HTMLTableCellElement; before: number; after: number }[] = [];
  let group: Element | null = null;
  let until: number[] = [];
  let count = 0;
  for (const [index, row] of [...table.rows].entries()) {
    if (row.parentElement !== group) {
      group = row.parentElement;
      until = [];
    }
    let column = 0;
    for (const cell of row.cells) {
      const start = column;
      while (until[column] > index) column++;
      const before = column - start;
      const after = cell.colSpan - 1;
      count += before + after;
      if (count > budget) return 0;
      if (before || after) additions.push({ cell, before, after });
      const end = column + cell.colSpan;
      if (cell.rowSpan !== 1) {
        const stop = cell.rowSpan === 0 ? Infinity : index + cell.rowSpan;
        for (let i = column; i < end; i++) until[i] = stop;
      }
      column = end;
    }
  }
  for (const { cell, before, after } of additions) {
    const blank = () => table.ownerDocument.createElement(cell.localName);
    for (let i = 0; i < before; i++) cell.before(blank());
    for (let i = 0; i < after; i++) cell.after(blank());
  }
  return count;
}
