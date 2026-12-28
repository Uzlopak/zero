import { zeroRequest } from '../../src/lib/services/zero-request';
import { expect, test } from 'vitest';

test('Zero sends sampling overrides and usage without llama-server controls', () => {
	const messages = [{ content: 'hello', role: 'user' as const }];
	const body = zeroRequest(
		{
			backend_sampling: true,
			chat_template_kwargs: { enable_thinking: true },
			frequency_penalty: 0,
			max_tokens: -1,
			messages,
			min_p: 0.02,
			presence_penalty: 1,
			reasoning_effort: 'high',
			repeat_last_n: -1,
			repeat_penalty: 1.1,
			stream: true,
			temperature: 0,
			thinking_budget_tokens: 512,
			top_k: 40,
			top_p: 0.9
		},
		0
	);

	expect(JSON.parse(JSON.stringify(body))).toEqual({
		enable_thinking: true,
		frequency_penalty: 0,
		max_tokens: -1,
		messages,
		min_p: 0.02,
		presence_penalty: 1,
		reasoning_budget: 512,
		reasoning_effort: 'high',
		repeat_last_n: -1,
		repeat_penalty: 1.1,
		return_progress: true,
		seed: 0,
		stream: true,
		stream_options: { include_usage: true },
		temperature: 0,
		top_k: 40,
		top_p: 0.9
	});
});

test('default requests inherit the server settings and explicit off survives', () => {
	expect(JSON.stringify(zeroRequest({ messages: [] }))).toBe('{"messages":[]}');
	expect(
		zeroRequest({ chat_template_kwargs: { enable_thinking: false }, messages: [] }).enable_thinking
	).toBe(false);
});

test('Zero sends only enabled function definitions and preserves the tool result chain', () => {
	const tools = [
		{
			function: {
				description: 'Lookup',
				name: 'lookup',
				parameters: { properties: { key: { type: 'string' } }, type: 'object' }
			},
			type: 'function' as const
		}
	];
	const messages = [
		{ content: 'lookup', role: 'user' as const },
		{
			content: '',
			role: 'assistant' as const,
			tool_calls: [
				{ function: { arguments: '{}', name: 'lookup' }, id: 'call_0', type: 'function' as const }
			]
		},
		{ content: 'ok', role: 'tool' as const, tool_call_id: 'call_0' }
	];

	expect(JSON.parse(JSON.stringify(zeroRequest({ messages, tools })))).toEqual({ messages, tools });
	expect(JSON.stringify(zeroRequest({ messages: [], tools: [] }))).toBe('{"messages":[]}');
});

test('no-argument tool schemas are closed for GPU constraints without changing open maps', () => {
	const parameters = { properties: {}, required: [], type: 'object' };
	const map = { ...parameters, additionalProperties: { type: 'string' } };
	const tools = [parameters, map].map((schema, index) => ({
		function: { name: 'tool' + index, parameters: schema },
		type: 'function' as const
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
			zeroRequest({ messages: [], min_p: 0, thinking_budget_tokens: budget, top_k: 0 })
		).toMatchObject({ min_p: 0, reasoning_budget: budget, top_k: 0 });
	}
});

test('keeps the flag that lets "Skip reasoning" end the thinking', () => {
	expect(zeroRequest({ messages: [], reasoning_control: true }).reasoning_control).toBe(true);
});
