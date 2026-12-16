import test from 'node:test';
import assert from 'node:assert/strict';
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
