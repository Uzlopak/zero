import test from 'node:test';
import assert from 'node:assert/strict';
import { synthesize } from './synthesis.ts';
import { grounding } from './citations.ts';

const model = { name: 'fixture', url: 'https://model.test' };
const sources = ['A', 'B', 'C'].map((title) => ({ title, url: 'https://docs.test/' + title, text: title }));

test('numeric examples are neither evidence nor invalid references', async (t) => {
  let text = '';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      choices: [{ message: { content: JSON.stringify({ text, sourceIds: [1] }) } }]
    })
  );
  const report = () => synthesize(model, sources, {}, undefined, t.signal);
  for (const sample of ['`items[1]`', '~~~ts\nitems[1]\n~~~', '\\[1]', '![1](https://docs.test/A)']) {
    text = sample;
    await assert.rejects(report(), /citation/, sample);
  }
  text = 'Read `items[0]` first [1].\n\n```js\nitems[99]\n```';
  assert.equal((await report()).text, text);
});

test('numbered Markdown links must point to the source they cite', async (t) => {
  let text = '';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      choices: [{ message: { content: JSON.stringify({ text, sourceIds: [1, 2] }) } }]
    })
  );
  const report = () => synthesize(model, sources, {}, undefined, t.signal);
  for (const ref of [
    '[1](https://docs.test/B)',
    '[2](https://other.test/B)',
    '[1, 2](https://docs.test/A)',
    '[1]\n\n[1]: https://docs.test/B'
  ]) {
    text = 'First [1]. Also ' + ref;
    await assert.rejects(report(), /citation/, text);
  }
  text = 'Details [2](https://docs.test/B#install).';
  assert.deepEqual((await report()).grounding, [{ id: 2, title: 'B', url: 'https://docs.test/B' }]);
});

test('grounding lists only the actually cited sources in order of first use', async (t) => {
  const text = 'Third [3]. Repeated [3]. Second [2].';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      choices: [{ message: { content: JSON.stringify({ text, sourceIds: [1, 2, 3] }) } }]
    })
  );
  const result = await synthesize(model, sources, {}, undefined, t.signal);
  assert.deepEqual(
    result.grounding?.map((s) => s.id),
    [3, 2]
  );
});

test('inline examples, deleted claims and HTML link labels cannot supply citations', async (t) => {
  let text = '';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      choices: [{ message: { content: JSON.stringify({ text, sourceIds: [1, 2] }) } }]
    })
  );
  const report = () => synthesize(model, sources, {}, undefined, t.signal);
  for (const sample of [
    'Example <code class="js">items[1]</code>',
    'Example <code>items[1]\n\n</code>\n\n',
    'Output <samp>items[1]</samp>',
    'Press <kbd>[1]</kbd>',
    'Link <a href="https://elsewhere.test/">[1]</a>',
    'Example <CODE>[1](https://docs.test/A)</CODE>',
    'Withdrawn ~~claim [1]~~'
  ]) {
    text = sample;
    await assert.rejects(report(), /Missing citation/, sample);
    text = sample + ' Actual citation [2].';
    assert.deepEqual(
      (await report()).grounding?.map((ref) => ref.id),
      [2],
      sample
    );
  }
  text = 'Read <code>items[99]</code> first [1].';
  assert.equal((await report()).text, text);
});

test('numbered links use the visible label and decoded Markdown destination', async (t) => {
  const sources = [{ title: 'Guide', url: 'https://docs.test/page?edition=2&lang=en', text: 'Example' }];
  let text = '';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      choices: [{ message: { content: JSON.stringify({ text, sourceIds: [1] }) } }]
    })
  );
  const report = () => synthesize(model, sources, {}, undefined, t.signal);
  for (const label of ['**1**', '_1_', '&#49;', '1']) {
    text = 'See [' + label + '](https://docs.test/page?edition=2&amp;lang=en#intro)';
    assert.equal((await report()).grounding?.[0].url, sources[0].url);
    text = 'Correct [1]. Wrong [' + label + '](https://elsewhere.test/).';
    await assert.rejects(report(), /citation link/, label);
  }
  text = 'Code [`1`](https://docs.test/page?edition=2&lang=en).';
  await assert.rejects(report(), /Missing citation/);
});

test('plain citations follow the visible numbers across emphasis and character references', () => {
  for (const text of [
    'Facts [**2**, *1*].',
    'Facts [&#50;, 1].',
    'Quote [***2***].\n\n- Footnote [**1**]',
    '| Topic | Fact |\n|---|---|\n| [**2**] | [*1*] |'
  ]) {
    assert.deepEqual(
      grounding(text, [1, 2], sources).map((ref) => ref.id),
      [2, 1],
      text
    );
  }
  for (const ref of ['[**2**]', '[&#50;]', '[1, *2*]', '[1&ndash;**2**]']) {
    assert.throws(() => grounding('First [1]. Also ' + ref, [1], sources), /citation/, ref);
  }
});

test('visible citation digits cannot be joined across separate blocks or ignored examples', () => {
  for (const text of [
    'First [\n\n1]',
    '| Row | Row |\n|---|---|\n| [ | 1] |',
    'Example [~~omitted~~1]',
    'Example [`code`1]',
    'Example [![alt](/image)1]',
    'Example [<code>example</code>1]',
    'Example <kbd>[**1**]</kbd>',
    'Example \\[**1**]'
  ]) {
    assert.throws(() => grounding(text, [1], sources), /Missing citation/, text);
  }
});

test('the first line of an indented code example stays code during report validation', async (t) => {
  let text = '';
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      choices: [{ message: { content: JSON.stringify({ text, sourceIds: [1] }) } }]
    })
  );
  const report = () => synthesize(model, sources, {}, undefined, t.signal);
  for (const indent of ['    ', '\t', '\r\n    ']) {
    text = indent + 'data[1]';
    await assert.rejects(report(), /Missing citation/);
    text = indent + 'data[99]\n\nActual claim [1].';
    assert.equal((await report()).text, text);
  }
  for (text of ['   ', 'x'.repeat(50000) + '[1]']) await assert.rejects(report(), /report must/);
});
