import { expect, type Page, test } from '@playwright/test';

const errors: string[] = [];
const composer = (page: Page) => page.getByRole('textbox', { name: 'Type a message...' });
const replies = (page: Page) => page.getByRole('group', { name: 'Assistant message with actions' });

async function send(page: Page, text: string) {
	const input = composer(page);

	await input.fill(text);
	const response = page.waitForResponse((r) => r.url().endsWith('/v1/chat/completions'));

	await input.press('Enter');
	const stream = await response;

	expect(stream.ok()).toBe(true);
	expect(stream.headers()['content-type']).toContain('text/event-stream');

	return stream;
}

test.beforeEach(async ({ page }) => {
	errors.length = 0;
	page.on('pageerror', (e) => errors.push(e.message));
	page.on('console', (m) => {
		if (m.type() === 'error') errors.push(m.location().url + ' ' + m.text());
	});
	await page.goto('/');
	await expect(composer(page)).toBeVisible();
});
test.afterEach(() => expect(errors).toEqual([]));

test('embedded client streams Markdown, regenerates and persists the conversation', async ({
	page
}) => {
	await expect(page).toHaveTitle('Zero');
	const result = await send(page, 'Hello **world**');

	expect(result.request().postDataJSON()).not.toHaveProperty('tools');
	expect(result.request().postDataJSON()).toMatchObject({
		return_progress: true,
		stream: true,
		stream_options: { include_usage: true }
	});
	await expect(replies(page).locator('strong')).toHaveText('world');
	const regenerated = page.waitForResponse((r) => r.url().endsWith('/v1/chat/completions'));

	await replies(page).getByRole('button', { name: 'Regenerate' }).click();
	await (await regenerated).finished();
	await expect(replies(page).getByRole('button', { name: 'Regenerate' })).toBeVisible();
	await expect(replies(page).locator('strong')).toHaveText('world');
	await page.reload();
	await expect(replies(page).locator('strong')).toHaveText('world');
});

test('a follow-up reuses the 4k prefix', async ({ page }) => {
	const first = await send(page, 'garden '.repeat(590).trim());

	await first.finished();
	await expect(replies(page).getByRole('button', { name: 'Regenerate' })).toBeVisible();
	const second = await send(page, 'follow up');
	const events = (await second.text())
		.split('\n')
		.filter((line) => line.startsWith('data: {'))
		.map((line) => JSON.parse(line.slice(6)));
	const timings = events.find((e) => e.timings)?.timings;

	expect(timings.cache_n).toBeGreaterThanOrEqual(4096);
	const fmt = new Intl.NumberFormat(undefined, { maximumFractionDigits: 2 }).format;
	const stats = replies(page).last().getByLabel('Reply statistics');

	await expect(stats).toContainText(
		`${fmt(timings.cache_n)} of ${fmt(timings.cache_n + timings.prompt_n)} cached`
	);
	await expect(stats).toContainText(`Decode ${fmt(timings.predicted_per_second)} tok/s`);
	await expect(replies(page).last()).toContainText('follow up');
});

