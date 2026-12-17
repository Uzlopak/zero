import { defineConfig } from '@playwright/test';

const port = 18547;
const baseURL = `http://127.0.0.1:${port}`;
export default defineConfig({
	testDir: 'tests/zero',
	workers: 1,
	reporter: 'line',
	use: {
		baseURL,
		...(process.env.CI ? {} : { channel: 'chrome', launchOptions: { chromiumSandbox: true } })
	},
	webServer: [port, port + 1].map((serverPort) => ({
		command:
			`"${process.env.ZERO_BINARY ?? '../../../build/zero'}" serve --fake -c 16384 --port ${serverPort} --temp 0.65 --top-p 0.83` +
			' --repeat-last-n 96 --repeat-penalty 1.15 --presence-penalty 0.1 --frequency-penalty -0.5' +
			(serverPort === port ? '' : ' --api-key zero-test --mcp-origin http://127.0.0.1:18549'),
		url: `http://127.0.0.1:${serverPort}/health`,
		timeout: 10000
	}))
});
