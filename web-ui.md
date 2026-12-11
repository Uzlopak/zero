# Web UI for zero: assessment of the other engines and a prioritized plan

Written 2026-12-11. Sources read: `llama.cpp/ui` (Llama Chat, SvelteKit), `inferzero/webui` + `docs/server.md` + `docs/features.md`,
`granit/serve/web` (the Basalt console), `Strata/terminal/serve/web` + `docs/TERMINAL.md`, `vllm/examples`. Nothing was run; sizes and
feature lists come from the trees and docs. Licences: llama.cpp MIT, granit MIT, Strata MIT, inferzero Apache-2.0, vllm Apache-2.0.

## Where zero stands

- `zero serve` (civetweb, `src/serve_*.cpp`, `docs/server.md`) is an OpenAI-compatible API only: `POST /v1/chat/completions`,
  `POST /v1/completions`, `GET /v1/models`, `GET /health`. No page, no `/props`, no `/metrics`, no per-request timings, no slot or cache
  introspection. It serves one reply at a time; others wait. CORS is off, a loopback server refuses foreign `Host` names, a non-loopback
  one needs `--api-key`.
- **`serve_backend.cpp` / `serve_cli.cpp` have no Qwen4 mention** (grep, 2026-12-11): the server names Inkling and Qwen3.5. Qwen4 runs from
  the CLI (`zero -m ... --ple ...`, `--prompt-cache`, `--draft`). A UI for Qwen4 therefore needs the Qwen4 backend in `zero serve` first.
  This is the real prerequisite, and it is outside the UI work itself.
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

Not yet executed. The plan:

- **Vendor** `llama.cpp/ui` at d3178706c (MIT) under `third_party/llama-ui/`: `apps/chat` (`src` 6.7 MB, `static` 240 KB, `scripts` 76 KB, `package.json`,
  `package-lock.json`, Vite/Svelte/TS configs) and the libraries it compiles from source: `lib/ui` (2.2 MB), `lib/harness`, `lib/mcp`, `lib/voice`.
  `lib/huggingface` and `lib/demo` stay out unless a build needs them (the app has a `huggingface-disabled` stub). About 10 MB of text; no `node_modules`,
  no `dist`. `VENDOR.md` records the upstream commit, the licence text and every local change.
- **Tests migrate too**: Vitest unit tests (`tests/unit`), Vitest browser component tests (`tests/client`), Storybook stories run as tests
  (`tests/stories`) and Playwright end-to-end tests (`tests/e2e`). The e2e suite expects a llama-server; it runs against `zero serve --fake`
  (no weights, no GPU), so it can run on any machine with Chrome or Playwright's Chromium. Tests that need llama-server-only features (router mode,
  model download, Hugging Face) are adapted or marked skipped with a reason in `VENDOR.md`, not deleted silently.
- **Build**: an optional CMake target runs `npm ci` and `npm run build` (Node 20 or later; this machine has v26), then a CMake-only script, modelled on
  llama.cpp's `ui-assets.cmake`, generates `ui.cpp` with the gzipped files (Apple splash PNGs left out). The default `cmake --build` does not need Node; without
  the target `/` answers 404 and the API is unaffected. `npm ci` needs the network, and the lockfile pins ~9,400 entries: documented.
- **Local changes kept small and listed**: app name and branding, router-mode and Hugging Face parts hidden, image and audio attachments hidden (no Qwen4
  vision in zero). Everything zero-specific goes on the separate `/console` page, so the vendored app stays mergeable with upstream.
- **Refresh procedure**: copy a newer upstream tree over `third_party/llama-ui/`, review the diff against the list in `VENDOR.md`, rerun the migrated tests.
- **Open**: repo size (~10 MB; alternative: a pinned download or submodule), and whether CI runs the browser suites or only Vitest unit tests.

## Classification

Priority: **P0** must have for a usable UI; **P1** should have, high value for zero's use; **P2** later, nice to have; **P3** skip (does not fit zero).
Effort: **S** < 1 day, **M** 1-3 days, **L** a week or more. "Src" names where the idea was seen. "Needs" lists server or engine work.

### Server prerequisites (not UI, but nothing works without them)

