import { expect, test } from 'vitest';
import { prefillProgress, replyStats } from '../../src/lib/services/zero-timing';

test('prefill ETA and rate count only tokens read after the cached prefix', () => {
	const prompt = { cache: 7000, processed: 7250, total: 8000, time_ms: 1000 };
	expect(prefillProgress(prompt)).toMatchObject({
		done: 250,
		remaining: 750,
		total: 1000,
		eta: 3,
		rate: 250
	});
	expect(prefillProgress({ ...prompt, processed: 7000 }).eta).toBeUndefined();
	expect(prefillProgress({ ...prompt, time_ms: 100 }).eta).toBeUndefined();
	expect(prefillProgress({ ...prompt, processed: 8000 }).eta).toBeUndefined();
	expect(prefillProgress({ ...prompt, total: 7000, processed: 7000 }).rate).toBeUndefined();
});

test('server rates take priority, persisted replies use only actual decode steps', () => {
	const timings = { prompt_n: 25, cache_n: 75, prompt_ms: 100, predicted_n: 6, predicted_ms: 200 };
	expect(replyStats(timings)).toMatchObject({ total: 100, prefill: 250, decode: 25 });
	expect(
		replyStats({ ...timings, predicted_per_second: 24.9, prompt_per_second: 248 })
	).toMatchObject({
		decode: 24.9,
		prefill: 248
	});
	expect(replyStats({ ...timings, predicted_n: 1 }).decode).toBeUndefined();
	expect(replyStats({ ...timings, predicted_ms: 0 }).decode).toBeUndefined();
	expect(replyStats({}).prefill).toBeUndefined();
});
