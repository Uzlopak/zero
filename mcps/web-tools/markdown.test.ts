import test from 'node:test';
import assert from 'node:assert/strict';
import { marked } from 'marked';
import { extract } from './pages.ts';

const url = 'https://docs.test/guide';

test('subscripts and exponents keep their meaning in Markdown', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<p>2<sup>3</sup> is 8. H<sub>2</sub>O. 10<sup>−12</sup> and x<sub>i</sub><sup>n+1</sup>.</p>'
  });
  assert.equal(page.text, '2³ is 8. H₂O. 10⁻¹² and x_(i)^(n+1).');
});

test('superscript reference links stay attached to their destinations', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<p>Report<sup><a href="#note">1</a></sup> and a citation.</p>'
  });
  assert.match(page.text, /\[1\]\(https:\/\/docs.test\/guide#note\)/);
});

test('HTML task lists retain checked and unchecked states without exposing form values', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<article><ul>' +
      '<li><input type="checkbox" checked disabled value="private"> Built</li>' +
      '<li><label><input type="checkbox" disabled>Review</label></li>' +
      '<li><input type="checkbox" hidden checked>Ordinary item</li>' +
      '</ul><form><input type="checkbox" checked>Do not include</form></article>'
  });
  assert.match(page.text, /\* +\[x\] Built/);
  assert.match(page.text, /\* +\[ \] Review/);
  assert.match(page.text, /\* +Ordinary item/);
  assert.doesNotMatch(page.text, /private|Do not include/);
});

test('checkbox-only table cells keep their status', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<table><tr><th>Version</th><th>Supported</th></tr>' +
      '<tr><td>1.0</td><td><input type="checkbox" disabled></td></tr>' +
      '<tr><td>2.0</td><td><input type="checkbox" checked disabled></td></tr></table>'
  });
  assert.match(page.text, /\| 1\.0 \| \[ \] \|/);
  assert.match(page.text, /\| 2\.0 \| \[x\] \|/);
});

test('reversed and discontinuous HTML list numbers survive Markdown rendering', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<ol reversed><li>Third</li><li>Second</li><li>First</li></ol>' +
      '<ol start="4"><li>Fourth</li><li value="8"><p>Eighth</p><ol><li>Nested</li></ol></li><li>Ninth</li></ol>' +
      '<ol reversed start="7"><li>Seven</li><li value="3">Three</li><li>Two</li></ol>'
  });
  const html = marked.parse(page.text, { async: false });
  for (const label of [
    '3. Third',
    '2. Second',
    '1. First',
    '4. Fourth',
    '8. Eighth',
    '9. Ninth',
    '7. Seven',
    '3. Three',
    '2. Two'
  ])
    assert(html.includes(label), html);
  assert.match(html, /<ol>\s*<li>Nested<\/li>/);
});

test('ordinary ordered lists retain valid starts and never emit NaN markers', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<ol start="invalid"><li>First</li><li>Second</li></ol><p>More</p>' +
      '<ol start="4"><li>Fourth</li><li>Fifth</li></ol>'
  });
  assert.match(page.text, /^1\. +First\n2\. +Second/);
  assert.match(page.text, /4\. +Fourth\n5\. +Fifth$/);
});

test('adjacent ordered lists do not renumber the second list as a continuation', () => {
  const text = extract({
    url,
    type: 'text/html',
    body: '<ol><li>A</li><li>B</li></ol><ol start="7"><li>Seven</li><li>Eight</li></ol>'
  }).text;
  const html = marked.parse(text, { async: false });
  assert.match(html, /<ol start="7">|7\. Seven/);
});

test('list normalization keeps neighboring explanatory text', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<ol reversed><p>In descending order</p><li>B</li><li>A</li></ol>'
  });
  assert.match(page.text, /In descending order/);
});

test('literal HTML examples and entity names stay visible outside code blocks', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<p>Type &lt;Enter&gt; and &lt;button&gt;Save&lt;/button&gt;. Write &amp;copy; or &amp;#65;.</p>' +
      '<p><code>&lt;Enter&gt; &amp;copy;</code></p><pre>&lt;button&gt; &amp;#65;</pre>'
  });
  const html = marked.parse(page.text, { async: false });
  assert.doesNotMatch(html, /<Enter>|<button>/);
  assert.match(html, /&lt;Enter(?:>|&gt;)/);
  assert.match(html, /&amp;copy; or &amp;#65;/);
  assert.match(page.text, /`<Enter> &copy;`/);
  assert.match(page.text, /\n<button> &#65;\n/);
});

test('literal entities in link and image destinations survive conversion and reparsing', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<p>Open <a href="/guide?x=3&amp;copy;=0&amp;y=1" title="Use &amp;copy;">&lt;Guide&gt;</a>.' +
      ' <img src="/image?key=&amp;#65;" alt="&amp;copy;"></p>'
  });
  const reloaded = extract({ url, type: 'text/markdown', body: page.text });
  assert.deepEqual(reloaded.links, page.links);
  assert.deepEqual(page.links, ['https://docs.test/guide?x=3&copy;=0&y=1']);
  const html = marked.parse(page.text, { async: false });
  assert.match(html, /title="Use &amp;copy;"/);
  assert.match(html, /image\?key=&amp;#65;/);
  assert.match(html, /alt="&amp;copy;"/);
  assert.doesNotMatch(html, /<Guide>/);
});
