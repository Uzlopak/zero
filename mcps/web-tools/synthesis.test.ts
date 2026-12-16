import test from 'node:test';
import assert from 'node:assert/strict';
import { complete, outputValidator, synthesize } from './synthesis.ts';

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

test('incomplete or refused model responses cannot pass as successful JSON', async (t) => {
  const model = { name: 'fixture', url: 'https://model.test' };
  const message = { content: '{"text":"usable-looking answer"}' };
  let choice: unknown;
  t.mock.method(globalThis, 'fetch', async () => Response.json({ choices: [choice] }));
  for (const reason of ['length', 'content_filter', 'tool_calls', 'function_call']) {
    choice = { finish_reason: reason, message };
    await assert.rejects(complete(model, 'summary', {}, t.signal), /incomplete/);
  }
  choice = { finish_reason: 'stop', message: { ...message, refusal: 'unavailable' } };
  await assert.rejects(complete(model, 'summary', {}, t.signal), /refused/);
  choice = { finish_reason: 'stop', message };
  assert.deepEqual(await complete(model, 'summary', {}, t.signal), { text: 'usable-looking answer' });
});

test('overflow in structured output must not turn a validated number into null on the wire', async (t) => {
  const model = { name: 'fixture', url: 'https://model.test' };
  const sources = [{ title: 'Guide', url: 'https://docs.test/', text: 'evidence' }];
  const validate = outputValidator({ type: 'array', items: { type: 'number' } });
  let content = '{"text":"Result [1]","sourceIds":[1],"structured":[1e400]}';
  t.mock.method(globalThis, 'fetch', async () => Response.json({ choices: [{ message: { content } }] }));
  await assert.rejects(synthesize(model, sources, {}, validate, t.signal), /number/);
  content = content.replace('1e400', '1e10');
  assert.deepEqual((await synthesize(model, sources, {}, validate, t.signal)).structured, [1e10]);
});

test('repeat requests share only an exact, independent snapshot of the last output schema', () => {
  const schema = { type: 'object', const: { label: 'first' } };
  const same = structuredClone(schema);
  const check = outputValidator(schema);
  assert(check);
  schema.const.label = 'second';
  assert(check({ label: 'first' }));
  assert(!check({ label: 'second' }));
  assert.throws(() => outputValidator({ ...same, pattern: 'unsupported' }), /Unsupported/);
  assert.equal(outputValidator(same), check);
  assert(check({ label: 'first' }));
  const changed = outputValidator(schema);
  assert(changed);
  assert.notEqual(changed, check);
  assert(changed({ label: 'second' }));
  assert(!changed({ label: 'first' }));
  assert.notEqual(outputValidator(same), check);
  assert.equal(outputValidator(undefined), undefined);
});

test('out-of-range schema numbers cannot alias a cached JSON null', () => {
  const check = outputValidator({ const: null });
  assert.throws(() => outputValidator(JSON.parse('{"const":1e400}')), /finite/);
  assert.equal(outputValidator({ const: null }), check);
});

test('output schema character limit counts Unicode code points', () => {
  const schema = { type: 'string', description: '' };
  schema.description = '😀'.repeat(8192 - JSON.stringify(schema).length);
  assert(outputValidator(schema)?.('ok'));
  schema.description += 'a';
  assert.throws(() => outputValidator(schema), /8192 characters/);
});

test('model answer limit counts Unicode code points before parsing JSON', async (t) => {
  const model = { name: 'fixture', url: 'https://model.test' };
  const answer = { text: '' };
  answer.text = '😀'.repeat(100000 - JSON.stringify(answer).length);
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ choices: [{ message: { content: JSON.stringify(answer) } }] })
  );
  assert.equal((await complete(model, 'summary', {}, t.signal)).text, answer.text);
  answer.text += 'a';
  await assert.rejects(complete(model, 'summary', {}, t.signal), /oversized/);
});

test('model numbers cannot be rounded into valid citations or structured output', async (t) => {
  const model = { name: 'fixture', url: 'https://model.test' };
  const sources = [{ title: 'Guide', url: 'https://docs.test/', text: 'evidence' }];
  const validate = outputValidator({ type: 'integer' });
  let content = '';
  t.mock.method(globalThis, 'fetch', async () => Response.json({ choices: [{ message: { content } }] }));
  const report = (number: string, id = '1') => {
    content = '{"text":"Result [1]","sourceIds":[' + id + '],"structured":' + number + '}';
    return synthesize(model, sources, {}, validate, t.signal);
  };
  for (const number of ['9007199254740993', '1e-400', '1.00000000000000001', '-9007199254740993']) {
    await assert.rejects(report(number), /number/i, number);
  }
  await assert.rejects(report('1', '1.00000000000000001'), /number/i);
  for (const number of ['42.0', '4.20e1', '4200e-2', '0.04200E+3']) {
    assert.equal((await report(number)).structured, 42);
  }
});

test('invalid Unicode in model text, structured keys and values fails before storage', async (t) => {
  const model = { name: 'fixture', url: 'https://model.test' };
  let content = '';
  t.mock.method(globalThis, 'fetch', async () => Response.json({ choices: [{ message: { content } }] }));
  for (const invalid of [{ text: '\ud800' }, { structured: ['\udc00'] }, { structured: { ['\ud800']: 1 } }]) {
    content = JSON.stringify(invalid);
    await assert.rejects(complete(model, 'report', {}, t.signal), /Unicode/);
  }
  content = '{"text":"\\ud83d\\ude00","structured":[1.25e-3,0.10,-0.000]}';
  assert.deepEqual(await complete(model, 'report', {}, t.signal), {
    text: '😀',
    structured: [0.00125, 0.1, 0]
  });
});
