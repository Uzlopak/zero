import { expect, test, type Page } from '@playwright/test';

const input = (page: Page) => page.getByRole('textbox', { name: 'Type a message...' });

async function send(page: Page) {
	await page.goto('/');
	await input(page).fill('test response');
	await page.getByRole('button', { name: 'Send', exact: true }).click();
}

// Hold an SSE stream between individual events so each transient state is observable.
async function controlledStream(page: Page) {
	await page.addInitScript(() => {
		const original = window.fetch;
		window.fetch = async (...args) => {
			const target = args[0] instanceof Request ? args[0].url : String(args[0]);
			if (!target.endsWith('/v1/chat/completions')) return original(...args);
			const stream = new ReadableStream({
				start(controller) {
					const write = (value: string) =>
						controller.enqueue(new TextEncoder().encode('data: ' + value + '\n\n'));
					window.addEventListener('test-chunk', (event) => {
						const data = (event as CustomEvent).detail;
						if (!data) {
							write('[DONE]');
							controller.close();
						} else
							write(JSON.stringify({ id: 'cmpl-this', model: 'zero-fake', choices: [], ...data }));
					});
					write(
						JSON.stringify({ id: 'cmpl-this', model: 'zero-fake', choices: [], queue_position: 3 })
					);
				}
			});
			return new Response(stream, { headers: { 'Content-Type': 'text/event-stream' } });
		};
	});
	return (detail: unknown) =>
		page.evaluate(
			(detail) => window.dispatchEvent(new CustomEvent('test-chunk', { detail })),
			detail
		);
}

test('live queue, uncached prefill progress and persisted draft statistics', async ({ page }) => {
	const emit = await controlledStream(page);
	let polls = 0;
	await page.route('**/queue', (route) => {
		polls++;
		return route.fulfill({
			json: [
				{ request_id: 'cmpl-other', position: 1, queue_ms: 65000 },
				{ request_id: 'cmpl-this', position: 2, queue_ms: 4200 }
			]
		});
	});
	await page.setViewportSize({ width: 390, height: 844 });
	await send(page);
	await expect(page.getByText('Queue position 3')).toBeVisible();
	await expect(page.getByText('Queue position 2')).toBeVisible();
	await expect(page.getByText(/Waiting [45]s/)).toBeVisible();
	await emit({ prompt_progress: { cache: 7000, processed: 7250, total: 8000, time_ms: 1000 } });
	const bar = page.getByRole('progressbar', { name: 'Prefill' });
	await expect(bar).toHaveAttribute('value', '250');
	await expect(bar).toHaveAttribute('max', '1000');
	await expect(page.getByText('Prefill 25%')).toBeVisible();
	await expect(page.getByText('About 3s left')).toBeVisible();
	await expect(page.getByText('7,000 cached')).toBeVisible();
	await expect(page.getByText(/Queue position/)).toHaveCount(0);
	await emit({ prompt_progress: { cache: 7000, processed: 8000, total: 8000, time_ms: 4000 } });
	await emit({ choices: [{ delta: { content: 'Finished' } }] });
	await expect(bar).toHaveCount(0);
	await expect(page.getByText('Finished', { exact: true })).toBeVisible();
	await emit({
		timings: {
			prompt_n: 1000,
			cache_n: 7000,
			prompt_ms: 4000,
			predicted_ms: 200,
			predicted_n: 6,
			predicted_per_second: 25,
			draft_n: 8,
			draft_n_accepted: 4
		}
	});
	await emit(null);
	const stats = page.getByLabel('Reply statistics');
	await expect(stats).toContainText('Prefill 250 tok/s');
	await expect(stats).toContainText('Decode 25 tok/s');
	await expect(stats).toContainText('7,000 of 8,000 cached');
	await expect(stats).toContainText('4 of 8 drafts accepted');
	expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
	await page.reload();
	await expect(stats).toContainText('4 of 8 drafts accepted');
	expect(polls).toBe(1);
});

test('a single output token has no decode speed or drafts', async ({ page }) => {
	await page.goto('/');
	await input(page).fill('x');
	await input(page).press('Enter');
	const stats = page.getByLabel('Reply statistics');
	await expect(stats).toContainText('1 token');
	await expect(stats).not.toContainText('Decode');
	await expect(stats).not.toContainText('drafts');
});

test('a long first prompt keeps progress on screen until cancellation', async ({ page }) => {
	const emit = await controlledStream(page);
	await page.goto('/');
	await input(page).fill('A long trail leads up the mountain. '.repeat(350));
	await input(page).press('Enter');
	await expect(page.getByText('Queue position 3')).toBeVisible();
	await emit({ prompt_progress: { cache: 0, processed: 1024, total: 4096, time_ms: 3000 } });
	await expect(page.getByRole('progressbar', { name: 'Prefill' })).toBeInViewport();
	await page.keyboard.press('Escape');
	await expect(page.getByRole('progressbar', { name: 'Prefill' })).toHaveCount(0);
});

test('queue polling uses the API key and the wait indicator clears on stop', async ({ page }) => {
	await controlledStream(page);
	await page.addInitScript(() => {
		localStorage.setItem('LlamaUi.config', JSON.stringify({ apiKey: 'fixture-key' }));
	});
	await page.route('**/queue', async (route) => {
		await route.fulfill({ json: [{ request_id: 'cmpl-this', position: 1, queue_ms: 1000 }] });
	});
	const pending = page.waitForRequest('**/queue');
	await send(page);
	expect((await pending).headers().authorization).toBe('Bearer fixture-key');
	await expect(page.getByText('Queue position 1')).toBeVisible();
	await page.keyboard.press('Escape');
	await expect(page.getByText(/Queue position/)).toHaveCount(0);
});
