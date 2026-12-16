import test from 'node:test';
import assert from 'node:assert/strict';
import { execute, type Driver } from './run.ts';
import { openTools } from './tools.ts';
import { tasks } from './tasks.ts';
import { analyze } from './score.ts';

const url = 'https://docs.test/page';
const query = 'how to test';
const quote = 'A useful sentence that supports the answer.';
const answer = JSON.stringify({ claims: [{ text: 'Answer', citations: [{ source: 1, quote }] }] });
const task = tasks[0];
function action(name: string, args: unknown, id: string) {
  return {
    role: 'assistant',
    content: null,
    tool_calls: [{ id, type: 'function', function: { name, arguments: JSON.stringify(args) } }]
  };
}

test('fixed search uses the production MCP tools and reads only the top three hits', async (t) => {
  const fetch = t.mock.method(globalThis, 'fetch', async () =>
    Response.json({
      results: Array.from({ length: 6 }, (_, i) => ({ url: url + i, title: 'Title', content: 'Evidence' }))
    })
  );
  const read = t.mock.fn(async (url: string) => ({ url, title: 'Title', text: quote, links: [] }));
  await using tools = await openTools('https://search.test', read);
  const trial = await execute(task, tools, t.signal);
  assert.equal(fetch.mock.callCount(), 1);
  assert.equal(trial.calls[0].results?.length, 5);
  assert.equal(read.mock.callCount(), 3);
  assert.equal(trial.turns, 0);
  assert.deepEqual(
    trial.calls.map((c) => c.input),
    [task.query, url + '0', url + '1', url + '2']
  );
});

test('agent can recover after a failed read without exposing rubric or fetching arbitrary links', async (t) => {
  const fetch = t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ results: [{ url, title: 'Guide', content: 'Evidence' }] })
  );
  const read = t.mock.fn(async (url: string) => ({ url, title: 'Guide', text: quote, links: [] }));
  await using tools = await openTools('https://search.test', read);
  const actions = [
    action('web_fetch', { urls: ['https://unlisted.test'] }, 'c0'),
    action('web_search', { query }, 'c1'),
    action('web_fetch', { urls: [url] }, 'c2'),
    action('web_fetch', { urls: [url] }, 'c3'),
    { role: 'assistant', content: answer }
  ];
  const sent: string[] = [];
  const driver: Driver = async (messages) => {
    sent.push(JSON.stringify(messages));
    return actions.shift()!;
  };
  const trial = await execute({ ...task, fault: 'web_fetch' }, tools, t.signal, driver);
  assert.equal(fetch.mock.callCount(), 1);
  assert.equal(read.mock.callCount(), 1);
  assert(!sent[0].includes(task.rubric));
  assert(sent.at(-1)?.includes(quote));
  assert.deepEqual(
    trial.calls.map((c) => c.error),
    ['unlisted URL', undefined, 'injected', undefined]
  );
  assert(analyze(trial).passed);
  assert.equal(trial.turns, 5);
  assert.equal(trial.calls[3].page?.source, 1);
});

test('a provider exception becomes a bounded failure without exposing the URL or token', async (t) => {
  await using tools = await openTools('https://search.test', async () => assert.fail('unexpected page'));
  const trial = await execute(task, tools, t.signal, async () => {
    throw new Error('private-key at https://secret.example');
  });
  assert.equal(trial.error, 'provider failure');
  assert.doesNotMatch(JSON.stringify(trial), /private-key|secret.example/);
});

test('budget, unapproved tools, malformed output and timeout stay visible as failed trials', async (t) => {
  const fetch = t.mock.method(globalThis, 'fetch', async () => assert.fail('unexpected external fetch'));
  await using tools = await openTools('https://search.test', async () => assert.fail('unexpected page'));
  const invoke = (driver: Driver, signal = t.signal) => execute(task, tools, signal, driver);
  const exhausted = await invoke(async () => action('web_fetch', { urls: [] }, 'id'));
  assert.equal(exhausted.calls.length, 8);
  assert.equal(exhausted.error, 'call limit');
  assert.equal((await invoke(async () => action('agent_run', { query }, 'id'))).error, 'invalid tool call');
  assert.equal(
    (await invoke(async () => ({ role: 'assistant', content: 'not JSON' }))).error,
    'invalid answer'
  );
  assert.equal(
    (await invoke(async () => ({ role: 'assistant', content: answer }), AbortSignal.abort())).error,
    'timeout'
  );
  assert.equal(fetch.mock.callCount(), 0);
});
