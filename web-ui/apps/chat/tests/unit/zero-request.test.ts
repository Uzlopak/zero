import { expect, test } from 'vitest';
import { zeroRequest } from '../../src/lib/services/zero-request';

test('Zero sends sampling overrides and usage without llama-server controls', () => {
	const messages = [{ role: 'user' as const, content: 'hello' }];
	const body = zeroRequest(
		{
			messages,
			stream: true,
			temperature: 0,
			top_p: 0.9,
			max_tokens: -1,
			chat_template_kwargs: { enable_thinking: true },
			reasoning_effort: 'high',
			top_k: 40,
			min_p: 0.02,
			repeat_penalty: 1.1,
			repeat_last_n: -1,
			presence_penalty: 1,
			frequency_penalty: 0,
			thinking_budget_tokens: 512,
			backend_sampling: true
		},
		0
	);
	expect(JSON.parse(JSON.stringify(body))).toEqual({
		messages,
		stream: true,
		temperature: 0,
		top_p: 0.9,
		top_k: 40,
		min_p: 0.02,
		reasoning_budget: 512,
		repeat_penalty: 1.1,
		repeat_last_n: -1,
		presence_penalty: 1,
		frequency_penalty: 0,
		max_tokens: -1,
		seed: 0,
		enable_thinking: true,
		reasoning_effort: 'high',
		return_progress: true,
		stream_options: { include_usage: true }
	});
});

test('default requests inherit the server settings and explicit off survives', () => {
	expect(JSON.stringify(zeroRequest({ messages: [] }))).toBe('{"messages":[]}');
	expect(
		zeroRequest({ messages: [], chat_template_kwargs: { enable_thinking: false } }).enable_thinking
	).toBe(false);
});

test('Zero sends only enabled function definitions and preserves the tool result chain', () => {
	const tools = [
		{
			type: 'function' as const,
			function: {
				name: 'lookup',
				description: 'Lookup',
				parameters: { type: 'object', properties: { key: { type: 'string' } } }
			}
		}
	];
	const messages = [
		{ role: 'user' as const, content: 'lookup' },
		{
			role: 'assistant' as const,
			content: '',
			tool_calls: [
				{ id: 'call_0', type: 'function' as const, function: { name: 'lookup', arguments: '{}' } }
			]
		},
		{ role: 'tool' as const, content: 'ok', tool_call_id: 'call_0' }
	];
	expect(JSON.parse(JSON.stringify(zeroRequest({ messages, tools })))).toEqual({ messages, tools });
	expect(JSON.stringify(zeroRequest({ messages: [], tools: [] }))).toBe('{"messages":[]}');
});

test('no-argument tool schemas are closed for GPU constraints without changing open maps', () => {
	const parameters = { type: 'object', properties: {}, required: [] };
	const map = { ...parameters, additionalProperties: { type: 'string' } };
	const tools = [parameters, map].map((schema, index) => ({
		type: 'function' as const,
		function: { name: 'tool' + index, parameters: schema }
	}));
	const result = zeroRequest({ messages: [], tools });
	expect(result.tools?.[0].function.parameters).toEqual({
		...parameters,
		additionalProperties: false
	});
	expect(result.tools?.[1].function.parameters).toEqual(map);
	expect(parameters).not.toHaveProperty('additionalProperties');
});

test('explicit zero and unlimited overrides survive the Zero adapter', () => {
	for (const budget of [-1, 0]) {
		expect(
			zeroRequest({ messages: [], top_k: 0, min_p: 0, thinking_budget_tokens: budget })
		).toMatchObject({ top_k: 0, min_p: 0, reasoning_budget: budget });
	}
});
