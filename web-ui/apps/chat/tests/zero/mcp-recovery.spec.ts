// Adapted from llama.cpp test_mcp_servers.py for Zero's browser-owned MCP client.
import { startMcpFixture } from '../helpers/zero-mcp';
import { expect, test } from '@playwright/test';

const origin = 'http://127.0.0.1:18548';
const tool = {
	description: 'Look up a record',
	inputSchema: { properties: {}, type: 'object' },
	name: 'lookup'
};
const call = '<tool_call>\n<function=lookup>\n</function>\n</tool_call>';

for (const scenario of ['error', 'timeout', 'stop']) {
	test(
		'MCP ' + scenario + ' during execution allows a separately approved retry',
		async ({ page }) => {
			const late = Promise.withResolvers<string>();

			let attempts = 0;

			const fixture = await startMcpFixture(origin, 18549, [tool], () => {
				if (++attempts > 1) return 'Record found';

				return scenario === 'error' ? { error: 'Lookup unavailable' } : late.promise;
			});

			try {
				await page.addInitScript(
					({ seconds, url }) => {
						localStorage.setItem(
							'LlamaUi.config',
							JSON.stringify({
								apiKey: 'zero-test',
								enableMcp: true,
								mcpRequestTimeoutSeconds: seconds,
								mcpServers: JSON.stringify([{ enabled: true, id: 'library', name: 'Library', url }])
							})
						);
					},
					{ seconds: scenario === 'timeout' ? 1 : 60, url: fixture.url }
				);
				const requests: {
					role: string;
					content: string;
					tool_call_id?: string;
					tool_calls?: { id: string }[];
				}[][] = [];

				page.on('request', (req) => {
					if (req.url().endsWith('/v1/chat/completions'))
						requests.push(req.postDataJSON().messages);
				});
				await page.goto(origin);
				const input = page.getByRole('textbox', { name: 'Type a message...' });
				const allow = page.getByRole('button', { exact: true, name: 'Allow once' });
				const ask = async () => {
					await input.fill(call);
					await input.press('Enter');
					await expect(allow).toBeVisible();
				};

				await ask();
				expect(fixture.calls).toHaveLength(0);
				await allow.click();
				await expect.poll(() => fixture.calls.length).toBe(1);

				if (scenario === 'stop') {
					await page.getByRole('button', { exact: true, name: 'Stop' }).click();
				} else {
					await expect.poll(() => requests.length).toBe(2);
					const [assistant, result] = requests[1].slice(-2);

					expect(result).toMatchObject({ role: 'tool', tool_call_id: assistant.tool_calls![0].id });
					expect(result.content).toMatch(
						scenario === 'error' ? /Lookup unavailable/ : /timed out|timeout/i
					);
					await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
				}

				if (scenario !== 'error') await expect.poll(() => fixture.cancelled).toEqual([0]);

				late.resolve('Late reply');
				await ask();
				expect(fixture.calls).toHaveLength(1);
				await allow.click();
				await expect(page.getByText('Record found', { exact: true }).last()).toBeVisible();
				expect(fixture.calls).toHaveLength(2);
				expect(requests).toHaveLength(scenario === 'stop' ? 3 : 4);
				const [assistant, result] = requests.at(-1)!.slice(-2);

				expect(result).toMatchObject({
					content: 'Record found',
					role: 'tool',
					tool_call_id: assistant.tool_calls![0].id
				});

				if (scenario !== 'stop')
					expect(result.tool_call_id).not.toBe(requests[1].at(-1)!.tool_call_id);

				expect(JSON.stringify(requests)).not.toContain('Late reply');
			} finally {
				late.resolve('Late reply');
				fixture.close();
			}
		}
	);
}
