import test from 'node:test';
import assert from 'node:assert/strict';
import { Search } from './search.ts';

const tool = 'web_search_advanced';
const endpoint = 'https://search.test/';
const snippets = () => new Search(endpoint, async () => assert.fail('unexpected page read'));

test('additional queries can recover from an empty degraded search without losing rank order', async (t) => {
  const batches: Record<string, number[]> = { empty: [], failed: [], first: [1, 2, 3, 4], second: [2, 5] };
  t.mock.method(globalThis, 'fetch', async (request: URL) => {
    const query = request.searchParams.get('q')!;
    return Response.json({
      results: batches[query].map((id) => ({ url: 'https://docs.test/' + id })),
      unresponsive_engines: query === 'failed' ? [['engine', 'timeout']] : []
    });
  });
  const options = { query: 'failed', type: 'lite', additionalQueries: ['empty'] };
  const search = snippets();
  await assert.rejects(search.find(tool, options, t.signal), /engines were unavailable/);
  const hits = await search.find(
    tool,
    { ...options, additionalQueries: ['first', 'second'], numResults: 4 },
    t.signal
  );
  assert.deepEqual(
    hits.map((hit) => hit.url),
    [1, 2, 5, 3].map((id) => 'https://docs.test/' + id)
  );
});
