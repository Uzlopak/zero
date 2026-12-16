import { createServer } from 'node:http';
import { once } from 'node:events';

type Arguments = Record<string, unknown>;

/** Real loopback HTTP transport shared by the echo and live-model browser checks. */
export async function startMcpFixture(
	origin: string,
	port: number,
	tools: object[],
	run: (name: string, args: Arguments) => string | { error: string }
) {
	const auth: string[] = [];
	const calls: { name: string; arguments: Arguments }[] = [];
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
			res.writeHead(202).end();
			return;
		}
		let result: unknown = {};
		if (method === 'initialize')
			result = {
				protocolVersion: params.protocolVersion,
				serverInfo: { name: 'Library', version: '1' },
				capabilities: { tools: {} }
			};
		if (method === 'tools/list') result = { tools };
		if (method === 'tools/call') {
			calls.push({ name: params.name, arguments: params.arguments });
			const reply = run(params.name, params.arguments);
			result = {
				content: [{ type: 'text', text: typeof reply === 'string' ? reply : reply.error }],
				isError: typeof reply !== 'string'
			};
		}
		res
			.writeHead(200, { 'Content-Type': 'application/json' })
			.end(JSON.stringify({ jsonrpc: '2.0', id, result }));
	});
	server.listen(port, '127.0.0.1');
	await once(server, 'listening');

	return {
		auth,
		calls,
		url: 'http://127.0.0.1:' + port + '/mcp',
		close() {
			server.close();
			server.closeAllConnections();
		}
	};
}
