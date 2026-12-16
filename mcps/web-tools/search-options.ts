import { domainToASCII } from 'node:url';
import { count } from './network.ts';
import { exceedsCharacters, truncate } from './text.ts';

export const maxPageReads = 30;

export interface SearchOptions {
  query: string;
  numResults?: number;
  category?: string;
  type?: string;
  additionalQueries?: string[];
  includeDomains?: string[];
  excludeDomains?: string[];
  startPublishedDate?: string;
  endPublishedDate?: string;
  startCrawlDate?: string;
  endCrawlDate?: string;
  includeText?: string[];
  excludeText?: string[];
  moderation?: boolean;
  userLocation?: string;
  textMaxCharacters?: number;
  contextMaxCharacters?: number;
  enableSummary?: boolean;
  summaryQuery?: string;
  enableHighlights?: boolean;
  highlightsQuery?: string;
  highlightsMaxCharacters?: number;
  highlightsNumSentences?: number;
  highlightsPerUrl?: number;
  maxAgeHours?: number;
  livecrawlTimeout?: number;
  subpages?: number;
  subpageTarget?: string[];
}

export function phrase(value: string, name = 'query', limit = 2000) {
  if (!value?.trim() || exceedsCharacters(value, limit))
    throw new Error(name + ' must contain 1 to ' + limit + ' characters');
  return value.trim();
}

