import { expect, test, type Page } from '@playwright/test';

const call = (id: number) =>
	'<tool_call>\n<function=review>\n<parameter=id>\n' +
	id +
	'\n</parameter>\n</function>\n</tool_call>';
const next = (page: Page) => page.waitForRequest('**/v1/chat/completions');
const button = (page: Page, name: string) => page.getByRole('button', { name, exact: true });
async function send(page: Page, text: string) {
	const input = page.getByRole('textbox', { name: 'Type a message...' });
	await input.fill(text);
	await input.press('Enter');
}
async function approve(page: Page) {
	await button(page, 'Allow once').click();
}
async function resume(page: Page) {
	const request = next(page);
	await button(page, 'Resume agent').click();
	return (await request).postDataJSON().messages;
}

async function setup(
	page: Page,
	mode: 'repeat' | 'batch' | 'disconnect' | 'timeout' | 'error' | 'pending'
) {
	const calls: number[] = [];
	const url = 'http://127.0.0.1:18549/review';
	await page.addInitScript((url) => {
		if (localStorage.getItem('LlamaUi.config')) return;
		localStorage.setItem(
			'LlamaUi.config',
			JSON.stringify({
				apiKey: 'zero-test',
				enableMcp: true,
				mcpRequestTimeoutSeconds: 1,
				mcpServers: JSON.stringify([{ enabled: true, id: 'review', name: 'Review', url }])
			})
		);
	}, url);
	await page.route(url, async (route) => {
		const req = route.request();
		if (req.method() !== 'POST') return route.fulfill({ status: 405 });
		const { id, method, params } = req.postDataJSON();
		if (id == null) return route.fulfill({ status: 202 });
		let result: unknown = {};
		if (method === 'initialize')
			result = {
				protocolVersion: params.protocolVersion,
				serverInfo: { name: 'Review', version: '1' },
				capabilities: { tools: {} }
			};
		if (method === 'tools/list')
			result = {
				tools: [
					{
						name: 'review',
						description: 'Review an item',
						inputSchema: {
							type: 'object',
							properties: { id: { type: 'integer' } },
							required: ['id']
						}
					}
				]
			};
		if (method === 'tools/call') {
			calls.push(params.arguments.id);
			if (calls.length === 1 && mode === 'disconnect') return route.abort('connectionclosed');
			if (calls.length === 1 && (mode === 'timeout' || mode === 'pending')) return;
			const fail = mode === 'error' && calls.length === 1;
			const text = fail
				? 'No such item'
				: mode === 'repeat'
					? call(7)
					: 'Recorded ' + params.arguments.id;
			result = { content: [{ type: 'text', text }], isError: fail };
		}
		await route.fulfill({ json: { jsonrpc: '2.0', id, result } });
	});
	await page.goto('http://127.0.0.1:18548/');
	return calls;
}

test('repeating the same successful action never executes it twice', async ({ page }) => {
	const calls = await setup(page, 'repeat');
	await send(page, call(7));
	await approve(page);
	await expect(page.getByText(/Repeated tool call blocked/).last()).toBeVisible();
	await expect(button(page, 'Allow once')).toHaveCount(0);
	expect(calls).toEqual([7]);
});

test('reload between batch approvals keeps only completed calls and resumes from their results', async ({
	page
}) => {
	const calls = await setup(page, 'batch');
	await send(page, call(7) + '\n' + call(8));
	await approve(page);
	await expect.poll(() => calls).toEqual([7]);
	await expect(page.locator('pre').filter({ hasText: '8' }).last()).toBeVisible();
	await page.reload();
	const history = await resume(page);
	expect(history.at(-2).tool_calls).toHaveLength(1);
	expect(history.at(-1)).toMatchObject({
		role: 'tool',
		content: 'Recorded 7',
		tool_call_id: history.at(-2).tool_calls[0].id
	});
	await expect(button(page, 'Resume agent')).toHaveCount(0);
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
	expect(calls).toEqual([7]);
});

