# Web UI for zero: assessment of the other engines and a prioritized plan

Written 2026-12-11. Sources read: `llama.cpp/ui` (Llama Chat, SvelteKit), `inferzero/webui` + `docs/server.md` + `docs/features.md`,
`granit/serve/web` (the Basalt console), `Strata/terminal/serve/web` + `docs/TERMINAL.md`, `vllm/examples`. The initial comparison used source trees and documentation for sizes and feature lists. Licences: llama.cpp MIT, granit MIT, Strata MIT, inferzero Apache-2.0, vllm Apache-2.0.

## Where zero stands on 2026-12-16

- The [server](server.md) supports Qwen4, `--fake`, up to eight parallel slots, prompt caching,
  speculation and authenticated API access. Server prerequisites S1 through S8 are implemented.
- `-DZERO_BUILD_WEB_UI=ON` builds and embeds the [pinned chat client](../web-ui/VENDOR.md).
  The default build returns 404 at `/`. A prebuilt client is also supported.
  See the [build instructions](server.md#optional-embedded-browser-assets).
- The API exposes model capabilities, text tokenization, live slot and queue snapshots, Prometheus
  metrics and final timings. Streaming clients can opt in to prefill and queue events. See the
  [route contracts](server.md#routes) for field names and authentication.

- Constraints from `AGENTS.md`: no Python in `scripts/` (shell or compiled tools only); per-token model work stays on the GPU (a UI only
  displays); files stay small and single-purpose. Memory: the user wants low RAM and a single binary (`zero`), llama.cpp flag names.
- What the engine already knows and a UI could show: prefill and decode tok/s, MTP/draft acceptance counts and kept-draft length, prompt-cache
  hit, context fill, `--profile` per-kernel times, GPU clock (770-2298 MHz swings), memory (GPUReclaim-aware free memory).

## What the other engines ship

| Engine | UI | Size / stack | Server-side state | Distinctive features |
| --- | --- | --- | --- | --- |
| **llama.cpp** | "Llama Chat": SvelteKit app on a component library, embedded in `llama-server` (CMake `ui-assets.cmake` generates `ui.cpp`, optional gzip); also `npx llama-chat` against any server | built `dist` 8.4 MB (mostly PWA splash PNGs); needs Node only to rebuild | none: conversations live in browser IndexedDB | streaming + reasoning blocks, branching by edit/regenerate, tabs, search, import/export, images/PDF/audio/text attachments, Markdown+KaTeX+Mermaid, code highlighting, MCP client with permission prompts, built-in agent loop, router-mode model manager (load/unload/download), context gauge, per-reply timings, resumable streams after a dropped connection, voice dictation, PWA, light/dark, shortcuts, Hugging Face sharing |
| **inferzero** | one hand-written `webui/index.html` (380 KB, no framework) served by `serverz` | single file | **server keeps** one folder per chat (files, images, audio), memory notes, projects | chats, Files (reads DOCX/PDF/XLSX), web search + page reading done by the server, Talk (open mic, sentence-wise TTS, barge-in), Transcripts/Meetings, **Queue and Steer** (type while it answers; steer into the running answer), memory + projects (folder + AGENTS.md), MCP servers, GPU-memory and advanced settings panels, remote access (tunnel + password, PWA on phone), prefill progress shown from `: prefill N/M` SSE comments |
| **granit (Basalt)** | "console": vanilla JS (`app.js` 87 KB, `chat.js` 38 KB, `monitor.js`, `bench.js`, `share.js`, `logs.js`, i18n en/es/ru/zh), 544 KB total, served by the Python server | no build step | server keeps request log, parked conversations, totals | **speed hero** (live tok/s), request monitor with search/filter and per-request read view (keyboard j/k), slots, hardware pane, log pane, **built-in benchmark** (`bench.js`), **share card** of best decode/prefill with build and commit, Prometheus `/metrics`, language picker, security headers |
| **Strata** | web app (`app.js` 115 KB, chats UI, history, math, i18n locales) plus `monitor.html` + a Textual terminal monitor | 1.2 MB with fonts, no framework build | chat store on server | telemetry schema v1 with documented field sources and "missing is `--`, never copied" rule, per-GPU VRAM trend, in-flight/occupied slots/queued shown as distinct fields, first-token time split (queue, load, prompt read), expert heat/hit-rate view (`experts.js`), prompt-read progress as "read N new", read-only `status --json` for other UIs |
| **vllm** | none built in; examples with Gradio, Prometheus/Grafana and Perses dashboards, OpenTelemetry | examples only | n/a | metrics-first: scrape `/metrics`, import a dashboard |

## Options for zero

| Option | What it is | Effort | Pros | Cons |
| --- | --- | --- | --- | --- |
| **A. Embed llama.cpp's built Llama Chat** | Vendor `dist` (MIT) into the repo, generate `ui.cpp` with a CMake script (copy of `ui-assets.cmake`), serve from civetweb at `/`; add the endpoints it expects | S-M | Best chat UI of the five on day one: branching, attachments, reasoning blocks, tools/MCP, timings, PWA; no Node needed to *use* it; conversations stay in the browser, so zero stays stateless | Binary grows by the (gzipped) assets: strip the Apple splash PNGs (most of 8.4 MB); upstream moves fast, so a vendored build drifts; it expects llama-server extensions (`/props`, `timings`, `prompt_progress`, `/slots`, `/models` in router mode) that zero must fake or implement; rebuilding needs Node (we ship only the artefact); no zero-specific panels |
| **B. Own small UI, vanilla JS, embedded** | Chat + console in the style of granit (no framework, no build step), written for zero's API | M-L | Total control, tiny (target < 250 KB), can show engine-specific data (MTP acceptance, GPU clock, prompt cache), no Node anywhere, fits "one binary" | Chat features cost real work (Markdown, code, math, branching, attachments); we maintain it; risk of a mediocre chat while the console is good |
| **C. A + a zero console (recommended)** | Option A for chat at `/`, plus a small hand-written **console** page at `/console` (live tok/s, requests, last-reply timings, acceptance, GPU clock/memory, prompt cache, benchmark button, logs) fed by `/metrics` and a JSON status endpoint | M | Chat quality of A, engine insight of granit/Strata's monitor; the console is small (granit-sized `monitor.js` + `bench.js` ≈ 40 KB) and independent of upstream churn | Two pages to keep consistent (shared CSS tokens only) |
| D. Only metrics (vllm style) | `/metrics` + a Grafana dashboard JSON, no page | S | Cheap, standard | Not a UI; poor for a single laptop user |

Recommendation: **C**, built in the order of the priorities below. **Decided 2026-12-11: option A is done by vendoring the source and building it** (see "Decision").

## Decision (user, 2026-12-11): vendor the source and build from it

The optional chat UI uses the MIT-licensed llama.cpp source at `d3178706c` in
[web-ui/](../web-ui/). [VENDOR.md](../web-ui/VENDOR.md) lists the imported libraries,
local changes, refresh steps and browser test commands. The source build keeps
the npm lockfile and excludes generated dependencies and assets from Git.

The Zero variant offers browser tools and MCP as separate opt-ins. It disables
model management, voice and Hugging Face sharing. It supports text attachments and PDF text extraction. Sampling controls
match Zero's API. Conversations stay in IndexedDB.

**Statistics** — The chat setting controls per-reply measurements. The sidebar's
[Statistics overview](server.md#statistics-overview) opens `/console` in a new tab.
It reads protected server metrics, live slots, the queue and the last 100 requests.
Only timing, token counts, server-assigned IDs and outcomes are kept for the history.

## Classification

Priority: **P0** must have for a usable UI; **P1** should have, high value for zero's use; **P2** later, nice to have; **P3** skip (does not fit zero).
Effort: **S** < 1 day, **M** 1-3 days, **L** a week or more. "Src" names where the idea was seen. "Needs" lists server or engine work.

### Server prerequisites

| # | Item | Pri | Status |
| --- | --- | --- | --- |
| S1 | Qwen4 serving | P0 | Implemented with chat templates, tools, PLE, cache and draft flags |
| S2 | Embedded assets | P0 | Optional bundled source or prebuilt directory, gzip, ETags and cache policy |
| S3 | Model discovery | P0 | `/props`, `/v1/models`, `/tokenize` and an empty server tool list at `/tools` |
| S4 | Timings and prefill | P0 | Final SSE timings and opt-in `return_progress` events |
| S5 | Browser security | P0 | Host and origin checks, CSP, framing denied, public login assets, bearer-protected API |
| S6 | Prometheus metrics | P1 | Implemented, including device information when available |
| S7 | Slot status | P1 | `/slots` reports per-sequence phase, context usage, cache source and counts |
| S8 | Queue visibility | P1 | `/queue` reports FIFO positions by request ID. Opt-in streams announce the initial position |
| S9 | Resumable streams after a dropped connection | P2 | Deferred. `/v1/streams/lookup` reports no resumable sessions. Replay requires a reply buffer |
| S10 | Server-kept chats, files, memory and projects | P3 | Out of scope. Use browser storage |

### Chat features

| # | Item | Pri | Effort | Src | Notes |
| --- | --- | --- | --- | --- | --- |
| C1 | Streaming chat, stop button (`Esc`), regenerate, edit-and-resend, copy | **P0** | in A / M in B | all | disconnect already ends a reply server-side |
| C2 | Reasoning (`reasoning_content`) in a collapsible block, with a "think" / effort control mapped to `reasoning_effort` and `enable_thinking` | **P0** | in A / S in B | llama.cpp | Qwen4's template opens `<think>`; the server already returns `reasoning_content` |
| C3 | Markdown (GFM), code highlighting with copy button, tables | **P0** | in A / M in B | all | `marked` (granit ships it, 60 KB) |
| C4 | Conversations in the browser (IndexedDB), list, search, rename, delete, export/import JSON | **P0** | in A / M in B | llama.cpp | no server state |
| C5 | Generation settings panel: temperature, top-p, (top-k when added), max tokens, seed, system prompt; defaults from `/props` | **P0** | in A / S in B | llama.cpp | server rejects unsupported options with 400, so the panel must only show what is implemented |
| C6 | Context gauge and token count per message | P1 | S | llama.cpp | from `usage` and `/props` context |
| C7 | Per-reply stats line: prompt tok/s, decode tok/s, cached prefix, draft accepted/total | P1 | S | llama.cpp, granit | needs S4; distinguishes zero from generic UIs |
| C8 | Prefill progress bar during long prompts (N/M, ETA) | P1 | S | inferzero, llama.cpp | needs S4; pp is ~300-400 tok/s so a 8k prompt takes 20+ s and a silent UI looks hung |
| C9 | Branching by edit/regenerate (tree of replies) | P1 | in A / L in B | llama.cpp | cheap only through option A |
| C10 | [Browser tools and MCP](server.md#browser-tools-and-mcp) | Implemented | M | llama.cpp, inferzero | Each execution needs approval. The browser connects to permitted MCP origins and returns tool results to the model. |
| C11 | Image / PDF / text attachments | P2 | in A | llama.cpp, inferzero | [PNG and JPEG](mmproj.md) enabled by `/props` with `--mmproj`. Text and PDF text extraction remain available |
| C12 | KaTeX math, Mermaid diagrams | P2 | in A / M in B | llama.cpp, Strata | |
| C13 | Queue-and-steer (type while it answers) | P2 | M | inferzero | needs S8 and cancel-and-continue; a single GPU stream makes steering a restart of the reply |
| C14 | Light/dark, mobile layout, PWA, keyboard shortcuts | P2 | in A / S in B | llama.cpp | |
| C15 | i18n | P2 | S per language | granit, Strata | English first |
| C16 | Model manager / router mode (load, unload, download from Hub) | P3 | L | llama.cpp | one model per process; the CLI selects it |
| C17 | Voice, TTS, transcripts, meetings, web search, Hugging Face sharing | P3 | L | inferzero, llama.cpp | outside the engine's scope |
| C18 | Prompt-cache controls (`--prompt-cache FILE`): show "prefix cached: 7,800 of 7,900 tokens", button to drop it | P1 | S | zero-specific | memory `qwen4-prompt-cache`: 8.7 s to 0.06 s, so showing the hit is valuable |

### Console / observability

| # | Item | Pri | Effort | Src | Notes |
| --- | --- | --- | --- | --- | --- |
| M1 | Live speed hero: current decode tok/s, prefill tok/s, last-reply summary | P1 | S | granit | |
| M2 | Searchable request log and [request inspector](server.md#request-inspector) | Implemented | M | granit, Strata | Follow queued and active requests through completion. Inspect timing, cache use, token gaps, speculation and sampled hardware for the last 100 completions. Metadata only. |
| M3 | Speculation panel: drafts proposed/kept/accepted, kept-length histogram, acceptance per draft position, current draft-length threshold | P1 | S-M | zero-specific (granit `draft_cum`) | supports the MTP/DFlash2 work in `others.md` |
| M4 | GPU panel: clock (the 770-2298 MHz swing explains benchmark noise), temperature/power from sysfs, memory used and `GPUReclaim` | P1 | M | Strata, granit | Linux `xe` sysfs/fdinfo; render `--` for missing sensors, never invented values (Strata's rule) |
| M5 | **Benchmark button**: runs pp/tg with fixed prompt, shows a result card with build/commit, device, clock | P1 | M | granit `bench.js` | respects "no timing runs without a yes": the button is the yes; warm-up and clock readout included |
| M6 | Per-kernel profile view (`--profile` table with GB/s against the 69.5 GB/s ceiling) | P2 | M | inferzero `--prof`, others.md I18 | engine must expose it on request; useful for kernel work |
| M7 | Logs pane (server stderr ring) | P2 | S | granit | |
| M8 | Share card (best decode/prefill with build id) | P2 | S | granit | |
| M12 | Request states `queued`, `prompt`, `thinking`, `answering`, `finished` (granit `live.py`), shown in the log and in `/slots` | P1 | S | granit | replaces the rough phases in M2; finished ids kept (1024) so a late call hears "finished", not "unknown" |
| M13 | Lifetime totals file (requests, prompt, reused, written, prompt ms, decode ms) kept next to the config, read at start, written when a request ends | P2 | S | granit `totals.py` | survives restarts; skip the dollar-cost pricing |
| M14 | Latency histograms: time to first token, end-to-end, time per output token | P2 | S | granit, vllm | `/metrics`; first-token time split into queue, load, prompt read as Strata does |
| M15 | Draft counters per position (offered/accepted) and **tokens per verify pass** as the headline speculation number ("acceptance alone misleads") | P1 | S | granit `bench.js`, `/metrics` | engine already counts accepted and kept drafts; folds into M3 |
| M16 | Decode-gap counters (gaps over a bar, last and max gap in ms), engine decode-busy seconds and tokens | P2 | S | granit | exposes idle gaps between decode steps, the same question as others.md I1 |
| M17 | Benchmark with four fixed fixtures in a **fixed order** (conversation, structured output, prose, 16.7k-token prefill), because drafter state carries across requests; seeded filler text, same on every machine | P1 | M | granit `bench.js` | folds into M5; the order and the filler rule are what make runs comparable |
| M9 | Prometheus dashboard JSON (Grafana/Perses) | P3 | S | vllm | only if someone scrapes |
| M10 | Expert selection heatmap | Implemented | M | Strata `experts.js` | [Expert activity](server.md#expert-activity) shows routing frequency, per-layer load and top experts for prefill and decode. Qwen4 collects these counts automatically. |
| M11 | Remote access (tunnel, password, install as phone app) | P3 | L | inferzero | `--api-key` plus the user's own reverse proxy covers it |

## Implementation phases

1. **Phase 1, chat (P0) implemented.** The source build embeds the gzip assets and omits Apple splash images.
   Chrome tests cover streaming, regeneration, persistence, reasoning, cancellation, settings, API keys, mobile text attachments and a cached 4k-token follow-up.
   A Qwen4 smoke test also verified reasoning, the final answer and stopping an active reply.
2. **Chat timing and progress implemented.** Chat shows the live queue position and wait, prefill progress and ETA for uncached tokens, context usage and per-reply rates, cache hits and draft acceptance. Cache visibility is read-only. Dropping server cache state remains deferred.
3. **Server overview implemented.** The standalone `/console` page covers throughput, request activity, speculation and GPU information. It shows live queue waits, queue and first-token percentiles, end-to-end latency, inter-token gaps and selectable stall counts. Speculation shows tokens per verification pass, accepted lengths, acceptance by position, per-reply history and the final MTP threshold when available. Hardware history covers up to 15 minutes of clock, utilization, memory, power and temperature samples where counters are available. The benchmark button (M5) remains out of scope.
4. **Phase 4, polish (P2):** C9/C10/C12 come with option A; add M6-M8 and i18n.
5. P3 items stay out unless asked.

## Open questions for the user

- Should CI run the browser suites on every change or only run Vitest unit tests by default?
- Should the UI be allowed to show prompt/answer text in the request log (privacy), or only metadata? Strata logs metadata only by default.
- Any UI feature that would run a timing loop (M5, M6) needs your yes before it ships, per the benchmarking rule.
