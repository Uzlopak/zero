import timers from 'node:timers/promises';

const transient = new Set([408, 429, 500, 502, 503, 504]);
const connectionErrors = new Set([
  'ECONNRESET',
  'ETIMEDOUT',
  'EAI_AGAIN',
  'UND_ERR_SOCKET',
  'UND_ERR_CONNECT_TIMEOUT'
]);

export function retryAfter(response: Response) {
  const value = response.headers.get('retry-after');
  if (!value) return;
  if (/^\d{1,9}$/.test(value)) {
    const seconds = Number(value);
    return { ms: seconds * 1000, label: seconds + (seconds === 1 ? ' second' : ' seconds') };
  }
  // Accept canonical HTTP dates only. Arbitrary header text is private.
  const date = new Date(value);
  if (Number.isFinite(date.getTime()) && date.toUTCString() === value)
    return { ms: Math.max(0, date.getTime() - Date.now()), label: value };
}

function transientConnection(error: unknown) {
  if (!(error instanceof TypeError)) return false;
  const code = (error.cause as NodeJS.ErrnoException | undefined)?.code;
  return !!code && connectionErrors.has(code);
}

// Only retry bodyless reads before consuming a response. Reuse the caller's
// dispatcher, redirect policy and signal across attempts and delays.
export async function fetchResponse(url: URL, init: RequestInit & { signal: AbortSignal }) {
  const { signal } = init;
  const retries = (init.method ?? 'GET') === 'GET' && init.body == null ? 2 : 0;
  for (let attempt = 0; ; attempt++) {
    signal.throwIfAborted();
    let wait = 200 * 2 ** attempt;
    let response: Response | undefined;
    try {
      response = await globalThis.fetch(url, init);
    } catch (error) {
      signal.throwIfAborted();
      if (attempt >= retries || !transientConnection(error)) throw error;
    }
    if (response) {
      if (!signal.aborted) {
        if (attempt >= retries || !transient.has(response.status)) return response;
        if (response.headers.has('retry-after')) {
          const hint = retryAfter(response);
          if (!hint || hint.ms > 2000) return response;
          wait = Math.max(wait, hint.ms);
        }
      }
      discardBody(response);
      signal.throwIfAborted();
    }
    try {
      await timers.setTimeout(wait, undefined, { signal });
    } catch (error) {
      signal.throwIfAborted();
      throw error;
    }
  }
}

// Never wait for an upstream connection to finish closing.
export function discardBody(response: Response) {
  void response.body?.cancel().catch(() => {});
}