test('reload while a tool is in flight preserves the uncertain outcome without replaying it', async ({
	page
}) => {
	const calls = await setup(page, 'pending');
	await send(page, call(7));
	await approve(page);
	await expect.poll(() => calls.length).toBe(1);
	await page.reload();
	await expect(page.getByText(/outcome unknown/i).last()).toBeVisible();
	const history = await resume(page);
	expect(history.at(-1).content).toMatch(/outcome unknown/i);
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
	expect(calls).toEqual([7]);
});

for (const mode of ['disconnect', 'timeout', 'error'] as const) {
	test('recovers after MCP ' + mode + ' without replaying the call', async ({ page }) => {
		const calls = await setup(page, mode);
		await send(page, call(7));
		await expect(button(page, 'Allow once')).toBeVisible();
		const result = next(page);
		await approve(page);
		const history = (await result).postDataJSON().messages;
		expect(history.at(-1).content).toMatch(mode === 'error' ? /No such item/ : /outcome unknown/i);
		await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
		expect(calls).toEqual([7]);
		await send(page, call(8));
		await approve(page);
		await expect(page.getByText('Recorded 8', { exact: true }).last()).toBeVisible();
		expect(calls).toEqual([7, 8]);
	});
}

test('persistent repeats pause the run after one corrective response', async ({ page }) => {
	const calls = await setup(page, 'batch');
	await send(page, [call(7), call(7), call(7)].join('\n'));
	await approve(page);
	await expect(button(page, 'Resume agent')).toBeVisible();
	await expect(page.getByText('Repeated tool call blocked. The agent paused.')).toBeVisible();
	await expect(page.getByText('3 tool requests', { exact: true })).toBeVisible();
	expect(calls).toEqual([7]);
	const history = await resume(page);
	expect(history.filter((row: { role: string }) => row.role === 'tool')).toHaveLength(3);
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
	expect(calls).toEqual([7]);
});

test('a stopped partial answer resumes after the last result, including after reload', async ({
	page
}) => {
	const calls = await setup(page, 'batch');
	await send(page, call(7));
	await expect(button(page, 'Allow once')).toBeVisible();
	await page.route(
		'**/v1/chat/completions',
		async (route) => {
			await route.fulfill({
				contentType: 'text/event-stream',
				body:
					'data: {"choices":[{"index":0,"delta":{"content":"An interrupted answer"},"finish_reason":null}]}\n\n' +
					'data: {"error":{"message":"stream interrupted","type":"server_error"}}\n\n'
			});
		},
		{ times: 1 }
	);
	await approve(page);
	await expect(page.getByText('An interrupted answer', { exact: true }).last()).toBeVisible();
	await expect(button(page, 'Resume agent')).toHaveCount(1);
	await page.reload();
	const history = await resume(page);
	expect(history.at(-1)).toMatchObject({ role: 'tool', content: 'Recorded 7' });
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
	expect(calls).toEqual([7]);
});

test('a stream that ends with an unconfirmed tool call offers no execution', async ({ page }) => {
	const calls = await setup(page, 'batch');
	await page.route(
		'**/v1/chat/completions',
		(route) =>
			route.fulfill({
				contentType: 'text/event-stream',
				body:
					'data: ' +
					JSON.stringify({
						choices: [
							{
								index: 0,
								delta: {
									tool_calls: [
										{
											index: 0,
											id: 'unfinished',
											type: 'function',
											function: { name: 'review', arguments: '{"id":7}' }
										}
									]
								},
								finish_reason: null
							}
						]
					}) +
					'\n\n'
			}),
		{ times: 1 }
	);
	await send(page, 'read one item');
	await expect(page.getByText(/stream ended before/i).last()).toBeVisible();
	await expect(button(page, 'Allow once')).toHaveCount(0);
	expect(calls).toEqual([]);
});
