import test from 'node:test';
import assert from 'node:assert/strict';
import { synthesize } from './synthesis.ts';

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
