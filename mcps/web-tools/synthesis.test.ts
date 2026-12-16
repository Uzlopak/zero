import test from 'node:test';
import assert from 'node:assert/strict';
import { synthesize } from './synthesis.ts';

test('validate every citation in numeric groups and ranges against declared sources', async (t) => {
  const sources = ['A', 'B', 'C'].map((title) => ({ title, url: 'https://docs.test/' + title, text: title }));
  const model = { name: 'fixture', url: 'https://model.test' };
  let content = '';
  t.mock.method(globalThis, 'fetch', async () => Response.json({ choices: [{ message: { content } }] }));
  const report = (text: string, sourceIds: number[]) => {
    content = JSON.stringify({ text, sourceIds });
    return synthesize(model, sources, {}, undefined, t.signal);
  };
  for (const ref of ['[1, 999]', '[1, 2]', '[1–3]', '[3-1]', '[1, 0]', '[1, 2, 3]']) {
    await assert.rejects(report('First [1]. Also ' + ref, [1, 3]), /citation/);
  }
  for (const ref of ['[1, 2, 3]', '[1-3]', '[1][2][3]']) {
    const result = await report('Sources ' + ref, [1, 2, 3]);
    assert.equal(result.grounding?.length, 3);
  }
});
