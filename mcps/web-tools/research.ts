import { Jobs } from './jobs.ts';
import { count, publicUrl } from './network.ts';
import { metadataLabel } from './pages.ts';
import { phrase } from './search-options.ts';
import { Search } from './search.ts';
import { complete, outputValidator, synthesize, type Json, type Model } from './synthesis.ts';

type Request = {
  query?: string;
  objective?: string;
  instructions?: string;
  runId?: string;
  researchId?: string;
  previousRunId?: string;
  budget?: { maxCostDollars?: number; maxDurationSeconds?: number };
  dataSources?: { provider: string }[];
  systemPrompt?: string;
  input?: Json;
  model?: string;
  effort?: string;
  outputSchema?: Json;
  structuredOutput?: boolean;
  numResults?: number;
  search_queries?: string[];
  type?: string;
  highlightMaxCharacters?: number;
};
const levels: Record<string, number> = {
  minimal: 1,
  low: 2,
  medium: 3,
  high: 4,
  xhigh: 5,
  ultra: 6,
  auto: 3
};

// Saved grounding is an open JSON field. Only local citation records can
// supply public planning hints. Preserve sparse IDs and first-use order.
function sourceHints(grounding: unknown) {
  if (!Array.isArray(grounding)) return;
  const seen = new Set<number>();
  const hints: { id: number; title: string; host: string }[] = [];
  for (const source of grounding) {
    const id = source?.id;
    if (!Number.isSafeInteger(id) || id < 1 || seen.has(id) || typeof source.url !== 'string') continue;
    let host: string;
    try {
      host = publicUrl(source.url).hostname;
    } catch {
      continue;
    }
    seen.add(id);
    hints.push({ id, title: metadataLabel(source.title) || host, host });
  }
  return hints.length ? hints : undefined;
}

export async function research(
  name: string,
  args: Request,
  owner: string,
  jobs: Jobs,
  search: Search,
  model: Model | undefined,
  signal: AbortSignal,
  onRunStarted?: (id: string) => void | Promise<void>
) {
  signal.throwIfAborted();
  if (name === 'deep_researcher_check') {
    const state = jobs.get(owner, args.researchId!);
    return {
      researchId: state.id,
      status: state.status,
      report: state.output?.text,
      parsedOutput: state.output?.structured,
      grounding: state.output?.grounding,
      error: state.error
    };
  }
  if (name === 'agent_run_status') return jobs.get(owner, args.runId!);
  if (args.runId) {
    if (Object.keys(args).length !== 1) throw new Error('A continuation accepts only runId');
    return jobs.wait(owner, args.runId, signal);
  }
  const query = phrase(args.query ?? args.objective ?? args.instructions ?? '', 'research objective', 8000);
  if (args.budget?.maxCostDollars !== undefined)
    throw new Error('This backend cannot enforce maxCostDollars');
  if (args.dataSources?.some((s) => s.provider !== 'searxng'))
    throw new Error('Only the searxng provider is configured');
  const ms = count(args.budget?.maxDurationSeconds, 120, 600, 'maxDurationSeconds') * 1000;
  const effort =
    args.effort ??
    (args.model === 'research-pro' || args.type === 'deep-reasoning'
      ? 'high'
      : args.model === 'research'
        ? 'medium'
        : 'low');
  const breadth = levels[effort];
  const n = count(args.numResults, name === 'deep_search' ? 8 : breadth * 2, 20, 'numResults');
  const limit = count(args.highlightMaxCharacters, 4000, 10000, 'highlightMaxCharacters');
  const outputSchema = args.outputSchema ?? (args.structuredOutput ? { type: 'object' } : undefined);
  const validate = outputValidator(outputSchema);
  const prior = args.previousRunId ? jobs.get(owner, args.previousRunId) : undefined;
  if (prior && !prior.outputReady) throw new Error('previousRunId must be complete');
  const previousSources = sourceHints(prior?.output?.grounding);
  if (prior && !prior.output?.text?.trim() && prior.output?.structured == null && !previousSources)
    throw new Error('previousRunId has no report or sources to continue');
  if (!model || !search.endpoint) throw new Error('Research requires MODEL_URL and SEARXNG_URL');
  if ((args.search_queries?.length ?? 0) > 5) throw new Error('At most five search_queries');
  const supplied = args.search_queries?.map((q) => phrase(q, 'search_queries', 200));
  const work = async (abort: AbortSignal) => {
    const queries = new Set(supplied);
    if (!queries.size) {
      const plan = await complete(
        model,
        'Plan web research. Return {"queries":["short query"]} with up to ' +
          breadth +
          ' distinct public search terms.' +
          (previousSources?.length
            ? ' Use previousSources to resolve earlier citations by ID, title or host.'
            : ''),
        { query, previousSources },
        abort
      );
      if (
        !Array.isArray(plan.queries) ||
        !plan.queries.length ||
        plan.queries.some((q) => typeof q !== 'string')
      )
        throw new Error('Invalid research plan');
      for (const candidate of plan.queries) {
        queries.add(phrase(candidate, 'planned query', 500));
        if (queries.size === breadth) break;
      }
    }
    const [primary, ...additionalQueries] = queries;
    const sources = await search.find(
      'deep_search',
      {
        query: primary,
        additionalQueries,
        numResults: n,
        enableHighlights: true,
        highlightsMaxCharacters: limit,
        highlightsNumSentences: 30,
        highlightsQuery: query
      },
      abort
    );
    return synthesize(
      model,
      sources,
      {
        query,
        effort,
        input: args.input,
        previousReport: prior?.output?.text,
        previousStructured: prior?.output?.structured,
        previousSources,
        instructions: args.systemPrompt,
        outputSchema,
        structuredOutput: !!outputSchema
      },
      validate,
      abort
    );
  };
  if (name === 'deep_search') return work(signal);
  const id = jobs.start(owner, ms, work);
  if (name === 'deep_researcher_start') return { researchId: id, status: 'running' };
  // The job already exists. A closed or stalled progress channel must
  // never turn that success into an error that invites a duplicate run.
  if (onRunStarted) void Promise.try(onRunStarted, id).catch(() => {});
  return jobs.wait(owner, id, signal);
}
