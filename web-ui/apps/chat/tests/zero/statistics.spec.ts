import { expect, test } from '@playwright/test';

test('statistics shows real completions, filters, refreshes and fits mobile', async ({
	page,
	request
}) => {
	const errors: string[] = [];
	page.on('pageerror', (error) => errors.push(error.message));
	page.on('console', (message) => {
		if (message.type() === 'error') errors.push(message.text());
	});
	await page.goto('/');
	await page.getByRole('button', { name: 'Expand navigation' }).first().click();
	const link = page.getByRole('link', { name: 'Statistics' });
	await expect(link).toHaveAttribute('href', './console');
	await expect(link).toHaveAttribute('target', '_blank');
	await page.goto('/console');
	await expect(page.getByRole('heading', { name: 'Statistics' })).toBeVisible();
	await expect(page.getByText('zero-fake', { exact: true })).toBeVisible();
	await page.getByRole('button', { name: 'Pause updates' }).click();
	const result = await request.post('/v1/completions', {
		data: { prompt: 'do-not-log', max_tokens: 3 }
	});
	const { id } = await result.json();
	await page.getByRole('button', { name: 'Refresh now' }).click();
	const row = page.getByRole('row').filter({ hasText: id });
	await expect(row).toContainText('Length');
	await expect(page.locator('body')).not.toContainText('do-not-log');
	await page.getByRole('searchbox').fill('no-such-request');
	await expect(row).toHaveCount(0);
	await page.getByRole('searchbox').fill(id);
	await expect(row).toBeVisible();
	await page.setViewportSize({ width: 390, height: 844 });
	expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
	await page.getByRole('button', { name: 'Resume updates' }).click();
	expect(errors).toEqual([]);
});

test('direct access to a protected overview requires a key', async ({ page, baseURL }) => {
	const url = new URL('/console', baseURL);
	url.port = String(Number(url.port) + 1);
	await page.goto(url.href);
	await page.getByLabel('API key').fill('zero-test');
	await page.getByRole('button', { name: 'Connect', exact: true }).click();
	await expect(page.getByText('zero-fake', { exact: true })).toBeVisible();
	await expect(page.locator('body')).not.toContainText('zero-test');
	expect(await page.evaluate(() => JSON.stringify(localStorage))).not.toContain('zero-test');
});

test('the overview recovers from an unavailable server without erasing its last sample', async ({
	page
}) => {
	await page.goto('/console');
	await expect(page.getByRole('status')).toHaveText('Live');
	await page.getByRole('button', { name: 'Pause updates' }).click();
	const metrics = '**/metrics';
	await page.route(metrics, (route) => route.fulfill({ status: 503, body: 'Unavailable' }));
	await page.getByRole('button', { name: 'Refresh now' }).click();
	await expect(page.getByRole('status')).toHaveText('Offline');
	await expect(page.getByText('zero-fake', { exact: true })).toBeVisible();
	await page.unroute(metrics);
	await page.getByRole('button', { name: 'Resume updates' }).click();
	await expect(page.getByRole('status')).toHaveText('Live');
	await expect(page.getByRole('alert')).toHaveCount(0);
});

