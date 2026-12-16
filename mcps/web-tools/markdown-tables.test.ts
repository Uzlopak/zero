import test from 'node:test';
import assert from 'node:assert/strict';
import { marked } from 'marked';
import { extract } from './pages.ts';

function tableRows(rows: string) {
  const page = extract({
    url: 'https://docs.test/',
    type: 'text/html',
    body: '<table>' + rows + '</table>'
  });
  const [table] = marked.lexer(page.text);
  assert(table?.type === 'table', page.text);
  return [table.header, ...table.rows].map((row) => row.map((cell: { text: string }) => cell.text));
}

test('a spanning header or narrow first row cannot hide the last values in a rendered table', () => {
  for (const header of ['<th colspan="2">Feature</th><th>Linux</th>', '<th>Feature</th>']) {
    const [head, row] = tableRows('<tr>' + header + '</tr><tr><td>Build</td><td>SDK</td><td>Yes</td></tr>');
    assert.deepEqual(row, ['Build', 'SDK', 'Yes']);
    assert.deepEqual(head, ['Feature', '', header.includes('Linux') ? 'Linux' : '']);
  }
});

test('row and column spans keep later values under the correct heading', () => {
  const rows = tableRows(
    '<tr><th>Platform</th><th>Release</th><th>CPU</th><th>GPU</th></tr>' +
      '<tr><td rowspan="2" colspan="2">v1</td><td>AVX</td><td>Arc</td></tr>' +
      '<tr><td>SSE</td><td>Xe</td></tr>' +
      '<tr><td>Other</td><td>v2</td><td colspan="2">Both</td></tr>'
  );
  assert.deepEqual(rows.slice(1), [
    ['v1', '', 'AVX', 'Arc'],
    ['', '', 'SSE', 'Xe'],
    ['Other', 'v2', 'Both', '']
  ]);
});

test('rowspan zero lasts until the end of its own row group', () => {
  const rows = tableRows(
    '<thead><tr><th>Item</th><th>Type</th><th>Value</th></tr></thead>' +
      '<tbody><tr><td>A</td><td rowspan="0">Height</td><td>42</td></tr>' +
      '<tr><td>B</td><td>24</td></tr></tbody>' +
      '<tbody><tr><td>C</td><td>Width</td><td>17</td></tr></tbody>'
  );
  assert.deepEqual(rows.slice(1), [
    ['A', 'Height', '42'],
    ['B', '', '24'],
    ['C', 'Width', '17']
  ]);
});

test('oversized spans fall back to compact rows without dropping the actual data', () => {
  const values = Array.from({ length: 31 }, (_, i) => 'Value ' + i);
  const rows = tableRows(
    '<tr><th>Label</th></tr><tr>' +
      values.map((value) => '<td colspan="1000">' + value + '</td>').join('') +
      '</tr>'
  );
  assert.deepEqual(rows[1], values);
});
