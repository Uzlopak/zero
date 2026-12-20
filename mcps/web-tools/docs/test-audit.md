# Web Tools test coverage audit

Inventory of static test declarations in the former TypeScript Web Tools server and the local Exa MCP checkout, reviewed against the Rust server. The TypeScript server was removed after this audit; its sources can be inspected with `git show 67ab251e6603a23f8f8835f4933dfe5fdaf707a1:mcps/web-tools/<file>`. Line references below describe that historical snapshot. Source declarations inside loops or `each` can represent multiple runtime cases; they remain one inventory row and their variants require individual coverage. The audit is a coverage map, not proof of full behavioral equivalence.

**Covered** means a corresponding Rust regression exercises the behavior. **Partial** means related Rust coverage exists but the exact case or every parameter variant is not established. **Missing** means no related test was identified. **Different** records a verified contract difference, not a coverage or acceptance claim. **Not applicable** identifies a separate harness or upstream-specific contract; it does not assert that a similar capability is impossible or undesirable.

## TypeScript Web Tools


### agent-contract.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| stdio preserves terminal states and sends text-only errors before a run ID exists (`agent-contract.test.ts:11`) | covered | [tests/agent_contract.rs](../tests/agent_contract.rs) — Matching behavior exercised. |

### agent-progress.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| nested searches and page reads contribute to one run summary (`agent-progress.test.ts:28`) | covered | [tests/progress_peer.rs](../tests/progress_peer.rs) — Joined MCP progress tests exercise the start, aggregated counts, bounded heartbeat and completion cleanup. |
| unknown activity cannot postpone the idle heartbeat or replace the current phase (`agent-progress.test.ts:42`) | different | [tests/progress.rs](../tests/progress.rs) — Unknown activity is unrepresentable in the Rust enum; exact heartbeat timing is not tested for this case. |
| bounded summaries and heartbeats include current source totals and elapsed time (`agent-progress.test.ts:58`) | covered | [tests/progress_peer.rs](../tests/progress_peer.rs) — Joined MCP progress tests exercise the start, aggregated counts, bounded heartbeat and completion cleanup. |
| a burst emits leading and trailing updates and closing clears pending timers (`agent-progress.test.ts:69`) | different | [tests/progress.rs](../tests/progress.rs) — Rust watch channels coalesce snapshots; the TypeScript leading/trailing timer sequence is not guaranteed. |
| pending counts flush before an immediate milestone (`agent-progress.test.ts:89`) | different | [tests/progress.rs](../tests/progress.rs) — Rust watch channels coalesce snapshots; a flush-before-milestone callback is not guaranteed. |
| slow listeners receive the latest activity and cannot send after cleanup (`agent-progress.test.ts:102`) | different | [tests/progress.rs](../tests/progress.rs) — Slow subscribers receive the latest snapshot; TypeScript asynchronous callback cleanup is a different API. |

### backend.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a provider error in a successful HTTP response cannot masquerade as an empty or usable search (`backend.test.ts:10`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |
| conflicting completion fields cannot hide truncation, refusal or another answer (`backend.test.ts:30`) | covered | [tests/network_audit.rs](../tests/network_audit.rs) — Matching behavior exercised. |
| model replies must be assistant answers without provider errors or pending tools (`backend.test.ts:52`) | covered | [tests/model_failures.rs](../tests/model_failures.rs) — Matching behavior exercised. |
| provider failures identify the backend and report safe retry hints without replaying calls (`backend.test.ts:75`) | covered | [tests/retry.rs](../tests/retry.rs) — Matching behavior exercised. |
| connection and streaming failures keep provider URLs and raw errors out of tool results (`backend.test.ts:109`) | covered | [tests/network_audit.rs](../tests/network_audit.rs) — Matching behavior exercised. |

### browser.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| Zero chat discovers tools, honors denials and renders the selected page (`browser.test.ts:11`) | covered | [tests/browser.mjs](../tests/browser.mjs) — Chromium exercises discovery, denial, permission reload, a local HTTPS page, the 3,000-character emoji boundary, matching read/search/model counts and research resume. The readiness run used an isolated engine and UI build from this checkout, with Chromium GPU disabled. |

### citations.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| numeric examples are neither evidence nor invalid references (`citations.test.ts:9`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| numbered Markdown links must point to the source they cite (`citations.test.ts:25`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| grounding lists only the actually cited sources in order of first use (`citations.test.ts:46`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| inline examples, deleted claims and HTML link labels cannot supply citations (`citations.test.ts:60`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| numbered links use the visible label and decoded Markdown destination (`citations.test.ts:90`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| plain citations follow the visible numbers across emphasis and character references (`citations.test.ts:109`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| visible citation digits cannot be joined across separate blocks or ignored examples (`citations.test.ts:127`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| the first line of an indented code example stays code during report validation (`citations.test.ts:142`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |

### eval/report.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| local report validates the review against its run and avoids overwrites (`eval/report.test.ts:23`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| search review scores relevance separately from official host matches and penalizes empty ranks (`eval/report.test.ts:43`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| comparison refuses different task sets, modes and suite revisions (`eval/report.test.ts:81`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| smoke mode ignores real endpoints and keys and exercises both recovery paths (`eval/report.test.ts:98`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |

### eval/run.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| fixed search uses the production MCP tools and reads only the top three hits (`eval/run.test.ts:21`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| agent can recover after a failed read without exposing rubric or fetching arbitrary links (`eval/run.test.ts:40`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| a provider exception becomes a bounded failure without exposing the URL or token (`eval/run.test.ts:72`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| budget, unapproved tools, malformed output and timeout stay visible as failed trials (`eval/run.test.ts:81`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |

### eval/score.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| the task manifest covers six balanced groups with stable IDs and review criteria (`eval/score.test.ts:42`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| ranking checks host and path boundaries and keeps unreviewed rates unknown (`eval/score.test.ts:55`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| quotes must occur in the cited body and each claimed source counts separately (`eval/score.test.ts:68`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| reviewed claims determine accuracy and unsupported-claim rate independently of excerpts (`eval/score.test.ts:89`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |
| failed tasks stay in denominators and recovery requires a completed answer after a fault (`eval/score.test.ts:107`) | not applicable | TypeScript evaluation harness; not part of the MCP server port. |

