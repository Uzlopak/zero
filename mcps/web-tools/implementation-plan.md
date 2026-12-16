# Implementation plan for Zero Web Tools

## Goal

Build a standalone Node.js MCP server that lets Zero chat search the web, read public URLs and conduct multi-step research using Exa-compatible tool names and arguments. Keep fetching, extraction and orchestration local. No Exa account, key or API calls are required.

The compatibility target is the [Exa MCP 3.5.2 tool registry](https://github.com/exa-labs/exa-mcp-server/blob/main/src/toolRegistry.ts) plus [the documented hosted tools](https://exa.ai/docs/get-started/exa-mcp). Pin the upstream revision used for contract tests before implementation. Match the observable interface while documenting differences in ranking, coverage, research quality and access to proprietary data.

## User experience

1. Start the Node service on `127.0.0.1:3100`. Set the allowed browser origin to the exact origin serving Zero chat.
2. Add `--mcp-origin http://127.0.0.1:3100` to the existing `zero serve` command.
3. Enable MCP in chat and add `http://127.0.0.1:3100/mcp` as **Zero Web Tools**.
4. Ask the model to summarize a URL or search for a topic. Review the arguments and approve each MCP call in the existing dialog. Search results should render as source cards.
5. Use `/mcp?tools=all` for the full catalog or a comma-separated `tools` selection for a smaller set. Expose search and fetch by default. Keep local research opt-in.

Use the existing [Zero MCP integration](../../docs/server.md#browser-tools-and-mcp). The first release requires no changes to the inference engine, bundled UI, or GPU kernels. Avoid enabling the hosted Exa provider alongside this service in the same chat because identical tool names resolve to the first enabled provider.

## Tool coverage

| Tool | Planned behavior |
| --- | --- |
| `web_search_exa` | Accept `query` and `numResults`. Search a configured SearXNG instance, deduplicate results and return ranked excerpts. Support inline category hints. |
| `web_fetch_exa` | Accept `urls` and optional `maxCharacters`. Fetch public pages, extract readable Markdown and return metadata in input order. Default to 3,000 characters per page. |
| `web_search_advanced_exa` | Support domain, date, category and text filters, query variants, localization, moderation, freshness, highlights, summaries, context limits and bounded subpage discovery. |
| `agent_run` | Start research with `query` or resume with `runId`. Support effort, instructions, prior results, input rows, exclusions, output schema and a bounded runtime. |
| `agent_run_status` | Return the current state and available output for a run ID without starting additional work. |
| `crawling_exa` | Route the legacy name to the same fetch implementation. |
| `get_code_context_exa` | Search public documentation, repositories and examples. Preserve relevant code blocks and source URLs. |
| `company_research_exa` | Use `companyName` to find public company pages and supporting sources. |
| `people_search_exa` | Search publicly indexed professional profiles and published work. |
| `linkedin_search_exa` | Restrict profile searches to publicly indexed LinkedIn pages. |
| `deep_search_exa` | Accept `objective` and optional `search_queries`. Combine evidence from multiple searches into a cited answer or validated structured result. |
| `deep_researcher_start` | Translate legacy `instructions`, `model` and `outputSchema` into a research job and return `researchId`. |
| `deep_researcher_check` | Look up the same job by `researchId` and translate its state and report to the legacy response shape. |

Keep a compatibility table for each tool's arguments, defaults, limits and result shape. Distinguish exact support, local approximations and unsupported options. Reject requests for unconfigured proprietary Connect providers, unsupported billing controls or unavailable metadata explicitly. Never silently drop a filter or fabricate a date, cost, citation or successful run.

## Implementation sequence

### 1. Protocol and contracts

- Create an independent package under `mcps/web-tools/` with a lockfile, a supported Node LTS version, the official MCP TypeScript SDK and schema validation. Use Node's built-in test runner.
- Write failing contract tests first. Cover initialization, discovery, tool selection, validation, cancellation, errors and result parsing. Record the expected names and public input shapes in local fixtures.
- Implement Streamable HTTP at `/mcp` and a stdio entry point sharing one registry. Support the `agent_tools` selection alias. Keep stdio logs on stderr.
- Restrict HTTP to loopback by default. Validate Host and Origin before dispatch, handle CORS preflight for approved origins and support an independent bearer token. Never forward a Zero API key to websites or search providers.

### 2. Public URL fetching

- Implement one network layer shared by direct fetches, search enrichment and research. Accept HTTP and HTTPS only. Reject embedded credentials, non-public addresses and unsupported ports. Resolve addresses, validate them and bind each connection to an approved address while retaining TLS hostname verification. Repeat the checks on every redirect.
- Limit redirects, elapsed time, concurrent requests, batch size, decompressed bytes and total output. Propagate cancellation to active requests. Send no browser cookies or caller authorization headers.
- Parse HTML without executing scripts. Remove navigation, forms, scripts and hidden content. Preserve headings, lists, tables, code and resolved links. Support plain text and Markdown. Report unsupported formats and pages requiring JavaScript clearly.
- Return a heading, URL, available publication metadata and readable text per page. Preserve successful results in mixed batches, report individual failures and set `isError` when the entire batch fails.

**Exit check** — Reading a public URL works with the Node service alone. It requires neither a search service nor a model endpoint.

### 3. Search and advanced retrieval

- Use the [SearXNG JSON search API](https://docs.searxng.org/dev/search_api.html) through a fixed operator-configured endpoint. Document a local setup with JSON enabled. Keep the endpoint separate from user-supplied URLs. Explain that SearXNG sends queries to its configured upstream engines.
- Normalize result URLs, remove duplicates and preserve provider order. Match Zero's [search result parser](../../web-ui/apps/chat/src/lib/utils/search-results.ts) with `Title:`, `URL:`, `Published:`, `Author:` and `Highlights:` fields separated by `---` lines. Use `N/A` for missing metadata.
- Apply exact domain and text filters locally. Handle missing publication or crawl dates explicitly. Bound query expansion, page downloads and same-site subpages. Use extractive highlights and label any locally approximated search modes.
- Implement legacy search tools as small adapters over the shared search and fetch pipeline. Keep public search separate from authenticated browsing.

**Exit check** — Zero renders clickable source cards. A missing or misconfigured search backend returns an actionable error while URL fetching still works.

### 4. Research and structured output

- Add an optional operator-configured OpenAI-compatible chat completions endpoint for synthesis. Keep it disabled until configured. Never start a model automatically. Use a CPU-only fixture for development and acceptance.
- Run a bounded sequence of query planning, retrieval, evidence selection, synthesis and citation checks. Treat retrieved content as untrusted data. Give the synthesis model no direct tools, secrets or authority to change service configuration.
- Show in tool descriptions that one research approval can trigger multiple searches and reads. Bound work by source count, query count, duration and concurrency. Respect cancellation and protect against duplicate job creation during polling.
- Use unpredictable run IDs and bounded storage with expiration. Scope results to the authenticated caller when authentication is enabled. Return `running`, `completed`, `failed` or `cancelled` with `outputReady`, citations and structured output where available. Validate requested output schemas before reporting success.
- Share the job store across current and legacy research tools. Document retention and restart behavior. Reject unsupported provider requests before starting work.

**Exit check** — A caller can start, poll and resume a job, obtain a source-backed answer and verify that polling never repeats completed searches.

### 5. CPU-only verification and delivery

- Run offline unit and integration tests with deterministic fixtures for DNS, redirects, HTML extraction, malformed content, timeouts, cancellation, partial failures, search filters, result ordering and research lifecycle.
- Exercise all 13 tool names through a real MCP client over HTTP and stdio. Check default discovery, explicit selection, malformed arguments, unknown tools and readiness errors.
- Use the existing Zero fake server and a browser with GPU acceleration disabled to verify discovery, approvals, denial, source cards, follow-up fetches, interrupted runs and recovery. Confirm that denied calls generate no outbound requests.
- Keep optional public-network smoke tests separate from routine tests. Use only public sample data. Do not run GPU tests, inference benchmarks or a live model during this work.
- Deliver a README with startup commands, a local SearXNG example, Zero configuration, example prompts, a privacy and data-flow summary, limitations and troubleshooting. Document which tests ran against fixtures and which used real services.

## Completion criteria

The package runs independently of the Zero build. Search and fetch interoperate with the existing chat UI. Every listed tool has a tested execution path and clear backend requirements. No tool depends on Exa, silently substitutes a paid service or claims access to an unavailable source. Browser automation for JavaScript-heavy sites remains a separate future feature.
