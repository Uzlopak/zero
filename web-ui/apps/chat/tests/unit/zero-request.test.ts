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
			presence_penalty: 1,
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
