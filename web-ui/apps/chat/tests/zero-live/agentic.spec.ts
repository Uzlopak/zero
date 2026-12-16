import { expect, test } from '@playwright/test';
import { startMcpFixture } from '../helpers/zero-mcp';

const tools = [
	{
		name: 'lookup_book',
		description: 'Look up a book ID by its catalog code.',
		inputSchema: {
			type: 'object',
			properties: { code: { type: 'string' } },
			required: ['code'],
			additionalProperties: false
		}
	},
	{
		name: 'get_book_title',
		description: 'Get the exact title of a book by numeric ID.',
		inputSchema: {
			type: 'object',
			properties: { id: { type: 'integer' } },
			required: ['id'],
			additionalProperties: false
		}
	}
];

test('Qwen4 uses a lookup result in a separately approved MCP call', async ({
	page,
	baseURL
}, testInfo) => {
	const expected = [
		{ name: 'lookup_book', arguments: { code: 'BX-17' }, result: '{"id":4827}' },
		{ name: 'get_book_title', arguments: { id: 4827 }, result: 'The Cartographer of Glass' }
	];
	const fixture = await startMcpFixture(baseURL!, 18552, tools, (name, args) => {
		const match = expected.find(
			(step) =>
				step.name === name &&
				Object.entries(step.arguments).every(([key, value]) => args[key] === value)
		);
		return match?.result ?? 'Unknown book';
	});
	try {
		const errors: string[] = [];
		page.on('pageerror', (error) => errors.push(error.message));
		await page.addInitScript((url) => {
			localStorage.setItem(
				'LlamaUi.config',
				JSON.stringify({
					enableMcp: true,
					mcpServers: JSON.stringify([{ enabled: true, id: 'library', name: 'Library', url }])
				})
			);
		}, fixture.url);
		await page.goto('/');
		const input = page.getByRole('textbox', { name: 'Type a message...' });
		await input.fill(
			'Use lookup_book for catalog code BX-17. Use the returned ID with get_book_title. Reply with only the exact title.'
		);
		await input.press('Enter');
		const ids = new Set<string>();
		for (const [index, step] of expected.entries()) {
			const allow = page.getByRole('button', { name: 'Allow once', exact: true });
			await expect(allow).toBeVisible();
			await expect(page.getByText('Allow use of ' + step.name + ' from Library?')).toBeVisible();
			await expect(
				page
					.locator('pre')
					.filter({ hasText: String(Object.values(step.arguments)[0]) })
					.last()
			).toBeVisible();
			expect(fixture.calls).toHaveLength(index);
			await page.screenshot({ path: testInfo.outputPath(step.name + '.png') });

			const next = page.waitForRequest('**/v1/chat/completions');
			await allow.click();
			const request = await next;
			const messages = request.postDataJSON().messages;
			const assistant = messages.at(-2);
			expect(assistant.tool_calls).toHaveLength(1);
			const toolCall = assistant.tool_calls[0];
			expect(toolCall.id).toBeTruthy();
			expect(ids.has(toolCall.id)).toBe(false);
			ids.add(toolCall.id);
			expect(toolCall.function.name).toBe(step.name);
			expect(JSON.parse(toolCall.function.arguments)).toEqual(step.arguments);
			expect(fixture.calls[index]).toEqual({ name: step.name, arguments: step.arguments });
			expect(messages.at(-1)).toMatchObject({
				role: 'tool',
				tool_call_id: toolCall.id,
				content: step.result
			});
			const response = await request.response();
			expect(response?.ok()).toBe(true);
			await response!.finished();
		}
		const final = page.getByRole('group', { name: 'Assistant message with actions' }).last();
		await expect(final.getByRole('button', { name: 'Regenerate' })).toBeVisible();
		await expect(final.getByText(expected[1].result, { exact: true })).toBeVisible();
		expect(fixture.calls).toHaveLength(2);
		expect(errors).toEqual([]);
		await page.screenshot({ path: testInfo.outputPath('answer.png') });
	} finally {
		fixture.close();
	}
});
