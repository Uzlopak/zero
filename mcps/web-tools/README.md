# Zero Web Tools

Read public pages as Markdown from Zero chat or another MCP client. Page reads
work on their own. Search uses a SearXNG instance you choose. Research and
generated summaries also use a configured chat completions endpoint.

## Start the server

Use Node.js 26.x. Node runs the TypeScript sources directly.

```sh
cd mcps/web-tools
npm ci
node main.ts
```

The HTTP service listens on `http://127.0.0.1:3100/mcp`. For a read-only setup
without a search provider, run `WEB_TOOLS_ENABLED=web_fetch node main.ts`.

1. Add `--mcp-origin http://127.0.0.1:3100` to your existing `zero serve` command.
2. Open Zero chat at `http://127.0.0.1:8080`. In **Settings**, turn on **Enable MCP**.
3. In **MCP → Add New Server**, enter **Zero Web Tools** and the full endpoint URL.
   Set the separate MCP bearer token if configured.
4. Choose tools under **+ → Tools**. Ask “Read https://example.org/ and tell me
   what the domain is for.” Review the URL and select **Allow once** or **Deny**.

The browser connects directly to the MCP service. Loopback refers to the
browser's machine. If discovery fails, check both the allowed MCP origin in
Zero and the exact chat origin here. For example, opening chat at
`http://localhost:8080` requires `WEB_TOOLS_ORIGIN=http://localhost:8080`.
Use a compatible secure transport if serving chat over TLS. See
[Zero's MCP setup](../../docs/server.md#browser-tools-and-mcp).

For a client that starts a subprocess, set its working directory to this
package and use `node main.ts --stdio` or `node main.ts --stdio --tools=all`.
Only MCP messages go to stdout. This mode ignores the HTTP listener settings
`WEB_TOOLS_PORT`, `WEB_TOOLS_ORIGIN` and `WEB_TOOLS_TOKEN`.

## Configure providers and access

Set environment variables in the shell or run `node --env-file=.env main.ts`.
An example for locally operated services follows. Supply full endpoint paths.

```dotenv
SEARXNG_URL=http://127.0.0.1:8888/search
MODEL_URL=http://127.0.0.1:8080/v1/chat/completions
MODEL_NAME=qwen4
WEB_TOOLS_DB=./research.sqlite
```

| Variable | Default and purpose |
| --- | --- |
| `WEB_TOOLS_PORT` | Decimal HTTP port from 1 to 65535, default `3100`, bound to IPv4 loopback |
| `WEB_TOOLS_ORIGIN` | One exact allowed browser origin, default `http://127.0.0.1:8080` |
| `WEB_TOOLS_TOKEN` | Optional bearer token for HTTP clients. Set one to restrict access from other local processes. |
| `WEB_TOOLS_ENABLED` | Operator allowlist, default `all`. Accepts comma-separated names and `agent_tools`. |
| `WEB_TOOLS_USER_AGENT` | Default `User-Agent` for public page reads over HTTP or stdio. If unset or blank, Node's fetch supplies its default. |
| `SEARXNG_URL` | Search endpoint, disabled until set |
| `MODEL_URL` | OpenAI-compatible chat completions endpoint, disabled until set |
| `MODEL_NAME` | Model ID sent to that endpoint, default `qwen4` |
| `MODEL_KEY` | Optional bearer token sent only to that endpoint |
| `WEB_TOOLS_DB` | SQLite file path, default `:memory:` |

Allow `json` in the SearXNG instance's `search.formats` list alongside `html`.
A search returning HTTP 403 can mean that JSON is disabled. The model must
follow instructions to return JSON objects. Provider URLs must respond directly.
The server rejects backend redirects and never starts a model or selects
another backend on failure. HTTP errors identify the provider. For HTTP 429
and 503, a valid `Retry-After` delay or date is shown when available.

Search and page GET requests can retry twice after a temporary connection
failure or HTTP 408, 429, 500, 502, 503 or 504. The delays start at 200 ms
and 400 ms. A valid `Retry-After` can extend either wait to two seconds.
Longer or malformed hints return the error immediately. Retries share the
original timeout and stop on cancellation. Model requests, job creation and
partially read responses are never replayed by this policy.

Use separate printable ASCII tokens without whitespace for the service and
the model. Browser requests must match the configured
origin. Clients without an Origin header can connect locally. The service
does not forward browser cookies, MCP tokens or Zero credentials to pages.
SearXNG receives queries and search options and can send them to its engines.
The model sees the objective, evidence and any supplied rows, instructions
and previous report. Tool results become part of the chat history.

## Choose tools

| HTTP path | Tools |
| --- | --- |
| `/mcp` | `web_search` and `web_fetch` |
| `/mcp?tools=web_fetch,crawling` | The two names for the same reader |
| `/mcp?tools=agent_tools` | `agent_run` and `agent_run_status` |
| `/mcp?tools=all` | All enabled tools |

An explicit list replaces the defaults. The operator allowlist always applies.
Use the same names with `--tools=` for stdio. The [tool catalog](implementation-plan.md#tool-catalog)
links to every input contract. A tool with a missing backend returns a configuration
error. Other tools continue to work.

### Prompts and resources

Use the `web_search_help` prompt without arguments to plan a search or
page review. The `tools_list` resource at `zero://tools/list` is a JSON
catalog. Its `enabled` flags reflect the selection for this connection.

Selecting `agent_run` also makes the following available.

| Name | Use |
| --- | --- |
| `agent_research_help` | Pass an optional `task` string to plan research with the attached guide. |
| `agent_research_guide` | Read `zero://agent/skill` for starting, resuming and checking a run. |
| `agent_schema_templates` | Copy the `brief` or `comparison` schema from `zero://agent/schema-templates` into `outputSchema`. |

Retrieving help never starts a job or calls a provider.

### Tool calls

Tool arguments must fit in 65,536 characters of compact JSON. Use valid
Unicode and finite numbers, including in research input rows and schemas.

Cancelling a foreground call stops its provider requests. For 2025-era HTTP
clients, send the `Mcp-Session-Id` returned by `initialize` on both tool calls
and cancellation notifications. Clients without that ID can close the HTTP
request to cancel it. A retained research job survives cancellation of its wait.

**Zero compatibility.** The server advertises the complete Draft 7 schemas.
The current Zero compiler accepts the full catalog together under
`--constrain-tools`. The [generation profile](../../docs/tool-calls.md#gpu-generation-profile)
allows four container levels in a free-form object, including its root.
Use ordinary automatic tool calling for more deeply nested input rows or
output schemas. Older builds that reject the Draft 7 declaration need an update.

### Reading pages

To set the user agent for one connection, open **MCP** in Zero chat and add or
edit the Web Tools server. Choose **Use browser user agent** under **Custom
Headers**. This copies the current browser value into an editable
`X-Zero-User-Agent` header. Save it as is or enter a custom value. Remove the
row to restore the server default. Other HTTP clients can set the same header.

The override takes precedence over `WEB_TOOLS_USER_AGENT`. Use up to 1,024
printable ASCII characters. Every page and redirect receives this value,
including pages read during search or research. Keep secrets out of it.
Requests to SearXNG and the model are unaffected.

`web_fetch` and `crawling` accept 1–10 URLs in order. The default is 3,000
characters per page, with a maximum of 50,000 per page and 100,000 per batch.
Request URLs are limited to 4,096 characters after encoding and fragment removal.
Repeated URLs and links to different sections of one page share a read within
the batch. Each input keeps its position in the response, even on failure.
Text limits count Unicode code points, so an emoji such as 😀 counts as one.
Each read has a 15-second deadline, five redirects and a 2 MiB limit after
decompression. Up to three reads run concurrently per batch. Only public HTTP
and HTTPS destinations on standard ports are allowed. Each new destination
must pass address checks before the connection opens.

HTML becomes Markdown. Plain text and Markdown pass through. Advanced search
can follow same-origin subpages linked from HTML or Markdown. The reader runs
no page scripts and has no login session or PDF decoder. Mixed batches include
a result or error per URL. Treat retrieved content as untrusted.

### Searching

`web_search` returns links and snippets, ten by default. Opening a result with
`web_fetch` needs a separate approval. `web_search_advanced` in `auto` mode and
`get_code_context` can read multiple pages in one call. The `lite`, `fast` and
`instant` modes use snippets only. Each search can request up to 100 matches,
five additional queries and 30 total page reads including same-origin subpages.

- Domain exclusions win over inclusions. Phrase filters apply to each page and
  subpage before truncation. Search tries later results in provider order to
  replace filtered pages. Failed reads and subpages count toward the same
  30-read limit. When several pages link to the same subpage, it uses one
  read per search. `subpageTarget` ranks links by visible labels and URLs,
  including percent-encoded words. Publication filters require a valid provider date.
- Search treats a page containing only `N/A` as unavailable. Direct fetches
  still return the page text. Missing titles fall back to the source hostname.
- Search skips blocked destinations, including redirects outside the requested
  domains, even if the provider supplied a snippet. For ordinary read failures,
  an available search excerpt respects the requested text or highlight limit.
  A separate notice identifies the fallback.
  If the context cannot fit even a short notice, only the source header is shown.
- Redirects to the same final URL share one result and summary. The context
  limit can shorten highlights or omit later results. If the first card's
  header cannot fit, the tool reports the minimum required character count.
- News uses the news category. GitHub, PDF and LinkedIn searches restrict result
  URLs. PDF search accepts direct `.pdf` links and explicit `pdf_url` downloads
  from paper results. Domain filters apply to the selected link. Company,
  publication, financial report, personal site and people searches
  add query terms. Only publicly indexed profiles are available.
- `userLocation` supplies a language and region hint. `moderation` requests
  SearXNG SafeSearch. Availability and ranking depend on the configured engines.
  If SearXNG reports unavailable engines and no matches remain after filtering,
  the tool flags the incomplete search as an error. It keeps usable matches
  from any query.
- Highlights rank sentences across the page. A fenced code example counts as one
  passage. If the example exceeds the highlight budget, the reader selects its
  best matching line and keeps the code fence. Summaries require the model.
  Pages up to 12,000 characters are summarized intact. On longer pages the
  server selects passages matching `summaryQuery` or the original query
  within the same character limit. Page reads
  are always fresh. Crawl-date filters and `highlightsPerUrl` return errors.
  Use `highlightsMaxCharacters` for the passage budget.

### Research and recovery

One research approval can issue multiple searches, page reads and model calls.
`deep_search` returns a cited report in one call. Research keeps pages that fit
the evidence budget intact. For longer pages it ranks passages locally using
the objective and search terms, including additional queries. The model receives available
bylines and publication dates alongside each source's text. `agent_run` starts with
`query` and waits up to eight seconds. If still running, use the returned `id`
as `runId` with `agent_run_status` for immediate status or `agent_run` to wait
again. A new query can use a completed `previousRunId`. The search planner
receives the prior citation IDs, source titles and hostnames to interpret follow-up
questions. Each new report cites its own set of retrieved sources.
Only the synthesis step receives the previous report, its structured data and
the new input rows. Incomplete citation records are skipped when building
search hints. A completed run with no report, structured data or usable sources
cannot provide follow-up context.
For a background job,
call `deep_researcher_start` with `instructions` and pass its `researchId` to
`deep_researcher_check`. The three research presets select low, medium and high
effort on the same configured model.

Stopping a wait leaves the job running. When an `agent_run` request includes
an MCP progress token, its first notification includes the run ID. Save that
ID to resume after a disconnect. If your client does not support progress,
use `deep_researcher_start` for an immediate ID. Checking an ID never repeats work.

Each active wait starts its progress counter at zero. Updates report the
current phase and counts of completed searches, successful page reads and
distinct sources. Phase changes are immediate. The server groups rapid count
updates over one second. After three seconds without activity it sends a
heartbeat with elapsed time since the job started, repeating every three
seconds while idle. Notifications stop when the call returns or disconnects.
A resumed wait picks up the current activity with a fresh counter. Only the
tool result reports the job's final status or returns a running job for later
resumption.

Zero chat displays MCP progress below the running call. The text disappears
when the wait ends and stays out of conversation history and model input.
When an MCP session expires, chat reconnects for future requests. It does
not automatically replay a tool marked `idempotentHint: false`.

Failed jobs set the MCP error flag and retain their ID, status and error
details. The agent tools return the same JSON in text and structured content.
Zero blocks duplicate status calls in one turn. Ask again in a later message.
The server checks citation IDs, including groups and ranges such as `[1, 3]`
and `[1–3]`, against collected sources and validates requested
structured results. Code samples, deleted text and image labels do not count
as citations. Links inside examples and deleted passages in HTML and Markdown
are excluded from subpage discovery.
Numbered Markdown links must point to the matching source. The grounding list
contains the cited sources in order of first use. These checks cannot verify
the truth of each claim. With `structuredOutput: true`, `deep_search` requests
and validates a JSON object by default. Supplying `outputSchema` enables
structured output and takes precedence over that default. Output schemas
support simple typed objects, arrays, bounds, enums and required fields within
8,192 characters and eight nested levels. References, patterns and combinators
are rejected. The process caches the last successfully compiled output schema
for identical requests. The cache keeps no research rows or model answers.
Both the chat completion response and the JSON answer must contain unique
keys in each object. Answers must contain valid Unicode and
numbers that round-trip through JSON without changing value. Request strings
for high-precision decimals and large identifiers.
Only the `searxng` provider is implemented. Dollar budgets cannot
be enforced and return an error.

Up to four background jobs run concurrently for 120 seconds by default, with
a maximum of 600 seconds. The store keeps fewer than 100 jobs and expires
entries after 24 hours. The server holds an exclusive SQLite lock while running.
Give each process its own database and restrict file access to its operator.
HTTP clients sharing an origin and token share a job scope.
Stdio has a separate scope. In-memory jobs disappear on exit. With a file,
finished results survive restarts and interrupted jobs are marked cancelled.

## Evaluate search and agent reliability

Run `npm run eval -- list` to see the 36 research tasks or `npm run eval -- smoke`
to check the harness locally without a model. The [evaluation guide](eval/README.md)
explains live search, agent runs, evidence review and baseline comparisons.

## Verify

```sh
npm test
npm run check
ZERO_BROWSER_TEST=1 node --test browser.test.ts
```

The first two commands use Node's test runner with local fixtures and TypeScript
with `--noEmit`. The optional browser test needs the repository's `build/zero`
with the web UI, the chat workspace's Playwright installation, Chrome and free
ports 18548 and 18549. It uses `zero serve --fake` and disables browser GPU
acceleration. A runtime-only install uses `npm ci --omit=dev`.
