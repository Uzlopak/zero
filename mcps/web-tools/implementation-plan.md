# Zero Web Tools implementation plan

## Scope

Build a standalone MCP service in TypeScript for Node.js 26 in `mcps/web-tools/`. A user can paste a public URL into Zero chat, approve a read and ask questions about the page. Search and multi-step research are optional capabilities.

| Capability | Required components | Data leaving the service |
| --- | --- | --- |
| Read a URL | Node.js | A request to the destination and any approved redirect destinations |
| Search the web | A configured [SearXNG instance](https://docs.searxng.org/dev/search_api.html) | The query and selected filters go to SearXNG, which contacts its configured engines |
| Synthesize research | Search and an operator-configured chat completions endpoint | The objective, selected evidence and approved input rows go to the configured model |

No hosted account or commercial API key is required. Keep URL reading usable when search or synthesis is offline. Never start a model automatically or switch to an unconfigured provider. Interactive browsing, signed-in sessions and JavaScript rendering are outside this release.

## Connecting Zero chat

1. Start the service on `127.0.0.1:3100`. Set the allowed browser origin to the scheme, host and port serving Zero chat.
2. Add `--mcp-origin http://127.0.0.1:3100` to the existing `zero serve` command.
3. Enable MCP in chat and add `http://127.0.0.1:3100/mcp` as **Zero Web Tools**. Loopback refers to the browser's computer.
4. Select the tools for the conversation and approve each call through the [existing permission dialog](../../docs/server.md#browser-tools-and-mcp).

The default endpoint advertises only `web_search` and `web_fetch`. A comma-separated `?tools=` list replaces those defaults. Support `?tools=agent_tools` for the two agent tools and `?tools=all` for the full catalog. Reject unknown names, remove duplicates and keep discovery order stable. Enforce the selected set on both `tools/list` and `tools/call`. Selection narrows discovery within the operator's enabled set and cannot grant additional access.

## Tool catalog

| Tool and input schema | Behavior |
| --- | --- |
| [`web_search`](./schemas/web_search.schema.json) | Return ranked source cards. Use ten results by default. |
| [`web_fetch`](./schemas/web_fetch.schema.json) | Read URLs in input order. Return up to 3,000 characters per page by default. |
| [`web_search_advanced`](./schemas/web_search_advanced.schema.json) | Apply filters, expand queries and retrieve selected passages or subpages. |
| [`crawling`](./schemas/crawling.schema.json) | Share the complete `web_fetch` handler and limits. |
| [`get_code_context`](./schemas/get_code_context.schema.json) | Prioritize public repositories and technical documentation. Preserve fenced code and source links. |
| [`company_research`](./schemas/company_research.schema.json) | Return public company pages, filings and news with sources. |
| [`people_search`](./schemas/people_search.schema.json) | Find publicly indexed professional profiles and published work. |
| [`linkedin_search`](./schemas/linkedin_search.schema.json) | Restrict profile results to public LinkedIn URLs. |
| [`deep_search`](./schemas/deep_search.schema.json) | Combine multiple searches into a cited answer or structured response in one call. |
| [`agent_run`](./schemas/agent_run.schema.json) | Start research or continue waiting for an existing run. |
| [`agent_run_status`](./schemas/agent_run_status.schema.json) | Read a saved run without scheduling work. |
| [`deep_researcher_start`](./schemas/deep_researcher_start.schema.json) | Create a job in the shared store and return `researchId`. |
| [`deep_researcher_check`](./schemas/deep_researcher_check.schema.json) | Return the job state and completed report using `researchId`. |

## Runtime and project layout

Use **Node.js 26.x and native TypeScript** for the service, adapters, tests and maintenance scripts. Set `"type": "module"` and `"engines": { "node": "26.x" }` in the package manifest. Commit a lockfile. Start directly from the checked-in TypeScript sources after `npm ci`. No JavaScript generation, bundling, runtime loader or build directory is needed.

Follow [Node's native TypeScript rules](https://nodejs.org/api/typescript.html). Use explicit `.ts` extensions for local modules and `import type` for types. Use erasable syntax, avoiding enums, parameter properties, runtime namespaces, decorators and compiler-only aliases. Load the JSON files with `with { type: 'json' }` or read them relative to `import.meta.url`.

Use [Node's built-in `globalThis.fetch`](https://nodejs.org/api/globals.html#fetch) for all outbound HTTP requests, including page reads, SearXNG queries and model calls. Use `undici` only to configure the per-request connection dispatcher. Never import a replacement `fetch` or change the global dispatcher.

Use the [native Node.js test runner](https://nodejs.org/api/test.html) for every test in this package. Import `test`, hooks and mocks from `node:test` and assertions from `node:assert/strict`. Keep tests beside the modules they cover as `*.test.ts`. Set the package's `test` script to `node --test` so local runs and CI use the same command without a transpiler or runner dependency.

| Planned command from `mcps/web-tools/` | Purpose |
| --- | --- |
| `node main.ts` | Serve Streamable HTTP at `/mcp` |
| `node main.ts --stdio` | Use stdio with protocol messages on stdout and diagnostics on stderr |
| `npm test` | Run all package tests with `node --test` |
| `npm run check` | Run `tsc --noEmit` for static checks only |

Node removes types at runtime and does not check them. Configure the separate development check with `strict`, `noEmit`, `erasableSyntaxOnly`, `verbatimModuleSyntax`, `allowImportingTsExtensions` and `resolveJsonModule`. Use `module: "NodeNext"` and `target: "ESNext"`. Verify that a production install without development dependencies starts directly.

Keep `main.ts` responsible for startup. Share one tool registry and one set of handlers between HTTP and stdio. Separate public network access, document extraction, search, research jobs and model calls so tests can substitute local fixtures for each dependency.

## Dependencies

### Runtime packages

| Package | Responsibility |
| --- | --- |
| `@modelcontextprotocol/server` | Use SDK v2 for the tool registry, stdio transport and `fromJsonSchema` validation of the checked-in contracts. |
| `@modelcontextprotocol/node` | Connect Streamable HTTP to a native `node:http` server. |
| `html-encoding-sniffer` | Identify the encoding from the byte order mark, HTTP charset or document declaration before decoding with Node's `TextDecoder`. |
| `jsdom` | Parse downloaded HTML using the final URL and any document base for relative links. Keep scripts and external resource loading disabled. |
| `@mozilla/readability` | Extract the main article, title and byline from the DOM. |
| `turndown` | Convert the extracted DOM to Markdown with fenced code blocks. |
| `turndown-plugin-gfm` | Preserve tables, task lists and strikethrough in GitHub Flavored Markdown. |
| `marked` | Read Markdown tokens to check report citations and their destinations without rendering the report. |
| `ipaddr.js` | Classify IPv4, IPv6 and IPv4-mapped IPv6 addresses before connecting. |
| `undici` | Supply an `Agent` that connects native `fetch` to an address validated by the public URL policy. |

Use `node:dns/promises` for name resolution, `node:sqlite` for retained research jobs and Node's optional `--env-file` for local configuration. Keep secrets and the job database outside version control.

### Development packages

Use `typescript` for `tsc --noEmit`, with `@types/node` matching Node 26, `@types/jsdom` and `@types/turndown`. Add a small local `.d.ts` declaration for the GFM plugin. Use `@modelcontextprotocol/client` v2 to exercise both transports from `node:test`.

## Contract rules

The JSON files in `schemas/` are the authoritative Draft 7 schemas. Load each tool's file as its MCP `inputSchema` and validate incoming arguments against that same object. Publish the [agent result schema](./schemas/agent_run.output.schema.json) as `outputSchema` for both agent tools. Return the same result in `structuredContent` and as serialized JSON in a text block for clients that read only text.

- Twelve input shapes and the agent result shape come from the version 3.5.2 discovery response. Tool names, descriptions and three research model labels are provider-neutral. The separate `agent_run_status` input is derived from the documented `runId` lookup. It is the only input defined outside that discovery response.
- Preserve the spelling of `search_queries`, `highlightMaxCharacters` in deep search and `highlightsMaxCharacters` in advanced search. Keep the published numeric types. Check that counts are whole and within operational limits before dispatch.
- Keep defaults in handlers and descriptions. Reject empty queries, empty URL lists, incompatible arguments and unavailable capabilities before making any request. Include the field, reason and accepted limit in the error. Never quietly discard a filter or substitute a provider.
- Preserve the full Draft 7 declarations. Test the complete catalog against the [Zero constrained generation profile](../../docs/tool-calls.md#gpu-generation-profile), including `outputSchema`, arbitrary input rows and the 32,000-character `systemPrompt` bound. Document the depth limit for free-form maps.
- All 13 tools can be implemented with local orchestration. Search coverage, ranking, freshness and available metadata depend on the configured sources. Public profile lookup only sees public pages. Unsupported data providers and unenforceable cost limits must produce explicit errors.

## Implementation sequence

### 1. Protocol and permissions

Start with failing discovery and validation tests. Use the official MCP TypeScript SDK for both transports. Bind HTTP to loopback by default. Check the Host header and accept only configured browser origins. Handle preflight for those origins. Support a separate service token and never forward browser credentials or Zero's API key to outside destinations.

**Exit check** — Both transports list the same tools for the same selection. An unknown, disabled, malformed or denied call causes no outbound request.

### 2. Public page reading

Route direct reads, search enrichment and research through one TypeScript helper around native `fetch`. Accept public HTTP and HTTPS destinations. Reject embedded credentials, non-public addresses and disallowed ports. Use `redirect: "manual"` and validate each redirect target before following it. Use Node's per-request `dispatcher` option to bind connections to validated addresses while preserving the original hostname for TLS. Keep operator-configured backend endpoints separate from user-supplied URLs and reject redirects on backend requests.

Combine the caller's signal and a single end-to-end deadline with `AbortSignal.any()` and `AbortSignal.timeout()`. Reuse that signal across redirects and body reads. Check `Response.ok` after redirect handling. Stream `Response.body` to enforce the decompressed byte limit before buffering the document. Cancel unread bodies on redirects, errors and early exits.

Bound batch size, parallelism, redirects and total output. For HTML, parse the bounded response with `jsdom`, run Readability on a cloned document and pass its extracted DOM directly to Turndown with the GFM plugin. If Readability finds no article, use the cleaned main content or body from the original document. Remove navigation, scripts, forms and hidden content. Preserve headings, lists, tables, code and resolved links. Pass plain text and Markdown through without HTML conversion. Explain unsupported formats and pages requiring JavaScript.

Return a heading, final URL, available metadata and Markdown per page in input order. Apply `maxCharacters` after extraction. Keep successful pages in mixed batches and attach individual errors. Set `isError` when every page fails.

**Exit check** — Both fetch names work without search or model configuration, including mixed success, redirects, timeouts and cancellation.

### 3. Search and specialist tools

Use the operator's SearXNG JSON endpoint. Normalize URLs, deduplicate results and preserve provider order. Match Zero's [search result parser](../../web-ui/apps/chat/src/lib/utils/search-results.ts). Emit one block per source with `Title:`, `URL:`, `Published:`, `Author:` and `Highlights:` on separate lines. Separate blocks with a line containing `---`. Use `N/A` for missing author or date. Check completed source cards independently of the UI's name-based label during streaming.

Apply domain and phrase filters locally, including subdomain boundaries and exclusion precedence. Distinguish publication dates from crawl dates. Exclude unverifiable matches when a date filter requires evidence. Bound query expansion and same-site subpage reads. Support extractive highlights locally and require the configured model for generated summaries. Document local search mode mappings and any unsupported filters.

Share this pipeline across code, company and profile searches. Keep citations tied to the returned URLs. A missing search backend must leave direct fetching available.

**Exit check** — A search followed by a separately approved fetch opens the selected source. Verify deduplication, filtering, missing metadata and result rendering in Zero chat.

### 4. Research and job lifecycle

Configure an optional OpenAI-compatible chat completions endpoint for planning and synthesis. Use bounded search, retrieval and evidence selection. Treat retrieved content as untrusted data. Give the model no direct tools, secrets or control over backend configuration. Explain in each research tool's description that a single approval can trigger multiple reads.

- Require one of `query` or `runId` for `agent_run`. A new query can reference a completed `previousRunId`. A continuation accepts only `runId`. It waits for the existing job within the call deadline. A status lookup returns immediately.
- Map `research-fast`, `research` and `research-pro` to low, medium and high local effort. Share the job store with `deep_researcher_start` and `deep_researcher_check`. Return `researchId`, status and, on completion, the report and any validated `parsedOutput`.
- Generate unpredictable IDs. Bound job count, runtime, source count and stored data. Scope reads to the caller, expire retained jobs and document restart behavior. Distinguish cancelling a wait from cancelling work. Polling must never start another search.
- Set `success` for running and completed jobs. Set `outputReady` only for completed jobs. Keep failed and cancelled outcomes distinct. Report usage and cost only when measured.
- Validate caller-supplied schemas with size and depth limits and remote references disabled. Verify structured results and cited source IDs before marking a run complete. Return a clear failure if evidence or schema validation fails.

**Exit check** — A caller can start, wait for and retrieve a cited report without duplicated work. Check expired IDs, access isolation, bad structured responses and Zero chat's repeated-call guard when polling.

### 5. CPU-only acceptance and delivery

1. Run `node --test` offline under Node.js 26. Use test-scoped mocks for handler tests and local `node:http` fixtures to exercise native fetch. Cover malformed requests, conflicting options, unavailable providers, address checks, redirect chains, HTTP errors, oversized streamed responses and cancellation. Close each fixture with the test context's teardown hook.
2. Run an MCP client against HTTP and stdio. Compare every advertised schema with its file in `schemas/`. Cover all 13 names, selection rules, shared handler behavior and result validation.
3. Exercise Zero's fake server with browser GPU acceleration disabled. Use deterministic search, page and model fixtures for approvals, denial, source cards, follow-up reads and interrupted research. Keep routine checks independent of a GPU, live inference and public network access.
4. Verify a fresh production install launches both transports directly from `.ts` files and leaves no generated JavaScript in the project. Document startup, backend configuration, data flow, limits and troubleshooting in the package README.