| # | Item | Pri | Effort | Src | Needs |
| --- | --- | --- | --- | --- | --- |
| S1 | Qwen4 backend in `zero serve` (chat template with reasoning effort, tool calls, `--ple`, `--prompt-cache`, `--draft`) | **P0** | M-L | all | engine glue, outside the UI |
| S2 | Static file serving from civetweb with embedded assets (generated `ui.cpp`, gzip, ETag, `Cache-Control: immutable` for hashed files, `index.html` no-cache) | **P0** | S | llama.cpp `ui-assets.cmake` | CMake script, no Python |
| S3 | `GET /props` (model name, context size, default sampling, `chat_template` caps, modalities none) and `GET /v1/models` extras | **P0** | S | llama.cpp | trivial JSON |
| S4 | Per-reply `timings` in the final SSE chunk (prompt tokens/s, predicted tokens/s, cached tokens, draft accepted/total) and `prompt_progress` chunks during prefill | **P0** | S-M | llama.cpp, inferzero (`: prefill N/M`) | engine counters; progress needs a callback between prefill chunks (we already poll for disconnects there) |
| S5 | Security for a page: same-origin only, `Content-Security-Policy`, `X-Frame-Options: DENY`, API key via a login prompt in the UI for non-loopback | **P0** | S | inferzero, granit | extends the existing Host and key checks |
| S6 | `GET /metrics` (Prometheus text): tokens, tok/s, queue, acceptance, GPU clock and memory | P1 | S-M | granit, vllm | engine counters, a sampling thread that reads sysfs |
| S7 | `GET /slots`-like JSON: current request, phase (queued, loading, prefilling N/M, decoding), context fill, prompt-cache state | P1 | S | llama.cpp `/slots`, Strata field matrix | single slot today, so simple |
| S8 | Request queue with visible position instead of an invisible wait | P1 | M | Strata, inferzero | `serve_http` currently blocks other requests |
| S9 | Resumable streams after a dropped connection (conv id + offset) | P2 | M | llama.cpp | reply buffer per request |
| S10 | Server-kept chats / files / memory / projects | P3 | L | inferzero | stateless server is a feature; browser storage suffices |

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
| C10 | Tool calls: show calls and results, browser-side tools with a permission prompt, MCP servers | P1 | in A / L in B | llama.cpp, inferzero | server already parses `<tool_call>` into OpenAI `tool_calls`; the loop runs in the browser, so zero needs nothing |
| C11 | Image / PDF / text attachments | P2 | in A | llama.cpp, inferzero | Qwen4 vision is not in zero; text and PDF-as-text only, images disabled via `/props` modalities |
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
| M2 | Request log with phases (queued, loading, prefill N/M, decode) and per-request read view, filter/search | P1 | M | granit, Strata | in-memory ring of the last N requests; no prompt text unless a flag allows it |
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
| M10 | Expert hit-rate / heat map | P3 | M | Strata `experts.js` | all experts are resident in zero |
| M11 | Remote access (tunnel, password, install as phone app) | P3 | L | inferzero | `--api-key` plus the user's own reverse proxy covers it |

## Proposed phases

1. **Phase 1, chat that works (P0):** S2, S3, S5 (+ S1 in parallel by whoever owns the Qwen4 server), then vendor the Llama Chat source, build it with the optional CMake target, run the migrated Vitest, Storybook and Playwright suites against `zero serve --fake`, and embed the build (Apple splash images removed, gzip on). Check in a real browser: stream, stop, reasoning block, settings from `/props`, a 4k-token follow-up hitting the
   prompt cache. Acceptance: no console errors, first byte of the page < 100 ms, binary growth reported.
2. **Phase 2, timing and progress (P1):** S4, C7, C8, C6, C18, S7; the stats line and the prefill bar are what make a 300 tok/s prefill tolerable.
3. **Phase 3, console (P1):** S6, M1, M2, M3, M4, M5 as a separate `/console` page in vanilla JS (granit's structure: topbar, hero, tabs).
4. **Phase 4, polish (P2):** C9/C10/C12 come with option A; add M6-M8, i18n, queue position (S8).
5. P3 items stay out unless asked.

## Open questions for the user

- Repo size of the vendored source (~10 MB), and whether CI runs the browser suites or only Vitest unit tests (decided: vendor the source and migrate all tests).
- Should the UI be allowed to show prompt/answer text in the request log (privacy), or only metadata? Strata logs metadata only by default.
- Is the Qwen4 backend in `zero serve` already planned? Without it there is nothing to put a UI on.
- Any UI feature that would run a timing loop (M5, M6) needs your yes before it ships, per the benchmarking rule.