### highlights.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| highlights can find a later match after a long preamble and keep ties in source order (`highlights.test.ts:10`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| highlights recognize CR-only line breaks in plain text (`highlights.test.ts:35`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| ranking stops consuming input once enough passages match every distinct term (`highlights.test.ts:51`) | covered | [src/passages.rs](../src/passages.rs) — A bounded prose fast path stops before later candidates once enough distinct-term matches are found; possible fences fall back to Markdown parsing. |
| a matched code example stays intact and separated from prose (`highlights.test.ts:61`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| a code match near the end of a long example fits inside the highlight limit (`highlights.test.ts:79`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| a highlight from an EOF-terminated example cannot hide a generated summary (`highlights.test.ts:97`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| tight highlights keep a late focus term on a long Unicode line (`highlights.test.ts:112`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| a late match can use the entire character allowance when no context fits (`highlights.test.ts:137`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| context before a late focus term cannot turn a partial URL into a different link (`highlights.test.ts:153`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| fallback snippets respect the requested highlight focus and sentence count (`highlights.test.ts:179`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |

### http-calls.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| session detection passes non-JSON requests to the SDK without reading or parsing them (`http-calls.test.ts:8`) | covered | [tests/http_cancellation.rs](../tests/http_cancellation.rs) — The socket regression shows a non-JSON request is rejected without waiting for its body. |
| (batch ? 'batched' : 'ordinary') + ' initialization enables cancellation on a separate HTTP request' (`http-calls.test.ts:27`) | different | [tests/http_cancellation.rs](../tests/http_cancellation.rs) — Normal and one-item-batch initialization and cancellation are covered; cancellation response details differ. |
| two HTTP clients can cancel the same request ID independently (`http-calls.test.ts:104`) | covered | [tests/http_cancellation.rs](../tests/http_cancellation.rs) — Matching behavior exercised. |
| cancellation scopes distinguish owners and release IDs when a handler exits (`http-calls.test.ts:152`) | different | [tests/http_cancellation.rs](../tests/http_cancellation.rs) — Numeric and string IDs, reuse, and duplicate rejection are covered; TypeScript owner-scope semantics differ. |
| closing a sessionless HTTP call still aborts the page read (`http-calls.test.ts:174`) | covered | [tests/http_cancellation.rs](../tests/http_cancellation.rs) — Matching behavior exercised. |

### jobs-recovery.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a saved structured report beyond SQLite JSON depth survives reopening with other jobs (`jobs-recovery.test.ts:10`) | different | [tests/jobs_failures.rs](../tests/jobs_failures.rs) and [tests/service_audit.rs](../tests/service_audit.rs) — The 1001-level TypeScript output exceeds the bounded Rust limit. Accepted and rejected boundaries are tested through SQLite reopen and both MCP transports. |
| one unreadable job cannot prevent recovery of a separate interrupted job (`jobs-recovery.test.ts:33`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| recover missing legacy flags but reject inconsistent or malformed terminal states (`jobs-recovery.test.ts:61`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |

### jobs-wait.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| cancelling one wait preserves its reason and leaves other waiters and research running (`jobs-wait.test.ts:6`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| each call window hands off the same ID and releases the caller before completion (`jobs-wait.test.ts:26`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |

### jobs.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| restart retains completed work, cancels unfinished work and expires old results (`jobs.test.ts:10`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| reject unsafe or oversized report schemas before launching research (`jobs.test.ts:29`) | covered | [tests/validation.rs](../tests/validation.rs) — Matching behavior exercised. |
| retention evicts the oldest job when several have identical timestamps (`jobs.test.ts:41`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| shutdown settles waiters and prevents queued work from starting (`jobs.test.ts:56`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| a job deadline settles waiters even when the provider ignores cancellation (`jobs.test.ts:69`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| 'a ' + mode + ' SQLite update settles the wait and prevents a permanently running status' (`jobs.test.ts:90`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| a second job store cannot cancel live work as if the server had restarted (`jobs.test.ts:114`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| startup cancels an orphaned running row once the database is free (`jobs.test.ts:136`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |
| a failed insert at the retention limit leaves all saved reports available (`jobs.test.ts:159`) | covered | [tests/jobs_failures.rs](../tests/jobs_failures.rs) — Matching behavior exercised. |

### markdown-tables.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a spanning header or narrow first row cannot hide the last values in a rendered table (`markdown-tables.test.ts:17`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| row and column spans keep later values under the correct heading (`markdown-tables.test.ts:25`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| rowspan zero lasts until the end of its own row group (`markdown-tables.test.ts:39`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| oversized spans fall back to compact rows without dropping the actual data (`markdown-tables.test.ts:53`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |

### markdown.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| subscripts and exponents keep their meaning in Markdown (`markdown.test.ts:8`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| superscript reference links stay attached to their destinations (`markdown.test.ts:17`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| HTML task lists retain checked and unchecked states without exposing form values (`markdown.test.ts:26`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| checkbox-only table cells keep their status (`markdown.test.ts:43`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| reversed and discontinuous HTML list numbers survive Markdown rendering (`markdown.test.ts:56`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| ordinary ordered lists retain valid starts and never emit NaN markers (`markdown.test.ts:81`) | covered | [tests/markdown_parity.rs](../tests/markdown_parity.rs) — Matching behavior exercised. |
| adjacent ordered lists do not renumber the second list as a continuation (`markdown.test.ts:93`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| list normalization keeps neighboring explanatory text (`markdown.test.ts:103`) | covered | [tests/markdown_parity.rs](../tests/markdown_parity.rs) — Matching behavior exercised. |
| literal HTML examples and entity names stay visible outside code blocks (`markdown.test.ts:112`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| literal entities in link and image destinations survive conversion and reparsing (`markdown.test.ts:128`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |

### model-output.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| model output rejects duplicate plan, citation and nested result fields (`model-output.test.ts:5`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| independent JSON objects and quoted examples can reuse field names (`model-output.test.ts:18`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |

### network.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| reject private addresses, alternate notation, credentials and mixed DNS results (`network.test.ts:10`) | covered | [tests/destination.rs](../tests/destination.rs) — Matching behavior exercised. |
| each redirect is checked before requesting the next hop (`network.test.ts:30`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| native fetch limits decoded bytes and handles a cancelled body (`network.test.ts:38`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Local socket tests exercise cancellation and response cleanup. |
| HTML extraction preserves Markdown and safe links, without running scripts (`network.test.ts:64`) | covered | [tests/extraction.rs](../tests/extraction.rs) — HTML, safe links, scripts, Markdown and unsupported empty PDF are exercised. |
| mixed batches preserve order and cap each page (`network.test.ts:80`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local batch fixtures exercise the source case. |
| page limits count Unicode code points and keep the result valid for Zero (`network.test.ts:96`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local batch fixtures exercise the source case. |
| redirects must also obey the per-call search policy (`network.test.ts:106`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| five distinct redirects can reach the document but a sixth is rejected (`network.test.ts:117`) | covered | [tests/fetch_policy.rs](../tests/fetch_policy.rs) — Matching behavior exercised. |
| stop a redirect loop before repeating a request, even with a new fragment (`network.test.ts:132`) | covered | [tests/fetch_policy.rs](../tests/fetch_policy.rs) — Matching behavior exercised. |
| HTTP error responses never become article text (`network.test.ts:143`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| a failed batch stops dispatching queued work (`network.test.ts:148`) | not applicable | [tests/tools.rs](../tests/tools.rs) — The JS generic mapLimit throws on an uncaught callback; Rust batch reads collect per-URL errors and have no corresponding throwing helper. |
| headerless tables keep content without passing raw HTML through (`network.test.ts:164`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| malformed provider responses do not leak body fragments (`network.test.ts:174`) | covered | [tests/network_audit.rs](../tests/network_audit.rs) — Matching behavior exercised. |
| a late successful page read cannot turn a cancelled fetch into a result (`network.test.ts:179`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Cancellation drops the Rust future and closes the socket before a delayed response can become a result. |
| backend dispatch and body decoding honor cancellation even with a late response (`network.test.ts:192`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Cancellation drops the Rust future and closes the socket before a delayed response can become a result. |
| a page that arrives after cancellation is discarded before reading its body (`network.test.ts:205`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Cancellation drops the Rust future and closes the socket before a delayed response can become a result. |
| backend JSON rejects malformed UTF-8 before parsing and accepts a leading UTF-8 BOM (`network.test.ts:225`) | covered | [tests/backend_encoding.rs](../tests/backend_encoding.rs) — Matching behavior exercised. |
| the URL limit applies to the actual request after encoding and removing the fragment (`network.test.ts:238`) | covered | [tests/destination.rs](../tests/destination.rs) — Matching behavior exercised. |

### pages.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| decode document bytes using BOM, response charset, HTML declarations and UTF-8 fallback (`pages.test.ts:7`) | covered | [tests/decoding.rs](../tests/decoding.rs) — Matching behavior exercised. |
| preserve section anchors in Markdown while fetching each subpage once (`pages.test.ts:24`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| link discovery never joins split addresses into new subpage destinations (`pages.test.ts:36`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| resolve relative links against the document base and retain same-origin read limits (`pages.test.ts:52`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| literal pipes and line breaks stay inside their Markdown table cells (`pages.test.ts:69`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| preformatted examples keep whitespace, token spans and language hints (`pages.test.ts:78`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| Markdown examples cannot close their surrounding fence (`pages.test.ts:92`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| captions and column groups cannot turn a Markdown table back into raw HTML (`pages.test.ts:101`) | covered | [tests/markdown_parity.rs](../tests/markdown_parity.rs) — Matching behavior exercised. |
| empty and multi-row table headers produce exactly one Markdown divider (`pages.test.ts:115`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| hidden sections cannot contribute excerpts or subpage links (`pages.test.ts:135`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| a hidden document root reports an unreadable page instead of a DOM error (`pages.test.ts:149`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| inline styles on MathML elements do not discard the entire article (`pages.test.ts:154`) | covered | [tests/markdown_parity.rs](../tests/markdown_parity.rs) — Matching behavior exercised. |
| a clipped code block does not absorb the next fetched page (`pages.test.ts:164`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local batch fixtures exercise the source case. |
| Markdown exposes same-origin page links while preserving the original body (`pages.test.ts:183`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| batch fetch shares reads by document and reports failures at each original position (`pages.test.ts:200`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local batch fixtures exercise the source case. |
| subpage discovery skips inline code examples and deleted Markdown links (`pages.test.ts:222`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| HTML examples and deleted links do not consume the subpage discovery budget (`pages.test.ts:231`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| Markdown links resolve character references before URL and origin checks (`pages.test.ts:241`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |
| XML examples in plain text and Markdown cannot switch the document encoding (`pages.test.ts:256`) | covered | [tests/extraction.rs](../tests/extraction.rs) — Matching behavior exercised. |

### research-evidence.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| overlapping queries can recover excerpt evidence from a later result for the same article (`research-evidence.test.ts:9`) | covered | [tests/research_planning.rs](../tests/research_planning.rs) — Matching behavior exercised. |
| a provider placeholder cannot ground a report when the article is unreadable (`research-evidence.test.ts:56`) | covered | [tests/research_planning.rs](../tests/research_planning.rs) — Matching behavior exercised. |
| research sends available bylines and publication dates with the correct source IDs (`research-evidence.test.ts:80`) | covered | [tests/research_planning.rs](../tests/research_planning.rs) — Matching behavior exercised. |
| a placeholder page uses a marked excerpt or yields to the next usable result (`research-evidence.test.ts:149`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| a clipped URL or code fence alone cannot ground a report (`research-evidence.test.ts:174`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| a clipped page yields its spot to usable evidence before source IDs are assigned (`research-evidence.test.ts:204`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |

### research-history.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| 'a follow-up keeps structured context with ' + (mixed ? 'partial' : 'non-list') + ' grounding' (`research-history.test.ts:37`) | covered | [tests/research_planning.rs](../tests/research_planning.rs) — Matching behavior exercised. |
| a completed job with no context cannot silently start unrelated research (`research-history.test.ts:84`) | covered | [tests/agent_contract.rs](../tests/agent_contract.rs) — Matching behavior exercised. |

### research-output.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| structuredOutput requests and validates an object unless the caller supplied a schema (`research-output.test.ts:15`) | covered | [tests/research_output.rs](../tests/research_output.rs) — Matching behavior exercised. |

### research-passages.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| research keeps short pages in order and finds late evidence for secondary queries (`research-passages.test.ts:11`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| retained research can cite a matching example beyond the default evidence budget (`research-passages.test.ts:60`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — A retained job completes with late fenced evidence and citations. |

### research-progress.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| repeated agent handoffs and cancelled resumes keep one running job (`research-progress.test.ts:15`) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Two timed resumptions preserve job-age heartbeats, ID and one execution through cancellation and completion. |
| only active waits for the same owner receive updates from a background job (`research-progress.test.ts:74`) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Concurrent HTTP listeners and owner isolation are exercised; cancelling one wait leaves the other running. |
| 'a progress listener that ' + failure + ' cannot lose the job ID or block completion' (`research-progress.test.ts:106`) | covered | [tests/progress_peer.rs](../tests/progress_peer.rs) — Stalled and failed progress transport cannot lose a new or retained job ID or prevent completion. |

### research.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a follow-up resolves sparse citation IDs without copying private report data into searches (`research.test.ts:15`) | covered | [tests/research_planning.rs](../tests/research_planning.rs) — Matching behavior exercised. |
| a cancelled create starts no job and discloses no run ID (`research.test.ts:71`) | covered | [tests/progress_peer.rs](../tests/progress_peer.rs) — A pre-cancelled server context creates no job, contacts no provider and discloses no run ID. |
| repeated planned queries do not consume the research effort allowance (`research.test.ts:84`) | covered | [tests/research_planning.rs](../tests/research_planning.rs) — Matching behavior exercised. |
| status-only sessions can follow the running job guidance without agent_run (`research.test.ts:122`) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — Matching end-to-end local behavior exercised. |

### response-cleanup.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a failed response body cannot replace the HTTP status, content type or redirect (`response-cleanup.test.ts:8`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Local socket tests exercise cancellation and response cleanup. |
| backend diagnostics do not wait for a discarded stream to finish cancelling (`response-cleanup.test.ts:27`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Local socket tests exercise cancellation and response cleanup. |
| a byte limit releases the reader even if the source cannot finish cancelling (`response-cleanup.test.ts:50`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Local socket tests exercise cancellation and response cleanup. |
| a partial response is never presented as a complete page or provider result (`response-cleanup.test.ts:71`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching local-provider behavior exercised. |

### retry.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| permanent errors and unsuitable retry hints stop immediately (`retry.test.ts:9`) | covered | [tests/retry.rs](../tests/retry.rs) — Matching local-provider behavior exercised. |
| search retries transient errors twice, discarding failed bodies before backoff (`retry.test.ts:30`) | covered | [tests/retry.rs](../tests/retry.rs) — Matching local-provider behavior exercised. |
| retry delays honor short Retry-After hints and share the original cancellation signal (`retry.test.ts:52`) | different | [tests/retry.rs](../tests/retry.rs) — A real HTTP-date delay, first retry and cancellation before the third request are tested; Rust task cancellation does not expose a JavaScript AbortSignal reason. |
| page reads retry a reset using the same checked dispatcher and deadline (`retry.test.ts:79`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — TCP reset retry uses one client, resolver and bounded deadline. |
| persistent failures stop after three attempts and never replay a model request (`retry.test.ts:102`) | covered | [tests/retry.rs](../tests/retry.rs) — Matching local-provider behavior exercised. |

### search-cards.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a combined context limit never presents an excerpt as a successful page read (`search-cards.test.ts:11`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| escaping a card separator preserves surrounding blank lines and indentation (`search-cards.test.ts:20`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| card separators are escaped only outside fenced examples (`search-cards.test.ts:25`) | covered | [src/search_format.rs](../src/search_format.rs) — Matching behavior exercised. |
| a context limit closes a Markdown fence without cutting through its delimiters (`search-cards.test.ts:35`) | covered | [src/search_format.rs](../src/search_format.rs) — Card rendering exercises all original fence budgets. |
| a placeholder HTML title cannot hide an otherwise valid card in Zero (`search-cards.test.ts:45`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching end-to-end local behavior exercised. |

### search-options.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| snippet modes identify incompatible arguments before any provider call (`search-options.test.ts:10`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Validation fails before provider dispatch and identifies incompatible options. |
| lite rejects each page retrieval option independently (`search-options.test.ts:35`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Every option fails before provider dispatch. |
| lite combines provider options and local filters without reading pages (`search-options.test.ts:55`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| empty filter lists in snippet searches are equivalent to omitted filters (`search-options.test.ts:102`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| normalized extra queries run once and phrase filters match trimmed input (`search-options.test.ts:118`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Provider and page fixtures exercise distinct queries and trimmed phrase filters. |
| only usable metadata reaches source cards and publication filters (`search-options.test.ts:139`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| query limits count Unicode code points (`search-options.test.ts:177`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| LinkedIn profile search filters non-profile pages before counting results (`search-options.test.ts:183`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| PDF results retain their URL restriction after a redirect (`search-options.test.ts:209`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching end-to-end local behavior exercised. |
| basic search consumes standalone category hints without changing literal URLs (`search-options.test.ts:225`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| international domain filters match their ASCII hostnames and respect exclusions (`search-options.test.ts:248`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| reject malformed host labels and URL parts in domain filters before search (`search-options.test.ts:270`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| publication filters reject impossible time zone offsets even for legacy provider dates (`search-options.test.ts:291`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |

### search-redirects.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a destination refused by the connector is excluded even when fetch wraps the error (`search-redirects.test.ts:17`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — A refused resolver address is excluded before considering the next result. |
| a blocked redirect cannot reappear as a snippet ahead of the next matching result (`search-redirects.test.ts:33`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| a transient failure after an allowed redirect still supports a labeled excerpt (`search-redirects.test.ts:68`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |

### search-results.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| malformed provider URLs cannot turn into different destinations or consume a result slot (`search-results.test.ts:10`) | different | [tests/search_results.rs](../tests/search_results.rs) — Control characters and valid encoded URLs are tested. Rust rejects a provider response containing a lone surrogate; TypeScript skips the malformed row. |
| a full set of excerpts still accepts missing metadata from later eligible duplicates (`search-results.test.ts:31`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |
| additional queries can recover from an empty degraded search without losing rank order (`search-results.test.ts:49`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |
| engine failures remain visible when all candidates are discarded or filtered (`search-results.test.ts:72`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |
| paper results use author lists and valid fallback dates without losing the article link (`search-results.test.ts:108`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |
| article metadata replaces missing provider values but preserves real titles and authors (`search-results.test.ts:147`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Full page metadata fills only missing provider fields. |
| PDF searches select explicit paper downloads and apply scope and deduplication to the chosen URL (`search-results.test.ts:173`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |
| extensionless PDF declarations apply only to the original download, never a redirect (`search-results.test.ts:202`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| actual PDF bytes yield a clearly marked provider excerpt (`search-results.test.ts:222`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| a later duplicate can fill an empty snippet at the result limit without relaxing filters (`search-results.test.ts:244`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |
| a successful redirect to an earlier failed result replaces its excerpt without changing rank (`search-results.test.ts:273`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Full page fixture covers redirect replacement and result ordering. |
| a provider URL too long to open after encoding leaves room for the next search result (`search-results.test.ts:312`) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |

### search-summary.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| summarizing Markdown without subpages leaves link discovery lazy (`search-summary.test.ts:10`) | covered | [src/extraction.rs](../src/extraction.rs) and [src/fetch_test.rs](../src/fetch_test.rs) — Markdown link discovery is skipped without subpages; local summary and no-child-fetch tests cover the workflow. |
| focused summaries receive late passages independently of highlights and displayed text (`search-summary.test.ts:31`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| a clipped URL alone cannot prompt a summary or crowd out a usable page (`search-summary.test.ts:61`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| a summary without a matching term keeps the available opening context in order (`search-summary.test.ts:88`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |

### search.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| metadata, text, highlights and combined search context preserve Unicode boundaries (`search.test.ts:17`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Unicode page and context limits, with metadata bounds in tests/search_options.rs. |
| each subpage must independently pass both phrase filters before truncation (`search.test.ts:43`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| filtered results are replaced in provider order without reading past the requested count (`search.test.ts:67`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| replacement reads share the 30-page budget with subpages (`search.test.ts:83`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| failed reads respect excerpt limits and still identify the fallback (`search.test.ts:109`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| a failed summary cancels other reads before they can request another summary (`search.test.ts:122`) | different | [tests/search_options.rs](../tests/search_options.rs) — Sequential Rust reads stop after a failed summary; TypeScript aborts several concurrent reads. |
| redirect aliases share a summary and leave room for the next distinct page (`search.test.ts:148`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| context limits never create a truncated search result URL (`search.test.ts:171`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| blank focus strings use the search query for highlights and summaries (`search.test.ts:185`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| passage ranking skips blank lines and counts each focus term once (`search.test.ts:207`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| subpage redirects cannot repeat the parent or an earlier child (`search.test.ts:238`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| equivalent subpage target hints do not outweigh two distinct matches (`search.test.ts:252`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| advanced search follows a targeted Markdown subpage within the requested budget (`search.test.ts:274`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| cancellation during the final summary prevents a late result and further page reads (`search.test.ts:292`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — A real MCP HTTP cancellation prevents a late summary and subsequent page reads; the fake resolver is test-only. |
| shared subpages are read once per search even across batches and on failure (`search.test.ts:314`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| a shared subpage leaves the last read in the budget for a replacement (`search.test.ts:349`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |

### service.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| page user agents must be a single printable header value (`service.test.ts:14`) | covered | [tests/http.rs](../tests/http.rs) — Matching behavior exercised. |
| page reads use the per-request user agent or server default across redirects (`service.test.ts:20`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Matching behavior exercised. |
| selection is deterministic, closed and bounded by the operator (`service.test.ts:56`) | covered | [tests/http.rs](../tests/http.rs) — Matching behavior exercised. |
| stdio uses the operator allowlist independently of HTTP listener settings (`service.test.ts:73`) | covered | [tests/http.rs](../tests/http.rs) — Matching behavior exercised. |
| mode + ' discovery and rejected calls on all tools' (`service.test.ts:95`) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — HTTP and stdio discovery, schemas, annotations, help and rejected calls are checked. |
| the HTTP adapter enforces the selection and validates legacy discovery (`service.test.ts:260`) | covered | [tests/http.rs](../tests/http.rs) — Matching behavior exercised. |
| a failed HTTP bind releases the research database for a retry (`service.test.ts:310`) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — A failed HTTP bind releases the SQLite database. |
| reject a non-finite value in a free-form input row before it can become JSON null (`service.test.ts:325`) | different | [tests/service_audit.rs](../tests/service_audit.rs) — Stdio returns a correlated JSON-RPC invalid-params error for a valid unambiguous call with an out-of-range number; TypeScript returns a tool-level isError result. |
| standalone crawling discovery does not direct the agent to a disabled web_fetch tool (`service.test.ts:342`) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — Local MCP service exercises the behavior. |

### settings.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| HTTP ports are decimal port numbers in the usable TCP range (`settings.test.ts:6`) | covered | [tests/cli_config.rs](../tests/cli_config.rs) — Matching behavior exercised. |
| reject unusable bearer values at startup without printing them (`settings.test.ts:16`) | covered | [tests/cli_config.rs](../tests/cli_config.rs) — Matching behavior exercised. |
| URL configuration errors identify the variable and omit its value (`settings.test.ts:31`) | covered | [tests/cli_config.rs](../tests/cli_config.rs) — Matching behavior exercised. |

### stdio.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| shutdown + ' cancels retained work before the stdio process exits' (`stdio.test.ts:13`) | covered | [tests/stdio.rs](../tests/stdio.rs) — Matching behavior exercised. |

### subpage-target.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| 'targeted subpages distinguish ' + hint + ' in ' + body (`subpage-target.test.ts:27`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| type + ' subpage hints match visible labels even when an earlier link shares the URL' (`subpage-target.test.ts:42`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end local page and provider fixtures exercise the source case. |
| subpage hints match decoded paths without rewriting the requested URL (`subpage-target.test.ts:54`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |

### synthesis.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| validate every citation in numeric groups and ranges against declared sources (`synthesis.test.ts:5`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| incomplete or refused model responses cannot pass as successful JSON (`synthesis.test.ts:23`) | covered | [tests/synthesis_audit.rs](../tests/synthesis_audit.rs) — Matching behavior exercised. |
| overflow in structured output must not turn a validated number into null on the wire (`synthesis.test.ts:38`) | covered | [tests/synthesis_audit.rs](../tests/synthesis_audit.rs) — Overflow is rejected with a number diagnostic; valid structured values remain intact. |
| repeat requests share only an exact, independent snapshot of the last output schema (`synthesis.test.ts:49`) | different | [tests/synthesis_audit.rs](../tests/synthesis_audit.rs) — Validator snapshot isolation is tested; Rust does not cache or reuse validator identities. |
| out-of-range schema numbers cannot alias a cached JSON null (`synthesis.test.ts:69`) | different | [tests/synthesis_audit.rs](../tests/synthesis_audit.rs) — Out-of-range JSON is rejected by serde before schema validation; Rust has no validator cache. |
| output schema character limit counts Unicode code points (`synthesis.test.ts:75`) | covered | [tests/synthesis_audit.rs](../tests/synthesis_audit.rs) — Matching behavior exercised. |
| model answer limit counts Unicode code points before parsing JSON (`synthesis.test.ts:83`) | covered | [tests/synthesis_audit.rs](../tests/synthesis_audit.rs) — Matching behavior exercised. |
| model numbers cannot be rounded into valid citations or structured output (`synthesis.test.ts:95`) | covered | [tests/research.rs](../tests/research.rs) — Matching behavior exercised. |
| invalid Unicode in model text, structured keys and values fails before storage (`synthesis.test.ts:114`) | different | [tests/synthesis_audit.rs](../tests/synthesis_audit.rs) — Lone surrogates are rejected as invalid JSON; diagnostics and negative-zero serialization differ from TypeScript. |

### text.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| a document that leaves a fence open at EOF cannot absorb the next fetched page (`text.test.ts:12`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Page batches and rendered cards keep later sections outside open fences. |
| open source fences cannot turn later source cards or excerpt notices into code (`text.test.ts:30`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Page batches and rendered cards keep later sections outside open fences. |
| search closes the summary, primary page and each child before the next section (`text.test.ts:39`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — End-to-end summary, primary and child fences remain distinct. |
| truncated balanced fences retain their original marker and stay within the character limit (`text.test.ts:61`) | covered | [tests/tools.rs](../tests/tools.rs) — Matching behavior exercised. |
| cutting a web address cannot create a clickable link to a different page (`text.test.ts:69`) | covered | [tests/tools.rs](../tests/tools.rs) — Matching behavior exercised. |
| the combined search budget cannot turn a subpage URL into a different address (`text.test.ts:91`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Combined context truncation cannot emit a clipped subpage URL. |
| search snippet limits and fallback notices do not preserve half of an address (`text.test.ts:100`) | covered | [src/fetch_test.rs](../src/fetch_test.rs) — Live highlights and fallback clipping tests prevent partial URLs. |
| cutting immediately before sentence punctuation preserves a complete bare URL (`text.test.ts:133`) | covered | [tests/tools.rs](../tests/tools.rs) — Matching behavior exercised. |

### workflow.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| limits and unavailable filters fail before dispatch (`workflow.test.ts:13`) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — Local MCP service exercises the behavior. |
| one approved research job runs once, scoped by owner, with interruptible waiting (`workflow.test.ts:28`) | covered | [tests/sdk-smoke.mjs](../tests/sdk-smoke.mjs) — Matching behavior exercised. |
| mode + ' all tools with local search and model fixtures' (`workflow.test.ts:49`) | different | [tests/workflow-fixture.mjs](../tests/workflow-fixture.mjs) exercises all tools over both transports with local search, model and HTTPS fixtures, including cancellation/resume, progress, summaries, research and provider failures; [tests/network_audit.rs](../tests/network_audit.rs) covers search cancellation. [tests/stdio_errors.rs](../tests/stdio_errors.rs) and [tests/http_audit.rs](../tests/http_audit.rs) cover invalid Unicode. TypeScript returns a tool-level error for unpaired surrogates; Rust returns a correlated JSON-RPC invalid-params error on stdio and a JSON parse error on HTTP. |
| unreadable results without excerpts cannot ground research (`workflow.test.ts:449`) | covered | [tests/research_planning.rs](../tests/research_planning.rs) — Matching behavior exercised. |
| publication filters require a valid calendar date (`workflow.test.ts:459`) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |

## Exa MCP


### unit/api/mcp.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [falls back to EXA_API_KEY without marking it as user-provided](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:150) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [uses x-api-key as the highest-priority user-provided API key](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:162) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [passes the MCP session id through request config and sanitized MCP request](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:183) | not applicable | Exa hosted sanitized request configuration; local transport manages session ownership directly. |
| [passes one structured MCP client object using request headers](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:198) | not applicable | Exa hosted client metadata projection has no corresponding local provider interface. |
| [falls back to unknown when initialize clientInfo cannot be extracted](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:218) | different | [tests/http_audit.rs](../tests/http_audit.rs) — Malformed initialize clientInfo is rejected rather than replaced with unknown. |
| [assigns a stateless MCP session id on initialize responses](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:246) | covered | [tests/http.rs](../tests/http.rs) — Matching behavior exercised. |
| [stores initialize clientInfo and reuses it for later session requests](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:267) | not applicable | Exa Redis-backed clientInfo persistence; the local server does not use Redis. |
| [does not assign an MCP session id on non-initialize responses](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:332) | covered | [tests/http_audit.rs](../tests/http_audit.rs) — Matching behavior exercised. |
| [uses a plain Authorization bearer token before query parameters](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:351) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [uses an OAuth JWT from Authorization bearer tokens](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:370) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [accepts a keyless OAuth JWT from Authorization bearer tokens](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:394) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns 401 with invalid_token WWW-Authenticate when a Bearer JWT fails verification](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:417) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns 401 with invalid_token error for plugin clients sending an invalid OAuth JWT](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:442) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [uses exaApiKey query parameters when no key header is present](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:464) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [expands the agent tool alias from query parameters](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:477) | different | [tests/http_audit.rs](../tests/http_audit.rs) — The agent_tools alias registers agent_run and agent_run_status; Exa registers only agent_run. |
| [enables agent tools with key](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:491) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [expands the agent tool alias from ENABLED_TOOLS](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:509) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [requires auth before initializing MCP when query-selected tools require user-provided auth](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:525) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [requires auth before initializing MCP when an explicit selected tool requires user-provided auth](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:559) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [allows unauthenticated requests when only public tools are selected](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:574) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [accepts %s as a defaultSearchType query parameter](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:588) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [ignores the defaultSearchType query parameter %o, which names no search type](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:599) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [falls back to DEFAULT_SEARCH_TYPE=%s from the environment](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:611) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [prefers ?defaultSearchType over DEFAULT_SEARCH_TYPE](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:622) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [reads %o as dynamicHighlights %o](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:632) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [falls back to DYNAMIC_HIGHLIGHTS from the environment](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:644) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [prefers ?dynamicHighlights over DYNAMIC_HIGHLIGHTS](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:652) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [falls back to DEFAULT_SEARCH_TYPE when ?defaultSearchType is invalid](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:662) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [ignores a DEFAULT_SEARCH_TYPE that names no search type](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:672) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [uses agentCallWindowMs from the query parameter before the environment](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:681) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [requires auth before initializing MCP when OAuth is forced](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:693) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns 401 with WWW-Authenticate when ?login is set and no credentials are present (#378)](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:703) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [accepts ?login=true as an explicit OAuth challenge opt-in](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:726) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [does not force OAuth when login=false so free-tier remains available](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:734) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [allows authenticated requests through when ?login is set](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:747) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [uses the internal bypass API key without treating it as user-provided](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:765) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [does not swap to the bypass API key when the user provides their own key](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:784) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [adds CORS headers to successful MCP responses](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:804) | different | [tests/http.rs](../tests/http.rs) — Local allowlisted-origin CORS is tested; Exa expects wildcard origin and different fixed headers. |
| [rejects unparsable JSON bodies before they reach the MCP handler](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:818) | different | [tests/http_audit.rs](../tests/http_audit.rs) and [src/http.rs](../src/http.rs) — Malformed JSON returns 400 with JSON-RPC parse error and configured-origin CORS before provider dispatch or session-handler construction. Exa uses a fixed error message and wildcard CORS; Rust preserves rmcp’s message and restricts CORS to the configured origin. |
| [passes non-JSON content types through without parsing the body](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:836) | different | [tests/http_cancellation.rs](../tests/http_cancellation.rs) — The adapter forwards non-JSON without reading it; the MCP SDK returns 415 rather than Exa’s mocked handler response. |
| [returns CORS headers for MCP preflight requests](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:849) | different | [tests/http.rs](../tests/http.rs) — Local preflight and denied origins are tested; Exa expects wildcard origin and a fixed Max-Age. |
| [includes CORS headers on OAuth challenge responses](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:859) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [includes CORS headers on rate limit responses](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:871) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [rate limits batched tools/call requests when over the limit](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:897) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [charges one rate limit token per tools/call member in a batch](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:925) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [does not rate limit batches without tools/call members](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:954) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [requires auth before initializing MCP when deep researcher tools are selected](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:982) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [includes CORS headers when the MCP handler throws](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:997) | different | [src/http.rs](../src/http.rs) — Explicit 500 responses retain configured-origin CORS; Exa tests a thrown JavaScript handler exception. |
| [serves OAuth protected resource metadata for the MCP resource](/home/aras/workspace/exa-mcp-server/tests/unit/api/mcp.test.ts:1009) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |

### unit/claudePlugin.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [%s declares a valid name matching its directory](/home/aras/workspace/exa-mcp-server/tests/unit/claudePlugin.test.ts:36) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [ships the same skills as the repository root](/home/aras/workspace/exa-mcp-server/tests/unit/claudePlugin.test.ts:46) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [carries the package version](/home/aras/workspace/exa-mcp-server/tests/unit/claudePlugin.test.ts:61) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [contains nothing that triggers a dependency install](/home/aras/workspace/exa-mcp-server/tests/unit/claudePlugin.test.ts:68) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |

### unit/mcp-handler.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [registers the default public tools, help prompt, and tools resource](/home/aras/workspace/exa-mcp-server/tests/unit/mcp-handler.test.ts:12) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — Local default tools, help and catalog verified. |
| [accepts prompts/get for web_search_help when arguments are omitted](/home/aras/workspace/exa-mcp-server/tests/unit/mcp-handler.test.ts:42) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — Local MCP service exercises the behavior. |
| [respects explicit tool selection and deprecated aliases](/home/aras/workspace/exa-mcp-server/tests/unit/mcp-handler.test.ts:71) | different | [tests/service_audit.rs](../tests/service_audit.rs) — Explicit selection is tested; Exa legacy _exa aliases are not supported. |
| [only registers deep_search_exa when the user provided an API key](/home/aras/workspace/exa-mcp-server/tests/unit/mcp-handler.test.ts:85) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [registers opt-in Agent tools, prompt, and schema resource when authenticated](/home/aras/workspace/exa-mcp-server/tests/unit/mcp-handler.test.ts:96) | different | [tests/service_audit.rs](../tests/service_audit.rs) — Agent prompts and resources are tested; Exa API-key gating is not part of this backend. |
| [does not register Agent tools without user-provided auth](/home/aras/workspace/exa-mcp-server/tests/unit/mcp-handler.test.ts:157) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |

### unit/stdio.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [buildConfigFromEnv treats EXA_API_KEY as user-provided](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:59) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [buildConfigFromEnv expands the agent tool alias](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:79) | different | [tests/service_audit.rs](../tests/service_audit.rs) — The agent_tools alias selects both agent_run and agent_run_status; Exa selects only agent_run. |
| [buildConfigFromEnv leaves userProvidedApiKey false when EXA_API_KEY is missing](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:89) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [buildConfigFromEnv reads DYNAMIC_HIGHLIGHTS=%s as %s](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:109) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [buildConfigFromEnv includes optional integration metadata](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:121) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [buildConfigFromEnv accepts %s as a default search type](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:133) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [buildConfigFromEnv ignores the default search type %o, which names no search type](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:144) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [main() wires the McpServer through stdio transport with env-derived config](/home/aras/workspace/exa-mcp-server/tests/unit/stdio.test.ts:155) | covered | [tests/stdio.rs](../tests/stdio.rs) — Matching behavior exercised. |

### unit/toolRegistry.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [expands agent_tools to the single agent_run tool](/home/aras/workspace/exa-mcp-server/tests/unit/toolRegistry.test.ts:5) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [maps every legacy Agent selection to agent_run](/home/aras/workspace/exa-mcp-server/tests/unit/toolRegistry.test.ts:9) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [deduplicates aliases and the canonical name](/home/aras/workspace/exa-mcp-server/tests/unit/toolRegistry.test.ts:21) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |

### unit/tools/agentProgress.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [correlates nested tool and source activity to the parent call](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentProgress.test.ts:16) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [uses native search trace tool names and call IDs](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentProgress.test.ts:63) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [ignores unknown events without changing meaningful activity](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentProgress.test.ts:83) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [builds bounded aggregate summaries and heartbeat messages](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentProgress.test.ts:90) | different | [tests/progress.rs](../tests/progress.rs) — Local aggregate counts and idle heartbeat are covered; Exa provider narration is absent. |
| [emits leading and trailing updates for a burst](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentProgress.test.ts:119) | different | [tests/progress.rs](../tests/progress.rs) — The local watch channel coalesces snapshots and does not promise Exa callback order. |
| [flushes coalesced state before an immediate milestone](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentProgress.test.ts:156) | different | [tests/progress.rs](../tests/progress.rs) — The local watch channel does not guarantee Exa flush-before-milestone callbacks. |

### unit/tools/agentRun.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [defaults every client to a 45-second window](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:131) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [clamps the default window to a shorter platform ceiling](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:135) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [honors AGENT_CALL_WINDOW_MS above the default window](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:139) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [caps AGENT_CALL_WINDOW_MS at max duration minus headroom](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:143) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [accepts new-run, resume, provider, and effort inputs](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:156) | different | [tests/agent_contract.rs](../tests/agent_contract.rs) — Local inputs are covered; only SearXNG is supported and Exa providers and cost budgets are not. |
| [rejects malformed run IDs, providers, and effort values](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:185) | covered | [tests/agent_contract.rs](../tests/agent_contract.rs) — Stdio MCP validation exercises the source cases. |
| [includes the run ID and a useful event field](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:198) | different | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Local start messages include the run ID and phase; Exa provider event names and payload text are not present. |
| [caps progress messages](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:207) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Local MCP notifications are bounded, monotonic and include an idle heartbeat. |
| [does not start a paid run when the request is already aborted](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:215) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns a run-ID handoff at the call boundary without cancelling](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:235) | different | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Initial and resumed HTTP handoffs are tested; Exa-only handoffReason is not emitted. |
| [cannot hand off a run when the stream has not yielded an ID by the boundary](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:259) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [turns clean EOF and read errors with a known ID into recoverable handoffs](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:279) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns a resumable handoff when abort races a stream read failure](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:302) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [bounds a hanging progress callback](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:328) | covered | [tests/progress_peer.rs](../tests/progress_peer.rs) — Stalled and failed progress transport cannot lose a new or retained job ID or prevent completion. |
| [stops waiting without cancelling when a resume request is already aborted](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:350) | different | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Rust drops an already-cancelled HTTP future rather than returning an Exa handoff response. |
| [returns a run-ID handoff without cancelling when a resume wait is aborted mid-poll](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:373) | different | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Cancelled resume preserves the running job; Rust does not guarantee an Exa-style response to a disconnected client. |
| [always creates new runs with streaming and returns the canonical terminal shape](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:400) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [forwards a provider outside the self-serve list for the API to authorize](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:433) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [forwards an explicit effort](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:443) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [forwards a budget with the effort](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:449) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [relays monotonic MCP progress notifications](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:463) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Local MCP notifications are bounded, monotonic and include an idle heartbeat. |
| [bridges richer events and ignores unknown events until terminal](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:479) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [uses the heartbeat only after meaningful progress becomes idle](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:516) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Local MCP notifications are bounded, monotonic and include an idle heartbeat. |
| [returns a non-error run-ID handoff without cancelling at the stream boundary](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:555) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [warns about unknown upstream state when a stream fails before yielding an ID](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:575) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [resumes a retained run with GET polling](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:585) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns the ID again if a resumed run outlives another call window](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:605) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Matching end-to-end local behavior exercised. |
| [returns the retained run when the MCP client aborts a streaming create call](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:624) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Matching behavior exercised. |
| [stops a resume wait without cancelling when the MCP client aborts](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:646) | different | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Cancelled resume preserves the running job; Rust does not guarantee an Exa-style response to a disconnected client. |
| [errors if the MCP client aborts before a run ID is received](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:671) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns failed and cancelled terminal states](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:686) | covered | [tests/agent_contract.rs](../tests/agent_contract.rs) — Matching behavior exercised. |
| [registers the MCP outputSchema alongside the input schema](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:727) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Matching behavior exercised. |
| [serializes nullable strings as anyOf branches, not a type array](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:733) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [emits completed runs with nullable output, files, and stopReason](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:748) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [emits running handoffs](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:793) | covered | [tests/http_research_cancel.rs](../tests/http_research_cancel.rs) — Matching end-to-end local behavior exercised. |
| [emits cancelled runs](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:806) | covered | [tests/agent_contract.rs](../tests/agent_contract.rs) — Matching behavior exercised. |
| [emits failed runs as isError with schema-conformant structuredContent](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:824) | covered | [tests/stdio.rs](../tests/stdio.rs) — Matching behavior exercised. |
| [falls back to a text-only error when the terminal payload has no usable ID](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:848) | not applicable | Exa external terminal stream payload; local job IDs are allocated and persisted internally. |
| [never emits structuredContent for pre-ID stream failures](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:860) | covered | [tests/agent_contract.rs](../tests/agent_contract.rs) — Matching behavior exercised. |
| [rejects invalid argument combinations and resume-only create options](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:868) | covered | [tests/agent_contract.rs](../tests/agent_contract.rs) — Stdio MCP validation exercises the source cases. |
| [requires user authentication](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:885) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [registers the streaming handoff contract and non-idempotent annotations](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:892) | different | [tests/agent_contract.rs](../tests/agent_contract.rs) — Local annotations and resume schema are tested; Exa long-running/alternative-tool prose differs. |
| [only names alternative tools that are registered in the session](/home/aras/workspace/exa-mcp-server/tests/unit/tools/agentRun.test.ts:909) | different | [tests/agent_contract.rs](../tests/agent_contract.rs) — Agent-only listings do not name disabled tools; Exa alternative-tool guidance is not emitted. |

### unit/tools/config.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [includes the Exa integration header](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:9) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [appends source and forwards MCP session id as an Exa reporting header when present](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:15) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [includes Authorization bearer header when OAuth access token is present](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:27) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [forwards MCP client metadata as one structured header](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:38) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [omits oversized MCP client metadata](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:65) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [escapes non-ASCII MCP client metadata into a header-safe JSON string](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:77) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [percent-encodes non-ASCII bytes of the integration source](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:88) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [sets API key auth and Agent integration headers](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:97) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [uses OAuth without falling back to x-api-key](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:113) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |
| [forwards MCP client metadata through shared header plumbing](/home/aras/workspace/exa-mcp-server/tests/unit/tools/config.test.ts:122) | not applicable | Exa-specific hosted API, OAuth, integration metadata, plugin packaging or upstream behavior. |

### unit/tools/searchType.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [accepts %s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:44) | not applicable | Exa internal type parser; local accepted and rejected modes are covered through JSON Schema. |
| [names no search type for %o](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:50) | not applicable | Exa internal parser undefined-return contract; local invalid inputs are rejected by JSON Schema. |
| [lists the legacy types after the recommended ones](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:59) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [searches with auto when no default search type is configured](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:74) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [sends the configured %s default unchanged](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:83) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [does not let the caller choose the search type](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:99) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [advertises auto and lite and describes fast and instant as legacy](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:119) | different | [tests/search_options.rs](../tests/search_options.rs) — The four local modes are accepted; the shared schema does not describe fast/instant as Exa legacy modes. |
| [rejects the %o type at schema validation](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:133) | covered | [tests/search_options.rs](../tests/search_options.rs) — Matching behavior exercised. |
| [searches with auto when no type is given](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:142) | not applicable | Exa POST type field; the SearXNG backend does not send an Exa request. |
| [searches with auto when the server has a default search type configured](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:154) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [still accepts the legacy %s type and sends it unchanged](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:172) | not applicable | Exa POST legacy type field; the SearXNG backend does not send an Exa request. |
| [sends the parameters lite does not serve when the type is %s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:189) | not applicable | Exa upstream parameter forwarding contract; SearXNG has different parameters. |
| [sends a lite search with every parameter lite serves and no livecrawl default](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:210) | not applicable | Exa lite POST and livecrawl defaults; this server uses SearXNG. |
| [refuses a lite search that sets %o without calling the API](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:250) | not applicable | Exa lite supports a different set of retrieval options; local lite rejects page retrieval options. |
| [names every parameter lite does not serve, top-level ones first](/home/aras/workspace/exa-mcp-server/tests/unit/tools/searchType.test.ts:281) | not applicable | Exa-specific lite restrictions and request diagnostics differ from the local snippet contract. |

### unit/tools/validation.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [%s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:16) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [rejects %s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:27) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [accepts %s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:40) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [falls back to undefined on %s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:54) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [undefined stays undefined](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:64) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [treats %s as unset, not 0](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:70) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [accepts positive number](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:84) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [%s -> undefined](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:90) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [coerces %s -> %s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:106) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [falls back to undefined on %s](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:125) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [undefined stays undefined](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:135) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [accepts arrays, JSON-encoded arrays, and bare URL strings](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:144) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [each lenient helper produces a JSON Schema with a type field](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:178) | not applicable | Exa zod lenient helpers are not used; local advertised tool schema fields are tested in [tests/service_audit.rs](../tests/service_audit.rs). |
| [each registered tool advertises non-empty inputSchema fields](/home/aras/workspace/exa-mcp-server/tests/unit/tools/validation.test.ts:200) | covered | [tests/service_audit.rs](../tests/service_audit.rs) — Local MCP service exercises the behavior. |

### unit/tools/webFetch.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [sends a contents request and formats fetched pages with per-url errors](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webFetch.test.ts:34) | not applicable | Exa contents POST, integration headers and response fields; local per-URL fetch errors are tested separately. |
| [returns an MCP error when all URLs fail](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webFetch.test.ts:74) | covered | [tests/tools.rs](../tests/tools.rs) — Matching behavior exercised. |

### unit/tools/webSearch.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [sends a sanitized search request and formats highlighted results](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearch.test.ts:34) | not applicable | Exa POST, integration headers and response fields; local SearXNG search and cards are tested separately. |
| [uses an instant default search type when configured](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearch.test.ts:78) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [requests dynamic highlights with the Exa-Beta header when the server has them on](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearch.test.ts:102) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [returns a friendly message when Exa has no results](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearch.test.ts:119) | covered | [tests/search_results.rs](../tests/search_results.rs) — Matching behavior exercised. |

### unit/tools/webSearchAdvanced.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [requests dynamic highlights with the Exa-Beta header when the server has them on](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearchAdvanced.test.ts:32) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [sends no highlights when the server has dynamic highlights on but the call does not enable them](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearchAdvanced.test.ts:50) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [refuses highlightsMaxCharacters without calling the API when the server has dynamic highlights on](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearchAdvanced.test.ts:61) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [allows dynamic highlights on a lite search](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearchAdvanced.test.ts:82) | not applicable | Exa beta dynamic highlights on lite; local lite is a snippet-only contract. |
| [keeps per-URL highlights and sends no Exa-Beta header with server config %o](/home/aras/workspace/exa-mcp-server/tests/unit/tools/webSearchAdvanced.test.ts:98) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |

### unit/utils/agentErrorHandler.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [marks 402 as not retryable and points at billing](/home/aras/workspace/exa-mcp-server/tests/unit/utils/agentErrorHandler.test.ts:6) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [keeps the API message and adds no guidance for statuses without one](/home/aras/workspace/exa-mcp-server/tests/unit/utils/agentErrorHandler.test.ts:20) | not applicable | Exa raw API error-message formatting; local backend errors deliberately do not expose provider bodies. |
| [formats non-Exa errors with the tool name](/home/aras/workspace/exa-mcp-server/tests/unit/utils/agentErrorHandler.test.ts:29) | not applicable | Exa JavaScript thrown-error formatting; local backend errors are sanitized. |

### unit/utils/errorHandler.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [formats free MCP rate limits as an isError notice with API key setup guidance](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:15) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [formats keyed 429s as normal Exa errors without the rate-limit marker](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:24) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [keeps Exa error status and timestamp when rate limit guidance does not apply](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:38) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [formats unknown errors without throwing](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:56) | not applicable | Exa handler formats arbitrary JavaScript thrown primitives; Rust uses typed errors. |
| [retries transient Exa errors before resolving](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:63) | covered | [tests/search_results.rs](../tests/search_results.rs) — Local transient search errors retry and then succeed. |
| [does not retry non-transient Exa errors](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:77) | covered | [tests/retry.rs](../tests/retry.rs) — Matching behavior exercised. |
| [resolves when the wrapped function completes before the timeout](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:84) | not applicable | Exa generic withTimeout helper; local operations use tokio timeouts. |
| [rejects with the expected message when the timeout is exceeded](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:92) | not applicable | Exa generic withTimeout helper; local operations use tokio timeouts. |
| [propagates errors from the wrapped function](/home/aras/workspace/exa-mcp-server/tests/unit/utils/errorHandler.test.ts:102) | not applicable | Exa generic withTimeout helper; local operations use typed Rust error returns. |

### unit/utils/exaResponseSanitizer.test.ts

| Source case | Assessment | Rust evidence / note |
| --- | --- | --- |
| [removes sensitive keys recursively](/home/aras/workspace/exa-mcp-server/tests/unit/utils/exaResponseSanitizer.test.ts:12) | not applicable | Exa response-object sanitizer; local SearXNG results use a safe-field projection. |
| [keeps safe search fields and drops invalid or sensitive response data](/home/aras/workspace/exa-mcp-server/tests/unit/utils/exaResponseSanitizer.test.ts:30) | not applicable | Exa response-object sanitizer; local SearXNG results use a safe-field projection. |
| [sanitizes contents responses through the same top-level response rules](/home/aras/workspace/exa-mcp-server/tests/unit/utils/exaResponseSanitizer.test.ts:77) | not applicable | Exa contents response sanitizer; local fetch uses its own response contract. |
| [preserves structured deep search output content while sanitizing grounding](/home/aras/workspace/exa-mcp-server/tests/unit/utils/exaResponseSanitizer.test.ts:100) | not applicable | Exa structured deep-search sanitizer; local research validates its own output and grounding. |
| [keeps well-formed notices with their details and drops malformed ones](/home/aras/workspace/exa-mcp-server/tests/unit/utils/exaResponseSanitizer.test.ts:133) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [keeps well-formed warnings without any extra fields](/home/aras/workspace/exa-mcp-server/tests/unit/utils/exaResponseSanitizer.test.ts:159) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |
| [leaves notices and warnings out of sanitized search responses](/home/aras/workspace/exa-mcp-server/tests/unit/utils/exaResponseSanitizer.test.ts:169) | not applicable | Exa-specific API, provider contract, coercion, billing, streaming or hosted-service behavior. |


Counts of static declarations: covered: 229; partial: 3; different: 35; missing: 0; not applicable: 155. These counts do not count parameter variants separately.
