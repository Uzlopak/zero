import { defineConfig } from '@playwright/test';

const vision = Boolean(process.env.ZERO_MMPROJ);
const baseURL = 'http://127.0.0.1:18551';
export default defineConfig({
	testDir: 'tests/zero-live',
	testIgnore: vision ? ['**/agentic.spec.ts', '**/recovery.spec.ts'] : '**/vision.spec.ts',
	workers: 1,
	reporter: 'line',
	timeout: 240000,
	expect: { timeout: 90000 },
	use: {
		baseURL,
		actionTimeout: 90000,
		screenshot: 'only-on-failure',
		...(process.env.CI ? {} : { channel: 'chrome', launchOptions: { chromiumSandbox: true } })
	},
	webServer: {
		command:
			'exec "${ZERO_BINARY:-../../../build/zero}" serve -m "${ZERO_MODEL:?Set ZERO_MODEL}" ' +
			'--ple "${ZERO_PLE:?Set ZERO_PLE}" --host 127.0.0.1 --port 18551 --temp 0 ' +
			(vision
				? '-c 1024 -n 16 --expert-cache-max-slots 16 --mmproj "${ZERO_MMPROJ}"'
				: '-c 8192 -n 384 ' +
					'--draft --expert-cache-max-slots 80 --constrain-tools --mcp-origin http://127.0.0.1:18552'),
		url: baseURL + '/health',
		timeout: 120000
	}
});
