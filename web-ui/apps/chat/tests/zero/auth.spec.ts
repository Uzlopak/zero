import { expect, test } from '@playwright/test';

test('a protected server accepts the key entered in the login form', async ({ page, baseURL }) => {
	const url = new URL(baseURL!);
	url.port = String(Number(url.port) + 1);
	const unauthorized = page.waitForResponse(
		(r) => r.url().endsWith('/props') && r.status() === 401
	);
	await page.goto(url.href);
	await unauthorized;
	await page.getByRole('button', { name: 'Enter API Key' }).click();
	await page.getByRole('textbox', { name: 'API Key' }).fill('zero-test');
	await page.getByRole('button', { name: 'Save & Retry' }).click();
	const input = page.getByRole('textbox', { name: 'Type a message...' });
	await input.fill('authorized');
	const response = page.waitForResponse('**/v1/chat/completions');
	await input.press('Enter');
	expect((await response).status()).toBe(200);
	await expect(page.getByRole('group', { name: 'Assistant message with actions' })).toContainText(
		'authorized'
	);
	url.pathname = '/console';
	await page.goto(url.href);
	await expect(page.getByText('zero-fake', { exact: true })).toBeVisible();
	await expect(page.getByRole('row').filter({ hasText: 'Stop' }).first()).toBeVisible();
});
