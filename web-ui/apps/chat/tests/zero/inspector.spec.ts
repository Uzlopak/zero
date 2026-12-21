import { expect, test } from '@playwright/test';

test('inspect a real completion by keyboard without logging content', async ({ page, request }) => {
	const response = await request.post('/v1/completions', {
		data: { prompt: 'never-display-this', max_tokens: 1 }
	});
	const { id } = await response.json();
	await page.goto('/console');
	await page.getByRole('searchbox').fill(id);
	const button = page.getByRole('button', { name: 'Inspect ' + id });
	await expect(button).toBeVisible();
	await button.focus();
	await page.keyboard.press('Enter');
	const dialog = page.getByRole('dialog', { name: 'Request inspector' });
	await expect(dialog).toContainText(id);
	await expect(dialog).toContainText('No token intervals');
	await expect(dialog).toContainText('No verified drafts');
	await expect(dialog).toContainText('No hardware samples');
	await expect(page.locator('body')).not.toContainText('never-display-this');
	await page.keyboard.press('Escape');
	await expect(dialog).toBeHidden();
	await expect(button).toBeFocused();
	await expect(page.getByRole('searchbox')).toHaveValue(id);
});

test('expert counters remain visible when routing is unavailable and reflect eviction', async ({
	page
}) => {
	let resident = 246;
	await page.route('**/metrics', async (route) => {
		const response = await route.fetch();
		await route.fulfill({
			response,
			body:
				(await response.text()) +
				'\nzero_experts_loaded ' +
				resident +
				'\nzero_expert_cache_loads_total 7210\n'
		});
	});
	await page.goto('/console');
	await expect(page.locator('#experts-loaded')).toHaveText('246');
	await expect(page.locator('#cache-loads')).toHaveText('7,210');
	resident = 0;
	await page.getByRole('link', { name: 'Expert activity' }).click();
	await expect(page.locator('#expert-message')).toContainText('Expert activity is unavailable');
	await expect(page.locator('#experts-loaded')).toHaveText('0');
	await expect(page.locator('#cache-loads')).toHaveText('7,210');
});

test('track a queued request through prefill to completion and preserve its details on mobile', async ({
	page
}) => {
	const id = 'chatcmpl-1234';
	let stage = 0;
	await page.route('**/queue', (route) =>
		route.fulfill({
			json: stage === 0 ? [{ request_id: id, position: 2, phase: 'queued', queue_ms: 20 }] : []
		})
	);
	await page.route('**/slots', (route) =>
		route.fulfill({
			json:
				stage === 1
					? [
							{
								id: 0,
								request_id: id,
								is_processing: true,
								phase: 'prompt',
								processed: 240,
								total: 512,
								cache: 128,
								cache_start: 'extended',
								n_ctx: 4096,
								context_used: 240,
								n_decoded: 0
							}
						]
					: []
		})
	);
	await page.route('**/requests', (route) =>
		route.fulfill({
			json:
				stage === 2
					? [
							{
								request_id: id,
								finish_reason: 'length',
								finished_ms: Date.now(),
								queue_ms: 50,
								wait_ms: 60,
								ttft_ms: 360,
								duration_ms: 1100,
								prompt_tokens: 512,
								cached_tokens: 128,
								completion_tokens: 4,
								prefill_tps: 1280,
								decode_tps: 4.05,
								itl_ms: { 80: 1, 160: 1, 320: 0, 1000: 1, '+Inf': 0 },
								last_gap_ms: 20,
								max_gap_ms: 580,
								draft_tokens: 4,
								draft_accepted: 3,
								draft_rounds: 2,
								mtp_threshold: 0.3
							}
						]
					: []
		})
	);
	await page.route('**/metrics', async (route) => {
		const response = await route.fetch();
		await route.fulfill({
			response,
			body: (await response.text()) + '\nzero_gpu_clock_mhz 1250\n'
		});
	});
	await page.setViewportSize({ width: 360, height: 800 });
	await page.goto('/console');
	await page.getByRole('button', { name: 'Pause updates' }).click();
	await page.getByRole('searchbox').fill(id);
	await page.locator('#outcome').selectOption('queued');
	await page.locator('#history tr').click();
	const dialog = page.getByRole('dialog');
	await expect(dialog).toContainText('Queue position 2');
	const refresh = () => dialog.getByRole('button', { name: 'Refresh request' }).click();
	stage = 1;
	await refresh();
	await expect(dialog).toContainText('240 / 512');
	await expect(dialog).toContainText('Extended');
	stage = 2;
	await refresh();
	await expect(dialog).toContainText('Length');
	await expect(dialog).toContainText('10 ms');
	await expect(dialog).toContainText('300 ms');
	await expect(dialog).toContainText('740 ms');
	await expect(dialog).toContainText('384');
	await expect(dialog).toContainText('75%');
	await expect(dialog).toContainText('2.5');
	await expect(dialog).toContainText('30%');
	await expect(dialog).toContainText('1,250 MHz');
	await expect(dialog.getByRole('listitem')).toHaveCount(5);
	await expect(dialog.locator('#request-stalls')).toHaveText('1');
	await dialog.getByLabel('Count request stalls over').selectOption('80');
	await expect(dialog.locator('#request-stalls')).toHaveText('2');
	expect(await dialog.evaluate((el) => el.scrollWidth <= el.clientWidth)).toBe(true);
	await expect(dialog).toContainText(id);
	await dialog.getByRole('button', { name: 'Close' }).click();
	await expect(dialog).toBeHidden();
	await expect(page.locator('#outcome')).toHaveValue('queued');
});

test('errors without a first token stay inspectable and a locked console closes the dialog', async ({
	page
}) => {
	await page.route('**/requests', (route) =>
		route.fulfill({
			json: [
				{
					request_id: 'cmpl-failure',
					finish_reason: 'error',
					finished_ms: Date.now(),
					ttft_ms: null,
					duration_ms: 215,
					wait_ms: 15,
					queue_ms: 10,
					completion_tokens: 0,
					prompt_tokens: 0,
					cached_tokens: 0,
					itl_ms: { 80: 0, '+Inf': 0 }
				}
			]
		})
	);
	await page.goto('/console');
	await page.getByRole('button', { name: 'Inspect cmpl-failure' }).click();
	const dialog = page.getByRole('dialog');
	await expect(dialog).toContainText('After admission');
	await expect(dialog).toContainText('First token · —');
	await expect(dialog).not.toContainText(/NaN|Infinity|undefined/);
	await page.route('**/metrics', (route) => route.fulfill({ status: 401, body: 'Unauthorized' }));
	await expect(dialog).toBeHidden({ timeout: 6000 });
	await expect(page.getByLabel('API key')).toBeVisible();
});
