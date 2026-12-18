import { afterEach, expect, test, vi } from 'vitest';

vi.mock('#lib/constants/app.constants.ts', async (importOriginal) => ({
	...(await importOriginal<typeof import('#lib/constants/app.constants.ts')>()),
	ZERO_UI: true
}));

import { API_CHAT } from '#lib/constants/index.ts';
import { AttachmentType, MessageRole, MessageType } from '#lib/enums/index.ts';
import { ChatService } from '#lib/services/chat.service.ts';
import { settingsStore } from '#lib/stores/settings/index.svelte.ts';
import type { DatabaseMessage } from '#lib/types/index.ts';
import { shouldCompactPrompt } from '#lib/utils/compaction.ts';

afterEach(() => {
	vi.unstubAllGlobals();
	vi.restoreAllMocks();
});

test('counts and generation send the same authenticated Zero request with tools and attachments', async () => {
	const fetch = vi
		.fn<typeof globalThis.fetch>()
		.mockResolvedValueOnce(
			Response.json({ context_length: 100, prompt_tokens: 60, remaining_tokens: 40 })
		)
		.mockResolvedValueOnce(
			new Response(
				'data: {"choices":[{"delta":{"content":"yes"},"finish_reason":"stop"}]}\n\ndata: [DONE]\n\n'
			)
		);

	vi.stubGlobal('fetch', fetch);
	vi.spyOn(settingsStore, 'config', 'get').mockReturnValue({ apiKey: 'secret' });
	const messages: DatabaseMessage[] = [
		{
			children: [],
			content: 'Inspect',
			convId: 'conv',
			extra: [{ content: 'contents', name: 'hi.txt', type: AttachmentType.TEXT }],
			id: 'one',
			parent: null,
			role: MessageRole.USER,
			timestamp: 0,
			type: MessageType.TEXT
		}
	];
	const options = {
		enableThinking: true,
		min_p: 0.1,
		stream: true,
		thinkingBudgetTokens: 0,
		tools: [
			{
				function: { name: 'today', parameters: { properties: {}, type: 'object' } },
				type: 'function' as const
			}
		],
		top_k: 25
	};

	expect(await ChatService.countPromptTokens(messages, options)).toBe(60);
	await ChatService.sendMessage(messages, options);
	const [[countUrl, count], [chatUrl, chat]] = fetch.mock.calls;

	expect(countUrl).toBe(API_CHAT.COMPLETIONS + '/count_tokens');
	expect(chatUrl).toBe(API_CHAT.COMPLETIONS);
	expect(count?.headers).toEqual(chat?.headers);
	expect(new Headers(count?.headers).get('authorization')).toBe('Bearer secret');
	expect(count?.method).toBe('POST');
	expect(count?.body).toBe(chat?.body);
	expect(count?.body).toContain('contents');
	expect(JSON.parse(String(count?.body))).toMatchObject({
		enable_thinking: true,
		min_p: 0.1,
		reasoning_budget: 0,
		tools: [{ function: { parameters: { additionalProperties: false } } }],
		top_k: 25
	});
});

test('an absent, malformed or unreachable count endpoint yields no exact count', async () => {
	const fetch = vi
		.fn()
		.mockResolvedValueOnce(new Response(null, { status: 404 }))
		.mockResolvedValueOnce(Response.json({ prompt_tokens: -1 }))
		.mockResolvedValueOnce(Response.json({ prompt_tokens: '450' }))
		.mockRejectedValueOnce(new Error('offline'));

	vi.stubGlobal('fetch', fetch);
	for (let i = 0; i < 4; i++) expect(await ChatService.countPromptTokens([])).toBeNull();
});

test('exact counts overrule estimates both ways near the threshold and fall back when unavailable', async () => {
	const count = vi
		.fn()
		.mockResolvedValueOnce(100)
		.mockResolvedValueOnce(99)
		.mockResolvedValueOnce(null)
		.mockRejectedValueOnce(new Error('lookup failed'));

	expect(await shouldCompactPrompt(20, 100, count)).toBe(false);
	expect(await shouldCompactPrompt(120, null, count)).toBe(false);
	expect(count).not.toHaveBeenCalled();
	expect(await shouldCompactPrompt(94, 100, count)).toBe(true);
	expect(await shouldCompactPrompt(120, 100, count)).toBe(false);
	expect(await shouldCompactPrompt(110, 100, count)).toBe(true);
	expect(await shouldCompactPrompt(95, 100, count)).toBe(false);
	expect(await shouldCompactPrompt(100, 100)).toBe(true);
});
