// "Skip reasoning" names the running completion: a run of several keeps each id on its own message.
import { completionIdRecorder } from '#lib/utils/index.ts';
import { describe, expect, it, vi } from 'vitest';

describe('completionIdRecorder', () => {
	const setup = () => {
		const message = { id: 'm1' };
		const save = vi.fn(async () => {});
		const record = completionIdRecorder(() => message.id, save);

		return { message, record, save };
	};

	it('records the first id a message streams, once', () => {
		const { record, save } = setup();

		record('');
		record('chatcmpl-1');
		record('chatcmpl-1');

		expect(save.mock.calls).toEqual([['m1', 'chatcmpl-1']]);
	});

	it('records again for the next message of the run', () => {
		const { message, record, save } = setup();

		record('chatcmpl-1');
		message.id = 'm2';
		record('chatcmpl-2');

		expect(save.mock.calls).toEqual([
			['m1', 'chatcmpl-1'],
			['m2', 'chatcmpl-2']
		]);
	});

	it('tries again after a failed save', async () => {
		const save = vi.fn(async () => {});

		save.mockRejectedValueOnce(new Error('full'));
		const record = completionIdRecorder(() => 'm1', save);

		record('chatcmpl-1');
		await Promise.resolve();
		await Promise.resolve();
		record('chatcmpl-1');

		expect(save).toHaveBeenCalledTimes(2);
	});
});
