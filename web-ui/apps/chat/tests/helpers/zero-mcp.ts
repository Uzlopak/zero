import { once } from 'node:events';
import { createServer } from 'node:http';

type Arguments = Record<string, unknown>;
type Reply = string | { error: string };

/** Real loopback HTTP transport shared by the echo and live-model browser checks. */
export async function startMcpFixture(
	origin: string,
	port: number,
	tools: object[],
	run: (name: string, args: Arguments) => Reply | Promise<Reply>
) {
	const auth: string[] = [];
	const calls: { name: string; arguments: Arguments }[] = [];
	const pending = new Map<string | number, number>();
	const cancelled: number[] = [];

	function cancel(id: string | number) {
		const index = pending.get(id);

		if (index === undefined) return;

		pending.delete(id);
		cancelled.push(index);
	}
	const server = createServer(async (req, res) => {
		res.setHeader('Access-Control-Allow-Origin', origin);
		res.setHeader('Access-Control-Allow-Methods', 'GET,POST,DELETE,OPTIONS');
		res.setHeader(
			'Access-Control-Allow-Headers',
			req.headers['access-control-request-headers'] || '*'
		);

		if (req.method !== 'POST') {
			res.writeHead(req.method === 'OPTIONS' ? 204 : 405).end();

			return;
		}

		auth.push(req.headers.authorization || '');
		let body = '';

		for await (const chunk of req) body += chunk;
		const { id, method, params } = JSON.parse(body);

		if (id == null) {
			if (method === 'notifications/cancelled') cancel(params.requestId);

			res.writeHead(202).end();

			return;
		}

		let result: unknown = {};

		if (method === 'initialize')
			result = {
				capabilities: { tools: {} },
				protocolVersion: params.protocolVersion,
				serverInfo: { name: 'Library', version: '1' }
			};

		if (method === 'tools/list') result = { tools };

		if (method === 'tools/call') {
			pending.set(id, calls.length);
			// Depending on the negotiated protocol the client can also abort the HTTP request.
			res.once('close', () => {
				if (!res.writableEnded) cancel(id);
			});
			calls.push({ arguments: params.arguments, name: params.name });
			const reply = await run(params.name, params.arguments);

			pending.delete(id);

			if (res.destroyed) return;

			result = {
				content: [{ text: typeof reply === 'string' ? reply : reply.error, type: 'text' }],
				isError: typeof reply !== 'string'
			};
		}

		res
			.writeHead(200, { 'Content-Type': 'application/json' })
			.end(JSON.stringify({ id, jsonrpc: '2.0', result }));
	});

	server.listen(port, '127.0.0.1');
	await once(server, 'listening');

	return {
		auth,
		calls,
		cancelled,
		close() {
			server.close();
			server.closeAllConnections();
		},
		url: 'http://127.0.0.1:' + port + '/mcp'
	};
}
