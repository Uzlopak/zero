import { expect, test } from '@playwright/test';
import { startMcpFixture } from '../helpers/zero-mcp';

function tool(name: string, description: string, field: string, type = 'string') {
	return {
		name,
		description,
		inputSchema: {
			type: 'object',
			properties: { [field]: { type } },
			required: [field],
			additionalProperties: false
		}
	};
}

test('Qwen4 recovers from a stale ID and resumes after a hold without placing it twice', async ({
	page,
	baseURL
}, info) => {
	const tools = [
		tool('lookup_book', 'Look up the numeric ID of a catalog entry.', 'code'),
		tool(
			'place_hold',
			'Place one hold using a numeric book ID. Returns a receipt.',
			'id',
			'integer'
		),
		tool('check_hold', 'Read the final status of a hold using its receipt.', 'receipt')
	];
	const steps = [
		{ name: 'lookup_book', arguments: { code: 'BX-17' } },
		{ name: 'place_hold', arguments: { id: 4827 } },
		{ name: 'place_hold', arguments: { id: 9172 } },
		{ name: 'check_hold', arguments: { receipt: 'R-606' } }
	];
	let holds = 0;
	const fixture = await startMcpFixture(baseURL!, 18552, tools, (name, args) => {
		if (name === 'lookup_book' && args.code === 'BX-17') return '{"id":4827}';
		if (name === 'place_hold' && args.id === 4827)
			return { error: 'Retired book ID. No hold placed. Use replacement ID 9172.' };
		if (name === 'place_hold' && args.id === 9172) {
			holds++;
			return '{"receipt":"R-606"}';
		}
		if (name === 'check_hold' && args.receipt === 'R-606' && holds === 1) return 'READY-389';
		return { error: 'Unexpected operation' };
	});
	try {
		await page.addInitScript((url) => {
			if (!localStorage.getItem('LlamaUi.config'))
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
			'Look up catalog code BX-17 with lookup_book. Place exactly one hold with place_hold. If the ID is retired, use its replacement. Once you have a receipt, call check_hold with it. Reply only with the final status code.'
		);
		await input.press('Enter');
		const allow = page.getByRole('button', { name: 'Allow once', exact: true });
		for (const [index, step] of steps.entries()) {
			const question = page.getByText('Allow use of ' + step.name + ' from Library?');
			await expect(question).toBeVisible();
			if (index === 3) {
				await page.reload();
				await expect(page.getByRole('button', { name: 'Resume agent' })).toBeVisible();
				await page.screenshot({ path: info.outputPath('paused.png') });
				const next = page.waitForRequest('**/v1/chat/completions');
				await page.getByRole('button', { name: 'Resume agent' }).click();
				const history = (await next).postDataJSON().messages;
				expect(history.at(-1)).toMatchObject({ role: 'tool', content: '{"receipt":"R-606"}' });
				expect(history.filter((m: { role: string }) => m.role === 'tool')).toHaveLength(3);
				await expect(question).toBeVisible();
			}
			await expect(
				page
					.locator('pre')
					.filter({ hasText: String(Object.values(step.arguments)[0]) })
					.last()
			).toBeVisible();
			expect(fixture.calls).toEqual(steps.slice(0, index));
			const next = page.waitForRequest('**/v1/chat/completions');
			await allow.click();
			const response = await (await next).response();
			expect(response?.ok()).toBe(true);
			expect(fixture.calls).toEqual(steps.slice(0, index + 1));
			await response!.finished();
		}
		const final = page.getByRole('group', { name: 'Assistant message with actions' }).last();
		await expect(final.getByText('READY-389', { exact: true })).toBeVisible();
		expect(holds).toBe(1);
		await page.screenshot({ path: info.outputPath('completed.png') });
	} finally {
		fixture.close();
	}
});
