import test from 'node:test';
import assert from 'node:assert/strict';
import { parseModelOutput } from './model-output.ts';

test('model output rejects duplicate plan, citation and nested result fields', () => {
  for (const json of [
    '{"queries":["a"],"queries":["b"]}',
    '{"text":"First [2]","text":"Second [1]","sourceIds":[1]}',
    '{"text":"Result [1]","sourceIds":[5],"source\\u0049ds":[1]}',
    '{"structured":{"rows":[{"score":1,"score":2}]}}',
    '{"structured":{"a":{"private":"discarded"},"a":null}}',
    '{"a":{"":1,"":2}}'
  ]) {
    assert.throws(() => parseModelOutput(json), /duplicate/i, json);
  }
});

test('independent JSON objects and quoted examples can reuse field names', () => {
  const value = {
    text: 'Example: {"sourceIds":[1],"sourceIds":[2]}. Path C:\\docs\\',
    sourceIds: [1, 2],
    structured: {
      '': { 'a:b': '"quoted": true' },
      '💬': [{ id: 1, label: 'a\\":b' }, { id: 2, label: ':' }, null],
      data: { ['__proto__']: 'value' }
    }
  };
  assert.deepEqual(parseModelOutput(JSON.stringify(value, null, 2)), value);
});
