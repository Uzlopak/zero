import { lookup } from 'node:dns/promises';
import { isIP } from 'node:net';
import { MIMEType } from 'node:util';
import sniffEncoding from 'html-encoding-sniffer';
import { Agent } from 'undici';
import ipaddr from 'ipaddr.js';

export function checkedAddresses(addresses: string[]) {
  if (
    !addresses.length ||
    addresses.some((address) => {
      const ip = ipaddr.process(address);
      return ip.range() !== 'unicast' || (ip.kind() === 'ipv6' && !ip.match(ipaddr.parse('2000::'), 3));
    })
  )
    throw new Error('Only public network addresses are allowed');
  return addresses;
}

export function publicUrl(raw: string): URL {
  const url = new URL(raw);
  const host = url.hostname.replace(/^\[|\]$/g, '').replace(/\.$/, '');
  if (
    !['http:', 'https:'].includes(url.protocol) ||
    url.username ||
    url.password ||
    url.port ||
    /(^|\.)(localhost|local|internal|onion)$/.test(host) ||
    raw.length > 4096
  )
    throw new Error('Use a public HTTP(S) URL without credentials or a custom port');
  if (isIP(host)) checkedAddresses([host]);
  url.hash = '';
  return url;
}

async function boundedBytes(response: Response, limit: number) {
  if (!response.ok || !response.body) {
    await response.body?.cancel();
    throw new Error('HTTP ' + response.status);
  }
  const reader = response.body.getReader();
  const chunks: Uint8Array[] = [];
  let length = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) return Buffer.concat(chunks, length);
      length += value.length;
      if (length > limit) throw new Error('Response exceeds byte limit of ' + limit);
      chunks.push(value);
    }
  } finally {
    await reader.cancel().catch(() => {});
  }
}

export async function boundedText(response: Response, limit: number): Promise<string> {
  const bytes = await boundedBytes(response, limit);
  try {
    // Replacement characters could silently change a source URL or model value.
    return new TextDecoder('utf-8', { fatal: true }).decode(bytes);
  } catch {
    throw new Error('Invalid UTF-8 response from backend');
  }
}

export type DocumentBody = { url: string; type: string; body: string };

async function fetchResponse(url: URL, init: RequestInit & { signal: AbortSignal }) {
  init.signal.throwIfAborted();
  const response = await globalThis.fetch(url, init);
  if (init.signal.aborted) {
    void response.body?.cancel().catch(() => {});
    init.signal.throwIfAborted();
  }
  return response;
}

export async function readPublic(
  raw: string,
  parent: AbortSignal,
  timeout = 15000,
  allowed?: (url: URL) => boolean
): Promise<DocumentBody> {
  const signal = AbortSignal.any([parent, AbortSignal.timeout(timeout)]);
  let url = publicUrl(raw);
  for (let hop = 0; hop <= 5; hop++) {
    signal.throwIfAborted();
    if (allowed && !allowed(url)) throw new Error('URL outside the requested source scope');
    // Resolve inside the connector. The socket receives only checked IPs, while
    // fetch retains the URL hostname for the Host header and TLS verification.
    const dispatcher = new Agent({
      connect: {
        lookup(host, options, callback) {
          lookup(host, { all: true, verbatim: false })
            .then((rows) => {
              checkedAddresses(rows.map((row) => row.address));
              const first = rows[0];
              if (options.all) callback(null, rows);
              else callback(null, first.address, first.family);
            })
            .catch((error) => callback(error, '', 0));
        }
      }
    });
    try {
      const init = {
        dispatcher,
        signal,
        redirect: 'manual' as const,
        headers: {
          'user-agent': 'Zero-Web-Tools/0.1',
          accept: 'text/html, text/markdown, text/plain, application/xhtml+xml'
        }
      };
      const response = await fetchResponse(url, init);
      const location = response.headers.get('location');
      if ([301, 302, 303, 307, 308].includes(response.status) && location) {
        await response.body?.cancel();
        url = publicUrl(new URL(location, url).href);
        continue;
      }
      const contentType = response.headers.get('content-type') ?? '';
      const type = contentType.split(';')[0].trim().toLowerCase();
      if (
        response.ok &&
        !['text/html', 'application/xhtml+xml', 'text/plain', 'text/markdown'].includes(type)
      ) {
        await response.body?.cancel();
        throw new Error('Unsupported content type: ' + (type || 'missing'));
      }
      const bytes = await boundedBytes(response, 2 * 1024 * 1024);
      signal.throwIfAborted();
      const charset = new MIMEType(contentType).params.get('charset') ?? undefined;
      // Plain text may begin with an XML example. Only a byte-order mark
      // can override its transport charset, never a declaration in the text.
      const sample = type === 'text/plain' || type === 'text/markdown' ? bytes.subarray(0, 3) : bytes;
      const encoding = sniffEncoding(sample, {
        transportLayerEncodingLabel: charset,
        defaultEncoding: 'UTF-8',
        xml: type === 'application/xhtml+xml'
      });
      return { url: url.href, type, body: new TextDecoder(encoding).decode(bytes) };
    } finally {
      await dispatcher.destroy();
    }
  }
  throw new Error('Redirect limit exceeded');
}

export async function backend(url: URL, signal: AbortSignal, init: RequestInit = {}) {
  const response = await fetchResponse(url, { ...init, signal, redirect: 'error' });
  const body = await boundedText(response, 2 * 1024 * 1024);
  signal.throwIfAborted();
  try {
    const data = JSON.parse(body);
    if (data && typeof data === 'object' && !Array.isArray(data)) return data as Record<string, unknown>;
  } catch {
    /* Keep the backend response out of public errors. */
  }
  throw new Error('Invalid JSON response');
}

export async function mapLimit<T, R>(items: T[], fn: (item: T, index: number) => Promise<R>): Promise<R[]> {
  const result: R[] = [];
  let next = 0;
  await Promise.all(
    Array.from({ length: Math.min(3, items.length) }, async () => {
      while (next < items.length) {
        const index = next++;
        try {
          result[index] = await fn(items[index], index);
        } catch (error) {
          next = items.length;
          throw error;
        }
      }
    })
  );
  return result;
}

export function count(value: number | undefined, fallback: number, limit: number, name: string) {
  const n = value ?? fallback;
  if (!Number.isInteger(n) || n < 1 || n > limit)
    throw new Error(name + ' must be an integer from 1 to ' + limit);
  return n;
}
export function reason(error: unknown): string {
  return error instanceof Error ? error.message : 'Request failed';
}
