import test from 'node:test';
import assert from 'node:assert/strict';
import { Jobs } from './jobs.ts';
import { research } from './research.ts';
import { Search } from './search.ts';

const model = { name: 'fixture', url: 'https://model.test/' };
const search = new Search('https://search.test/', async (url) => ({
  url,
  title: 'Paper',
  text: 'Distance: 42 km.',
  links: []
}));

test('structuredOutput requests and validates an object unless the caller supplied a schema', async (t) => {
  const jobs = new Jobs(':memory:');
  t.after(() => jobs.close());
  let value: unknown;
  let input: { outputSchema?: unknown; structuredOutput?: boolean } = {};
  t.mock.method(globalThis, 'fetch', async (url: URL, init: RequestInit) => {
    if (url.hostname === 'search.test')
      return Response.json({ results: [{ url: 'https://docs.test/paper' }] });
    input = JSON.parse(JSON.parse(String(init.body)).messages[1].content);
    const content = JSON.stringify({ text: '42 km [1]', sourceIds: [1], structured: value });
    return Response.json({ choices: [{ message: { content } }] });
  });
  async function report(structuredOutput: boolean, outputSchema?: Record<string, unknown>) {
    const result = await research(
      'deep_search',
      {
        objective: 'Distance?',
        search_queries: ['distance'],
        structuredOutput,
        outputSchema
      },
      'owner',
      jobs,
      search,
      model,
      t.signal
    );
    assert('text' in result);
    return result.structured;
  }
  for (value of [null, 42, true, '42', [42], undefined])
    await assert.rejects(report(true), /structured|outputSchema/i);
  value = { km: 42 };
  assert.deepEqual(await report(true), value);
  assert.deepEqual(input.outputSchema, { type: 'object' });
  assert.equal(input.structuredOutput, true);

  value = [42];
  const schema = { type: 'array', items: { type: 'integer' } };
  assert.deepEqual(await report(false, schema), value);
  assert.deepEqual(input.outputSchema, schema);
  assert.equal(input.structuredOutput, true);
  assert.equal(await report(false), undefined);
  assert.equal(input.outputSchema, undefined);
});
