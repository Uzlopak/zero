import { expect, test, type Page } from '@playwright/test';
import { createServer } from 'node:http';
import { once } from 'node:events';

const input = (page: Page) => page.getByRole('textbox', { name: 'Type a message...' });
async function ask(page: Page, content: string) {
	await input(page).fill(content);
	const outgoing = page.waitForRequest((r) => r.url().endsWith('/v1/chat/completions'));
	await input(page).press('Enter');
	return (await outgoing).postDataJSON();
}
function call(name: string, params = '') {
	return '<tool_call>\n<function=' + name + '>\n' + params + '</function>\n</tool_call>';
}
async function respond(page: Page, decision = 'Allow once') {
	const next = page.waitForRequest((r) => r.url().endsWith('/v1/chat/completions'));
	await page.getByRole('button', { name: decision, exact: true }).click();
	const req = await next;
	const messages = req.postDataJSON().messages;
	const tool = messages.at(-1);
	expect(tool.role).toBe('tool');
	expect(tool.tool_call_id).toBeTruthy();
	expect(messages.at(-2).tool_calls[0].id).toBe(tool.tool_call_id);
	expect((await req.response())?.ok()).toBe(true);
	return tool.content;
}

test('browser tools are opt-in, ask before executing, and return the result to Zero', async ({
	page
}) => {
	await page.goto('/');
	await expect(input(page)).toBeVisible();
	await page.keyboard.press('Control+,');
	await page.getByRole('switch', { name: 'Enable browser tools' }).click();
	await page.getByRole('button', { name: 'Close', exact: true }).click();
	const request = await ask(page, call('get_datetime'));
	expect(request.tools.map((t: { function: { name: string } }) => t.function.name)).toEqual(
		expect.arrayContaining(['get_datetime', 'get_info', 'run_javascript', 'search_chats'])
	);
	expect(await respond(page)).toMatch(/\d{4}-\d{2}-\d{2}/);
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
});

test('JavaScript runs in the isolated worker', async ({ page }) => {
	await page.addInitScript(() =>
		localStorage.setItem('LlamaUi.config', JSON.stringify({ enableBrowserTools: true }))
	);
	await page.goto('/');
	await ask(
		page,
		call(
			'run_javascript',
			'<parameter=code>\nreturn 6 * 7 + " " + typeof document + " " + typeof localStorage + " " + await fetch("http://127.0.0.1:18547/health").then(()=>"reachable",()=>"blocked")\n</parameter>\n'
		)
	);
	await expect(page.locator('pre').filter({ hasText: 'return 6 * 7' }).last()).toBeVisible();
	expect(await respond(page)).toContain('42 undefined undefined blocked');
});

test('deny sends a refusal to the model without starting a sandbox', async ({ page }) => {
	await page.addInitScript(() =>
		localStorage.setItem('LlamaUi.config', JSON.stringify({ enableBrowserTools: true }))
	);
	const frames: string[] = [];
	page.on('request', (req) => {
		if (req.url().endsWith('/zero-sandbox.html')) frames.push(req.url());
	});
	await page.goto('/');
	await ask(page, call('run_javascript', '<parameter=code>\nreturn 42\n</parameter>\n'));
	await expect(page.getByRole('button', { name: 'Deny', exact: true })).toBeVisible();
	await expect(page.getByRole('button', { name: 'More allow options' })).toHaveCount(0);
	expect(await respond(page, 'Deny')).toContain('denied');
	expect(frames).toEqual([]);
});

test('MCP discovery and permission-gated execution over an allowed origin keep the Zero key private', async ({
	page,
	baseURL
}) => {
	const auth: string[] = [];
	const calls: string[] = [];
	const server = createServer(async (req, res) => {
		res.setHeader('Access-Control-Allow-Origin', 'http://127.0.0.1:18548');
		res.setHeader('Access-Control-Allow-Methods', 'GET,POST,DELETE,OPTIONS');
		res.setHeader(
			'Access-Control-Allow-Headers',
			req.headers['access-control-request-headers'] || '*'
		);
		if (req.method !== 'POST') {
			res.writeHead(req.method === 'OPTIONS' ? 204 : 405).end();
			return;
		}
		auth.push(req.headers.authorization || '');
		let body = '';
		for await (const chunk of req) body += chunk;
		const { id, method, params } = JSON.parse(body);
		if (id == null) {
			res.writeHead(202).end();
			return;
		}
		let result: unknown = {};
		if (method === 'initialize')
			result = {
				protocolVersion: params.protocolVersion,
				serverInfo: { name: 'example', version: '1' },
				capabilities: { tools: {} }
			};
		if (method === 'tools/list')
			result = {
				tools: [
					{
						name: 'sample_lookup',
						description: 'Get the sample',
						inputSchema: { type: 'object', properties: {} }
					}
				]
			};
		if (method === 'tools/call') {
			calls.push(params.name);
			result = { content: [{ type: 'text', text: 'Sample ready' }] };
		}
		res
			.writeHead(200, { 'Content-Type': 'application/json' })
			.end(JSON.stringify({ jsonrpc: '2.0', id, result }));
	});
	server.listen(18549, '127.0.0.1');
	await once(server, 'listening');
	try {
		const url = new URL('/', baseURL);
		url.port = '18548';
		await page.addInitScript(() =>
			localStorage.setItem('LlamaUi.config', JSON.stringify({ apiKey: 'zero-test' }))
		);
		await page.goto(url.href);
		await expect(input(page)).toBeVisible();
		await page.keyboard.press('Control+,');
		await page.getByRole('switch', { name: 'Enable MCP' }).click();
		await page.getByRole('button', { name: 'Close', exact: true }).click();
		await page.getByRole('button', { name: 'Expand navigation' }).first().click();
		await page.getByRole('button', { name: 'MCP', exact: true }).click();
		await page.getByRole('button', { name: 'Add New Server' }).click();
		await page.getByLabel('Server URL').fill('http://127.0.0.1:18549/mcp');
		await page.getByRole('switch', { name: 'Authorization' }).click();
		await page.getByPlaceholder('Paste token here').fill('fixture');
		await page.getByRole('button', { name: 'Save', exact: true }).click();
		await expect(page.getByRole('dialog', { name: 'Add New MCP Server' })).toBeHidden();
		await page.getByRole('button', { name: 'Close', exact: true }).click();
		const request = await ask(page, call('sample_lookup'));
		expect(request.tools.map((t: { function: { name: string } }) => t.function.name)).toEqual([
			'sample_lookup'
		]);
		await expect(page.getByRole('button', { name: 'Deny', exact: true })).toBeVisible();
		expect(calls).toEqual([]);
		expect(await respond(page)).toContain('Sample ready');
		expect(calls).toEqual(['sample_lookup']);
		expect(auth.length).toBeGreaterThan(1);
		expect(auth.every((v) => v === 'Bearer fixture')).toBe(true);
	} finally {
		server.close();
		server.closeAllConnections();
	}
});
