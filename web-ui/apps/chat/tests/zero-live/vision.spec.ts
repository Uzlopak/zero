import { expect, test } from '@playwright/test';

const chat = '/v1/chat/completions';
for (const color of ['red', 'blue']) {
	test(`mobile image attachment reaches the projector and returns ${color}`, async ({ page }) => {
		await page.setViewportSize({ height: 844, width: 390 });
		await page.goto('/');
		await expect(page.getByText(/PNG or JPEG/)).toBeVisible();
		const data = await page.evaluate((fill) => {
			const canvas = document.createElement('canvas');
			canvas.width = canvas.height = 128;
			const ctx = canvas.getContext('2d')!;
			ctx.fillStyle = fill;
			ctx.fillRect(0, 0, 128, 128);
			return canvas.toDataURL();
		}, color);
		await page.getByRole('button', { name: 'Add files or prompts' }).first().click();
		const sheet = page.getByRole('dialog');

		await expect(sheet.getByRole('button', { name: 'Camera' })).toBeVisible();
		const picker = page.waitForEvent('filechooser');

		await sheet.getByRole('button', { name: /Add files.*Vision/ }).click();
		await (
			await picker
		).setFiles({
			buffer: Buffer.from(data.split(',')[1], 'base64'),
			mimeType: 'image/png',
			name: 'sample.png'
		});
		await expect(page.locator(`img[src="${data}"]`).first()).toBeVisible();
		const input = page.getByRole('textbox', { name: 'Type a message...' });

		await input.fill('Which color is this? Reply with one English word.');
		const stream = page.waitForResponse('**' + chat);

		await page.getByRole('button', { exact: true, name: 'Send' }).click();
		const response = await stream;
		const body = response.request().postDataJSON();

		expect(body.messages.at(-1).content).toContainEqual({
			type: 'image_url',
			image_url: { url: data }
		});
		expect(response.ok()).toBe(true);
		const events = (await response.text())
			.split('\n')
			.filter((line) => line.startsWith('data: {'))
			.map((line) => JSON.parse(line.slice(6)));
		const usage = events.find((event) => event.usage)?.usage;
		const reply = events.map((event) => event.choices?.[0]?.delta?.content ?? '').join('');

		expect(reply.toLowerCase()).toContain(color);
		expect(usage.prompt_tokens_details.cached_tokens).toBe(0);
		const count = await page.request.post(chat + '/count_tokens', { data: body });

		expect((await count.json()).prompt_tokens).toBe(usage.prompt_tokens);
		await expect(page.getByRole('group', { name: 'Assistant message with actions' })).toContainText(
			new RegExp(`\\b${color}\\b`, 'i')
		);
		const follow = await page.request.post(chat, {
			data: {
				...body,
				stream: false,
				stream_options: undefined,
				messages: [
					...body.messages,
					{ role: 'assistant', content: reply },
					{ role: 'user', content: 'Repeat that color.' }
				]
			}
		});
		const continuation = await follow.json();

		expect(continuation.usage.prompt_tokens_details.cached_tokens).toBeGreaterThanOrEqual(
			usage.prompt_tokens
		);
		expect(continuation.choices[0].message.content.toLowerCase()).toContain(color);
		await page.reload();
		await expect(page.locator(`img[src="${data}"]`).first()).toBeVisible();
	});
}

test('desktop sends two JPEGs in order after the server rejects corrupt image data', async ({
	page
}) => {
	const invalid = await page.request.post(chat, {
		data: {
			messages: [
				{
					role: 'user',
					content: [{ type: 'image_url', image_url: { url: 'data:image/png;base64,iVBORw0KGgo=' } }]
				}
			]
		}
	});

	expect(invalid.status()).toBe(400);
	await page.goto('/');
	await expect(page.getByText(/PNG or JPEG/)).toBeVisible();
	const images = await page.evaluate(() => {
		const canvas = document.createElement('canvas');
		canvas.width = canvas.height = 128;
		const ctx = canvas.getContext('2d')!;

		return ['red', 'blue'].map((color) => {
			ctx.fillStyle = color;
			ctx.fillRect(0, 0, 128, 128);
			return canvas.toDataURL('image/jpeg');
		});
	});

	await page.getByRole('button', { name: 'Add files or prompts' }).first().click();
	const picker = page.waitForEvent('filechooser');

	await page.getByRole('menuitem', { name: 'Add files' }).click();
	await (
		await picker
	).setFiles(
		images.map((data, i) => ({
			buffer: Buffer.from(data.split(',')[1], 'base64'),
			mimeType: 'image/jpeg',
			name: `sample-${i}.jpg`
		}))
	);
	for (const image of images)
		await expect(page.locator(`img[src="${image}"]`).first()).toBeVisible();
	const input = page.getByRole('textbox', { name: 'Type a message...' });

	await input.fill('Name the colors of the two pictures in order. Use only two words.');
	const result = page.waitForResponse('**' + chat);
	await input.press('Enter');
	const response = await result;
	expect(response.ok()).toBe(true);
	const parts = response.request().postDataJSON().messages.at(-1).content;
	expect(parts.filter((p: { type: string }) => p.type === 'image_url')).toEqual(
		images.map((url) => ({ type: 'image_url', image_url: { url } }))
	);
	await expect(page.getByRole('group', { name: 'Assistant message with actions' })).toContainText(
		/red\b.*\bblue/i
	);
});
