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
