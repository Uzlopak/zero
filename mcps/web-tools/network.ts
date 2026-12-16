import { lookup } from 'node:dns/promises';
import { isIP } from 'node:net';
import { MIMEType } from 'node:util';
import sniffEncoding from 'html-encoding-sniffer';
import { Agent } from 'undici';
import ipaddr from 'ipaddr.js';

// A rejected destination must also be excluded from search excerpt fallback.
export class DestinationError extends Error {}

export function checkedAddresses(addresses: string[]) {
  if (
    !addresses.length ||
    addresses.some((address) => {
      const ip = ipaddr.process(address);
      return ip.range() !== 'unicast' || (ip.kind() === 'ipv6' && !ip.match(ipaddr.parse('2000::'), 3));
    })
  )
    throw new DestinationError('Only public network addresses are allowed');
  return addresses;
}

export function publicUrl(raw: string, base?: URL): URL {
  return resolvePublicLink(raw, base).target;
}

export function resolvePublicLink(raw: string, base?: string | URL) {
  // URL would silently join split hosts and paths, or replace a lone surrogate.
  if (!raw.isWellFormed() || /[\r\n\t]/.test(raw.trim())) throw new DestinationError('Malformed URL');
  const url = URL.parse(raw, base);
  if (!url) throw new DestinationError('Invalid URL');
  const host = url.hostname.replace(/^\[|\]$/g, '').replace(/\.$/, '');
  if (
    !['http:', 'https:'].includes(url.protocol) ||
    url.username ||
    url.password ||
    url.port ||
    /(^|\.)(localhost|local|internal|onion)$/.test(host)
  )
    throw new DestinationError('Use a public HTTP(S) URL without credentials or a custom port');
  if (isIP(host)) checkedAddresses([host]);
  // Keep the fragment for readers, but never send it in a document request.
  const href = url.href;
  url.hash = '';
  // Search hands the serialized URL to the next fetch. Apply the limit
  // to that exact address, after percent encoding and fragment removal.
  if (url.href.length > 4096)
    throw new DestinationError('Request URL exceeds 4096 characters after encoding');
  return { href, target: url };
}

export class ResponseError extends Error {}

// Stream cancellation starts synchronously, but the upstream cleanup can
// reject or stall after the response status has already decided the outcome.
export function discardBody(response: Response) {
  void response.body?.cancel().catch(() => {});
}

async function boundedBytes(response: Response, limit: number) {
  // No caller requests byte ranges. Even a fragment that parses as JSON
  // cannot establish that the provider sent a complete answer.
  if (response.status === 206) {
    discardBody(response);
    throw new ResponseError('HTTP 206 Partial Content');
  }
  if (!response.ok || !response.body) {
    discardBody(response);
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
      if (length > limit) throw new ResponseError('Response exceeds byte limit of ' + limit);
      chunks.push(value);
    }
  } catch (error) {
    void reader.cancel().catch(() => {});
    throw error;
  } finally {
    reader.releaseLock();
  }
}

export async function boundedText(response: Response, limit: number): Promise<string> {
  const bytes = await boundedBytes(response, limit);
  try {
    // Replacement characters could silently change a source URL or model value.
    return new TextDecoder('utf-8', { fatal: true }).decode(bytes);
  } catch {
    throw new ResponseError('Invalid UTF-8 response');
  }
}

export type DocumentBody = { url: string; type: string; body: string };

export async function fetchResponse(url: URL, init: RequestInit & { signal: AbortSignal }) {
  init.signal.throwIfAborted();
  const response = await globalThis.fetch(url, init);
  if (init.signal.aborted) {
    discardBody(response);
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
  const visited = new Set<string>();
  for (let hop = 0; hop <= 5; hop++) {
    signal.throwIfAborted();
    if (allowed && !allowed(url)) throw new DestinationError('URL outside the requested source scope');
    if (visited.has(url.href)) throw new Error('Redirect loop detected');
    visited.add(url.href);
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
        discardBody(response);
        url = publicUrl(location, url);
        continue;
      }
      const contentType = response.headers.get('content-type') ?? '';
      const type = contentType.split(';')[0].trim().toLowerCase();
      if (
        response.ok &&
        !['text/html', 'application/xhtml+xml', 'text/plain', 'text/markdown'].includes(type)
      ) {
        discardBody(response);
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
    } catch (error) {
      // Native fetch wraps the connector's DNS refusal in a TypeError.
      if (error instanceof Error && error.cause instanceof DestinationError) throw error.cause;
      throw error;
    } finally {
      await dispatcher.destroy();
    }
  }
  throw new Error('Redirect limit exceeded');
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