test('GPU history records real clock samples and separates measured power and temperature', async ({
	page
}) => {
	let samples = 0;
	await page.route('**/metrics', async (route) => {
		const response = await route.fetch();
		const data = (await response.text())
			.split('\n')
			.filter((line) => !/^zero_(gpu_(temperature|power|energy|clock)|cpu_package)/.test(line));
		data.push(
			'zero_gpu_clock_mhz ' + (1200 + 100 * samples++),
			'zero_gpu_power_watts 14.5',
			'zero_cpu_package_temperature_celsius 61'
		);
		await route.fulfill({ response, body: data.join('\n') });
	});
	await page.goto('/console');
	const plots = page.locator('#gpu-plots');
	await expect(plots).toContainText('14.5 W');
	await expect(plots).toContainText('61 °C');
	await expect(page.locator('#gpuTemp')).toContainText('Unavailable');
	await page.getByRole('button', { name: 'Pause updates' }).click();
	await page.getByRole('button', { name: 'Refresh now' }).click();
	await expect(page.locator('#clock')).toContainText('1,300 MHz');
	await page.getByLabel('Hardware time range').selectOption('15');
	await expect(plots.locator('svg')).toHaveCount(8);
	await page.locator('#clock .trace').focus();
	await page.keyboard.press('ArrowLeft');
	await expect(page.locator('#clock')).toContainText('1,200 MHz');
	await page.keyboard.press('End');
	await expect(page.locator('#clock')).toContainText('1,300 MHz');
	await page.setViewportSize({ width: 390, height: 844 });
	expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
});

test('latency follows the request range and shows actual queue waits and token gaps', async ({
	page
}) => {
	const rows = Array.from({ length: 21 }, (_, i) => ({
		request_id: 'cmpl-' + i,
		finish_reason: 'length',
		finished_ms: Date.now() - i * 1000,
		duration_ms: i === 20 ? 2000 : 25,
		completion_tokens: 3,
		ttft_ms: i === 20 ? 400 : 12,
		queue_ms: i === 20 ? 300 : 0,
		itl_ms: { '1': 1, '5': 1, '+Inf': 0 }
	}));
	await page.route('**/requests', (route) => route.fulfill({ json: rows }));
	await page.route('**/queue', (route) =>
		route.fulfill({ json: [{ request_id: 'cmpl-waiting', position: 1, queue_ms: 1250 }] })
	);
	await page.goto('/console');
	await expect(page.locator('#queue')).toContainText('1.25 s');
	await expect(page.locator('#latency')).toContainText('12 ms');
	await expect(page.locator('#latency')).not.toContainText('400 ms');
	await expect(page.locator('#interval-count')).toContainText('40 intervals');
	await page.getByLabel('Request range').selectOption('50');
	await expect(page.locator('#latency')).toContainText('400 ms');
	await expect(page.locator('#latency')).toContainText('300 ms');
	await expect(page.locator('#interval-count')).toContainText('42 intervals');
	await expect(page.locator('#distribution')).toContainText('50%');
	await page.setViewportSize({ width: 360, height: 800 });
	expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
});

test('speculation shows verified prefixes, request history, adaptive thresholds and selectable stalls', async ({
	page
}) => {
	await page.route('**/metrics', async (route) => {
		const response = await route.fetch();
		const data = (await response.text()).split('\n').filter((s) => !s.startsWith('zero_draft_'));
		data.push(
			'zero_draft_tokens_total 21',
			'zero_draft_tokens_accepted_total 15',
			'zero_mtp_threshold 0.3125',
			...[10, 7, 4].map((n, i) => `zero_draft_position_offered_total{position="${i + 1}"} ${n}`),
			...[8, 5, 2].map((n, i) => `zero_draft_position_accepted_total{position="${i + 1}"} ${n}`)
		);
		await route.fulfill({ response, body: data.join('\n') });
	});
	const rows = Array.from({ length: 21 }, (_, i) => ({
		request_id: 'cmpl-' + i,
		finished_ms: Date.now() - i * 1000,
		finish_reason: 'stop',
		duration_ms: 750,
		completion_tokens: 4,
		draft_tokens: 4,
		draft_accepted: i === 0 ? 0 : 3,
		draft_rounds: 2,
		mtp_threshold: i === 0 ? 0.3125 : 0.28,
		itl_ms: { 80: 1, 160: 1, 320: 1, 1000: 0, '+Inf': 0 },
		last_gap_ms: 12,
		max_gap_ms: 215
	}));
	await page.route('**/requests', (route) => route.fulfill({ json: rows }));
	await page.goto('/console');
	await expect(page.locator('#tokens-per-pass')).toHaveText('2.5');
	await expect(page.locator('#mtp-threshold')).toContainText('31.25%');
	await expect(page.locator('#lengths [role=listitem]')).toHaveCount(4);
	await expect(page.locator('#lengths [role=listitem]').first()).toHaveAttribute(
		'aria-label',
		/0 drafts.*2 of 10/
	);
	await expect(page.locator('#stall-count')).toHaveText('20');
	await expect(page.locator('#stall-max')).toHaveText('215 ms');
	await page.getByLabel('Stall threshold').selectOption('320');
	await expect(page.locator('#stall-count')).toHaveText('0');
	await page.getByLabel('Stall threshold').selectOption('80');
	await expect(page.locator('#stall-count')).toHaveText('40');
	await page.getByLabel('Request range').selectOption('50');
	await expect(page.locator('#stall-count')).toHaveText('42');
	const plot = page.getByRole('slider', { name: 'Draft acceptance history' });
	await expect(plot).toHaveAttribute('aria-valuetext', /0% accepted/);
	await plot.focus();
	await page.keyboard.press('ArrowLeft');
	await expect(plot).toHaveAttribute('aria-valuetext', /75% accepted.*28%/);
	await page.setViewportSize({ width: 360, height: 800 });
	expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
});