function domain(value: string) {
  // Match URL.hostname's IDN encoding. Reject URL syntax before conversion
  // because domainToASCII can silently discard a path or query.
  const name = value.replace(/[。．｡]/g, '.').replace(/\.$/, '');
  const host = /[\s%/\\?#@:]/.test(name) || !name.includes('.') ? '' : domainToASCII(name);
  if (
    host.length > 253 ||
    host.split('.').some((label) => !/^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/.test(label))
  )
    throw new Error('Invalid domain filter: ' + truncate(value, 100));
  return host;
}

export function validDate(date: string) {
  return (
    /^\d{4}-\d{2}-\d{2}$/.test(date) &&
    Number.isFinite(Date.parse(date)) &&
    new Date(date).toISOString().slice(0, 10) === date
  );
}

export function publicationDate(value: string) {
  const date = value.slice(0, 10);
  if (!validDate(date)) return '';
  if (value === date) return date;
  const time = value.slice(10);
  // Date.parse accepts out-of-range offsets in space-separated timestamps.
  const clock =
    /^[T ](?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d(?:\.\d+)?)?(?:Z|[+-](?:[01]\d|2[0-3]):?[0-5]\d)?$/i;
  return clock.test(time) ? date : '';
}

export function parseOptions(tool: string, args: SearchOptions) {
  const options = { ...args };
  let query = phrase(args.query);
  const inline = /(?<!\S)category:(company|publication|news|personal\s*site|people)(?!\S)/i.exec(query);
  if (inline && tool === 'web_search') {
    options.category = inline[1].toLowerCase().replace(/^personal\s*site$/, 'personal site');
    const before = query.slice(0, inline.index).trimEnd();
    const after = query.slice(inline.index + inline[0].length).trimStart();
    query = phrase(before + ' ' + after);
  }
  let defaultCount = 10;
  if (tool === 'linkedin_search') {
    options.includeDomains = ['linkedin.com'];
    query += ' site:linkedin.com/in';
    defaultCount = 5;
  }
  if (tool === 'people_search') {
    options.category = 'people';
    defaultCount = 5;
  }
  if (tool === 'company_research') {
    options.category = 'company';
    defaultCount = 3;
  }
  if (tool === 'get_code_context') {
    query += ' documentation code examples';
    defaultCount = 8;
  }
  const numResults = count(args.numResults, defaultCount, 100, 'numResults');
  for (const key of [
    'includeDomains',
    'excludeDomains',
    'includeText',
    'excludeText',
    'additionalQueries',
    'subpageTarget'
  ] as const) {
    const values = options[key];
    if (!values) continue;
    if (values.length > (key === 'additionalQueries' ? 5 : 20)) throw new Error('Too many entries in ' + key);
    options[key] = values.length ? values.map((v) => phrase(v, key, 500)) : undefined;
  }
  const includes = options.includeDomains?.map(domain) ?? [];
  const excludes = options.excludeDomains?.map(domain) ?? [];
  const allowedHost = (url: URL) => {
    const host = url.hostname.replace(/\.$/, '');
    const matches = (d: string) => host === d || host.endsWith('.' + d);
    return (
      (options.category !== 'github' || matches('github.com')) &&
      (!includes.length || includes.some(matches)) &&
      !excludes.some(matches)
    );
  };
  const allowedResult = (url: URL) => {
    if (!allowedHost(url)) return false;
    if (options.category === 'pdf') return /\.pdf$/i.test(url.pathname);
    if (tool === 'linkedin_search')
      return (
        /^\/in\/[^/]+(?:\/[a-z]{2})?\/?$/i.test(url.pathname) ||
        /^\/pub\/(?!dir\/)[^/]+(?:\/[a-f0-9]+){3}\/?$/i.test(url.pathname)
      );
    return true;
  };
  if (args.startCrawlDate !== undefined || args.endCrawlDate !== undefined)
    throw new Error('SearXNG does not expose a reliable crawl date');
  for (const date of [args.startPublishedDate, args.endPublishedDate]) {
    if (date !== undefined && !validDate(date)) throw new Error('Invalid publication date. Use YYYY-MM-DD');
  }
  if (args.startPublishedDate && args.endPublishedDate && args.startPublishedDate > args.endPublishedDate)
    throw new Error('Publication date bounds are reversed');
  if (args.userLocation !== undefined && !/^[a-z]{2}$/i.test(args.userLocation))
    throw new Error('userLocation needs a two-letter country code');
  if (args.subpages !== undefined) count(args.subpages, 1, 10, 'subpages');
  if (options.subpageTarget && !args.subpages) throw new Error('subpageTarget requires subpages');
  if (args.summaryQuery !== undefined && !args.enableSummary)
    throw new Error('summaryQuery requires enableSummary');
  if (args.highlightsPerUrl !== undefined)
    throw new Error('Use highlightsMaxCharacters instead of highlightsPerUrl');
  if (args.highlightsNumSentences !== undefined)
    count(args.highlightsNumSentences, 1, 30, 'highlightsNumSentences');
  if (
    !args.enableHighlights &&
    [args.highlightsQuery, args.highlightsNumSentences, args.highlightsMaxCharacters].some(
      (v) => v !== undefined
    )
  )
    throw new Error('Highlight options require enableHighlights');
  if (args.maxAgeHours !== undefined && args.maxAgeHours < 0)
    throw new Error('maxAgeHours cannot be negative');
  const livecrawlTimeout = count(args.livecrawlTimeout, 15000, 30000, 'livecrawlTimeout');
  const contextMaxCharacters = count(args.contextMaxCharacters, 100000, 100000, 'contextMaxCharacters');
  const highlightsMaxCharacters = count(args.highlightsMaxCharacters, 1200, 10000, 'highlightsMaxCharacters');
  const short = args.type !== undefined && args.type !== 'auto';
  const retrieval = (
    [
      'includeText',
      'excludeText',
      'subpages',
      'enableSummary',
      'textMaxCharacters',
      'maxAgeHours',
      'livecrawlTimeout',
      'enableHighlights'
    ] as const
  ).filter((key) => options[key] !== undefined && options[key] !== false);
  if (short && retrieval.length)
    throw new Error('Search type ' + args.type + ' cannot use ' + retrieval.join(', ') + '. Use type auto.');
  const fetchPages =
    retrieval.length > 0 || tool === 'get_code_context' || (tool === 'web_search_advanced' && !short);
  if (fetchPages && numResults * (1 + (args.subpages ?? 0)) > maxPageReads)
    throw new Error('At most ' + maxPageReads + ' page reads per call');
  const textMaxCharacters = count(args.textMaxCharacters, 3000, 50000, 'textMaxCharacters');
  return {
    ...options,
    query,
    allowedHost,
    allowedResult,
    numResults,
    fetchPages,
    livecrawlTimeout,
    contextMaxCharacters,
    highlightsMaxCharacters,
    research: tool === 'deep_search',
    textMaxCharacters,
    showText: fetchPages && ((!args.enableHighlights && !args.enableSummary) || !!args.textMaxCharacters)
  };
}
export type Options = ReturnType<typeof parseOptions>;
