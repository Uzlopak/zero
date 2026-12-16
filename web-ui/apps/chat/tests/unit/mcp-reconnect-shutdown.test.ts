// A reconnect loop waits between attempts. Shutting the store down, as
// turning Enable MCP off does, must end the loop instead of letting it bring
// a connection back.

import { MCP_RECONNECT, type MCPConnection, type MCPServerConfig } from '@ggml-org/llama-mcp';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

vi.mock('#lib/extensions/mcp/client.ts', async (importOriginal) => ({
	...(await importOriginal<typeof import('#lib/extensions/mcp/client.ts')>()),
	MCPService: {
		connect: vi.fn(),
		callTool: vi.fn(),
		isSessionExpiredError: vi.fn(),
		disconnect: vi.fn(async () => {})
	}
}));

import { MCPService } from '#lib/extensions/mcp/client.ts';
import { mcpStore } from '#lib/extensions/mcp/stores/index.svelte.ts';

const connectMock = vi.mocked(MCPService.connect);
const disconnectMock = vi.mocked(MCPService.disconnect);
const CONFIG = { url: 'https://docs.example.com/mcp' } as MCPServerConfig;
const CONNECTION = { serverName: 'docs', tools: [] } as unknown as MCPConnection;

describe('mcpStore.autoReconnect', () => {
	beforeEach(() => {
		vi.useFakeTimers();
		vi.spyOn(console, 'log').mockImplementation(() => {});
		connectMock.mockReset();
		disconnectMock.mockClear();
	});

	afterEach(async () => {
		await mcpStore.shutdown();
		vi.useRealTimers();
		vi.restoreAllMocks();
	});

	it('reconnects a server that is still configured', async () => {
		connectMock.mockResolvedValue(CONNECTION);
		mcpStore.registerServerConfig('docs', CONFIG);

		const loop = mcpStore.autoReconnect('docs');

		await vi.advanceTimersByTimeAsync(MCP_RECONNECT.INITIAL_DELAY);
		await loop;

		expect(connectMock).toHaveBeenCalledOnce();
		expect(mcpStore.getConnections().get('docs')).toBe(CONNECTION);
	});

	it('keeps going, with the new config, when the server gets one while it waits', async () => {
		const edited = { url: 'https://docs.example.com/v2/mcp' } as MCPServerConfig;

		connectMock.mockResolvedValue(CONNECTION);
		mcpStore.registerServerConfig('docs', CONFIG);

		const loop = mcpStore.autoReconnect('docs');

		mcpStore.registerServerConfig('docs', edited);
		await vi.advanceTimersByTimeAsync(MCP_RECONNECT.INITIAL_DELAY);
		await loop;

		expect(connectMock).toHaveBeenCalledOnce();
		expect(connectMock.mock.calls[0][1]).toBe(edited);
		expect(mcpStore.getConnections().get('docs')).toBe(CONNECTION);
	});

	it('gives up when the store shuts down while it waits', async () => {
		mcpStore.registerServerConfig('docs', CONFIG);

		const loop = mcpStore.autoReconnect('docs');

		await mcpStore.shutdown();
		await vi.advanceTimersByTimeAsync(MCP_RECONNECT.INITIAL_DELAY);
		await loop;

		expect(connectMock).not.toHaveBeenCalled();
		expect(mcpStore.getConnections().size).toBe(0);
	});

	it('closes a connection that arrives after the store shut down', async () => {
		let arrive: (connection: MCPConnection) => void = () => {};

		connectMock.mockReturnValue(new Promise<MCPConnection>((resolve) => (arrive = resolve)));
		mcpStore.registerServerConfig('docs', CONFIG);

		const loop = mcpStore.autoReconnect('docs');

		await vi.advanceTimersByTimeAsync(MCP_RECONNECT.INITIAL_DELAY);
		await mcpStore.shutdown();
		arrive(CONNECTION);
		await loop;

		expect(disconnectMock).toHaveBeenCalledWith(CONNECTION);
		expect(mcpStore.getConnections().size).toBe(0);
	});
});

describe('session expiry during an approved call', () => {
	const old = {
		...CONNECTION,
		tools: [{ name: 'read', inputSchema: { type: 'object' as const } }]
	};
	const invoke = vi.mocked(MCPService.callTool);
	beforeEach(() => {
		vi.spyOn(mcpStore, 'isFeatureEnabled', 'get').mockReturnValue(true);
		vi.spyOn(mcpStore, 'getServerById').mockReturnValue({
			enabled: true,
			id: 'docs',
			url: CONFIG.url
		});
		mcpStore.registerServerConfig('docs', CONFIG);
		mcpStore.getConnections().set('docs', old);
		invoke
			.mockReset()
			.mockRejectedValueOnce(new Error('expired'))
			.mockResolvedValue({ content: 'ok', isError: false });
		vi.mocked(MCPService.isSessionExpiredError).mockReturnValue(true);
		connectMock.mockReset().mockResolvedValue({ ...old });
	});
	afterEach(async () => {
		await mcpStore.shutdown();
		vi.restoreAllMocks();
	});
	it('retries once on a fresh session with the same tool', async () => {
		const progress = vi.fn();
		expect(await mcpStore.executeToolByName('read', {}, undefined, 'docs', progress)).toMatchObject(
			{
				content: 'ok'
			}
		);
		expect(connectMock).toHaveBeenCalledOnce();
		expect(invoke).toHaveBeenCalledTimes(2);
		expect(invoke.mock.calls.map((call) => call[3])).toEqual([progress, progress]);
	});
	it('does not replay an explicitly non-idempotent job after losing its session', async () => {
		const jobConnection = {
			...old,
			tools: [{ ...old.tools[0], annotations: { idempotentHint: false, readOnlyHint: false } }]
		};
		mcpStore.getConnections().set('docs', jobConnection);
		connectMock.mockResolvedValue({ ...jobConnection });
		await expect(mcpStore.executeToolByName('read', {}, undefined, 'docs')).rejects.toThrow();
		expect(invoke).toHaveBeenCalledOnce();
		expect(connectMock).toHaveBeenCalledOnce();
		expect(mcpStore.getConnections().get('docs')).not.toBe(jobConnection);
		expect(await mcpStore.executeToolByName('read', {}, undefined, 'docs')).toMatchObject({
			content: 'ok'
		});
	});
	it('never forwards an approved call after the tool disappears', async () => {
		connectMock.mockResolvedValue(CONNECTION);
		await expect(mcpStore.executeToolByName('read', {}, undefined, 'docs')).rejects.toThrow();
		expect(invoke).toHaveBeenCalledOnce();
	});
	it('discards the new connection if MCP is disabled during reconnect', async () => {
		connectMock.mockImplementationOnce(async () => {
			await mcpStore.shutdown();
			return old;
		});
		await expect(mcpStore.executeToolByName('read', {}, undefined, 'docs')).rejects.toThrow();
		expect(invoke).toHaveBeenCalledOnce();
		expect(mcpStore.getConnections().size).toBe(0);
	});
});