test('expert activity is unavailable on the fake backend and fetched only on its tab', async ({ page }) => {
	let requests = 0;
	page.on('request', (request) => {
		if (request.url().endsWith('/experts')) requests++;
	});
	await page.goto('/console');
	await expect(page.getByRole('status')).toHaveText('Live');
	expect(requests).toBe(0);
	await page.getByRole('link', { name: 'Expert activity' }).click();
	await expect(page.locator('#expert-message')).toContainText('Expert activity is unavailable');
	await expect(page.locator('#expert-map')).toBeHidden();
	await page.getByRole('link', { name: 'Overview' }).click();
	await expect(page.getByText('Recent requests', { exact: true })).toBeVisible();
});

test('expert map inspects phases, latest pass and selected layer without losing focus', async ({
	page
}) => {
	const phase = {
		rows: 4,
		counts: [4, 2, 2, 0, 2, 2, 2, 2],
		latest_rows: 1,
		latest: [1, 0, 1, 0, 0, 1, 0, 1]
	};
	const blank = Array(8).fill(0);
	await page.route('**/experts', (route) =>
		route.fulfill({
			json: {
				enabled: true,
				layers: 2,
				experts: 4,
				used: 2,
				prefill: phase,
				decode: { rows: 0, counts: blank, latest_rows: 0, latest: blank }
			}
		})
	);
	await page.goto('/console#experts');
	await page.getByLabel('Routing phase').selectOption('prefill');
	const map = page.locator('#expert-map');
	await expect(map).toBeVisible();
	await map.focus();
	await page.keyboard.press('Home');
	await page.keyboard.press('ArrowRight');
	await expect(page.locator('#expert-reading')).toContainText('2 of 4 rows');
	await page.keyboard.press('ArrowDown');
	await expect(page.locator('#expert-layer')).toHaveText('Layer 1');
	await page.getByLabel('Map zoom').selectOption('3');
	await expect(page.locator('#expert-reading')).toContainText('Layer 1 · Expert 1');
	await page.getByLabel('Routing window').selectOption('latest');
	await expect(page.locator('#expert-reading')).toContainText('1 of 1 row');
	await page.getByLabel('Routing phase').selectOption('decode');
	await expect(page.locator('#expert-message')).toContainText('Waiting for decode');
	// The empty map stays up, with nothing counted.
	await expect(map).toBeVisible();
	await expect(page.locator('#expert-reading')).toContainText('0 of 0 rows (0%)');
	await page.getByLabel('Routing phase').selectOption('prefill');
	await page.setViewportSize({ width: 360, height: 800 });
	await expect(map).toBeVisible();
	expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(360);
});