test('generation settings inherit server defaults and send explicit overrides', async ({
	page
}) => {
	await page.keyboard.press('Control+,');
	await page.getByRole('switch', { name: 'Show advanced settings' }).click();
	await page.getByRole('button', { name: 'Generation' }).click();
	const field = (name: string) => page.getByRole('textbox', { exact: true, name });

	await expect(field('Temperature')).toHaveAttribute('placeholder', 'Default: 0.65');
	await expect(field('Top P')).toHaveAttribute('placeholder', 'Default: 0.83');
	await expect(field('Repeat last N')).toHaveAttribute('placeholder', 'Default: 96');
	await expect(field('Repeat penalty')).toHaveAttribute('placeholder', 'Default: 1.15');
	await expect(field('Presence penalty')).toHaveAttribute('placeholder', 'Default: 0.1');
	await expect(field('Frequency penalty')).toHaveAttribute('placeholder', 'Default: -0.5');
	await field('Repeat last N').fill('0');
	await field('Repeat penalty').fill('1.1');
	await field('Presence penalty').fill('0.2');
	await field('Frequency penalty').fill('-0.3');
	await field('Temperature').fill('0');
	await field('Top P').fill('0.9');
	await page.getByLabel('Top K', { exact: true }).fill('40');
	await field('Min P').fill('0.02');
	await page.getByLabel('Reasoning budget', { exact: true }).fill('1024');
	await field('Max tokens').fill('128');
	await field('Seed').fill('42');
	await page.getByRole('button', { exact: true, name: 'Close' }).click();
	await page.getByRole('button', { name: 'Reasoning effort' }).click();
	await page.getByRole('menuitem', { name: 'Off' }).click();
	const result = await send(page, 'Short reply');

	expect(result.request().postDataJSON()).toMatchObject({
		enable_thinking: false,
		frequency_penalty: -0.3,
		max_tokens: 128,
		min_p: 0.02,
		presence_penalty: 0.2,
		reasoning_budget: 1024,
		repeat_last_n: 0,
		repeat_penalty: 1.1,
		seed: 42,
		temperature: 0,
		top_k: 40,
		top_p: 0.9
	});
	await expect(replies(page)).toContainText('Short reply');
});

test('reasoning is displayed separately from the answer', async ({ page }) => {
	await page.getByRole('button', { name: 'Reasoning effort' }).click();
	await page.getByRole('menuitem', { name: 'High' }).click();
	const result = await send(page, '<think>draft</think>Final answer');

	expect(result.request().postDataJSON()).toMatchObject({ reasoning_effort: 'high' });
	await expect(replies(page)).toContainText('Final answer');
	await expect(
		replies(page)
			.getByRole('button', { name: /thought|thinking|reasoning/i })
			.first()
	).toBeVisible();
});

test('Escape cancels an outstanding request and the next turn still works', async ({ page }) => {
	// Hold the request until the browser has time to stop even on a fast echo backend.
	let release!: () => void;

	const gate = new Promise<void>((resolve) => {
		release = resolve;
	});

	await page.route(
		'**/v1/chat/completions',
		async (route) => {
			await gate;
			await route.continue();
		},
		{ times: 1 }
	);
	const input = composer(page);

	await input.fill('cancel this');
	const pending = page.waitForRequest('**/v1/chat/completions');

	await input.press('Enter');
	await pending;
	const stop = page.getByRole('button', { exact: true, name: 'Stop' });

	try {
		await expect(stop).toBeVisible();
		await page.keyboard.press('Escape');
		await expect(stop).toBeHidden();
	} finally {
		release();
	}
	await send(page, 'next turn');
	await expect(replies(page).last()).toContainText('next turn');
});

test('mobile composer attaches a text file and fits a narrow screen', async ({ page }) => {
	await page.setViewportSize({ height: 844, width: 390 });
	await page.getByRole('button', { name: 'Add files or prompts' }).first().click();
	const sheet = page.getByRole('dialog');

	await expect(sheet.getByRole('button', { name: 'Camera' })).toHaveCount(0);
	const opened = page.waitForEvent('filechooser');

	await sheet.getByRole('button', { exact: true, name: 'Add files' }).click();
	await (
		await opened
	).setFiles({
		buffer: Buffer.from('pink tulips'),
		mimeType: 'text/plain',
		name: 'garden.txt'
	});
	await expect(sheet).toBeHidden();
	await expect(page.getByText('garden.txt').first()).toBeVisible();
	expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
	await composer(page).fill('Which flowers?');
	const response = page.waitForResponse('**/v1/chat/completions');

	await page.getByRole('button', { exact: true, name: 'Send' }).click();
	const result = await response;

	expect(result.ok()).toBe(true);
	expect(result.request().postData()).toContain('pink tulips');
	await expect(replies(page)).toContainText('pink tulips');
});
