# Multi-agent replay benchmark

[Row 0](multi-agent-cache.md#0-establish-the-workload-and-controls) measures
how much of a returning conversation Zero can actually reuse. The benchmark
uses the production queue and checkpoint placement. It keeps independent
prefill as the historical control. Pass `--share-prefill` to reproduce
the current server default for eligible multi-slot text requests. The fork
oracle and explicit routing and placement flags exercise alternatives.
KV precision and inference arithmetic stay fixed for each comparison.

For [shared NVFP4 prefixes](split-kv.md), run
`scripts/bench_split_kv.sh waves` to compare private and shared KV with
the same prefill policy. The replay-only `--force-shared-kv` flag includes
prefixes smaller than the first mapping for parity tests and tuning.
It cannot be combined with `--device-kv-copy`.

The [results](agent-replay-results.md) include the 320-token fork,
long-context sweep, ten-agent workload and isolated throughput controls.

## Run

From the repository root set `MODEL` and `PLE` as in the
[run guide](../README.md#run-qwen4). Initialize oneAPI first for an mtmd
build. Use the same model, engram file, kernels and configuration on both
sides of a comparison.

```bash
cmake -S . -B build
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
export ZERO_KERNELS="$PWD/build/ze"
out=$(mktemp -d build/replay.XXXXXXXX)
bench=./build/qwen4_agent_replay
diag=./build/qwen4_agent_diagnostics
"$bench" --fixture tools 320 2 > "$out/tools.json"
"$bench" "$MODEL" "$PLE" 2 1024 "$out/tools.json" --closed > "$out/timed.jsonl"
"$diag" "$MODEL" "$PLE" 2 1024 "$out/tools.json" --closed > "$out/counters.jsonl"
"$diag" "$MODEL" "$PLE" 2 512 --oracle "$out/fork.f32" > "$out/oracle.jsonl"
"$bench" --fixture opencode 320 2 > "$out/chat.json"
"$diag" "$MODEL" "$PLE" 2 1024 "$out/chat.json" --verify "$out/check" > "$out/check.jsonl"
```

The two positional numbers after the model files are **slots and context
per slot**. Both executables check resident expert count, zero expert cache
slots, absent expert file and disabled profiling before the wave. They fail
if expert reads occur. Model load is outside workflow timing. Text uses
NVFP4 K and V. `--mmproj FILE` selects the existing FP32 vision path.
`--ram MIB` sets the total checkpoint budget, default 2,048 MiB. For disk
tests use a dedicated `--disk DIR` and run the same trace in a new process
against that directory. Omit the option for RAM-only comparisons.

### Correctness

The [oracle](../src/bench/agent_oracle.cpp) feeds 320 tokens and forces
one checkpoint. It selects two different slots for the children and checks
both 16-token suffixes. The last two cases mutate zero-based index 319,
then submit exactly the original prefix. The snapshot must be a strict
prefix, so those cases evaluate 336 and 320 tokens respectively. Each case
repeats from cold with greedy and temperature 0.7 sampling at seed 42.
The binary file contains the warm full FP32 logit vectors in case order,
one per emitted ID. A mismatch fails the command.

Use `--verify DIR` for arbitrary traces. Choose a fresh private directory.
The [verifier](../src/bench/agent_verify.cpp) executes the scripted requests
in file order, writes `logits.f32`, then clears every session before each
cold request. Chat uses authenticated in-process slot control. This checks
IDs, finish reasons and every emitted token's logits. Check for a
`verified` record and a successful exit. This serial diagnostic owns the
GPU during readback. Its timing excludes the scripted delays and cannot
be compared with concurrent replay. The concurrent diagnostic reports
IDs and boundaries without reading shared logit scratch.

For an image trace, the verifier also leases each just-used visual slot
and sends its exact expanded prompt IDs as text, without an image.
This bypasses the chat template, which escapes literal control tokens.
The `placeholder_control` record requires zero visual reuse and a
bitwise match against the same text IDs from a cleared slot.

### Paired timing

See [row 2 routing](resume-routing.md) for the `route` and `switch` fixtures,
`--split-seeds` correctness checks and `--routing-pair` comparisons.
For [row 4 placement](checkpoint-placement.md), select one policy with
`--placement NAME`. Use `--placement-pair periodic observed` after any
routing pair in the comparison script. Reverse both build arguments and
placement names when testing the opposite order. The default is `periodic`.
The alternatives require text replay with no disk cache. Zero checkpoint
RAM disables them.

| Name | Change from the control |
| --- | --- |
| `observed` (alias `--observed-forks`) | Capture an observed divergence during replay |
| `turns` | Keep the latest safe end even after a short continuation |
| `tail` | Keep one optional natural prefill boundary near the end |
| `space64`, `space256` | Thin intermediate snapshots in aligned 64- or 256-token intervals |
| `cap3` | Aim for three snapshots on each history, subject to protected entries |

For [row 5](prefix-prefill.md), use `--prefix-pair linear tree` to
compare registry lookups or `--prefix-pair linear share` to compare
independent and coordinated prefill. Put this option after any routing
and placement pairs. On an individual run use `--prefix-tree` or
`--share-prefill`. Sharing requires periodic placement and RAM-only text.
For a cold fork, `--verify` with sharing overlaps the first two admissions
and serializes their model execution for full logit reads. Use a separate
diagnostic without verification to observe simultaneous execution.
`prefill_offer` records the producer's attempted checkpoint and
`waited_for` records a follower's target. Check `source` and `cached`
for the actual restore. A skipped checkpoint can leave `source` at
`none` and `cached` at zero.

For [row 6a](private-kv-copy.md), add `--device-kv-copy` to an individual
replay to copy eligible attention rows from a live sibling. Use two or
more slots, RAM checkpoints and text input. This switch works independently
of `--share-prefill`. Compare the diagnostic `level_zero` record's `h2d`
and `d2d` fields to confirm which bytes changed source. An expired
device reference falls back to the same host checkpoint.

The [comparison script](../scripts/bench_agent_replay.sh) expects two build
directories containing the timing executable. It snapshots a trace and
alternates process order, with fresh model and cache state for each wave.
Wave zero is the discarded warmup. Waves 1–5 are the samples. Preserve the
per-wave JSONL, stderr, command and fixture hashes. Run profiling separately.

For the original row 0 baseline, use a separate copy of the replay source
tree. In that copy restore `src/serve/{sequences,generate}.cpp` and
`src/runner/{checkpoint_cache,state,disk_cache,sequence}.cpp` and
`src/ze/paged.cpp` from `be7adaf` before configuring
the build. Keep the fixture code, client, build definitions and friend
declarations identical. Only run the timing executable on that baseline.
Later rows can compare two ordinary builds that already have the harness.

```bash
export MODEL PLE
scripts/bench_agent_replay.sh "$BASE_BUILD" "$CANDIDATE_BUILD" \
  "$out/tools.json" 4 1024 "$out" --closed
```

The script needs Bash and jq. It writes `comparison.json` in the printed
wave directory. To recheck saved samples run
`scripts/bench_agent_replay.sh --summarize "$wave_directory"`. The summary
requires matching configurations, request order, input and output lengths
and finish reasons across all waves. It allows cache boundaries to vary.
Use `--verify` separately to compare token IDs and logit bits.

`median_ttft_ms` reports the spread of the five per-wave medians.
`ttft_ms`, `request_ms` and `queue_ms` pool individual samples across
the five measured waves. The tails use nearest ranks. A null value
means too few samples or an unavailable timestamp. For the fixed-arrival
comparisons, omit `--closed` and use the following inputs.

| Fixture | Prefix | Branches | Slots | Context |
| --- | ---: | ---: | ---: | ---: |
| `solo` | 320 | 4 | 1 and 4 | 1,024 |
| `tail` | 320 | 4 | 4 | 1,024 |
| `tools` | 320 | 4 | 4 | 1,024 |

Use the [fixed, generation and forced-rotation controls](multi-agent-cache.md#reproducible-controls)
alongside this measurement. Timing uses the production scheduler with the
request observers disabled. Only the diagnostic binary links the Level
Zero allocation and transfer wrappers.

## Trace format

[The parser](../src/bench/agent_trace.cpp) accepts a JSON object with
`version` equal to 1 and an ordered `turns` array of 1–128 complete
requests. The trace is limited to 64 MiB. A minimal example follows.

```json
{"version":1,"turns":[
  {"session_id":"00112233-4455-4677-8899-aabbccddeeff","tokens":[50,100,107],"seed":42,"max_tokens":4},
  {"session_id":"00112233-4455-4677-8899-aabbccddeeff","parent":0,"arrival_ms":150,"tool_delay_ms":20,"tokens":[50,100,107,114],"seed":42,"max_tokens":4}
]}
```

- Require a UUIDv4 `session_id`, unsigned `seed`, positive `max_tokens` and
  either nonempty `tokens` or `messages`. Use one transport per file.
  A UUID labels a logical conversation locally. It never authorizes reuse
  or changes the server request. Each request supplies its full history
  so both variants get identical inputs even if generation diverges.
- Token IDs go through `SequenceSlots::acquire` and `Session::run`.
  Messages go through `ServeApi::handle` at `/v1/chat/completions`, including
  rendering, tokenization, image preparation and admission. No network
  connection or external tool is used. A supplied `tool_result` must match
  the final text tool result in the messages.
- `arrival_ms` is relative to the common start. `parent` and `after`
  are zero-based earlier turn indices. Fixed mode uses scripted arrivals.
  With `--closed`, a child arrives after its parent's completion plus
  `tool_delay_ms`. An explicit `after` always waits for completion in
  either mode. A worker releases the lease before waking its dependents.
- Optional `temperature` defaults to zero. `cancel_after` stops after N
  emitted tokens. Chat cancellation requires the diagnostic executable.
  `expect_rejection` requires a context overflow. Invalid input, a failed
  model operation or a missing expected rejection fails the run.

## Workloads

Generate inputs with `--fixture NAME PREFIX BRANCHES`. The two numbers
control token-prefix length and fan-out. For chat, length controls the
amount of synthetic repository text, and the template determines the
actual token count. The [generator](../src/bench/agent_fixtures.cpp)
uses deterministic local data. The OpenCode case is a sanitized synthetic
history based on the [calculator workflow](agentic.md), with fixed tool
calls, responses and a final compacted prompt.

| Name | Exercise |
| --- | --- |
| `solo`, `rotation` | Repeat, extend, edit and rotate inputs with automatic routing. Keep `qwen4_cache_ttft` for forced rotation. |
| `fork`, `cold-fork` | Warm a common prefix plus a distinct tail, then fork. Alternatively, release all cold children at once. |
| `late-fork` | Run the parent and each sibling in sequence. The second request reveals the shared prefix, and later siblings can reuse it. |
| `tools`, `opencode` | Ten agents with three tool returns each, or one compacted conversation. Run fixed and closed arrivals. |
| `skew`, `unrelated` | Reverse long and short inputs, or change the first token while keeping a shared suffix. |
| `tail` | Six waves of unrelated clients. Four agents and five measured waves give 120 requests per build. |
| `pressure` | Grow prompts, fork and cancel. Lower the RAM budget to exercise eviction and retry with disk persistence. |
| `churn` | Repeat the six pressure rounds ten times with distinct prefixes. Use two branches for 120 requests. |
| `boundaries` | Repeat short prompts and extend one live sequence across page boundaries. Use two slots and at least 8,194 positions. |
| `alignment` | Edit the last message across 17 system prompt lengths. Use PREFIX 264 to span the first aligned checkpoint on this model. |
| `admission` | Two 128-token generations plus delayed arrivals and one over-context request. Choose at least three slots and context between PREFIX + 4 and PREFIX + 1024. |
| `vision` | Repeat, change, reorder and duplicate the red and blue PNGs from `tests/vision`, then issue a text request. Supply `--mmproj`. |

### GPU sweep

The [sweep script](../scripts/bench_agent_sweep.sh) starts a separate
diagnostic process for every prefix length and fan-out. It uses two,
four and eight slots, one per branch, and sizes the context to the
prefix plus 16 suffix tokens and four output tokens. It records
allocation refusals without reducing the workload. Other errors fail
the script. Each successful fan-out must agree with the two-slot parent
and first two children on emitted IDs and finish reasons.

```bash
export MODEL PLE
scripts/bench_agent_sweep.sh build "$out"
# Select individual prefix lengths for a rerun.
scripts/bench_agent_sweep.sh build "$out" 4096 8192 16384 40000
"$diag" --fixture boundaries 320 2 > "$out/edges.json"
"$diag" "$MODEL" "$PLE" 2 8194 "$out/edges.json" > "$out/edges.jsonl"
"$diag" --fixture alignment 264 2 > "$out/alignment.json"
"$diag" "$MODEL" "$PLE" 2 512 "$out/alignment.json" > "$out/alignment.jsonl"
```

In the fork sweep the specified length is the **common prefix**. In
`boundaries` it is the **entire prompt**. Generating one token leaves
exactly that many positions committed. Check cumulative `maps` before
and after an extension. In `alignment`, compare `message_start` with
the next edit's actual reuse.

### Growth at admission

Run `scripts/check_agent_growth.sh` with `MODEL` and `PLE` set in the
Level Zero build environment. The script builds the diagnostic replay
and keeps its inputs, commands, binary hashes and JSONL under a fresh
`build/multi-agent-cache/8/shadow.*` directory. It checks for resident
experts and disables profiling. Use the ordinary timing harness for
throughput comparisons. Use `scripts/check_agent_growth.sh --compare BEFORE AFTER`
with two result directories to compare outputs, work and committed bytes.

For text requests on paged slots, each diagnostic turn includes
`growth.committed` at admission, `shared_rows` predicted by the runner,
the request's `peak` of additional committed bytes and the number of
failed growth transactions affecting that slot. `step` and `window`
each report an exclusive position `end`, `predicted` bytes and measured
`peak` bytes through that position. The estimates cover the prompt
plus one or 32 decode positions, adding speculative lookahead up to
context capacity. A stop or cancellation can leave capacity unused.

The forecast uses the same row ranges and page rounding as dispatch.
Only attention K and V subtract the expected shared boundary. Index
buffers grow at their own absolute positions. Existing mappings and
published prefixes need no new pages. The scope is incremental paged
state. Optional checkpoint storage, new immutable publications and
other GPU allocations are accounted separately. A predicted hit can
expire before restore, so the estimate alone cannot authorize a write.

The three-slot cases wait 2.5 seconds before the long arrival. They
require both 128-token generations to have emitted a token and still be
active at admission. A fourth, over-context request must be rejected.
The two-slot case forks at 7,282 rows. In these fixtures each slot runs
one admitted turn and only grows before any trim. This lets the script
cross-check the sum of per-slot peaks against physical bytes newly
mapped during the wave. It also checks the final committed state after
subtracting unmaps. Aliases count once until the last mapping is gone.

#### Final mapping size

On the Arc 140T the page-size query returns 2 MiB for a 2 MiB request
and 64 KiB for a 64 KiB request. The [sequence allocator](../src/ze/paged.cpp)
uses the smaller supported alignment for the end of each reservation.
It preserves the 2 MiB growth increment and stable addresses. The
weight and DMA allocation paths are unchanged. Compare committed bytes
across builds, since the page counts use the selected alignment.

At context 7,680, each 288-byte K/V row buffer needs at most 2 MiB
plus 112 KiB. Row 7,282 crosses the original 2 MiB boundary by 64 bytes.
The ten key and ten value buffers each need one more mapping. Each
can now map 128 KiB for the rest of the context, down from 2 MiB.
The [GPU test](../src/runner/kv_growth_test.cpp) checks the split row,
trim, remap, zeroed suffix and final context row. For a longer context
where a full second chunk is addressable, the same crossing can still
commit 40 MiB.

The following diagnostic runs used resident NVFP4 inference with the
same inputs before and after capping the final mapping. Values in MiB
cover all slots. Final state excludes the separate immutable publication.

| Case | Newly mapped before → after | Final paged state before → after | Maps / unmaps in each run |
|---|---:|---:|---:|
| 7,281 prompt tokens, first append crosses | 60 → 20 | 300 → 207.5 | 30 / 0 |
| 7,280 prompt tokens, second append crosses | 60 → 20 | 300 → 207.5 | 30 / 0 |
| 7,280 prompt tokens, cancel after first output | 20 → 17.5 | 260 → 205 | 10 / 0 |
| Two slots sharing 7,282 rows | 80 → 37.5 | 200 → 160 | 40 / 20 |

The first two cases saved 37.5 MiB of K/V and 55 MiB of index storage
across the three slots. The 7,280-token case predicted and used 17.5 MiB
through the first append and 20 MiB through the second. Cancellation
left 2.5 MiB of the 32-position forecast unused. The fork follower
needed 17.5 MiB for index growth. No window underestimated observed
growth. All 785 generated token IDs and finish reasons matched by request.
The producer and follower exchanged roles in the concurrent fork. Both
runs had one cold producer and one follower reusing exactly 7,282 rows.
The separate `--share-prefill --verify` run on this fork matched cold
logits bit for bit for both branches. Its eight logit vectors also
matched the saved row 7 run at this boundary.

Single-slot throughput stayed within 0.3% of row 7 (`a6de940`).
The unprofiled `zero bench` controls used NVFP4, resident experts,
depth zero, seed 42 and three repetitions in each of four launches
(baseline, candidate, candidate, baseline). Median PP512 went from
670.08 to 668.49 tokens/s and TG128 from 23.00 to 23.01 tokens/s.
These controls check for regressions in the ordinary path. The
multi-slot runs above measure the change in physical backing.

#### Enforcing admission

Run the following from the repository root in the Level Zero build
environment with `MODEL` and `PLE` exported. Run the scripts separately
so only one workload uses the GPU at a time.

```sh
scripts/bench_growth_admission.sh
scripts/check_agent_growth.sh
```

The [window benchmark](../scripts/bench_growth_admission.sh) builds
both replay binaries. It generates a three-slot trace with a 7,280-token
arrival during two live decodes at context 7,680. It runs the timing
binary with `--growth-window 0`, `1` and `32`, then in reverse order.
Zero uses allocation-time checks alone. The override belongs to the
replay tools. All runs use NVFP4 and resident experts without profiling.

A separate diagnostic pass measures token gaps for the original streams
and compares generated IDs, finish reasons and work across windows.
`growth.admitted` is the initial promise, `renewals` counts horizon or
layout recalculations, `consumed` counts published mapping bytes and
`unused` is the balance immediately before release. Only an actual
mapping consumes a promise. The replay fails if any balance survives
the wave. The diagnostic binary also checks for live Level Zero
allocations after engine destruction.

The [boundary checks](../scripts/check_agent_growth.sh) cover both page
crossings, a cancellation and a shared fork under the server default.
Use `--compare` with a saved control directory to compare IDs and
cache work across builds. The [queue tests](../src/serve/growth_admission_test.cpp)
supply controlled headroom for the one-byte boundary and FIFO cases,
so the machine does not need to be driven into memory exhaustion.

On the Arc 140T with the 35B-A3B model, the two timing runs per
configuration gave the following means. Admission measures the third
request from ready to lease acquisition. Token gaps come from the
separate diagnostic run, pooling 254 intervals from the two existing
streams. The last column covers the long arrival only.

| Protected positions | Admission (ms) | Turns/s | Median gap (ms) | p95 gap (ms) | Initial claim (MiB) |
|---|---:|---:|---:|---:|---:|
| 0 | 0.021 | 0.13022 | 65.26 | 1,703 | 0 |
| 1 | 0.191 | 0.13059 | 65.77 | 1,650 | 17.5 |
| 32 | 0.167 | 0.13057 | 65.46 | 1,658 | 20 |

The throughput spread was under 0.3%. Each diagnostic run returned
the same 260 token IDs and had 17 intervals longer than 500 ms while
the server processed the arrival in eight prefill calls. The high p95
persists with admission disabled. The queue checks protect memory and
leave prefill scheduling unchanged.

The server uses **32 positions**. Each existing stream recalculated its
horizon three times in 128 output tokens, down from 127 with one-position
protection. The long arrival used 20 MiB, exactly the initial 32-position
claim. The smaller window needed another 2.5 MiB after admission. Neither
window underestimated its own horizon. Both ended with zero unused bytes
on the completed workload and no allocation failures.

Across the four boundary checks, all 785 generated IDs, finish reasons,
cache work and final committed bytes matched the pre-enforcement build
with the same final mapping size. Cancellation returned 2.5 MiB of
unused capacity after the first token. The fork follower reused 7,282
rows and claimed only the 17.5 MiB used by its index buffers. Both
branches matched cold logits bit for bit, including comparison with the
saved row 7 vectors. To repeat the cold check with a fresh slot directory,
set `out` to the boundary script's output directory and run

```sh
export ZERO_KERNELS="$PWD/build/ze"
verify=$(mktemp -d "$out/verify.XXXXXXXX")
build/qwen4_agent_diagnostics "$MODEL" "$PLE" 2 7680 "$out/fork.json" \
  --share-prefill --verify "$verify" > "$out/verified.jsonl"
```

For the single-slot control, compare the pre-enforcement build with
the same final mapping size against the enabled build. Run the following
in baseline, candidate, candidate, baseline order with each build's
`ZERO_KERNELS` set to its own `ze` directory.

```sh
"$bin/zero" bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
  -ctk nvfp4 -ctv nvfp4 -p 512 -n 128 -r 3 --seed 42 -o json
```

All four runs reported zero expert cache slots, a null expert cache
file and profiling disabled. Median PP512 was 671.45 tokens/s before
and 672.39 after. TG128 was 22.98 and 23.07 tokens/s respectively.
Both deltas were below 0.4%.

### Long tails and admission

For the near-limit chat run, keep the arrival times, cancellation and
expected rejection from `admission`. Convert the input lengths to repeated
words so the requests go through the server's chat template and context
check. Read the actual token counts from the diagnostic output. For the
long fork, extend each child's distinct 16-token suffix to 5,000 tokens.

```bash
"$diag" --fixture admission 40000 4 |
  jq -c '.turns |= map(.messages=[{role:"user", content:(" a" * (.tokens|length))}] | del(.tokens))' \
  > "$out/admission-chat.json"
"$diag" "$MODEL" "$PLE" 4 40512 "$out/admission-chat.json" > "$out/admission-chat.jsonl"
# Delay both arrivals until the short requests are generating tokens.
jq -c '.turns[0].messages[0].content="List all integers from 1 to 1000, one per line, without skipping any." |
  .turns[1].messages[0].content="List all integers from 2001 to 3000, one per line, without skipping any." |
  .turns[2].arrival_ms=2000 | .turns[3].arrival_ms=2050 |
  .turns[3].messages[0].content=(" b"*4096)' "$out/admission-chat.json" > "$out/active.json"
"$diag" "$MODEL" "$PLE" 4 40512 "$out/active.json" > "$out/active.jsonl"
"$diag" --fixture fork 40000 4 |
  jq -c '.turns[1:] |= map(.tokens += [range(4984) | 2000+(.%999)])' \
  > "$out/long-tail.json"
"$diag" "$MODEL" "$PLE" 4 45004 "$out/long-tail.json" > "$out/long-tail.jsonl"
```

Save stderr if a capacity guard refuses a run. The reported shortfall
applies to the failed allocation. Later allocations can require more.

## Reading JSONL

Times are milliseconds. Turn timestamps use a common epoch. Client TTFT
includes preparation and admission. The timed API measures the first
streamed content, reasoning or tool delta. Some short generations finish
before the parser emits a delta. Those turns count toward throughput but
have no client TTFT. `visible_turns` gives the sample count in each wave.
Diagnostic timing uses the session's emission point and records admission
and queue times even when the stream has no visible text.
The summary includes workflow delays. Per-agent request time sums
arrival through completion and excludes simulated tool waits. The report
withholds p95 below 100 samples and p99 below 500.

`matched` measures the selected live slot. `parent_match` compares text
prompt IDs with the scripted parent's input. `replayed` is the larger
match minus actual reuse, floored at zero. `evaluated` includes those
replayed tokens. `discarded` counts previous live positions outside the
retained match. A missing boundary can reflect several causes. Evictions
are counted independently. Checkpoint lookup includes registry and disk
selection. Apply measures the actual restore. Prefill includes scheduler
waits after restore and excludes measured capture time.

The cache record counts logical references separately from unique
checkpoint payload, live pinned rows, estimated checkpoint metadata and
paged state. The Level Zero record counts successful allocation, mapping,
copy, fill and queue-wait calls from the executable. It groups shared USM
with host memory and tracks device mappings by physical handle. Peak
host and device bytes refer to the same instant. Cache payload is already
included in the allocator totals when backed by Level Zero. Never add
the two reports together. These counts cover application allocations,
including arenas and retained scratch. They exclude driver-internal
memory, ordinary heap allocations and file-backed OS cache. The ledger
checks for outstanding allocations after shutdown.

Concurrent diagnostic runs sample process memory at request completion.
`allocation_bytes` covers the live Level Zero allocations and
`heap_bytes` samples glibc's in-use arena and mmap bytes. These samples
can include work by other threads. `disk_staging_bytes` gives the
largest detached checkpoint payload copied for the writer by this
request. It is part of the heap, and a write may finish before the heap
sample. The wave's allocator peak, heap samples and staging high-water
mark are separate measurements.
