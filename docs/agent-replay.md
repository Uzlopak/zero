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

Run [`scripts/check_session_routing.sh`](../scripts/check_session_routing.sh)
with `MODEL` and `PLE` set to check row 9 on the GPU. It places identical
320-token prompts under different UUIDs on two slots, then extends the
second conversation by 16 tokens. The newer slot must win the tie and
reuse all 320 rows. Changing the first token under the same UUID must
restore ordinary routing and reuse zero rows. The script compares all
four turns with cold execution, including every logit bit.

Use `--verify DIR` for arbitrary traces. Choose a fresh private directory.
The [verifier](../src/bench/agent_verify.cpp) executes the scripted requests
in file order, writes `logits.f32`, then clears every session before each
cold request. Chat uses authenticated in-process slot control. This checks
IDs, finish reasons and every emitted token's logits. Check for a
`verified` record and a successful exit. This serial diagnostic owns the
GPU during readback. Its timing excludes the scripted delays and cannot
be compared with concurrent replay. The concurrent diagnostic reports
IDs and boundaries without reading shared logit scratch.

With `--draft` or `--model-draft DIR` no logits are kept, so the verifier
compares IDs, finish reasons and prompt sizes only; its `verified` record
says `"logits":false`. `--start-prompt-cache [--start-cache-dir DIR]` turns
on the [start cache](disk-cache.md#start-cache); a restore from its
directory reports `"source":"start"`. When the model does not fit,
`--expert-cache-max-slots N` streams experts for a `--verify` run only: the
results stay exact, but no timing from that run is valid.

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
  Replay normalizes the UUID and forwards it to admission for token
  traces and in the chat request body for message traces. It can break
  ties between matching live prefixes. Each request supplies its full
  history so both variants get identical inputs even if generation diverges.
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
| `compaction`, `compaction-codex`, `compaction-ui` | Replay a client compaction with one system message and tool list throughout: six agent steps, a summary request, then a post-compaction request with the summary and the last kept steps copied verbatim. `compaction` appends a summarize instruction to the whole history. The Codex variant sends the summary request without tools. The UI variant leaves the kept steps out of it. Use PREFIX 9000 for a system prompt of about 9K tokens. Turns carry a `tools` array, so the trace parser and chat request must forward it. |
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
Zero uses allocation-time checks alone. The window benchmark passes
`--adaptive-prefill 0` to hold scheduling fixed across all three runs.
These overrides belong to the replay tools. All runs use NVFP4 and resident experts without profiling.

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

### Token gaps during long prefill

Run [`scripts/bench_prefill_gaps.sh`](../scripts/bench_prefill_gaps.sh)
with the same model and environment as the admission benchmark. The
replay-only `--prefill-chunk N` limits the number of prompt tokens in
one scheduler turn. Supplying this flag alone selects a fixed width
for historical comparisons. The diagnostic binary timestamps each successful prompt feed inside the scheduler
turn. These are elapsed times for the runner call, including CPU work
and GPU completion. They exclude the wait to acquire the turn. Use
`scripts/bench_prefill_gaps.sh --summarize FILE.jsonl` to recheck a run.

The [scheduler](../src/serve/scheduler.cpp) cannot interrupt a running
[feed](../src/serve/scheduler.hpp). Its priority rule acts between calls.
In the three-slot NVFP4 replay, the 7,280-token arrival needed seven
full calls, one 111-token call and a separate last-token selection.
Each full call occupied the scheduler for 1.70–1.86 seconds. Both
existing streams stalled across each call. Of 17 gaps longer than
500 ms, 16 overlapped the eight incoming feeds. The other occurred
before the long request arrived. Subtracting the actual overlap from
each affected gap left a p95 of 67 ms, close to ordinary joint decode.

The two streams contributed 254 token intervals per run. Each row
below uses one diagnostic replay. The overlap count includes only
gaps longer than 500 ms intersecting the long request's feeds.
All runs matched the original 260 generated IDs, finish reasons and
cache work. Matching IDs alone cannot establish logit parity.

| Tokens per turn | Feed calls | Time inside feeds | Stream p95 | Stream maximum | Overlap count |
|---:|---:|---:|---:|---:|---:|
| 1,024 | 8 | 12.98 s | 1,763 ms | 1,931 ms | 16 |
| 512 | 15 | 13.60 s | 968 ms | 1,052 ms | 30 |
| 256 | 29 | 15.17 s | 589 ms | 628 ms | 53 |
| 128 | 57 | 17.22 s | 364 ms | 597 ms | 0 |

Smaller calls provide more opportunities to decode. They also run
the prompt less efficiently and allow more decode work ahead of it.
The [joint scheduler](../src/serve/joint_schedule.cpp) counts both
streams against an eight-step allowance. At the original size, the
seven intervals between prefill calls each lasted 262–266 ms, about
four joint steps. At 128 tokens, 28 of 57 feeds began after both
original streams had already finished.

The timing binary repeated the three largest sizes in forward and
reverse order, with feed timestamps disabled. These are means of two
runs per size with all experts resident and profiling disabled. Time
to first token starts at the long request's arrival, 2.5 seconds into
the replay. Throughput counts all three completed turns.

| Tokens per turn | Arrival to first token | Turns/s | Change in turns/s |
|---:|---:|---:|---:|
| 1,024 | 15.19 s | 0.13010 | Baseline |
| 512 | 17.55 s | 0.12684 | −2.5% |
| 256 | 22.13 s | 0.12100 | −7.0% |

A fixed 512-token limit reduced p95 by 45% on this fixture, with more
frequent pauses and 2.36 seconds of additional latency for the incoming
request. The two 512-token timing samples varied from 0.12381 to 0.12987
turns/s, so the exact throughput cost is uncertain.

#### Adaptive prefill

Run `scripts/bench_prefill_gaps.sh --adaptive` to compare the
1,024-token control with the default policy and a 256-token limit.
Run `scripts/bench_prefill_gaps.sh --layers` to compare the control,
the default policy and the previous 512-token slices. Both use the
same environment as the fixed-width test. The replay-only override
`--adaptive-prefill 0` disables yielding. To force the old policy use
`--prefill-chunk 1024 --adaptive-prefill 512 --slices-only`. With no
override or fixed width, replay uses the server policy.

For parallel Qwen4 text with speculative decoding disabled, the
[scheduler](../src/serve/scheduler.cpp) checks for another active
decoder when it grants each prefill turn. Under contention, a full
1,024-token resident paged NVFP4 graph can yield between layers. Other
eligible prompts use a 512-token limit. Once the last peer releases
its slot, the next call can use the full remaining prompt piece without
yielding. Single-slot, vision and speculative configurations retain
their normal widths. Already submitted GPU calls run to completion.

At 512 tokens, four decode steps receive priority before another
waiting prefill can run. At 256 tokens, two steps receive priority.
A joint pass charges one step per sequence. This keeps approximately
the same number of priority steps per 1,024 prompt tokens. Checkpoint
and publication boundaries still follow the original prompt pieces.
The [session](../src/serve/generate.cpp) checks cancellation and
reports progress between slices. The [runner](../src/runner/prefill.hpp)
keeps the original exact leading rows and leaves a piece intact if a
split would change its dense or sparse attention decision. A turn can
therefore exceed the target width.

The script repeats the arrival with 32 output tokens on each existing
stream to check the return to 1,024 tokens. For a separate logit check,
combine `--adaptive-prefill 512` and `--verify DIR` with a single long
token prompt and at least two slots. The verifier retains a live decoder
during the first pass, releases it before the cold pass and checks that
the first pass yielded or used more feeds. It compares all emitted logit
bits and committed state with the cold result. The verifier writes
`prompt.state` in the verification directory, copying at most 1 MiB per
transfer. Logit readbacks remain serialized.

In the original token-slicing measurements on the Arc 140T with
the same 7,280-token arrival, each policy
produced the same 260 token IDs. Gap p95 and the count of pauses
longer than 500 ms use one diagnostic run per policy, pooling both
streams. First-token latency and throughput are means of two separate
timing runs in opposite orders, using resident NVFP4 and no profiling.

| Contended width | Stream p95 | Pauses over 500 ms during incoming feeds | Arrival to first token | Turns/s |
|---|---:|---:|---:|---:|
| Unchanged at 1,024 | 1,756 ms | 16 | 14.91 s | 0.13112 |
| 512 | 967 ms | 30 | 15.66 s | 0.12721 |
| 256 | 601 ms | 58 | 17.30 s | 0.11870 |

The 512-token default shortened p95 by 45% and made pauses more
frequent. The incoming request waited 0.76 seconds longer for its
first token and throughput fell 3.0%. The 256-token setting cost
2.40 seconds and 9.5% respectively. The 512-token policy prioritized
shorter gaps while keeping the observed throughput cost smaller.

When the original streams stopped after 32 tokens, the incoming prompt
used six 512-token calls, four 1,024-token calls and a final 111-token
call. The controlled adaptive run used 15 calls compared with eight
on the cold pass. All four emitted logit vectors matched the cold
result and the frozen pre-change build bit for bit.

The separate single-slot `zero bench` control used the same NVFP4
settings, resident experts and four-launch order as the admission
check. Median PP512 changed from 670.15 to 665.81 tokens/s and TG128
from 23.00 to 23.06 tokens/s. Neither changed by more than 0.7%.

#### Yield between layers

The [width diagnostic](../src/bench/prefill_width.cpp) runs the first
1,024 IDs of the arrival fixture from position zero. It warms both
widths, reverses their order and runs separate profiled passes.

```sh
cmake --build build --parallel 4 --target qwen4_prefill_width
build/qwen4_prefill_width "$MODEL" "$PLE" build/ze
scripts/bench_prefill_gaps.sh --layers
```

`submit_ms` measures command submission. `wait_ms` includes device work
while the host waits for completion. `other_host_ms` covers the rest of
the call, including engram preparation. Use the separate kernel profiles
to attribute device costs. Adding kernel times to the host wait would
count the same work twice. On the Arc 140T, splitting at token 512 added
about 70 ms in the joint IQ4_XS gate/up projection and 22 ms in the
Q4_K down projection in the initial profile. The final warmed width
check measured 1,556 ms for one call and 1,600 ms for two. Host work
outside submission and synchronization was 17.9 and 18.6 ms respectively,
and queue submission took less than 0.1 ms in both cases.

The [runner](../src/runner/prefill.cpp) records two command lists over
the same private scratch. On the 40-layer trunk the first list runs
19 layers, including the early embedding work. The second runs 21.
Without contention both lists go to the queue together. With contention
the first list drains before the [scheduler](../src/serve/joint_schedule.cpp)
serves queued decode steps from sibling sequences. Each sibling owns
its activations and state. No activation copy is needed. Controls and
other prefills wait for the full graph. The session observes completion,
cancellation and checkpoint eligibility only after the second list drains.
An interrupted request can therefore wait for the rest of the graph.

Diagnostics report a single 1,024-token feed with `pause_ms` and
`resume_ms` around the decoder window. The summary subtracts this
interval from prefill time and counts both uninterrupted GPU spans
separately for gap overlap. `stream_intervals_during_prefill` counts
the existing streams' token intervals ending between the first and
last incoming feeds. Check this alongside arrival latency so skipping
peer steps cannot masquerade as faster prefill.

On the Arc 140T with the same 7,280-token arrival, all three policies
produced the same 260 token IDs. The timings below are the means of two
unprofiled runs per policy, in opposite orders, with resident experts.

| Policy | Arrival to first token | Turns/s |
|---|---:|---:|
| Uninterrupted 1,024 | 15.47 s | 0.12711 |
| 512-token slices | 16.03 s | 0.12309 |
| 1,024 with a layer yield | 15.63 s | 0.12502 |

The layer yield recovered 0.40 seconds and 1.6% throughput compared
with slicing. It trailed uninterrupted prefill by 0.16 seconds and 1.6%.
The two uninterrupted runs differed by 0.22 seconds and 2.2% throughput.
An earlier version resumed prefill immediately after a joint batch,
allowing only 44 peer intervals during prefill. The bounded requeue
window restored 56, matching the slice control in the same comparison.

The diagnostic passes pooled 254 intervals from the two existing
streams per run. The two contended policies ran in both orders.

| Policy | Gap p95, ms | Worst gap, ms | Pauses over 500 ms overlapping prefill | Peer intervals during prefill |
|---|---:|---:|---:|---:|
| Uninterrupted 1,024 | 1,868 | 2,090 | 16 | 57 |
| 512-token slices | 991 / 1,028 | 1,027 / 1,129 | 30 / 30 | 56 / 55 |
| 1,024 with a layer yield | 978 / 969 | 1,106 / 999 | 30 / 30 | 56 / 56 |

Both contended policies had one additional gap over 500 ms outside
prefill in each run. The worst gap changed direction between runs.
Level Zero peak allocations were 22.95–22.97 GB for layer yields and
22.95–23.00 GB for slices. All runs mapped 20 MiB and drained growth
reservations. The measured peaks include the resident weights.

In the 32-token recovery check, four full graphs yielded. The last three
full graphs ran without interruption and the final feed used 111 rows.
Committed KV and recurrent bytes matched cold execution, and all four
logit vectors matched the frozen pre-change build bit for bit.
The single-slot PP512 and TG128 controls used two launches per build
with three repetitions each. The medians moved from 641.96 to 636.78
and 22.04 to 22.12 tokens/s respectively. These controls precede the
last change to the multi-slot yield boundary, which single-slot runs
do not use.

### Conversation parking

Run [`scripts/bench_parking.sh --verify`](../scripts/bench_parking.sh)
with `MODEL` and `PLE` set. The test displaces A with C, resumes A on
B's slot, changes the continuation under the same ID and then rewrites
the first token. The Arc 140T NVFP4 run restored 192 tokens on the other
slot, evaluated the 16 remaining tokens and then reused the same 192
rows for the alternate suffix. The rewrite reused zero rows. All six
turns matched cold token IDs, finish reasons and every FP32 logit bit.

Run the script without arguments for the full comparison. It writes
commands, input traces, token IDs, raw reports and a summary under
`build/multi-agent-cache/9/`. Wave zero warms up the device. `WAVES`
defaults to five measured waves in alternating order. Use
`scripts/bench_parking.sh --summarize FILE.jsonl ...` to recheck a run.
The benchmark uses two and four slots, 1,024 positions per slot,
2,048 MiB pooled RAM, 32 checkpoints per slot, resident experts,
shared prefill, closed-loop arrivals and no profiling.

| Replay option | What happens when a named turn completes |
|---|---|
| `--parking off` | Keep normal live state and existing prompt checkpoints. |
| `--parking eager` | Capture the consumed state immediately after delivery. |
| `--parking displace` | Capture only before another request would overwrite live state. |
| `--parking spare` | Defer capture, skip short gaps to an existing checkpoint and use optional RAM capacity. |

The parking comparison fixes eviction at LRU to reproduce the row 9
baseline. The server uses `spare` for eligible parallel Qwen4 text sessions. Its
64-token cutoff applies only when a validated fallback exists. A shorter
conversation with no checkpoint can still be parked. Optional snapshots
leave room for a regular checkpoint, can be skipped under pressure and
are first in line for eviction. A park attempt can therefore succeed
without retaining any new state. The original prompt checkpoint remains
eligible when a tool call is rendered differently on the next turn.

The `tools 320 2` fixture runs ten agents for four turns each. The table
shows one diagnostic wave per configuration. Hits count returns with
any cached prefix out of 30. Replay counts matching tokens evaluated
again. Peak is unique retained checkpoint storage at publication.
Occupancy is summed lease time divided by total slot time. Slowest is
the last two digits of the agent UUID and its cumulative request time.

| Slots | Policy | Attempts | Hits | Replay | Evictions | Peak MiB | Occupancy | Return TTFT median / max, s | Slowest agent / s |
|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 | off | 0 | 30 | 730 | 0 | 2,039 | 97.1% | 6.54 / 8.99 | 0a / 29.46 |
| 2 | eager | 40 | 30 | 793 | 40 | 2,043 | 97.6% | 6.70 / 8.27 | 0a / 28.78 |
| 2 | displace | 38 | 30 | 793 | 38 | 2,043 | 97.1% | 6.83 / 8.22 | 0a / 28.47 |
| 2 | spare | 0 | 30 | 730 | 0 | 2,039 | 97.8% | 6.73 / 9.21 | 0a / 29.67 |
| 4 | off | 0 | 30 | 941 | 21 | 1,343 | 96.6% | 5.88 / 7.92 | 08 / 29.28 |
| 4 | eager | 40 | 24 | 3,923 | 64 | 1,841 | 95.4% | 6.89 / 12.65 | 0a / 38.13 |
| 4 | displace | 36 | 30 | 572 | 51 | 1,976 | 95.9% | 6.23 / 7.26 | 0a / 30.27 |
| 4 | spare | 2 | 30 | 875 | 28 | 1,405 | 95.1% | 5.69 / 7.68 | 08 / 29.42 |

All eight diagnostic waves produced identical IDs for the 160 output
tokens. Use diagnostics for per-token latency because some short tool
responses finish before a visible content event. Use separate timed
replay for throughput. Scheduling and available host memory can change
the eviction counts between runs.

The `parking 192 2` fixture serializes ten unrelated prompts, then
returns to each with 16 more tokens. The one-token output leaves the
prompt as the last consumed position. This isolates the case where
the old 256-token prompt checkpoint threshold leaves no fallback.

The following unprofiled results average two launches per policy in
opposite orders. Return latency is the mean of the per-launch medians.
Each parking run had ten returns, all ten hits with spare capacity and
zero hits with parking disabled. Evaluated tokens fell from 4,000 to
2,080 in each run. Both `tools` policies had 30 hits in both launches.

| Workload | Slots | Return median off / spare | Total seconds off / spare |
|---|---:|---:|---:|
| Forced displacement | 2 | 751 / 430 ms | 15.25 / 12.56 |
| Forced displacement | 4 | 750 / 455 ms | 15.16 / 12.54 |
| Tool loop | 2 | See diagnostic table | 29.01 / 29.91 |
| Tool loop | 4 | See diagnostic table | 31.34 / 28.93 |

The two-slot tool runs evaluated identical inputs and 2,887 tokens in
each case. One spare run was faster and the other slower. With four
slots, one control had to evaluate 3,665 tokens. Treat the mixed tool
times as a check on overhead, with no general speedup claim. Eager
capture and unconditional capture on displacement remain replay options
because both pushed useful checkpoints out of the pool.

The unprofiled single-slot controls used the same four-launch order
and settings as the admission check. Across six samples per build,
median PP512 was 566.33 tokens/s before and 581.78 after. Median TG128
was 21.02 and 21.25 tokens/s. The ranges overlapped. These controls
exercise no conversation parking and show no clear solo regression.

### Checkpoint eviction

Run [`scripts/bench_checkpoint_eviction.sh`](../scripts/bench_checkpoint_eviction.sh)
to compare four eviction policies with 2,048 MiB pooled RAM, 32 entries
per slot, NVFP4 KV, shared prefill and the same parking policy. Only
the replay executables accept `--eviction lru|saved|recent|rebuild`.
`lru` forces the control and `saved` checks that the
[server default](server.md#parallel-checkpoint-eviction) is active.
`recent` gives a restored checkpoint 30 seconds of preference over
unused entries. `rebuild` ranks complete recurrent checkpoints by
the estimated cost of replay from their nearest retained ancestor,
discounted with age. The ancestor is recalculated at each decision.
Live KV keeps its own lifetime. KV alone cannot restore the recurrent state.

- **Scan.** Run `--fixture eviction-long 257 2` on two slots. Each of
  three phases reads a 257-token prompt twice, scans 33 distinct
  unrelated prompts, then returns to the repeated prompt. Each phase
  switches to a new frequently used prefix. A single selected token
  leaves 257 rows committed. Repeating the prompt requires restoring
  the 256-row checkpoint and selecting again. This tests whether the
  prefix survives a scan longer than the pool can hold.
- **Tool calls.** Replay `--fixture tools 320 2` on four slots with
  ten agents and 30 returns. Compare time to finish, evaluated tokens,
  return latency and the slowest agent. Inspect diagnostic data for
  actual bytes freed, eviction cost and the peak pool size. The script
  checks generated IDs and finish reasons across all four policies.
- **Changing activity under pressure.** Run the script with `--verify`
  for three shorter scans of five unrelated prompts each. A 256 MiB
  pool fits three checkpoints. The arriving agent must displace a
  previously popular checkpoint by the last phase. Compare each turn
  with cold inference, including every FP32 logit bit. The script
  also forces LRU and requires three misses with identical output IDs.
- **Reproduction.** The script records exact commands and inputs in
  `build/multi-agent-cache/10/`. Pass `--summarize "$out"/*.jsonl`
  with `out` set to the timing run's directory to recheck its reports.
  Use `--diagnostics` to stop after the eight instrumented runs.
  The full script defaults to wave zero and five more
  timed waves, reversing the policy order on alternate waves.

The [ranking](../src/runner/checkpoint_eviction.cpp)
counts successful applications, including restores on sibling slots.
It estimates the missing tokens from the longest retained ancestor
on the same path. It multiplies the gap by the Arc benchmark's
1,000 / 653.63 ms per token, subtracts mean measured restore time
and clamps the saving at zero. It weights that estimate by hits and
divides by both reclaimable MiB and `1 + idle_seconds / 30`. The rate
and 30-second aging scale were tested on the Arc 140T. A never-used
entry scores zero. The lowest score leaves first.

The initial version kept old hits ahead of every new checkpoint, even
as their scores decayed. It lost the third returning prefix at 256 MiB.
On the four-slot tool trace it also replayed 1,488 tokens versus 1,053
with LRU. Two adjustments address those cases.

- Forget old hits when the number of group evictions since the last
  restore reaches twice the current number of distinct checkpoints.
- When a longer checkpoint exists on the same path, a single restore
  can be ordinary progress through a conversation. Leave that ancestor
  in recency order. A second restore qualifies it for a reuse bonus.

With these adjustments the 256 MiB test recovered 256 of 257 tokens
on all three returns and matched all 24 cold outputs bit for bit.

The unit of eviction is one immutable checkpoint across all its slot
memberships. An active reader, pin or transfer prevents its selection.
Shared segments and backing allocations with outside owners contribute
zero reclaimable bytes. Multiple slices of one allocation count once.
If every single checkpoint would free zero bytes, the ranked policies
look for a complete set of evictable owners of one allocation. An
outside reader or live sequence prevents reclaiming that allocation.
Optional entries remain first in line. The diagnostic byte counter
measures the actual drop in pooled storage after the callbacks finish.
Per-slot count limits keep their existing replacement order.

#### GPU results

The short comparison used `WAVES=1`, two unprofiled launches per
policy in opposite orders, with resident experts. Both workloads
finished faster with the revised policy in both orders. These means
describe those two launches. The sample is too small to estimate a
general speedup. Slowest is the maximum cumulative request time for
one agent, averaged across launches.

| Workload | Policy | Total seconds | Slowest agent, s | Evaluated tokens | Hits per run |
|---|---|---:|---:|---:|---:|
| Scan | LRU | 58.57 | 1.25 | 26,988 | 0/3 |
| Scan | Saved time | 57.02 | 0.83 | 26,220 | 3/3 |
| Tool calls | LRU | 30.58 | 30.52 | 3,442.5 | 30/30 |
| Tool calls | Saved time | 28.59 | 28.52 | 3,083 | 30/30 |

Mean scan return medians fell from 554 to 49 ms. Only 11 of the 30
tool returns emitted visible content before finishing in timed replay.
The following separate diagnostic runs include first-token times for
every return. Both policies produced identical token IDs and finish
reasons on all 148 turns. Eviction time includes removal callbacks.

| Workload | Policy | Return median / max, ms | Replayed tokens | Peak MiB | Group decisions | MiB freed | Total eviction ms |
|---|---|---:|---:|---:|---:|---:|---:|
| Scan | LRU | 527 / 581 | 771 | 2,041 | 74 | 4,871 | 72.0 |
| Scan | Saved time | 51 / 51 | 3 | 2,041 | 71 | 4,674 | 84.6 |
| Tool calls | LRU | 5,543 / 7,782 | 1,063 | 1,153 | 28 | 887 | 15.4 |
| Tool calls | Saved time | 5,576 / 7,031 | 842 | 1,280 | 9 | 568 | 9.7 |

LRU decisions drop one membership. Saved-time decisions drop a whole
checkpoint and can remove multiple memberships. Nine such decisions
removed 17 memberships on the tool trace. The tool run retained 127 MiB
more at peak under the same 2,048 MiB limit. The scan spent an extra
12.6 ms on eviction over the entire workload.

Single-slot `zero bench` controls used NVFP4, resident experts,
`-p 512 -n 128 -r 3 --seed 42` and two launches per build in
opposite orders. The six-sample medians were 637.85 and 648.61
tokens/s for prefill, 22.32 and 22.09 for generation. The generation
ranges overlapped. These controls bypass the shared pool, so the
differences do not establish an eviction speedup or slowdown.

#### Four-policy diagnostic comparison

The Arc 140T reproduced all 148 generated token sequences and finish
reasons across the four policies. This was one diagnostic pass per
fixture and policy. The time columns include queueing. Replay counts
cover the three scan returns and 30 tool returns respectively.

| Policy | Scan hits | Scan replay | Scan median, ms | Tool replay | Tool median / max, ms | Tool peak MiB | Tool decisions | Tool MiB freed | Tool eviction ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| LRU | 0/3 | 771 | 513 | 819 | 5,169 / 6,921 | 1,344 | 32 | 823 | 26.6 |
| Saved time | 3/3 | 3 | 48 | 730 | 5,159 / 7,586 | 1,149 | 15 | 946 | 12.3 |
| Recent session | 3/3 | 3 | 47 | 1,554 | 6,266 / 7,723 | 1,083 | 18 | 1,149 | 34.9 |
| Rebuild cost | 0/3 | 771 | 508 | 1,998 | 6,457 / 8,416 | 842 | 19 | 1,209 | 34.5 |

All four hit on every tool return. Saved time replayed the fewest
tokens, although LRU had the shortest worst return in this pass.
Recent-session preference protected the repeated scan prefix but
replayed over twice as many tool tokens as saved time. Rebuild cost
used the least peak RAM and lost every scan return. Keep both as
benchmark options. These diagnostics alone cannot establish a throughput
win. Measure [disk restores](disk-cache.md#parallel-eviction-and-restart)
separately because enabling disk changes the available restore paths.

The row 10 solo controls used the same `zero bench` settings as above
in baseline, candidate, candidate, baseline order. Six-sample medians
were 600.25 versus 594.09 tokens/s for PP512 and 21.44 versus 21.33
for TG128. The ranges overlapped and a separate single-threaded CPU
build ran throughout this comparison. Treat these as approximate
regression checks. The solo path exercises neither eviction nor idle
slot reclamation.

### Visual cache ownership

Save `qwen4_agent_replay` and `qwen4_agent_diagnostics` from the row 10
build in a separate directory before rebuilding. Set `MODEL`, `PLE` and
`MMPROJ` as in the [image guide](mmproj.md). Use the same kernels and
mtmd libraries for both builds. A baseline run on the Arc 140T aborted
in the SYCL pool destructor while unmapping memory. The comparison used
the following setting for both processes. Server defaults are unchanged.

```bash
export GGML_SYCL_ENABLE_VMM=0
cmake --build build --parallel 4 --target qwen4_agent_replay qwen4_agent_diagnostics
scripts/bench_vision_cache.sh "$BASE_DIR" --verify
scripts/bench_vision_cache.sh "$BASE_DIR" --timed
```

The [script](../scripts/bench_vision_cache.sh) extends the vision fixture
with a follow-up that renders a short assistant answer and asks another
question about the same image. Both builds used two 512-token slots,
FP32 KV, the F16 projector and resident experts. All eight turns matched
the original output IDs, finish reasons, cache boundaries and full logit
bits. The same-slot follow-up restored 45 tokens and evaluated 18. The
exact repeat hit the projector cache and evaluated all 45 prompt tokens
on the other slot. All seven text-only placeholder controls reused zero
visual tokens. Each build also passed its own cold replay.

The [queue test](../src/serve/vision_queue_test.cpp) forces another
image to evict the queued projection before the slot becomes available.
It checks the original row address through upload, cancellation before
admission, release of the host rows before selection and release of the
compressed key on erase. The [layout tests](../src/model/vision_cache_identity_test.cpp)
independently check the full position map, including the continuation.

The timed run alternates builds in forward and reverse order. Initial
use includes mtmd startup work on the first image. Fresh measures the
first blue image after warming up on red. Times run from request arrival
to the first visible streamed token. The final image turn overlaps an
independent text request. Effective text prefill includes queueing and
first selection. Generation counts the subsequent tokens until completion.

| Build and run | Initial, ms | Fresh, ms | Projector hit, ms | Follow-up, ms | Concurrent text prefill, tokens/s | Concurrent generation, tokens/s |
|---|---:|---:|---:|---:|---:|---:|
| Row 10, first | 8,247 | 318 | 344 | 271 | 374 | 12.98 |
| Leased, first | 7,198 | 266 | 317 | 250 | 410 | 12.82 |
| Leased, second | 7,185 | 234 | 315 | 274 | 231 | 14.13 |
| Row 10, second | 7,005 | 261 | 379 | 302 | 286 | 12.44 |

Fresh, projector-hit and follow-up latencies improved in both orders
on these small PNGs. The sample is too small to predict a general
speedup. Both first runs delivered the text token before the image
token and both second runs delivered the image token first. The text
request evaluated 355 tokens and generated 32 in every run. Effective
text prefill moved in opposite directions between pairs. Total time for
the concurrent pair was 3.34 and 3.73 seconds before, 3.28 and 3.73
seconds after. No consistent concurrent slowdown was observed.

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
