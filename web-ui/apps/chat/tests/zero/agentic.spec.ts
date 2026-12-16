import { expect, test, type Page } from '@playwright/test';

const input = (page: Page) => page.getByRole('textbox', { name: 'Type a message...' });
const endpoint = 'http://127.0.0.1:18549';
const call = (name: string, args = '') =>
	'<tool_call>\n<function=' + name + '>\n' + args + '</function>\n</tool_call>';
const nextRequest = (page: Page) =>
	page.waitForRequest((request) => request.url().endsWith('/v1/chat/completions'));
async function send(page: Page, text: string) {
	await input(page).fill(text);
	const request = nextRequest(page);
	await input(page).press('Enter');
	return (await request).postDataJSON();
}
async function decide(page: Page, name = 'Allow once') {
	const button = page.getByRole('button', { name, exact: true });
	await expect(button).toBeVisible();
	const request = nextRequest(page);
	await button.click();
	return (await request).postDataJSON().messages;
}

async function setup(page: Page, servers: string[], disabled: string[] = []) {
	const calls: { path: string; name: string; arguments: unknown }[] = [];
	await page.addInitScript(
		({ servers, disabled, endpoint }) => {
			if (localStorage.getItem('LlamaUi.config')) return;
			localStorage.setItem('LlamaUi.disabledToolKeys', JSON.stringify(disabled));
			localStorage.setItem(
				'LlamaUi.config',
				JSON.stringify({
					apiKey: 'zero-test',
					enableMcp: true,
					mcpServers: JSON.stringify(
						servers.map((id) => ({
							enabled: true,
							id,
							name: id,
							url: endpoint + '/' + id
						}))
					)
				})
			);
		},
		{ servers, disabled, endpoint }
	);
	await page.route(endpoint + '/**', async (route) => {
		const request = route.request();
		if (request.method() !== 'POST') return route.fulfill({ status: 405 });
		const { id, method, params } = request.postDataJSON();
		const path = new URL(request.url()).pathname.slice(1);
		if (id == null) return route.fulfill({ status: 202 });
		let result: unknown = {};
		if (method === 'initialize')
			result = {
				protocolVersion: params.protocolVersion,
				serverInfo: { name: path, version: '1' },
				capabilities: { tools: {} }
			};
		if (method === 'tools/list')
			result = {
				tools: [
					{
						name: 'read_total',
						description: path,
						inputSchema: { type: 'object', properties: {} }
					},
					{
						name: 'adjust',
						description: path,
						inputSchema: {
							type: 'object',
							properties: { total: { type: 'integer' } },
							required: ['total']
						}
					}
				]
			};
		if (method === 'tools/call') {
			calls.push({ path, name: params.name, arguments: params.arguments });
			// Zero's echo model repeats the tool output as its next assistant turn.
			const text =
				params.name === 'read_total'
					? call('adjust', '<parameter=total>\n40\n</parameter>\n')
					: 'Adjusted total is ' + (params.arguments.total + 2);
			result = { content: [{ type: 'text', text }] };
		}
		await route.fulfill({ json: { jsonrpc: '2.0', id, result } });
	});
	await page.goto('http://127.0.0.1:18548/');
	return calls;
}

test('two dependent calls need separate approvals and survive a reload with MCP off', async ({
	page
}) => {
	const calls = await setup(page, ['Ledger']);
	await send(page, call('read_total'));
	const first = await decide(page);
	expect(first.at(-1).content).toContain('<function=adjust>');
	await expect(page.getByRole('button', { name: 'Allow once' })).toBeVisible();
	expect(calls).toEqual([{ path: 'Ledger', name: 'read_total', arguments: {} }]);
	const second = await decide(page);
	expect(calls[1]).toEqual({ path: 'Ledger', name: 'adjust', arguments: { total: 40 } });
	expect(second.at(-1).content).toBe('Adjusted total is 42');
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
	await page.keyboard.press('Control+,');
	await page.getByRole('switch', { name: 'Enable MCP' }).click();
	await page.getByRole('button', { name: 'Close', exact: true }).click();
	await page.reload();
	await expect(page.getByText('Adjusted total is 42', { exact: true }).last()).toBeVisible();
	const follow = await send(page, 'Check the previous total.');
	expect(follow.tools).toBeUndefined();
	const history = follow.messages.filter((m: { role: string }) => m.role === 'tool');
	expect(history.map((m: { tool_call_id: string }) => m.tool_call_id)).toEqual([
		first.at(-1).tool_call_id,
		second.at(-1).tool_call_id
	]);
	expect(calls).toHaveLength(2);
});

