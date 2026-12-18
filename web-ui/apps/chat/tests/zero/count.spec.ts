import { expect, type Page, test } from '@playwright/test';

const chat = '**/v1/chat/completions';
const count = chat + '/count_tokens';

async function send(page: Page, content: string) {
	const input = page.getByRole('textbox', { name: 'Type a message...' });

	await input.fill(content);
	const response = page.waitForResponse(chat);

	await input.press('Enter');

	return await response;
}

test.beforeEach(async ({ page }) => {
	await page.addInitScript(() =>
		localStorage.setItem(
			'LlamaUi.config',
			JSON.stringify({
				agenticAutoCompact: true,
				agenticAutoCompactBudgetPercent: 1,
				compactionPreservedSteps: 1,
				enableBrowserTools: true
			})
		)
	);
	await page.goto('/');
});

test('near the budget a follow-up counts the same request as the ensuing generation', async ({
	page
}) => {
	// Fake mode consumes a token per byte. At 1% of 16,384, the threshold is 163.
	const first = await send(page, 'a'.repeat(75));

	await first.finished();
	await expect(page.getByRole('button', { name: 'Regenerate' }).last()).toBeVisible();
	const result = page.waitForResponse(count);
	const second = await send(page, 'go');
	const counted = await result;

	expect(counted.ok()).toBe(true);
	expect(counted.request().postDataJSON().tools.length).toBeGreaterThan(0);
	expect(counted.request().postData()).toBe(second.request().postData());
	const usage = (await second.text())
		.split('\n')
		.filter((s) => s.startsWith('data: {'))
		.map((s) => JSON.parse(s.slice(6)))
		.find((event) => event.usage)?.usage;

	expect((await counted.json()).prompt_tokens).toBe(usage.prompt_tokens);
});

test('between steps the counter sees the approved tool result and frozen tool definitions', async ({
	page
}) => {
	// Localized clock text varies by timezone. Force a count below the threshold so the next
	// request must contain the untouched tool result instead of a compaction summary.
	await page.route(count, (route) =>
		route.fulfill({
			json: {
				context_length: 16384,
				prompt_tokens: 120,
				remaining_tokens: 16264
			}
		})
	);
	const prompt = '<tool_call>\n<function=get_datetime>\n</function>\n</tool_call>';

	await send(page, 'What time now?\n' + prompt);
	const counted = page.waitForRequest(count);
	const generated = page.waitForRequest(chat);

	await page.getByRole('button', { exact: true, name: 'Allow once' }).click();
	const request = await counted;

	expect(request.postDataJSON().messages.at(-1)).toMatchObject({ role: 'tool' });
	expect(request.postDataJSON().tools.length).toBeGreaterThan(0);
	expect(request.postData()).toBe((await generated).postData());
});
