import { count } from './network.ts';
import { truncate } from './text.ts';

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
  if (!value?.trim() || value.length > limit)
    throw new Error(name + ' must contain 1 to ' + limit + ' characters');
  return value.trim();
}

function domain(value: string) {
  const host = value.toLowerCase().trim().replace(/\.$/, '');
  if (!/^[a-z0-9-]+(?:\.[a-z0-9-]+)+$/.test(host))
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

export function parseOptions(tool: string, args: SearchOptions) {
  const options = { ...args };
  let query = phrase(args.query);
  const inline = /\bcategory:(company|publication|news|personal site|people)\b/i.exec(query);
  if (inline && tool === 'web_search') {
    options.category = inline[1].toLowerCase();
    query = phrase(query.replace(inline[0], ''));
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
  const includes = options.includeDomains?.map(domain) ?? [];
  const excludes = options.excludeDomains?.map(domain) ?? [];
  const allowed = (host: string) => {
    const matches = (d: string) => host === d || host.endsWith('.' + d);
    return (
      (options.category !== 'github' || matches('github.com')) &&
      (!includes.length || includes.some(matches)) &&
      !excludes.some(matches)
    );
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
  for (const [key, values] of Object.entries(options)) {
    if (Array.isArray(values)) {
      if (values.length > (key === 'additionalQueries' ? 5 : 20))
        throw new Error('Too many entries in ' + key);
      values.forEach((v) => phrase(v, key, 500));
    }
  }
  if (args.subpages !== undefined) count(args.subpages, 1, 10, 'subpages');
  if (args.subpageTarget && !args.subpages) throw new Error('subpageTarget requires subpages');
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
  const needText = !!(
    args.includeText ||
    args.excludeText ||
    args.subpages ||
    args.enableSummary ||
    args.textMaxCharacters ||
    args.maxAgeHours !== undefined ||
    args.livecrawlTimeout ||
    args.enableHighlights
  );
  if (short && needText) throw new Error('Use type auto for page retrieval');
  const fetchPages = needText || tool === 'get_code_context' || (tool === 'web_search_advanced' && !short);
  if (fetchPages && numResults * (1 + (args.subpages ?? 0)) > maxPageReads)
    throw new Error('At most ' + maxPageReads + ' page reads per call');
  const textMaxCharacters = count(args.textMaxCharacters, 3000, 50000, 'textMaxCharacters');
  return {
    ...options,
    query,
    allowed,
    numResults,
    fetchPages,
    livecrawlTimeout,
    contextMaxCharacters,
    highlightsMaxCharacters,
    textMaxCharacters,
    showText: fetchPages && ((!args.enableHighlights && !args.enableSummary) || !!args.textMaxCharacters)
  };
}
export type Options = ReturnType<typeof parseOptions>;