test('same-name MCP tools use the server whose definition was offered', async ({ page }) => {
	const calls = await setup(page, ['East', 'West']);
	const request = await send(page, call('read_total'));
	const offered = request.tools.filter(
		(t: { function: { name: string } }) => t.function.name === 'read_total'
	);
	expect(offered).toHaveLength(1);
	expect(offered[0].function.description).toBe('East');
	await expect(page.getByText(/Allow use of read_total.*from East/)).toBeVisible();
	await decide(page);
	expect(calls[0].path).toBe(offered[0].function.description);
	const denied = await decide(page, 'Deny');
	expect(denied.at(-1).content).toContain('denied');
	expect(calls).toHaveLength(1);
});

test('a disabled MCP group cannot supply the schema or execute a shared tool', async ({ page }) => {
	const calls = await setup(page, ['East', 'West'], ['mcp:East']);
	const request = await send(page, call('read_total'));
	expect(
		request.tools.map((t: { function: { description: string } }) => t.function.description)
	).toEqual(['West', 'West']);
	await expect(page.getByText(/Allow use of read_total.*from West/)).toBeVisible();
	await decide(page);
	expect(calls[0].path).toBe('West');
	await decide(page, 'Deny');
	expect(calls).toHaveLength(1);
});

test('the default server policy blocks external MCP and leaves plain chat usable', async ({
	page
}) => {
	const blocked = page.waitForEvent(
		'console',
		(m) => m.text().includes('connect-src') && m.text().includes(endpoint)
	);
	await page.addInitScript((url) => {
		localStorage.setItem(
			'LlamaUi.config',
			JSON.stringify({
				enableMcp: true,
				mcpServers: JSON.stringify([{ enabled: true, id: 'foreign', url }])
			})
		);
	}, endpoint + '/foreign');
	await page.goto('/');
	await blocked;
	const request = await send(page, 'plain chat');
	expect(request.tools).toBeUndefined();
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
});

test('two calls in one reply preserve their ids when the second is denied', async ({ page }) => {
	const calls = await setup(page, ['Ledger']);
	const adjust = (total: number) =>
		call('adjust', '<parameter=total>\n' + total + '\n</parameter>\n');
	await send(page, adjust(5) + '\n' + adjust(7));
	await page.getByRole('button', { name: 'Allow once', exact: true }).click();
	await expect.poll(() => calls.length).toBe(1);
	const messages = await decide(page, 'Deny');
	const [assistant, first, second] = messages.slice(-3);
	expect(assistant.tool_calls).toHaveLength(2);
	expect(assistant.tool_calls[0].id).not.toBe(assistant.tool_calls[1].id);
	expect(first).toMatchObject({
		role: 'tool',
		tool_call_id: assistant.tool_calls[0].id,
		content: 'Adjusted total is 7'
	});
	expect(second).toMatchObject({ role: 'tool', tool_call_id: assistant.tool_calls[1].id });
	expect(second.content).toContain('denied');
	expect(calls).toEqual([{ path: 'Ledger', name: 'adjust', arguments: { total: 5 } }]);
});

test('stopping at approval cancels the tool and the next request still works', async ({ page }) => {
	const calls = await setup(page, ['Ledger']);
	await send(page, call('read_total'));
	const allow = page.getByRole('button', { name: 'Allow once', exact: true });
	await expect(allow).toBeVisible();
	await page.getByRole('button', { name: 'Stop', exact: true }).click();
	await expect(allow).toBeHidden();
	const follow = await send(page, 'Continue without calling a tool.');
	await expect(page.getByText('Continue without calling a tool.', { exact: true })).toHaveCount(2);
	expect(
		follow.messages.filter((m: { tool_calls?: unknown[] }) => m.tool_calls?.length)
	).toHaveLength(0);
	expect(calls).toEqual([]);
});
