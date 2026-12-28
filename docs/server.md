# zero serve: OpenAI-compatible endpoint

```sh
cmake --build build --parallel --target zero
build/zero serve --fake                       # no weights, no GPU: for client development
build/zero serve -m MODEL.gguf --ple ENGRAM.gguf_file  # http://127.0.0.1:8080/v1
```

Options include `--host`, `--port`, `-c`, `--parallel` (`-np`), `--alias`, `--api-key`, `--temp`, `--top-p`,
`-n`, `--think`, `--constrain-tools`, [repetition penalties](#repetition-penalties) and the Qwen4 flags of `zero --help`.

Without `-c` a Qwen4 conversation has 32,768 tokens of context, or the model's context if that is smaller. With one
slot the KV cache is allocated in full at startup, at 47 KB a token with FP32 KV: about 1.5 GB at the default and
0.4 GB at `-c 8192`. With `--parallel` above 1 its pages are added as a conversation grows.

For [still-image input](mmproj.md), start the server with `--mmproj FILE`.
The default attention cache is FP32. Add `-ctk nvfp4 -ctv nvfp4` to use
NVFP4 for keys and values. Add `--draft` to enable the built-in MTP block
for both image and text requests. The server verifies image replies
against the visual position map. DFlash2 and n-gram lookup are unsupported
with a projector.
The native projector shares the decoder’s Level Zero context. User messages on `/v1/chat/completions` can
include inline `image_url` parts. The embedded UI enables image attachments
when `/props` advertises vision. The 8 MiB request limit includes base64 and
conversation history.

For [Qwen3-ASR](../src/qwen-asr/README.md#independent-decoder-batching),
add `--asr-model DIR`. Audio uploads to `/v1/audio/transcriptions` and
`input_audio` in chat share two transcription slots, independent of the
text `--parallel` setting. A third audio request receives HTTP 429 while
both are busy. The two decoders share weight reads and retain private KV.

For OpenCode, see [the project setup and coding-task checks](agentic.md).

Common flags mirror llama.cpp names, but this is a subset: supported values and
defaults can differ. `--spec-type draft-mtp` selects MTP; `--draft` is Zero's
boolean shorthand. `--ple`, `--constrain-tools` and the NVFP4 KV format are
Zero-specific. Chat requests can set `response_format` to request JSON objects
or a specific JSON Schema. For terminal prompts and conversations, see
[JSON Schema and grammar files](cli-schema.md).

Use [named presets](presets.md) for repeatable settings. Preview expert
placement with [`--fit-dry-run`](memory-fitting.md). To retain prompt state
across a restart, configure [`--cache-disk DIR`](disk-cache.md). Add
`--start-prompt-cache --start-cache-dir DIR --start-cache-max-size MIB` to keep
the [conversation-start checkpoint](disk-cache.md#start-cache) too. To release
the model between sessions, set [`--sleep-idle-seconds N`](idle.md).

For a saved conversation, enable [slot save, restore and erase](slot-control.md)
with `--slot-save-path DIR` and an API key. Use [assistant continuation or
code infill](continuations.md) for partial replies and code at the cursor.
The [advanced sampling guide](advanced-sampling.md) covers DRY, typical
sampling, XTC and the configurable filter order.

## Inspecting a prompt

Send the same JSON body you would send to `POST /v1/chat/completions` to
either inspection endpoint. These operations leave generation slots and
conversation history untouched. They can wake a sleeping model.

| Endpoint | Response |
| --- | --- |
| `POST /apply-template` | The decoded, fully formatted `prompt` string |
| `POST /v1/chat/completions/count_tokens` | `prompt_tokens`, `context_length` and `remaining_tokens` |

The count includes cached tokens, tools, injected constraints and the assistant
prefix. Oversized requests can be counted. Their remaining capacity is zero.
`POST /detokenize` accepts `{"tokens":[...]}` and returns `{"content":"..."}`.
Use [the Responses and Messages adapters](protocols.md) for those protocols'
generation and counting routes.

## Reasoning budgets

`--reasoning-budget N` sets the server default. A chat request can override it
with `reasoning_budget`. Enable thinking separately with `--think`,
`enable_thinking` or a supported `reasoning_effort`. The default of −1 leaves
reasoning unrestricted within the overall output limit. A budget of `0`
closes the thinking phase immediately. A positive value caps the number of thinking
tokens before the closing marker. The GPU can close earlier.

For example, `"reasoning_budget":128,"max_tokens":512` leaves room for the
closing marker and the answer if the context has enough space. Every generated
token, including the marker, counts toward `max_tokens`. Read the reasoning
count from `usage.completion_tokens_details.reasoning_tokens`. Request
`stream_options.include_usage` for usage in a stream.

A streaming request with `"reasoning_control": true` can have its thinking ended
while it runs. Send the reply's `id` to `POST /v1/chat/completions/control` as
`{"action":"reasoning_end","id":"chatcmpl-..."}`. The next token closes the
thinking and the model goes on to its answer. The response is
`{"success":true}`, or `false` when no running reply with that ID asked for
this. The web interface's "Skip reasoning" button uses it.

## API keys

Pass `--api-key-file FILE` to read one key per line at startup. Blank lines
and lines beginning with `#` are ignored. Keys must be printable ASCII without
spaces. The file must contain at least one key. An additional `--api-key KEY`
is accepted alongside those in the file. Restrict access to the file and
restart the server after changing it.

## After a GPU reset

If the GPU is reset after a fault or a hang, open requests get an error and the
server stops with exit code 1. It does not save the prompt cache then. A
supervisor can start it again, for example systemd with `Restart=on-failure`.

## Qwen4

```sh
build/zero serve -m Qwen4-...-00001-of-00002.gguf \
  --ple Qwen4-...-engram-Q8_0.gguf_file \
  -c 262144 -ctk nvfp4 -ctv nvfp4 --draft --constrain-tools
```

`--ple` accepts a Q8_0 or BF16 engram table for the model. To switch
formats, restart the server with the other file, for example
`--ple Qwen4-35B-A3B-engram-BF16.gguf_file`. Zero reads the selected rows
from disk and decodes them on the GPU. Use a separate prompt cache file for
each format.

Recommended for Qwen4/OpenCode: 262144 tokens of context, NVFP4 attention KV
(both keys and values) and MTP. Match the client's context limit to the server;
the [OpenCode example](examples/opencode.json) uses 262144. These explicit flags
select the recommended setup; the command-line defaults are unchanged.

Use `--expert-cache-max-slots 128 --expert-cache-idle-timeout 60` to
cache up to 128 [disk-backed experts](expert-streaming.md) per layer and release
cached weights after 60 idle seconds. All parallel requests share this
capacity and the reader pool. The timeout defaults to 0, which disables idle
eviction and leaves memory-pressure eviction active.
Use `--expert-cache-memory-reserve-mib` to adjust the available-memory target
(default 2048 MiB, 0 disables pressure eviction) and `--expert-cache-read-threads`
to set the number of disk readers (default 16). With caching enabled, startup
uses matching [packed experts](expert-streaming.md#optional-packed-experts)
beside the GGUF or suggests the split command on stderr if the file is missing.
The server continues loading without waiting for input. Add
`--expert-cache-unpacked-path DIR` to build the packed file in a new or empty
directory before serving, then reuse it on subsequent starts.

Chat and text completions accept an optional top-level `session_id`.
Generate a UUIDv4 once per conversation, reuse it across turns and give
each fork its own UUID. Always send the full history. The server accepts
either case and rejects malformed IDs before admission. When equally good
live prefixes match, it prefers the one from the same conversation.
Omitting the field keeps ordinary prefix routing. The ID grants no
access to stored history and does not reserve a slot.

For example, a browser client can call `crypto.randomUUID()` when it
creates a conversation and send the saved value on each request. The
[C++ helper](../src/serve/session_id.cpp) uses Linux `getrandom()` and
sets the version and variant bits. The server checks the UUIDv4 form
`xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx`, where `x` is a hexadecimal
digit and `y` is one of `8`, `9`, `a` or `b`.

With parallel Qwen4 text slots, a completed named conversation stays
live until a new request needs to replace its state. At that point the
server can [park it in spare checkpoint RAM](agent-replay.md#conversation-parking)
for reuse on any slot. A nearby checkpoint can cover short suffixes.
This requires RAM caching with at least two checkpoints per slot and
applies to non-speculative runs without a projector, disk cache or
prompt cache file. Parked state can be evicted under pressure. No
execution slot is reserved during tool calls. Keep the full transcript
on the client so an edited history or cache miss can be evaluated normally.

For concurrent agent requests, add `--parallel 2` (1 to 8, default 1). Each slot
has the full configured context capacity, its own KV/GDN/PLE and MTP state,
grammar and sampling sequence; packed model tensors share one device allocation.
Ready decode steps share one target-model pass: projection and expert kernels
process rows from multiple sequences together, while attention and recurrent
updates keep their separate histories. This also combines MTP and DFlash2
verification across requests; draft proposal work still runs per sequence.
One mandatory row per ready sequence is reserved before distributing draft
rows fairly within an eight-row pass. Two ready sequences can receive up to
three drafts each, three receive 2/2/1 with a rotating remainder, and four
receive one each. Configured draft ceilings remain in force. A lone sequence
uses its normal speculative path. `--draft-budget N` (1 to 8, default 0 for
automatic) optionally lowers the row budget; mandatory rows take priority.

With the MTP vocabulary screen enabled, the runner pairs ready proposals
at the same draft depth. Both slots read one copy of the screening weights.
Each keeps its own MTP state, scores, exact rescore and acceptance decision.
A shorter chain can stop while its peer continues. An unpaired proposal
uses the original path. See the [paired MTP measurements](joint-decoding.md#paired-mtp-proposals).

Completed prefill pieces (at most 1024 tokens) alternate with decode passes.
Decode/control calls receive bounded priority: after eight sequence steps a
waiting prefill piece runs. The scheduler waits at most 200 microseconds for
another active decoder to enqueue its next step; a lone decoder does not wait.
Network streaming holds no GPU turn. Per-sequence arithmetic, sampling draws
and constraints retain the serial result. Joint graphs are cached for up to
16 sequence/row compositions and release their scratch when evicted. Kernel
timestamp profiling supports the shared path; layer-by-layer residual tracing
uses individual steps.

Two independent text prompts can share a GPU prefill pass on the full
Qwen4 model with resident experts and NVFP4 KV. This works even when the
prompts have no matching prefix. Each slot keeps its own KV, attention,
recurrent state, engram history and checkpoints. MTP cache updates also
stay private. The server pairs nonfinal pieces of 8 to 512 tokens each
when both use the same attention mode throughout. It reuses one slot's
scratch and keeps one paired recording per model group.

A lone prompt proceeds immediately. With another concurrent text request
and no active decoder, the scheduler allows up to 2 ms for the other
piece to arrive, including time spent rendering the prompt. Active decode,
vision, split KV prefixes, DFlash2, n-grams and unsupported shapes retain
the individual prefill path. Matching-prefix reuse runs independently.

Multi-slot caches reserve stable virtual addresses and add zeroed device pages
as their token counts grow. Idle slots normally retain allocated pages for
reuse. If no eligible slot can admit a request, the scheduler can unmap unused
trailing pages from idle paged text slots and check capacity again. It keeps
live rows, shared prefixes and the first mapping of each buffer. Unused
262144-token capacity is not physically allocated per slot at startup. Sequence
state, prompt workspaces and draft buffers still cost additional memory. Startup
and cache growth check available memory and return errors if room runs out;
they never reduce context or change precision. Slots share one checkpoint RAM
budget and eviction order. Each slot keeps its own entry limit and save file.

### Parallel checkpoint eviction

For parallel Qwen4 text serving with resident experts and NVFP4 KV,
the shared RAM pool favors checkpoints that save the most estimated
replay time per MiB freed. This applies with at least two checkpoints
per slot, RAM caching enabled, and no speculation, projector, disk
cache or prompt file. Reuse depends on successful restores. A
`session_id` is optional. Old hits lose their influence as other
checkpoints are evicted. The [GPU comparison](agent-replay.md#checkpoint-eviction)
describes the calibration and limits. Other configurations retain LRU.
Optional parked entries are reclaimed first under either policy.

Completed RAM checkpoints are reusable across slots,
including while their owner is busy. This works without `--cache-disk`.
See [checkpoint metrics](disk-cache.md#verify-reuse) for restore sources,
latency, bytes and evictions. `--prompt-cache FILE` uses FILE for slot 0 and FILE.slotN
for each additional slot.
The target and MTP tensors are shared; DFlash2 currently retains its own drafter
weights and workspaces per slot.

### Parallel decoding metrics and options

`/metrics` exposes `zero_joint_batches_total` and `zero_joint_sequences_total`
to count completed shared target passes and their participating sequences.
The runner confirms sharing after a successful pass. Failed calls and
groups that run as separate passes leave both counters unchanged.
For multi-token prefill, `zero_paired_prefill_batches_total` counts
successful paired passes and `zero_paired_prefill_rows_total` counts
their combined input tokens, excluding any padding.
The [packed NVFP4 checks](joint-decoding.md) cover these counters, joint
throughput and cross-slot prompt reuse. Plain generation was fastest on
that short fixture and in the [earlier two-stream tests](../tests/structured/README.md).

Level Zero only. `--ple` (the engram table) is required. Speculation and the KV cache take the `zero`
command-line flags: `--draft` (MTP block), `--model-draft DIR` (DFlash 2), `--spec-type`, `--spec-ngram-size-n`,
`--spec-draft-n-max`, `-ctk`, `-ctv`, `--cache-ram`, `--ctx-checkpoints`. Thinking is off unless `--think` or the request asks (`reasoning_effort`:
`low`, `high`, `xhigh`; `none` is off). `--prompt-cache FILE` keeps the state checkpoints (below) and the sequence
in FILE: the first request restores the longest saved one it continues, and the file is written at shutdown
(`--prompt-cache-all`: after every reply). Each conversation adds to the file until `--cache-ram` or
`--ctx-checkpoints` drops its oldest entries. A file takes about 66 MB per checkpoint plus 47 KB per token.

## Optional embedded browser assets

`scripts/build.sh` embeds the [Zero chat client](../web-ui/VENDOR.md) by default.
A fresh direct CMake build serves the API only and returns 404 for `/` unless
you enable the client as shown below. Install Node
22.18 or newer, npm, gzip and the zlib development files. The first build runs
`npm ci` with the checked-in lockfile and needs registry access or a populated
cache. The resulting executable runs without Node or a separate asset directory.

```sh
cmake -S . -B build -DZERO_BUILD_WEB_UI=ON
cmake --build build --parallel 4 --target zero
build/zero serve --fake --api-key example
```

Open `http://127.0.0.1:8080/` and enter the key when the client prompts.
Use Settings → Show advanced settings → Generation to override server defaults.
Chat history stays in the browser. Escape stops a reply.

When a request has to wait, chat shows its queue position and elapsed wait.
The first position comes from the stream. While the queue indicator is visible,
the browser checks `/queue` once a second for that request ID. During prefill
the bar counts only new prompt tokens. It shows cached tokens separately and
estimates the remaining time from measured progress after at least half a second.

**Show statistics** adds the output token count, prefill and decode speeds,
cached prefix and, when available, accepted drafts below each reply. A single
output token comes from prefill and has no decode speed. Hover over the speed
badges for durations. These measurements stay with the conversation in the browser.

To build the frontend alone, use the `web-ui` target with the option enabled.
Its output lands in `build/web-ui/dist`. A trusted prebuilt directory can also
be embedded with `-DZERO_BUILD_WEB_UI=OFF -DZERO_WEB_UI_DIR=/path/to/dist`.
Set `-DZERO_BUILD_WEB_UI=OFF -DZERO_WEB_UI_DIR=` and rebuild for API-only use.

The embedder moves SvelteKit’s single inline startup script to a same-origin file. It omits
Apple splash images, serves gzip or identity with separate ETags and marks
`/_app/immutable/` files immutable. Other files revalidate on every visit.

Only include files intended for public download in that directory. The page and
its assets must be readable before login. API routes other than health still
require a bearer key when configured. The server rejects foreign browser origins
and disallows framing of chat and Statistics. Preserve the external Host when using a TLS reverse proxy.
Use TLS for remote access because the built-in HTTP listener is unencrypted.

## Browser tools and MCP

Open Settings with Ctrl+, and turn on **Enable browser tools**, **Enable MCP**,
or both. Both switches default to off. With no tools enabled, chat omits the
tool definitions. Use **+ → Tools** in the composer to choose tools for a chat.

- Browser tools provide local date and time, browser information, chat history
  search and JavaScript calculations. JavaScript runs in a disposable worker
  in an isolated frame without network access or access to the page's storage.
- To use an external MCP server, add its origin to the existing `zero serve`
  command. For example, an endpoint at `http://127.0.0.1:3100/mcp` needs
  `--mcp-origin http://127.0.0.1:3100`. Repeat the flag for additional
  trusted origins. Use a scheme, hostname or IPv4 address and optional port,
  without a path, wildcard or credentials. Chat otherwise permits only
  same-origin connections. Statistics always stays same-origin.
- After enabling MCP, open **MCP** in the sidebar and choose **Add New Server**.
  Enter the full endpoint URL including the path. Set a separate bearer token
  or custom headers if required. The browser stores these settings locally.
  Zero's API key is separate. The browser connects directly, so loopback
  refers to the browser's computer. For HTTP, the MCP service must allow
  the chat origin, methods and headers through CORS. Use HTTPS or WSS when
  serving chat over TLS. Zero provides no proxy or stdio process launcher.

For local tools, see the [calculator MCP](../mcps/calculator/README.md) for exact arithmetic
and the [logic MCP](../mcps/logic/README.md) for proofs, schedules and SMT constraints.

Connecting to an MCP server discovers its tools. For each proposed call,
review the tool, source and arguments and choose **Allow once** or **Deny**.
Approval sends those arguments to the tool. Its result becomes part of the
conversation and is sent to Zero for the next answer. This can include
content from earlier chats if you approve a search. Denial returns a refusal
to the model. Zero validates model calls against the supplied schemas and
executes no tools on the inference host.

An agent can use a result to request another tool. Each call needs its own
approval, including calls proposed together. Use **Stop** to end a run
while approval is pending. When multiple MCP servers offer the same tool
name, the first enabled match in Settings supplies the definition and runs
the call. To select a different server, disable the first match in **+ → Tools**
before sending your message.

During an MCP call, chat displays live progress below the running tool.
These updates stay out of the model input and chat history. With the
[web tools server](../mcps/web-tools/README.md), save the run ID from the
first update if you might stop a research wait. You can resume that job
with `agent_run` and the same `runId`.

### Recovering a browser agent run

If a tab closes during a run, reopen the chat and choose **Resume agent**.
The browser starts a new model turn from the last saved result. Unapproved
calls are omitted from the request and any new call still needs approval.
An interrupted answer stays on its original branch. A reply stream that
ends before Zero confirms a tool call cannot trigger execution.

Before dispatch, chat saves a pending result in IndexedDB. If the browser
loses the reply, it reports **Tool outcome unknown**. Check the external
service before asking for a retry. A timeout or disconnect cannot prove
whether an action took effect. An expired MCP session can be reconnected
once if the same server and tool are still available. When the tool declares
`idempotentHint: false`, chat restores the session for future requests and
leaves the interrupted call for you to verify.

Within one user request, chat blocks a repeated tool name and equivalent
JSON arguments. The model gets a chance to use the previous result. A
second consecutive repeat pauses the run. When a tool explicitly reports
failure, the model can request one identical retry with fresh approval
during that run. Resume treats saved results conservatively, including
failures. Send a new message to request an intentional repeat. These
checks apply to Zero's browser chat. External clients such as OpenCode
control their own tool loops.

## Terminal overview

When `zero serve` runs in the foreground of a terminal, it opens a full-screen
view of the running server, with the figures of the web console. `1` to `8`,
`Tab` or the left and right arrows pick a tab; up, down and page up/down move.

Point with the mouse at a hardware graph to read every graph at that moment, or
at a cell of the expert map for its count; `h` and `l` move the pointer and `Esc`
lets go. Tabs can be clicked and the wheel moves like up and down. While the
mouse is reported, hold `Shift` to select text, or press `m` to turn it off.

| Tab | Shows | Keys |
| --- | --- | --- |
| Overview | Rate graphs, totals, slots and queue, GPU, latency, recent requests, end of the log | |
| Requests | Queued, running and the last 100 finished requests | `f` outcome, `/` search, `Enter` inspect, `Esc` close |
| Timing | Throughput by request, latency percentiles, token gaps, stalls | `n` range, `t` stall limit |
| Speculation | Tokens per pass, accepted lengths, acceptance by position and by request | `n` range |
| Hardware | GPU and package readings and their graphs over time | `r` 1, 5 or 15 minutes |
| Experts | Layer by expert map, loaded experts and cache loads | `p` phase, `w` window |
| Log | The last 1,000 lines written to stderr | |
| Cache | The disk caches, one row per conversation | `↑`/`↓` select, `Enter` show its text, `d` delete, `D` delete all |

The statistics mean what [the web console's](#statistics-overview) mean. Hardware
history starts when the view opens. The log is printed to the ordinary screen
when the server stops. Totals reset when `--sleep-idle-seconds` releases the
model. `--no-stats` keeps plain log lines, which is also what a pipe, a file or a
background job gets. `NO_COLOR` turns color off, and the expert map then uses
shaded blocks instead of hexagons.

The server logs to stderr, with or without the view: model load, each request as
it arrives, queues, starts reading and finishes, refused requests with their
reason, and release or reload of an idle model. The lines hold metadata only,
never prompt or reply text.

At startup it prints the API address and, with the web UI built in, the addresses
of the chat and statistics pages. The view keeps them under its tabs; open one
with `Ctrl`+click, or `Ctrl`+`Shift`+click while the mouse is reported.

## Statistics overview

With the bundled UI enabled, open **Statistics** in the chat sidebar or visit
`http://127.0.0.1:8080/console`. The sidebar opens a separate tab so the
current chat can keep streaming. The console uses the chat client's saved
key when available. A key entered directly on the console stays in memory
until the page closes or reloads.

- Totals and average time to first token cover the server's lifetime. Cache
  hit rate counts tokens. The charts run from oldest to newest over the last
  20, 50 or 100 requests. Hover over either plot to inspect both rates for
  the same request. A one-token reply has no measured decode step.
- Request latency shows P50, P90 and P99 for queue wait, time to first token
  and end-to-end duration. The throughput range selects the last 20, 50 or
  100 requests. Both latency panels use the subset ending in `stop` or `length`.
  Percentiles use the nearest rank, so P99 is the maximum below 100 samples.
  Immediate admission counts as zero wait. A reply with no output has no
  first-token sample.
- Inter-token latency measures the gap between consecutive tokens as the
  server receives them from generation, before text parsing or network delivery.
  A reply with N output tokens contributes N − 1 gaps when N is positive.
  Tokens accepted together during speculation can arrive in a burst.
  Hover over a bar for its range and exact count.
- Decode stalls count gaps strictly longer than the selected limit (80, 160,
  320 or 1,000 ms, default 160). The panel shows how many successful replies
  in the selected range were affected, the last measured gap and the longest
  gap. Scheduling, sampling and stream delivery can all affect these intervals.
- Speculation reports tokens per verification pass as one target token plus the
  mean number of accepted drafts. Each sequence verifying at least one draft
  counts once, even in a joint pass. These are verification results, so a stop
  or output limit can shorten the reply. The histogram counts passes accepting
  exactly zero, one or more drafts. Both summaries cover the server's lifetime.
- Draft acceptance history follows the throughput request range. Hover or use
  the arrow keys to inspect a reply's acceptance, tokens per pass and final
  adaptive MTP threshold. Dashes mark replies without verified drafts. The
  threshold governs how far MTP extends a draft chain and is absent for other
  drafters. The overview shows the value at the last non-error completion.
- Hardware history covers the last 1, 5 or 15 minutes sampled by this tab,
  up to 1,000 observations. Reloading clears it. Hover or use the arrow keys
  on a graph to compare all measurements at the same time. Orange marks show
  throttling. Gaps indicate missing samples, including time spent paused.
- GPU power comes from a driver reading or the change in GPU energy divided
  by elapsed time. The latter needs two samples. Package power can include the
  integrated GPU, so do not add the two. A CPU package temperature remains
  labeled separately even when GPU temperature is unavailable.
- Live activity shows slot phases, context use and elapsed queue waits. Rates
  appear after two samples of the same request and phase. A request can finish
  between samples and still appear in the searchable history.
- Hardware readings depend on the driver. Available memory includes reclaimable
  GPU pages. Missing measurements appear as a dash. Speculation shows accepted
  drafts overall and by position when the server has verified drafts.
- The page polls every two seconds by default. Change the interval, pause or
  refresh manually with the controls at the top. Hidden tabs stop polling.
- When Qwen4 reports expert cache metrics, both Statistics tabs show the
  number of experts currently loaded across all layers and cumulative cache
  loads since startup, including reloads. Eviction can reduce the first
  number while the second stays unchanged.

### Request inspector

In **Statistics → Overview → Recent requests**, search by request ID or filter
by state. Select a row or press Enter on its ID. Escape closes the inspector.
Live rows appear above the last 100 measured completions. The inspector
follows the same ID through queueing, loading, prefill, thinking and answering,
even when it leaves the current filter. Short phases can fall between polls.
Only metadata appears in the log. Prompt and reply text stay out of it.

- The timeline separates preparation, FIFO queue time, time from slot
  acquisition to the first token, and time after that token until completion.
  Preparation is `wait_ms - queue_ms`. The first-token total includes all
  three initial stages. Without a first token the last segment covers all
  time after admission. The segments include server work such as cache setup
  and response delivery, so their durations can differ from GPU timings.
- The inspector shows cached and evaluated prompt counts, generation rates,
  token gaps, stalls and speculative verification results when available.
  The stall threshold starts at the overview setting and can be changed
  independently. Failed and aborted requests retain any measured intervals.
- Hardware ranges use the tab's recent samples from polls that saw this ID
  in an active slot. Compute load, energy-derived power and cache load
  increments require consecutive samples for that ID. Pauses and counter
  resets do not contribute increments. These are server-wide observations.
  Concurrent requests may contribute, and short requests can have no samples.

### Expert activity

Open **Statistics → Expert activity** or `/console#experts` on a Qwen4 server.
Zero records routing counts from startup, even when the page is closed.
Only the expert tab polls the routing data.

Each hexagon represents one layer and expert. Use 1×, 2× or 3× zoom and scroll horizontally to inspect nearby experts.

The blue heatmap shows the fraction of evaluated rows that selected each
expert. Rows of the grid are target layers, columns are expert IDs. Both
start at zero. The color scale uses the square root of the rate relative
to the displayed peak so that rare selections remain visible. Hover, tap or
use the arrow keys to inspect exact values. The selected layer shows its
eight most frequently selected experts, the number used and the ratio of
the busiest expert's count to the mean across all experts, including zeros.

Choose **Prefill** for newly evaluated prompt rows, including the final prompt
token, or **Decode** for generated inputs and all draft rows evaluated by
the verifier, including rejections. Reused prompt tokens, the drafter itself
and shared experts are excluded. **Last pass** shows the last completed
target pass containing the selected phase. One pass may combine slots.
**Since server start** accumulates across requests, slots and cache resets.
Neither view measures expert weight residency or execution time.

## Routes

- `POST /v1/chat/completions`: streaming and not, tools, `reasoning_content`, `stop`, `usage`.
- `POST /v1/chat/completions/control` ends a running reply's thinking ([above](#reasoning-budgets)).
- `POST /sleep` releases the model until `POST /wake` loads it again ([idle sleep and wake](idle.md#sleep-and-wake-on-request)).
- `POST /v1/completions`: a raw string prompt.
- `GET /v1/models` lists one text model and its context limit. `GET /health` is public.
- `GET /tools` returns an empty list. The server does not execute tools.
- `GET /experts` uses the same authentication as `/metrics`. It returns
  `{"enabled":false}` on the fake backend. A Qwen4 snapshot contains `layers`,
  `experts`, `used` (choices per row), `prefill` and `decode`. Each phase has
  `rows` and `counts` for the process lifetime, plus `latest_rows` and
  `latest` for the last pass. Both arrays use index `layer * experts + expert`.
  Each layer's counts sum to `rows * used`. The server retains only aggregate
  counts in memory and exposes no token IDs, routing weights or text.
- `POST /v1/streams/lookup` accepts a `conversation_ids` array of strings and returns
  an empty list. Disconnecting cancels generation. There is no replay buffer.
- `POST /tokenize` with `{"content":"text"}` returns `{"tokens":[...]}` without chat formatting.
- `GET /slots` returns one object per sequence. Each has `id`, `is_processing`, `request_id`,
  `phase` (idle, loading, prompt, thinking or answering), `n_ctx`, `total`, `processed`, `cache`,
  `cache_start` (fresh, extended, snapshot, file or reset), `n_decoded` and `context_used`.
  Counts describe the current or last request. Context usage counts processed prompt and
  emitted tokens. Idle slots have a null request ID.
- `GET /requests` returns the last 100 measured completions, newest first,
  including aborted and failed generations. Each entry has `request_id`,
  `finish_reason`, `finished_ms` (Unix milliseconds), `prompt_tokens` (including
  `cached_tokens`), `cached_tokens`, `completion_tokens`, `prefill_tps`,
  `decode_tps`, `wait_ms`, `queue_ms`, `ttft_ms`, `itl_ms` and `duration_ms`.
  `wait_ms` includes preparation before slot acquisition. `queue_ms` measures
  only time in the slot queue. `ttft_ms` runs from request acceptance through
  the first generated token, including queue time, and is null without a token.
  `itl_ms` maps inclusive upper bounds in milliseconds to disjoint interval
  counts. `+Inf` counts gaps over one second. `last_gap_ms` and `max_gap_ms` are null
  when the server recorded no consecutive tokens. `draft_tokens`,
  `draft_accepted` and `draft_rounds` count verified drafts, accepted drafts
  and verification passes with drafts for that sequence. `mtp_threshold`
  records the final adaptive MTP threshold or null. Rates use the same definitions as
  `/metrics`. History stays in memory, contains no prompt or response text and
  resets on restart. The server applies the same authentication as for `/metrics`.
- `GET /queue` returns waiting requests in admission order with `request_id`, `phase`,
  one-based `position` and elapsed `queue_ms`. The queue omits prompts, replies, cache filenames or keys.
- `GET /props`: llama.cpp's start-up object (`model_alias`, `default_generation_settings.n_ctx` and `params`,
  `total_slots` equal to `--parallel`, `modalities`, `role`, `chat_template` and
  `chat_template_caps.reasoning_effort_levels` for Qwen4), for web interfaces.
- `GET /metrics`: Prometheus text (behind `--api-key` when set): `zero_requests_running`, `zero_requests_waiting`,
  token counters (`zero_prompt_tokens_total`, `zero_generation_tokens_total`, `zero_prefix_cache_hit_tokens_total`,
  `zero_prefix_cache_query_tokens_total`), `zero_requests_finished_total{finish_reason}` (stop, length, abort,
  error), histograms of the time to the first token (queue included), the request and the time per output token,
  the last request's prompt and decode tokens per second, and `zero_max_context_tokens`.
  Qwen4 exposes two expert residency metrics.
  `zero_experts_loaded` counts routed experts currently resident across all
  trunk layers. Shared weights count once across sequences. With dynamic
  loading, the gauge starts at zero, excludes temporary prompt overflow and
  falls when the cache evicts experts. With resident loading it stays at the
  model total (10,240 for Qwen4-35B-A3B).
  `zero_expert_cache_loads_total` counts experts successfully loaded on cache
  misses since startup, including reloads and prompt overflow. Cache hits and
  fully resident loading leave this counter unchanged.
  `zero_queue_wait_seconds` records one observation per non-error request and
  `zero_inter_token_latency_seconds` records each gap between successive tokens
  in those requests. These Prometheus histograms use cumulative buckets.
  The optional `zero_mtp_threshold` gauge reports the last non-error request's
  adaptive MTP threshold as a fraction.
  Also `zero_draft_tokens_total` and `zero_draft_tokens_accepted_total` (speculation), `zero_draft_position_offered_total` and
  `zero_draft_position_accepted_total{position}` (1 is the first draft: where acceptance falls off along a draft), `zero_gpu_clock_mhz` and
  `zero_gpu_max_clock_mhz` (the xe driver's `act_freq` and `max_freq`), `zero_build_info{commit, tree, model, kv, draft,
  ngram, ...}` (always 1: what this server runs), `zero_prefix_starts_total{start}` (fresh, extended, snapshot, file, or
  reset: read again from the start), `zero_snapshots_taken_total` (requests that left one), `zero_tool_calls_total`,
  `zero_reasoning_tokens_total`, and `zero_memory_total_bytes` and `zero_memory_available_bytes`: the integrated GPU shares system RAM, so available is `MemAvailable` plus the driver's
  `GPUReclaim` pool (as Strata reads it). `zero_gpu_throttled` and `zero_gpu_throttle_reason{reason}` (the xe `throttle`
  folder: pl1, pl2, pl4, thermal, ...), `zero_gpu_memory_resident_bytes` (what this server holds on the card, from
  its own `/proc/self/fdinfo`), and `zero_gpu_busy_cycles_total` / `zero_gpu_cycles_total` by engine (the load of
  this server is the rate of busy over total). A value the machine does not give is left out, never reported as zero.
  Optional sensor gauges include `zero_gpu_temperature_celsius`,
  `zero_gpu_power_watts`, `zero_gpu_power_limit_watts` and
  `zero_cpu_package_temperature_celsius`. Linux can also supply
  `zero_gpu_energy_joules_total` and `zero_cpu_package_energy_joules_total`.
  The console derives average watts between consecutive readings and ignores
  counter resets. Zero checks the card’s [hwmon directory](https://docs.kernel.org/hwmon/sysfs-interface.html) and, for the Intel
  integrated GPU, the platform's labeled sensors and dedicated Linux perf
  energy events. Permissions and driver support determine which values appear.
- With `stream:true` and `return_progress:true`, a queued request first receives its
  `queue_position` and completion ID. Poll `/queue` by that ID for the current position.
  After prefix reuse and at each completed prefill chunk, `prompt_progress` reports
  `total`, `cache`, `processed` (including cache) and elapsed `time_ms`. These events
  have empty `choices`. An error after streaming starts is delivered in the stream.
- Every successful reply carries one llama.cpp `timings` object. Streams include it
  with the finish choice or, for `stream_options.include_usage:true`, in the separate
  usage event before `[DONE]`. Fields include `cache_n`, `prompt_n`, `prompt_ms`, `prompt_per_second`, `predicted_n`,
  `predicted_ms`, `predicted_per_second`, and `draft_n`, `draft_n_accepted` (llama.cpp's names).

The Llama Chat sentinel `max_tokens: -1` allows generation up to the context limit.
`max_completion_tokens` still requires a positive integer.

Each request can set `temperature`, `top_p`, `seed`, `max_tokens` or
`max_completion_tokens`, `stop`, [repetition penalties](#repetition-penalties)
and [sampling controls](sampling.md) including `top_k`, `min_p`, `logit_bias`,
`logprobs` and `top_logprobs`. Chat accepts `tool_choice` (auto, none, required
or a named function), `reasoning_effort`, `enable_thinking`, `reasoning_budget`
and `response_format` types `text`, `json_object` and `json_schema`. Free-form
JSON objects follow the [GPU generation profile](tool-calls.md#gpu-generation-profile).
Unsupported formats return HTTP 400 unless `--ignore-unsupported` is set.
Requests for more than one choice and invalid values of supported controls
remain errors. Forced tools and JSON Schema constraints remain checked.

Completed tool calls must name an offered function and pass its JSON Schema;
invalid generated calls are reported as errors before tool delivery.
See [tool validation, schema support and generation constraints](tool-calls.md).
`function.strict: true`, required/named choices and JSON Schema responses use GPU
constraints. `--constrain-tools` also enables these for automatic tools with
`strict: false`, as sent by OpenCode. Unsupported schema features fail before streaming.

## Repetition penalties

Set defaults on `zero serve` or override individual fields in `/v1/chat/completions`
and `/v1/completions`. Both streaming and ordinary requests use the same settings.
The Web UI shows the defaults from `/props` in **Settings → Generation**. Blank
controls and absent or null request fields inherit the corresponding server value.

| Server option | Request field | Default | Effect |
| --- | --- | ---: | --- |
| `--repeat-penalty R` | `repeat_penalty` | 1 | Positive factor applied once per seen token ID. Values above 1 discourage repetition. |
| `--repeat-last-n N` | `repeat_last_n` | 64 | Shared history window in tokens. Use `-1` for all retained context or `0` to disable all penalties. |
| `--presence-penalty P` | `presence_penalty` | 0 | Subtract P once per seen token ID. Range −2 to 2. |
| `--frequency-penalty F` | `frequency_penalty` | 0 | Subtract F per occurrence in the window. Range −2 to 2. |

History includes the prompt, chat template and tokens already consumed in
the current reply. Negative additive values encourage repetition. For example,
when the server starts with `--repeat-penalty 1.1`, send `"repeat_penalty": 1`
to turn off that factor for one request while retaining the other defaults.
Invalid values return HTTP 400 even with `--ignore-unsupported`.

## The fake model

It repeats the last message, one token per byte. Put `<think>...</think>` or a
`<tool_call>` block in the message to get reasoning or tool calls back. A tool
block also needs a matching function declaration in the request's `tools` array;
its arguments are validated just like real model output:

```
<tool_call>
<function=get_weather>
<parameter=city>
Oslo
</parameter>
</function>
</tool_call>
```

## What runs where

The GPU runs token embedding, every layer, repetition penalties and token selection
(greedy or temperature and top-p). The host handles HTTP, the chat template, text and token conversion,
reply parsing, stop strings and the random number behind each draw.
Schema compilation happens once per request on the CPU. Vocabulary masks and
grammar-state updates run on the GPU, including accepted MTP prefixes; completed
results receive a final CPU schema check.

With `--draft` the GPU guesses, then checks the guesses in one trunk pass and commits the
accepted ones, each in its own submission. Between them the host compares the GPU's picks with
the guesses (with a schema the GPU counts them). It applies at every temperature: each checked
position is selected as a plain step would select it, and the step stops at the first that
differs from the guess. It pays off when many guesses are right, and can be slower than plain
decoding otherwise.
`--spec-draft-n-max N` sets the guesses per step, as in llama.cpp: 1 to 3 (default 3) with the
MTP block, 1 to 7 with `--model-draft`.
The MTP block's proposals come from a 2-bit copy of the output head whose close candidates are
rescored exactly; it takes about 0.17 GB of extra memory.

## Behaviour

- Up to `--parallel` replies are active; further requests wait for a free sequence.
  Idle sequences retain their conversations, and admission prefers the best
  matching available prefix. One slot remains the default.
- A conversation that extends the previous one only processes the new tokens. The recurrent state cannot step
  back, so after a change to earlier tokens the server resumes from a checkpoint of it in host memory. Checkpoints
  are taken where a chat prompt's last message begins (so editing it, or an earlier turn's, does not read the
  history again), after about every 8192 tokens read, and before the last token of a prompt that read 256 tokens or more. None sit
  below 256 tokens. Only the last message's splits the prompt: a split slows the read, so earlier messages get none
  of their own. Those of one conversation share its
  KV rows; another conversation in between does not lose them. `-cram, --cache-ram N` limits their memory in MiB
  (default 2048; 0: none) and `-ctxcp, --ctx-checkpoints N` their number (default 32); the least recently used
  go first, also when the machine runs short of memory.
- A read resumed at a checkpoint is split into the same chunks as a cold one, when the checkpoint is where the
  edited last message begins or before the last token of a repeated prompt. The reply is then the cold one, byte
  for byte, if the state up to there was itself read from a prompt. Replies in the history that this server
  generated were computed one token at a time, which a cold read does in batches, so a later reply can be worded
  differently, as in any continued conversation. With `--model-draft`, a prompt's last 32 tokens are read one
  at a time, but none from before its last message, so that a checkpoint there holds what a cold read computes.
- A client that disconnects ends its reply, streaming or not: while queued, between the
  pieces of a long prompt, or before the next token. Pieces are 1024 tokens, or 2048 with one text slot, resident
  experts and no drafting: the engine then reads the experts once for both halves.
  A client that only shuts down its sending side counts as disconnected.
- Listening beyond this computer requires `--api-key` or `--api-key-file`. There are no CORS headers, `POST` requires
  `Content-Type: application/json`, and a loopback server refuses other `Host` names.
- The HTTP layer is civetweb. The engine itself still builds only on Linux.

## Menu launcher

`zero` on its own (or `scripts/run.sh`) shows the main settings of `zero serve`
with a memory estimate, then starts it. The choices are kept in
`~/.config/zero/run.conf`.
Models are looked for in `~/models/Qwen4-35B-A3B-GGUF` and
`~/models/Qwen4-35B-A3B-DFlash2`; `--model-dir` and `--dflash2-dir` change that.
It takes no other flags: it prints the `zero serve` command it runs, to copy
and extend. Without a terminal, bare `zero` prints the help.
