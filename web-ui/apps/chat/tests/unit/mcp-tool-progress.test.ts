import { MCPService, type MCPConnection } from '@ggml-org/llama-mcp';
import { expect, it, vi } from 'vitest';

it('keeps bounded live progress separate from the result and ignores late or cancelled updates', async () => {
	const controller = new AbortController();
	const progress = vi.fn();
	let emit: (event: { message?: string; progress: number; total?: number }) => void;
	const callTool = vi.fn(async (_params, options) => {
		emit = options.onprogress;
		emit({ progress: 0, message: '  Searching  ' });
		emit({ progress: 1, total: 4 });
		emit({ progress: 2, message: '😀'.repeat(500) });
		return { content: [{ text: 'report', type: 'text' }] };
	});
	const connection = { client: { callTool }, requestTimeoutMs: 10000 } as unknown as MCPConnection;
	const result = await MCPService.callTool(
		connection,
		{ name: 'research', arguments: {} },
		controller.signal,
		progress
	);
	emit!({ progress: 3, message: 'late' });
	expect(progress.mock.calls.map(([message]) => message)).toEqual([
		'Searching',
		'1 / 4',
		'😀'.repeat(200)
	]);
	expect(result.content).toBe('report');
	callTool.mockImplementationOnce(async (_params, options) => {
		controller.abort();
		options.onprogress({ progress: 1, message: 'cancelled' });
		return { content: [] };
	});
	await MCPService.callTool(
		connection,
		{ name: 'research', arguments: {} },
		controller.signal,
		progress
	);
	expect(progress).toHaveBeenCalledTimes(3);
});
