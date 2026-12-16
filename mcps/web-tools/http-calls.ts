import { randomUUID } from 'node:crypto';
import { isInitializeRequest, type McpHttpHandler, type RequestId } from '@modelcontextprotocol/server';

const sessionHeader = 'mcp-session-id';

// A legacy HTTP cancellation arrives on a separate POST. Give each client
// its own request ID namespace without retaining idle sessions or transports.
export function withSessionIds(handler: McpHttpHandler): Pick<McpHttpHandler, 'fetch'> {
  return {
    async fetch(request, options) {
      if (
        request.method !== 'POST' ||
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
      if (response.ok && isInitializeRequest(parsedBody)) response.headers.set(sessionHeader, randomUUID());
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
