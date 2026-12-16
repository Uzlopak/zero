import { randomUUID } from 'node:crypto';
import {
  isInitializeRequest,
  isJsonContentType,
  isJSONRPCRequest,
  type McpHttpHandler,
  type RequestId
} from '@modelcontextprotocol/server';

const sessionHeader = 'mcp-session-id';
type HttpHandler = Pick<McpHttpHandler, 'fetch'>;

// A legacy HTTP cancellation arrives on a separate POST. Give each client
// its own request ID namespace without retaining idle sessions or transports.
export function withSessionIds(handler: HttpHandler): HttpHandler {
  return {
    async fetch(request, options) {
      if (
        request.method !== 'POST' ||
        !isJsonContentType(request.headers.get('content-type')) ||
        request.headers.has(sessionHeader) ||
        request.headers.has('mcp-method')
      )
        return handler.fetch(request, options);
      // The Node adapter has already bounded the body. Leave malformed JSON
      // to the SDK and share the parsed value on successful requests.
      const parsedBody =
        options?.parsedBody ??
        (await request
          .clone()
          .json()
          .catch(() => undefined));
      const response = await handler.fetch(request, { ...options, parsedBody });
      // The legacy adapter accepts a single request inside a batch. Its
      // initialize schema alone also matches notifications, which lack an ID.
      const message = Array.isArray(parsedBody) && parsedBody.length === 1 ? parsedBody[0] : parsedBody;
      if (response.ok && isInitializeRequest(message) && isJSONRPCRequest(message))
        response.headers.set(sessionHeader, randomUUID());
      return response;
    }
  };
}

export class HttpCalls {
  private active = new Map<string, AbortController>();

  scope(request: Request, owner: string) {
    const session = request.headers.get(sessionHeader);
    if (!session) return;
    const key = (id: RequestId) => JSON.stringify([owner, session, id]);
    const active = this.active;
    return {
      cancel(id: RequestId) {
        active.get(key(id))?.abort();
      },
      begin(id: RequestId) {
        const name = key(id);
        if (active.has(name)) throw new Error('Duplicate active request ID');
        const controller = new AbortController();
        active.set(name, controller);
        return {
          signal: controller.signal,
          [Symbol.dispose]() {
            active.delete(name);
          }
        };
      }
    };
  }
}
