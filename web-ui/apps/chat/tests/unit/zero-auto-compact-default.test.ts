// Automatic compaction is on by default in the Zero build only: there the summary request
// continues the live context, so it costs the server almost nothing.

import { afterEach, describe, expect, it, vi } from 'vitest';

async function autoCompactDefault(zero?: string): Promise<unknown> {
	vi.resetModules();

	if (zero !== undefined) vi.stubEnv('VITE_PUBLIC_ZERO', zero);

	const { SETTING_CONFIG_DEFAULT, SETTINGS_KEYS } = await import('#lib/constants/index.ts');

	return SETTING_CONFIG_DEFAULT[SETTINGS_KEYS.AGENTIC_AUTO_COMPACT];
}

// each case loads the modules again: about 20 s alone, longer beside the rest of the suite
vi.setConfig({ testTimeout: 90_000 });

afterEach(() => {
	vi.unstubAllEnvs();
	vi.resetModules();
});

describe('Compact automatically default', () => {
	it('is on in the Zero build', async () => {
		expect(await autoCompactDefault('true')).toBe(true);
	});

	it('stays off upstream', async () => {
		expect(await autoCompactDefault('false')).toBe(false);
	});

	it('keeps the 80% budget in the Zero build', async () => {
		vi.resetModules();
		vi.stubEnv('VITE_PUBLIC_ZERO', 'true');

		const { SETTING_CONFIG_DEFAULT, SETTINGS_KEYS } = await import('#lib/constants/index.ts');

		expect(SETTING_CONFIG_DEFAULT[SETTINGS_KEYS.AGENTIC_AUTO_COMPACT_BUDGET_PERCENT]).toBe(80);
	});
});
