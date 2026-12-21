# Zero chat client

The source comes from [llama.cpp](https://github.com/ggml-org/llama.cpp/tree/d3178706c44cca43ac5f4c37b60715f9aa254938/ui)
commit `d3178706c44cca43ac5f4c37b60715f9aa254938`. The [MIT license](LICENSE)
is copied from that commit. Paths below are relative to this directory.

The import preserves `ui/README.md`, `ui/apps/chat` and the sibling libraries
`ui/lib/{demo,harness,huggingface,mcp,ui,voice}`, with the leading `ui/` removed.
The app compiles the libraries from source. It imports Hub constants even with
sharing disabled. The demo package is a local dependency of the locked install.

## Build and run

Follow the [server instructions](../docs/server.md#optional-embedded-browser-assets).
CMake runs the locked install on the first build and when its inputs change.
It sets `LLAMA_UI_OUT_DIR` under the build tree and enables the Zero variant
with `VITE_PUBLIC_ZERO=true`, `VITE_PUBLIC_APP_NAME=Zero`,
`VITE_PUBLIC_AGENTIC=true` and `VITE_PUBLIC_HUGGING_FACE=false`.
The chat project also writes ignored build intermediates in its source directory.
Run the upstream npm build and the CMake frontend build one at a time.

## Adaptations

- [Browser tools and MCP](../docs/server.md#browser-tools-and-mcp) use the
  upstream harness with independent opt-ins and per-call approval. Zero
  forwards enabled function definitions, preserves tool history and queue
  events, and offers no host tools or proxy. Keep `static/zero-sandbox.html`
  paired with the dedicated frame policy in `src/serve/assets.cpp`.
- Zero owns the standalone `apps/console` directory. CMake copies it into the
  chat build after Vite finishes. Preserve this directory when updating upstream.
  The Zero sidebar links to `/console` in a new tab.

- The app constants, greeting, search title, Vite logo alias, favicon generator,
  SVG mark and PWA manifest identify the Zero build.
- The settings registry and keys, attachment menu, voice hook and chat form
  hide unsupported controls. Text files and PDF text extraction remain available.
  The server supplies the initial sampling values and vision capability through
  `/props`. The Zero greeting and attachment menu follow that capability.
  Image validation limits uploads to PNG and JPEG for [mmproj](../docs/mmproj.md).
- The model properties store uses the advertised reasoning levels and falls back
  to Zero's three named presets for numeric effort. The chat store and settings
  types carry an optional seed. The request adapter and API types restrict the
  payload to supported parameters and request stream usage and prompt progress.
- The chat service skips pre-encoding, detached streams and resume probes. Stop
  aborts the HTTP request. The skip-reasoning endpoint is unavailable.
- The Zero chat stream passes queue announcements to the conversation's processing
  state. `ZeroQueue.svelte` refreshes the position while it is displayed. The
  chat screen follows the reply on first send so progress stays in view.
  `zero-timing.ts` supplies the uncached prefill estimate and the fallback
  rates for older messages. `ZeroReplyStats.svelte` groups measurements under
  the reply and preserves the server's first-token accounting.
- The summary request of a compaction continues the live context. It sends the
  messages a normal next turn sends, the steps the compaction keeps included,
  then the summarize instruction as the last user message. For kept steps the
  instruction says to summarize only what comes before the first of them, named
  by its opening words or, for a tool step, by its call. A bare step count was
  not followed by Qwen4. The server holds that
  conversation and reads only the instruction. The compaction node still
  records the kept steps, and the request after it is unchanged (`compaction.ts`,
  `summarizeIntoNode`).
- The context gauge's "Compact conversation" button always shows. While
  compaction is not possible it is disabled with a short reason beside it, such
  as "Needs more than 10 steps" with the actual number of kept steps, or while
  a run or compaction is in progress (`compactBlocker`).
- The open conversation's menu (sidebar row, tab, context menu) also offers
  "Compact conversation", disabled with the same reason as a tooltip, so it is
  reachable without the gauge and on a phone (`ConversationActions.svelte`).
- "Compact automatically" defaults to on in the Zero build (`ZERO_UI`) and stays
  off upstream. The 80% budget is unchanged.
- The TypeScript configuration preserves the demo package link so that its
  Playwright imports resolve against the app's locked dependencies.
- The Zero request unit tests, Playwright configuration and `tests/zero` exercise
  the integration. The loopback MCP fixture checks cancellation, late replies
  and separately approved retries after failures. No upstream tests were
  removed or disabled.

## Verification

Run the following from `web-ui/apps/chat` after building the embedded executable.
The browser suites use installed Chrome locally and Playwright Chromium in CI.
Set `ZERO_BINARY` to an absolute path for a different build directory.

```sh
node --test ../console/*.test.mjs
npm run check
npm run test:unit -- --run
npm run test:client -- --run --browser.headless
npm run test:ui -- --run
npm run test:e2e -- --workers=3
npx --no-install playwright test -c playwright.zero.config.ts
```

The upstream suites use their original fixtures, including mocked APIs and a
static build for Playwright. The final command launches the embedded Zero
executable with `serve --fake` on loopback ports 18547 and 18548 and exercises real HTTP
requests in the browser. It needs no GPU or weights.

### Live Qwen4 agent test

Run this separately from GPU benchmarks. From `web-ui/apps/chat`, set the
absolute paths to the first Qwen4 35B-A3B model shard and its engram file.

```sh
ZERO_MODEL=/path/to/model.gguf ZERO_PLE=/path/to/engram.gguf_file \
  npx --no-install playwright test -c playwright.zero-live.config.ts
```

The test starts the embedded server on loopback port 18551 with draft decoding,
temperature zero and constrained tools. A local MCP fixture on port 18552
returns a book ID, then a title. The browser approves each call separately
and checks the actual arguments, call IDs, tool results and final answer.
A second workflow rejects a retired ID, accepts a replacement and records
a simulated hold. The test reloads the tab, resumes from the saved receipt
and checks that the status is correct and exactly one hold was placed.
Playwright saves screenshots in its test output.

### Live Qwen4 vision tests

With the [vision build](../docs/mmproj.md), set `ZERO_MMPROJ` to select
the image tests on port 18551. These run without drafting. Unset the variable
to run the agent suite.

```sh
ZERO_MODEL=/path/to/model.gguf ZERO_PLE=/path/to/engram.gguf_file \
  ZERO_MMPROJ=/path/to/mmproj-F16.gguf \
  npx --no-install playwright test -c playwright.zero-live.config.ts
```

## Refreshing the pin

Export the listed paths from the new commit to a temporary directory with
`git archive`. Compare with the old upstream export, review additions and
deletions, then reapply the adaptations above. Refresh the license, pin and
file list together. Rebuild and run both sets of tests before updating the pin.
