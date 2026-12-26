# Multi-agent KV cache and conversation reuse

Let ten conversations take turns on two or four Qwen4 execution slots. An
agent can return from a tool call on any free slot, reuse a compatible prefix
and continue independently. When agents branch from the same prompt, aim to
compute that prefix once and keep one physical copy of its immutable KV rows.
Keep single-agent latency and throughput at least as good as today.

**Prioritize a stable shared prefix with a private writable tail for each
branch.** Establish the cost of a device copy first. Then let all readers
use the same immutable KV rows at their existing GPU address. Both paths
must work on the installed Intel driver. A newer driver is optional for
experiments with multiple virtual addresses for the same physical memory.

This is an implementation plan. **Build one row, verify it, benchmark it and
tune it before starting the next.** Follow the [Qwen-VL development
cycle](../src/qwen-vl/PLAN.md#performance-determines-when-to-move-on).
The first deliverable is a reproducible agent workload. Use **NVFP4 for
both keys and values** as the primary text configuration, including forks,
memory budgets and long-context trials. Compare identical cache formats
on both sides. Retain FP32 compatibility tests and the current FP32 vision
path. Keep different layouts in separate cache namespaces. This plan
leaves the CLI defaults unchanged.

Finish the cache project against the current text and mtmd paths first.
Row 11 defines the interfaces for [native Qwen-VL](../src/qwen-vl/PLAN.md)
and [Qwen-ASR](../src/qwen-asr/PLAN.md). Implement those projects afterward,
in that order. The linked upstream revisions below document the designs
being adapted. Keep Zero's build independent of those source trees.

An **agent** here is a logical conversation in a client. A **slot** is a
runner that can execute one request at a time. A **checkpoint** is a
validated model state after consuming a specific prefix. Clients still
own the transcript and tools. Evicting a checkpoint can increase work on
the next turn but must never lose a message or change the answer.

## Where the current server spends work

| Boundary | Current behavior | Question to measure |
|---|---|---|
| [Admission](../src/serve/sequences.cpp) and [session](../src/serve/generate.cpp) | Requests queue in FIFO order. Among idle slots, a matching explicit restore takes priority, then the longest matching token prefix and least recent use. | How often does the winning prefix fail to yield usable state? |
| [Qwen4 runner](../src/serve/runner_model.hpp) | A live text sequence can continue at its current position or reset. Its recurrent state cannot rewind to an arbitrary earlier token. A saved state can restore an exact earlier boundary. | How many tokens are replayed after an edit, branch or tool call? |
| [Checkpoint ownership](../src/runner/checkpoints.hpp) and [restore](../src/runner/checkpoint_cache.cpp) | Each slot owns a store. A weak index finds completed host snapshots, even from a busy sibling. The recipient can retain the same backing bytes. | How many unique bytes survive eviction, and how much is copied back to device? |
| [RAM limits](../src/serve/backend_qwen4.cpp) | All slots share a 2,048 MiB checkpoint budget by default. Shared backing counts once. Each slot retains its own entry limit. | How much storage does each eviction actually release? |
| [Device state](../src/runner/sequence_weights.cpp) | Model weights are shared. Each multi-slot sequence grows private mappings at stable addresses. [Restore](../src/runner/state.cpp) skips segments already present in that sequence and copies missing rows and whole buffers. | Can complete KV pages remain shared while each slot writes its own tail? |
| [Vision](../src/runner/vision.cpp) | The projector caches image rows. A slot can restore a local recurrent backup while its image KV survives. Automatic text checkpoints exclude vision. | Can another slot safely resume the same visual prefix? |

For four branches with an identical 40,000-token prefix and 5,000 new tokens
each, separate sequences hold 180,000 logical token rows. Ideal prefix
sharing needs 60,000 distinct rows. The difference is an upper bound on
KV savings. Report physical allocations including page rounding, mutable
tails, recurrent snapshots, auxiliary state and transient copies separately.

## Order of work

| Row | Implement just this capability | Compare before moving on |
|---|---|---|
| 0 | Reproducible multi-turn replay and memory counters | Unmodified engine versus instrumented engine with diagnostics disabled |
| 1 | Batch checkpoint transfers | Synchronous copies versus one submission and wait, then command reuse |
| 2 | Route by expected resume time | Token match, longest usable state and measured cost of switching |
| 3 | Pool the checkpoint RAM budget | Equal slices versus one byte budget with unique allocation accounting |
| 4 | Place recurrent checkpoints selectively | Current schedule, observed forks, turn boundaries, opportunistic tails and spacing |
| 5 | Find shared prefixes and deduplicate cold prefill | Linear lookup versus a compressed tree, then independent requests versus one producer |
| 6a | Establish the private-copy baseline | Host restore versus direct device copy at identical fork boundaries |
| 6b | Share a stable prefix with private tails | Compare shared reads with 6a on the installed driver |
| 6c (optional) | Map one allocation at multiple addresses | Compare long-lived aliases with 6a and 6b on the same capable driver |
| 7 | Isolate writes after forks | Eager private tails versus transactional copy-on-write |
| 8 | Reserve growth capacity before admission | Current free-memory checks versus explicit reservations for active work |
| 9 | Park and resume more conversations than slots | Ordinary replacement, eager capture and capture on displacement |
| 10 | Reclaim cold state and persist it | Global LRU, saved time per MiB, soft session preference, rebuild cost and optional disk spill |
| 11 | Define multimodal cache interfaces | Current mtmd path versus the same path through the new interfaces |
| 12 | Recover throughput during adaptive prefill | [Implemented and measured](agent-replay.md#yield-between-layers) for resident paged NVFP4 |

Within a row, benchmark each independently useful change before adding the
next. Apply the full acceptance loop separately to 6a and 6b. Continue
from 6b to 7 without waiting for 6c. Run 6c only after measuring and tuning
6b. Keep the last passing path if an experiment loses. Change the lookup
structure, eviction policy and page size in separate comparisons.

### Acceptance loop for every row

1. **Freeze the baseline.** Keep separate builds of the original engine
   and last accepted implementation. Record revisions, local patches, build
   flags, driver, kernel hashes, model and PLE hashes, context, KV layout,
   speculation, cache limits, fixtures and seeds. Use the same harness on
   both versions. Measure the target operation before changing it.
2. **Prove correctness.** Start with failing colocated tests. Compare each
   request with an independent cold run of the same model, configuration
   and token history. Save full logit bits, selected IDs, cache boundaries
   and finish reasons in diagnostic runs. Check greedy and fixed-seed
   sampling, including the next turn. Locate the first differing token,
   state buffer and row. Keep arithmetic and stored precision unchanged.
3. **Measure without profiling.** Run the stage comparison, the largest
   working agent scenario and the fixed pp and tg controls below. Alternate
   baseline and candidate on the same idle machine. Start with one discarded
   warmup and five measured waves per variant. Reset the workload to the same
   cache contents before each wave. Reverse the order for close results.
   Separate first use, warm reuse and sustained pressure.
4. **Tune one cost.** Trace separately to locate queueing, replay, copies,
   mapping, synchronization or retention. Change one variable, rerun tests
   and repeat the unprofiled measurements. Include deferred work through
   the next resume and eventual cleanup. Revert losing variants.
5. **Decide.** Require exact results and no repeatable regression in pp,
   tg, single-agent responsiveness or unrelated-agent tail latency. Seek
   lower end-to-end time to first token (TTFT), higher completed work per
   second or lower peak physical memory at equivalent speed. Confirm that
   gains exceed baseline variation and survive comparison with row 0.
   Prefer fewer bytes and simpler ownership when timings tie. If a repeatable
   regression remains, document the gap and get agreement on the trade-off
   before advancing. Keep the last passing build available for rollback.

For each row save the commands, raw samples, fixture hashes and diagnostic
traces under `build/multi-agent-cache/<row>/<variant>/`. Summarize the
decision in a checked-in results document with links to reproducible
fixtures. Use one line per workload and variant.

| Row and workload | Output parity | TTFT and queue wait | pp and tg | Work/s | Replayed tokens | Copied bytes | Peak unique bytes | Decision |
|---|---|---|---|---|---|---|---|---|
| Baseline and candidate | First mismatch or exact | Median, spread and tail | Tokens/s and deltas | Completed turns/s | Per turn | Per restore | Host, device and combined | Keep, tune or revert |

## 0. Establish the workload and controls

See the [replay guide](agent-replay.md) for the opt-in targets, trace format,
correctness checks and paired timing commands. The [row 0 results](agent-replay-results.md)
record the GPU sweep, paired controls, cold comparisons and resident
memory limits on the Arc 140T.

Start with [the existing RAM benchmark](ram-ttft.md#method) and
[`cache_ttft.cpp`](../src/bench/cache_ttft.cpp). Its 321-token prompts
and forced slot rotation make cross-slot restoration easy to check. It
bypasses automatic slot selection and does not measure agents branching
from a shared first token. Retain it as a control.

Add a C++ replay harness under `src/bench/` with a colocated fixture test
and an opt-in CMake target. Use the production backend, scheduler,
`SequenceSlots::acquire`, session and cache. Replay through the server API
as well to include tokenization, tool formatting, image preparation and
admission. Reuse production code for all device submissions and readbacks.
Keep timing loops, warmups and profiling out of CTest.

Define a versioned trace with a UUIDv4 per logical conversation, parent turn, ordered
messages or token IDs, arrival offset, dependency on a completed turn,
tool delay, fixed tool result, seed, output limit and optional cancellation.
Keep agent labels in the harness. Run identical trace files against both
builds. Use fixed arrivals for queue comparisons and a separate run where
each agent submits its next turn after the previous reply and tool delay.
A tool delay consumes no execution slot. Generate synthetic repository text
and tool outputs locally. Include a sanitized [OpenCode](agentic.md) replay
with real templating and an edited or compacted history.

Use a small deterministic fork as the first oracle. Force a checkpoint
after a 320-token prefix P. Submit P+A and P+B on separate slots, with
distinct 16-token suffixes. Each should reuse 320 and consume 16 prompt
tokens. Repeat with the first mismatch at token 319 and no earlier
checkpoint or usable live state. Expect zero reuse. Submit P alone with
only that snapshot available and verify the final token is evaluated.
Then remove forced routing and forced capture for the performance run.
Record what production admission and checkpoint placement actually reuse.

### Workloads

| Fixture | Construction | What it exposes |
|---|---|---|
| Solo | One agent on one slot, then one agent on a multi-slot server. Repeat, append and edit a prompt. | Routing, bookkeeping and idle-slot overhead |
| Rotation | Two and four slots. Repeat the existing cold, same-slot and forced cross-slot waves, then let routing choose. | Actual reuse versus the best available slot |
| Fork | Warm one common prefix, branch to two and four different tails. Repeat with all children arriving cold together. | Repeated prefill, duplicate physical KV and simultaneous misses |
| Tool loop | Ten conversations on two slots, then four. Each makes at least three tool round trips. Stagger returns and include a burst. | Displacement, resume time, fairness and state isolation |
| Skew | One long conversation, several short ones, then reverse their activity. Include a snapshot larger than an equal slice but smaller than the total budget. | Stranded capacity, starvation and eviction churn |
| Unrelated | Different first tokens with identical suffixes, plus equal-length histories that diverge early. | False hits and overhead when sharing cannot help |
| Pressure | Grow, fork, cancel, evict and repeat past the cache limit. Restart with disk caching off and then on. | Leaks, spill traffic, bounded memory and cold recovery |
| Admission | While two agents decode, submit a large prompt to a free third slot near the RAM limit. Repeat with a cancelled arrival and a request too large to fit alone. | Active decode stalls, avoidable failures, leaked reservations and queue progress |
| Vision | Same image on different slots, reordered or replaced images, duplicate images and a text-only request with matching placeholder IDs. | Image identity and separation of projection and decoder reuse |

Start small. Exercise lengths immediately below, at and above 256 tokens,
the 8-token message alignment, prefill chunk size, 8,192-token checkpoint
interval and actual page boundaries. Include 4K and 16K common prefixes
and the 40K example where resident memory permits. Size context for the
prefix, suffix and generation. Include eight active slots when they fit.
Report each unsupported case and memory shortfall rather than silently
changing its shape, context, expert placement or KV layout.

### Reproducible controls

Load all experts into unified RAM before timing. Use
`--expert-cache-max-slots 0` for both builds. With `MODEL` and `PLE` set as
in the [run guide](../README.md#run-qwen4), run from the repository root.
Use the matching executable and kernels for each variant. For a build
linked to SYCL mtmd, initialize oneAPI in the shell as described in the
[build instructions](../README.md#build). Run the controls below once per
variant and save each run in a separate directory.

```bash
cmake --build build --parallel 4 --target zero qwen4_cache_ttft
export ZERO_KERNELS="$PWD/build/ze"
out=$(mktemp -d build/agent-controls.XXXXXXXX)
./build/zero bench -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
  -ctk nvfp4 -ctv nvfp4 \
  -p 512 -n 128 -r 5 --seed 42 -o json > "$out/fixed.json"
./build/zero bench --generate -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 0 \
  -ctk nvfp4 -ctv nvfp4 \
  --prompt-file prompts/bench-code.txt --request-file prompts/bench-tool.txt \
  --modes plain --parallel 1,2,4 -n 128 --warmups 1 -r 5 --seed 42 \
  -o json > "$out/generation.json"
for slots in 2 4; do
  ./build/qwen4_cache_ttft "$MODEL" "$PLE" "$slots" --resident > "$out/ttft-$slots.csv"
done
```

Check the [fixed-input JSON](inference-benchmark.md) for
`runtime.max_expert_cache_slots_per_layer == 0`,
`runtime.expert_cache_file == null` and `runtime.profiling == false`.
Have the replay harness verify equivalent settings before starting and
reject any expert reads during timing. The existing TTFT control already
selects NVFP4 for both K and V. Repeat [real generation](generation-benchmark.md) with each
supported production mode under test. Never use a streamed run to pass
a performance gate. A disk **prompt** cache is a separate variable in row 10.

### Account for every request and allocation

- Record arrival, ready-to-run time, slot acquisition, restore completion,
  first emitted token and completion. Report preparation, queue, lookup,
  capture, restore, prefill and inter-token latency separately. Include
  queueing in client TTFT. Report sample counts, median and spread. Collect
  enough requests for meaningful p95 and p99 values before publishing them.
- Record matched, actually reused, newly evaluated and replayed tokens,
  restore source, missed boundary, discarded work, per-agent completions,
  aggregate generated tokens/s and time to finish the entire trace. Show
  the slowest agent alongside the aggregate. Exclude simulated tool time
  from engine service time and report it in workflow elapsed time.
- Track virtual reservation separately from physical commitment. Give each
  backing allocation one identity. Count it once across aliases, slices,
  stores and live sequences. Report logical referenced bytes as a separate
  number. Measure host and device peaks at the same instant against one
  unified RAM budget. Include private tails, padding, recurrent state,
  scratch, graph retention, metadata, temporary overlap, disk staging and
  evicted allocations held by readers. Verify a stable footprint after churn.
- Count host-to-device, device-to-host and device-to-device bytes, map and
  unmap calls, fills, waits and page copies. Compare bytes saved with work
  added in the consumer. Collect detailed counters in separate runs. Use
  existing [checkpoint metrics](../src/runner/checkpoint_metrics.hpp) where
  possible. Keep identities, token data and unbounded per-agent labels out
  of public metrics.

Keep the existing restore counters comparable. Add separate gauges for
unique retained bytes, pinned bytes, physical KV pages and shared mappings.
Record miss reasons such as no matching tokens, missing recurrent boundary,
size limit and eviction. Check the totals against the allocator after each
test wave. A higher cache hit rate alone cannot pass a row.

## 1. Batch checkpoint transfers

See the [transfer benchmark and results](checkpoint-transfers.md) for
the phase timings and correctness checks.

Zero's [immediate command list](../src/ze/context.cpp) is synchronous.
[Capture, materialization and restore](../src/runner/state.cpp) issue a
copy per region. Adapt the [Basalt transfer loop in the granit checkout](https://github.com/jesdga95/basalt/blob/007731b70f02ef0e036abf8fd9b6dc5301442f4c/src/core/checkpoint_transfer.cpp#L65-L101)
to Level Zero. First measure the number of copies and waits for whole
recurrent state, missing KV segments and a complete cross-slot restore.

1. Test a checked list of source, destination and byte ranges. Keep each
   allocation alive through completion. Skip already resident segments.
   Preserve ordering when successive segments overlap at the MTP boundary.
   Issue the copies directly into their final slices of the existing
   host blocks or device buffers. Avoid an intermediate packing buffer.
2. Compare the synchronous baseline with one recorded list, submission
   and completion wait per transfer phase. Start with capture, then
   benchmark restore separately. Keep the synchronous API available for
   other callers. Do not publish host state or start decoding until the
   corresponding transfer completes. Drain submitted work on failure.
3. If recording is material, compare rebuilding with replay for stable
   addresses and ranges. Invalidate before reallocating or changing a
   binding. Test device-to-device copy from a completed, protected source
   where available. Reuse that transfer path for the fork baseline in 6a.

Verify zero-length and invalid ranges, overlap ordering, partial submission
failure, cancellation and reuse of the host allocation. Compare exact state
bytes and continuation logits. Time capture and restore from entry through
completion, including list construction. Report waits, bytes and first-token
latency for same-slot and rotated requests, plus the delay to another
active decoder. Keep the simpler route for small transfers if it wins.

## 2. Route by expected resume time

Row 2 is complete as an opt-in implementation. The [final comparisons](resume-routing.md#final-comparisons)
cover the Arc timing profile, shared checkpoint revalidation and the
unrelated-request investigation. The original p95 TTFT gap fell from
104 to 16 ms and changed direction across run orders. Fixed arrivals
improved in both orders. Keep token matching as the default and control.
The ten-agent workflow still showed variable duplicate cold prefill.

Start with [slot selection](../src/serve/sequences.cpp),
[`Session::prefix_match`](../src/serve/generate.hpp) and
[the actual restore decision](../src/serve/generate.cpp). Add a read-only
description of usable boundaries. Distinguish a live extension, exact
checkpoint, explicit file restore and a token match that requires replay.
The final prompt token still needs evaluation. Preserve explicit restore
priority, erase semantics, FIFO admission and the existing vision guards.

Test two idle slots where one matches 4,000 tokens but has already advanced
past the fork, while the other can extend its entire 3,000-token state.
With no later usable checkpoint, choose the second. Repeat with a longer
completed shared snapshot, a busy owner and an eviction between scoring
and execution. Revalidate under the scheduler before use. A stale hint
falls back to normal lookup. Never read a busy slot's mutable state.

Adapt [InferZero's conversation switch](https://github.com/rizagp/inferzero/blob/e029e511578d166ad6f628135b80326d2e3c18d5/tools/server_cache.h#L473-L486).
It requires about 512 extra reusable tokens to justify loading a saved
conversation. Calibrate Zero's threshold with row 1 measurements for each
restore source and context depth. Estimate the time to park the outgoing
state, attach or copy the candidate, and prefill the remaining suffix.
Prefer the live continuation when the estimated saving is within noise.
Keep the current policy as the control until enough samples exist.

Test a longer checkpoint that saves fewer milliseconds of prefill than
its restore costs, then reverse the costs. Apply the decision to both
slot selection and the runner's automatic restore so a later lookup cannot
silently override the cheaper choice. Preserve explicit restore priority.
Compare current routing, longest usable prefix and predicted time. Measure
prediction error against actual elapsed time and cached tokens,
queue time and TTFT. Avoid disk I/O, GPU calls and LRU mutation while
holding the admission mutex. Keep lookups cheap on unrelated prompts.

## 3. Pool the checkpoint RAM budget

Row 3 is complete. Use the [accepted pooled build](checkpoint-pool.md#decision)
as the row 4 baseline. Keep the four-turn solo control in future comparisons
to track fresh-process latency. Qwen4 now
shares one `--cache-ram` limit and one eviction order across sibling sequences.
Row 3 used global LRU. [Row 10](#10-reclaim-memory-and-preserve-persistence)
changes victim selection for parallel NVFP4 text serving.
[Backend setup](../src/serve/backend_qwen4.cpp) passes the full limit.
The [pool](../src/runner/checkpoint_pool.cpp) preserves each slot's
`--ctx-checkpoints` count, named files and restore source. A busy slot
can use spare capacity from idle siblings. Solo capture stays lazy.

The [budget](../src/runner/checkpoint_budget.cpp) charges shared backing
once, including aliased slices, and accounts for reservations before
publication. Pooled runners release their individual spare blocks.
[Budget tests](../src/runner/checkpoint_budget_test.cpp) and
[store tests](../src/runner/checkpoints_test.cpp) cover pending copies,
pinning, replacement, cross-slot eviction, named exports, visual
reservations and allocation failure. Retained device pages still need
separate accounting in row 6b.

The skewed 144 MiB case avoided 319 prompt evaluations on return in
all ten measured pairs. One 96 MiB pool can retain only one of those
two histories. The [memory comparison](checkpoint-pool.md#correctness-and-memory)
records the cost of captures when neither history survives to reuse.

## 4. Place recurrent checkpoints where agents return

Row 4 is complete as an opt-in replay implementation. The
[placement comparisons](checkpoint-placement.md) found that observed
forks cut the three-sibling workflow by 19.4% against row 3. Short-turn
ends and natural tails saved 21.3% on repeats and 40.1% on edits, but
both cost more on exact appends. Wider spacing lost useful tool history.
The [unrelated request check](checkpoint-placement.md#unrelated-request-latency)
found a variable +1.9% full-request p95 difference across 15 pairs.
Keep the periodic server schedule and the opening-burst control for row 5.
The [replay flags](agent-replay.md#paired-timing) select one policy at a
time. The [session tests](../src/serve/serve_test.cpp) and
[retention tests](../src/runner/checkpoints_test.cpp) cover placement,
budget pressure and active readers.

Keep linear lookup and the current [capture schedule](../src/serve/generate.cpp)
as the control. At each boundary, record both the matching KV extent and
the deepest position with complete recurrent and auxiliary state. Follow
[vLLM's hybrid lookup](https://github.com/vllm-project/vllm/blob/de5288c690f70872de0bf3be58e6498661351c51/vllm/v1/core/kv_cache_coordinator.py#L764-L827)
and use the deepest position valid for **all** required state. For example,
if 12,000 KV rows match but the last compatible DeltaNet snapshot is at
8,192, replay from 8,192. Charge the 3,808 intervening tokens to replay.

Benchmark these changes separately with the same global byte budget.

1. **Observed forks and turn ends.** Adapt [SGLang's hybrid checkpoints](https://github.com/sgl-project/sglang/blob/0b94cf75c00d132d76dcf49b8f18009cf97d1d25/docs/docs/advanced_features/hybrid_cache_checkpoints.mdx)
   and [vLLM's shared-prefix option](https://github.com/vllm-project/vllm/blob/de5288c690f70872de0bf3be58e6498661351c51/vllm/config/cache.py#L345-L349).
   Compare periodic capture with retaining the latest safe turn or tool
   boundary and observed branch points. When a late sibling reveals a
   missing fork, capture it during replay from the nearest valid ancestor.
   Never reconstruct earlier recurrent state from later KV alone. Measure
   the first late fork and subsequent siblings separately.
2. **Near-tail checkpoint.** Try [Strata's tail policy](https://github.com/Niko1221/Strata/blob/51c71e19b53e8628e2c54809a497d2d75525a7c5/docs/PROMPT_CACHE_TAIL.md).
   Keep at most one extra completed prefill boundary within a chunk of
   the prompt end. Use actual chunk lengths. Avoid a new split, deduplicate
   existing positions and discard this optional state first under pressure.
   Compare edited last messages with exact append-only tool loops.
3. **Spacing.** Adapt [llama.cpp's checkpoint pruning](https://github.com/ggml-org/llama.cpp/blob/191ce2bbe06fb680b0a962145f38b15ccb3e9212/tools/server/server-context.cpp#L2727-L2768).
   Thin clusters of old intermediate states by retaining the newest useful
   boundary in each interval. Protect live readers. Prefer the earliest
   reusable ancestor, recent tails and proven forks within the budget.
   Compare interval widths and a soft per-path cap. Never remove the only
   valid resume point for an in-flight restore.

Check short turns, long shared prompts, late edits and compacted histories.
Report cold prefill splits, recurrent bytes captured, retained states per
path, bytes written to host, replay distance and time saved on return.
Keep an extra checkpoint only when later reuse justifies its cost.

## 5. Find shared prefixes and deduplicate cold prefill

Row 5 enables shared cold prefill by default for eligible server requests.
In [five measured pairs](prefix-prefill.md#paired-timing) four simultaneous
30,000-token prefixes required 30,064 total evaluations instead of
120,064. Shared prefill reduced median workflow time from 225.79 to
61.32 seconds. The server keeps linear lookup. Replay selects prefill
sharing and tree lookup independently. The [compressed index](../src/runner/prefix_index.cpp)
borrows token spans from weakly referenced checkpoints in one verified
layout. The [admission queue](../src/serve/prefill_queue.cpp) can arrange
for one producer to publish a checkpoint before generating its answer.
The [concurrency tests](../src/serve/prefill_flight_test.cpp) exercise
early wakeup, FIFO admission, incomplete publication and cancellation.
Followers restore their own device rows. Direct device copies and physical
sharing remain separate experiments in rows 6a and 6b.

First compare [the linear registry](../src/runner/checkpoint_registry.cpp)
with a compressed token-prefix tree over the same snapshots. Partition by
[model and state identity](cache-identity.md). Store spans of immutable
token storage where practical. Verify exact ordered tokens on every hit,
including after a hash match. A node is resumable only when it references
a complete compatible state at that boundary. Prune expired branches.
Test collisions, a mismatch at either end of a span, compacted histories,
prefixes shorter than a checkpoint and a query identical to a snapshot.
Keep linear lookup if the tree costs more at measured cache sizes.

Then adapt [SGLang's waiting-request comparison](https://github.com/sgl-project/sglang/blob/0b94cf75c00d132d76dcf49b8f18009cf97d1d25/python/sglang/srt/managers/schedule_policies/planner.py#L418-L455).
The [current queue](../src/serve/sequences.hpp) tracks request IDs and
arrival times. Add a bounded reference to immutable prompt data for the
duration of admission. Remove it on cancellation or admission. Compare
already waiting requests without adding an artificial delay to a lone
request. Select the earliest eligible producer. Confirm the full common
prefix and compatible model state before coordinating any work.

Compare independent prefill with one producer publishing a checkpoint
at the shared boundary as soon as its GPU work completes. Let followers
reuse it before the producer finishes generation. Preserve FIFO admission.
Bound any wait by the expected prefill saving and measure head-of-line
delay. Followers must never hold a GPU turn, cache lock or execution slot
while waiting for the producer. On cancellation, timeout, a skipped
checkpoint or failure, wake all followers and retry normal lookup.

Test four simultaneous 30,000-token prefixes with different tails. The
ideal common work is 30,000 evaluated tokens instead of 120,000. Account
for any replay required by the actual boundary. Include short accidental
matches, producer cancellation and an unrelated request behind the group.
Measure evaluated tokens, first and last child TTFT and unrelated queue time.

## 6a. Establish the private-copy baseline

Row 6a is implemented and benchmarked. Use the [optimized host restore](private-kv-copy.md)
as the server default and the row 6b control. Eliminating 61 redundant
fills per restore reduced median restore time by 15–30% at 4,096 and
16,384 tokens. The pinned device path remains available in replay with
`--device-kv-copy`. Both paths passed logit, parent continuation and
host fallback checks. The [GPU test](../src/runner/kv_copy_source_test.cpp)
checks the split row and destination guards. Track the higher pooled
[unrelated-request p95](private-kv-copy.md#unrelated-request-latency)
in later comparisons. The increase did not repeat in reverse order.

Start with two plain-text slots and a completed parent. Use the existing
[sequence allocations](../src/runner/sequence_weights.cpp) and the batched
transfers from row 1. Compare restoring host segments with copying the
same verified rows directly into a child's private device buffers. Pin
the source until GPU completion. Keep the host restore for a checkpoint
that no longer has a device owner. Both paths must leave the parent usable.

Measure capture, transfer, first append and cleanup for two and four
branches. Record the bytes copied per child, peak unique backing and
the cost of retaining a full private prefix for each branch. Tune the
device copy before using it as the control and fallback for 6b.

For [Qwen4-35B-A3B](qwen4-plan.md), [each NVFP4 head](../src/layers/attn.hpp)
uses 144 bytes. With two KV heads, [each separate K or V buffer](../src/runner/record.cpp)
uses 288 bytes per token. A 2 MiB page holds 7,281 rows and the first 224
bytes of the next row. A 4,096-token prefix occupies 1.125 MiB per buffer
and contains no complete page. At 16,384 tokens it occupies 4.5 MiB, with
two complete pages and a 0.5 MiB tail. Test both lengths and the split row.
Derive strides from [state_rows.hpp](../src/runner/state_rows.hpp) and
the actual model. Copy only valid bytes. Never round a verified prefix
up to a page boundary.

## 6b. Share a stable prefix with private tails

Row 6b is complete on the installed driver. In the [final four-agent
comparison](split-kv.md#four-agents-sharing-30000-tokens), a 30,000-token
prefix reduced committed state from 1,520 to 880 MiB. Median workflow
time fell from 57.826 to 57.459 seconds. All five measured pairs matched
output IDs, finish reasons and cache boundaries.

Compatible RAM-only NVFP4 text forks share an immutable
device allocation when a private mapping can be released. At two KV heads
and 2 MiB per mapping the threshold is 7,282 tokens. Shorter forks still
prefill once and use the row 6a private restore. The append, dense and
sparse kernels use hand-scheduled Xe assembly. Reproduce the comparisons
with [bench_split_kv.sh](../scripts/bench_split_kv.sh). Proceed to row 7
on this path. Row 6c remains optional.

Use the installed driver and ordinary device allocations. Keep one
immutable range per eligible buffer at one stable address in the same
device, context and sequence group. Transfer ownership of the completed
range to the checkpoint so the producing slot can reset or serve another
agent. Pin the allocation through the last GPU read, even after eviction,
cancellation or a joint pass. Account for all retained capacity, including
unused space pinned by a short prefix. Avoid retaining the whole runner.

1. For a verified prefix of P tokens, give every branch, including the
   continuing parent, a private tail starting at position P. Read token
   `i` from shared row `i` when `i < P` and private row `i - P` otherwise. Keep
   logical positions unchanged. Branches may share a prefix smaller than
   one physical page. A normal fork should copy zero shared KV bytes.
2. Pass the two base addresses, boundary and valid lengths to the attention
   kernels. Read both spans directly in the original reduction order.
   Avoid concatenation, repacking and per-turn remapping. Preserve the
   contiguous fast path for unshared requests. Rebind or rebuild recorded
   commands when their captured buffers or boundary change.
3. Test an empty prefix, an empty tail, and forks immediately before, at
   and after a vector or tile boundary. Check partial tiles and masked
   reads across the split with poisoned padding. For a nested fork that
   needs more than two spans, use 6a first. Benchmark a GPU block table
   separately only if repeated materialization is costly.

Begin with plain text and two slots. Classify state **per buffer** before
sharing. Use [capture and apply](../src/runner/state.cpp) as the reference.

| State | Initial policy |
|---|---|
| Append-only attention keys and values | Share verified whole rows at a stable address. Direct all new writes to the branch's private tail. |
| DeltaNet recurrent and convolution state, other whole buffers | Keep an exact snapshot at the prefix boundary. Restore into private writable state for each child. |
| Pooled index keys, draft KV, taps and MTP residual | Follow the existing per-buffer capture rules and keep mutable ranges private. A pooled row may span the branch and MTP can rewrite the preceding position. |
| Tokens, positions, PLE history, draft cursor and request state | Restore the exact history and cursor or rebuild from verified inputs. Keep each request's sampling, grammar, penalties and stop handling isolated. |

Calculate the shareable end independently for each layer and buffer.
Check padded and vectorized writes against that end. Use the
[row 7 write checks](kv-growth.md) and fall back to private storage for
unsupported rewrites. Reset drops the branch's reference while
other readers retain theirs. Keep unsupported layouts and modes on 6a.

Publish a snapshot only once its tokens, whole state, prefix references and
tail bytes agree on the same committed position. Keep strong references
while attaching. Prepare and validate the destination before exposing it
to the scheduler. On failure release staged references, preserve the parent
and reset or recover the destination before retrying. Never publish an
incomplete snapshot to the sibling registry or disk writer.

Compare 6b with the tuned 6a device copy at identical prefix boundaries.
Measure the extra addressing cost in prefill and sustained decode. Verify
that a fork adds only private tails, mutable state and metadata to the
shared allocation. Count any one-time copy needed to publish a prefix.
Measure capture through the last child becoming runnable. Include the
parent's setup cost and the next append. Avoid maintaining a second host
copy of the shared prefix. Materialize only when a consumer needs host
bytes, such as a named save or disk spill, while the source remains pinned.
Expose which snapshots are device-backed, host-backed or both. Charge
cache-only retained pages against the retention limit when live owners
depart. Reserve headroom for a private fallback before committing a fork.

## 6c. Optional experiment with multiple virtual mappings

Skip this row on the installed driver. No driver build, installation or
probe is required for 6a, 6b, later rows or release. If a capable runtime
is available, run it in isolation. Repeat 6a and 6b under that same runtime
before attributing any difference to aliasing.

1. Run the [Arc 140T probe](kv-alias.md) outside the server before enabling
   a driver-specific path. The installed driver rejects a second device
   mapping. Intel's development build passed direct sharing, but mapping
   and retiring individual 2 MiB pages took longer than device copies.
   Keep the device-copy fallback. Exclude the DMA-BUF workaround.
2. On the tested development driver a **single** 32 or 64 MiB mapping
   beat a same-size device copy. Benchmark allocating a contiguous region
   for a common token interval across several layers from the outset.
   Keep independent K and V offsets, honor alignment and give each child
   a private tail. Include padding, unused capacity, extra addressing,
   setup and retirement. Never count the combined size of separate
   allocations as one mapping. Reject any layout whose packing copies or
   retained slack erase the benefit.

Compare long-lived aliases across turns with mapping and retiring on each
fork. Use [ZePagedMemory](../src/ze/paged.hpp) to separate physical backing
ownership from each slot's virtual range. Share only complete immutable
pages. Copy valid bytes of a partial page into private storage, including
split rows. Leave weight mappings and existing DMA aliases untouched.
If the capability check fails, continue with 6b or the 6a fallback.

Serialize mapping changes after the last GPU use. Hold backing references
through completion, including cancelled requests and joint passes. On an
unverified driver retire every recorded list that may retain any mapping
in the affected reservation before replacing or releasing backing. Rebuild
the lists after binding. A stable pointer alone cannot establish replay
safety. Require a separate test that releases the old physical allocation
before allowing replay across its destruction. Keep device memory for live
state and GPU work per token. Follow the [engine rules](../AGENTS.md).

## 7. Make copy-on-write transactional

**Complete for the row 6b NVFP4 layout.** At 8,193 retained tokens,
median time through the first append fell from 100.88 to 57.25 ms.
The branch copied 45 MiB less and used 40 MiB fewer committed state
pages. Subsequent decode stayed within 0.5% across all four lengths.
See [checks, benchmarks and reproduction steps](kv-growth.md).

[Private page growth](../src/runner/kv_growth.cpp)
checks the whole write range across all participants before a joint
proposal. An append within mapped capacity needs no copies or mappings.
The [GPU test](../src/runner/kv_growth_test.cpp) injects mapping failures,
checks the prior rows and shared backing, and retries the same writes.

On a [rewind](../src/runner/kv_rewind.cpp) with an exact recurrent
checkpoint, the branch can keep a shorter view of its existing immutable
prefix. [Restore](../src/runner/state.cpp) reserves the new layout, copies
only divergent attention rows plus the required auxiliary and recurrent
state, then switches the binding after the GPU drains. Siblings keep their
original boundary. Direct writes into a shared range remain invalid.
Short prefixes and speculative layouts keep their private fallback.

The [write planner](../src/runner/kv_write_plan.cpp) and
[its tests](../src/runner/kv_write_plan_test.cpp) calculate replacement
capacity and exact copy spans for an entire set of writes. The
[transaction coordinator](../src/runner/kv_write_transaction.cpp) and
[failure-injection tests](../src/runner/kv_write_transaction_test.cpp)
cover rollback, failed-drain quarantine and retry. The production path
grows fixed-address storage and uses the existing checkpoint copy batch
for rewrites. Discarded KV rows require no boundary-page copy.

Adapt [Strata's page planner](https://github.com/Niko1221/Strata/blob/51c71e19b53e8628e2c54809a497d2d75525a7c5/engine/include/strata/core/shared_kv_plan.hpp#L76-L180).
Separate ownership and allocation decisions from device execution.
Use a pure host-side planner for ownership and allocation bookkeeping.
Keep all model computation and state copies on the GPU. Have the planner
return the retained prefix length, required private capacity and exact
source and destination copy spans. Coalesce adjacent compatible spans.
Only the optional 6c path needs to plan changes to shared mappings.

Test the planner without a GPU. Reserve the entire write set across
buffers and participants before publishing any change to a branch.
Validate again if ownership changed while waiting. Commit only after
allocations, copies and binding updates succeed. Inject exhaustion one page short
and failures at the first, middle and last operation. Verify reference
counts, free-list size, unchanged parent bytes and a successful retry.

Centralize preparation of a writable byte range before dispatch. Audit
[prompt processing](../src/runner/prompt.cpp), [joint execution](../src/runner/joint.cpp),
[speculation](../src/speculation/speculate.cpp), [draft preparation](../src/speculation/draft.cpp),
restore, reset, fills and any direct KV writes. A capacity check such as
`commit_state(end)` alone cannot protect a rewrite inside existing capacity.

- For each operation calculate the full write range, including speculative
  lookahead, rollback, alignment and the previous row where applicable.
  Append directly to the private tail. If a rewrite reaches into the
  prefix, shorten that branch's shared range to the first affected row.
  Keep the original allocation unchanged for siblings. Copy only still-valid
  rows needed in the new private tail. Use 6a if the layout cannot express
  the split safely.
  Skip copies on a proven complete overwrite. Initialize any padding read
  by kernels and test with poisoned recycled pages.
- Start with plain append, then branch inside a page, then rewind and
  overwrite. Compare eager boundary copies with deferred copying on first
  write. Add joint decode, MTP, n-gram and DFlash2 paths separately where
  already supported. Keep an unverified path on private storage.
- Reserve all required space before launch. On allocation or binding failure,
  unwind or mark the affected destination unusable until reset. Verify
  that an untouched sibling still matches the cold reference. Retire
  pending writes before making committed rows visible to other requests.

Test a fork one token before, on and after a page boundary, including a
boundary that differs between buffers. Let A and B append different tokens,
fork C from A, evict the original, cancel B during a joint pass, then
resume C. Compare independent logits after each step. Exercise rejected
drafts, a short output limit, stop tokens, slot erase and repeated reuse of
the same virtual address. Verify private tails, unchanged shared bytes and
zero outstanding references after shutdown.

Track bytes copied per fork and per generated token, setup latency, first
append, sustained tg and peak memory while both backings coexist. The
ordinary single-owner append should require no copies or remapping inside
an already writable page. Recheck pp and tg at depth with no sharing.

If private tail growth is costly, benchmark allocation granularity and
then a bounded reserve separately. Compare elastic growth with a small
pool as in [Basalt's KV reservoir](https://github.com/jesdga95/basalt/blob/007731b70f02ef0e036abf8fd9b6dc5301442f4c/include/basalt/core/kv_reservoir.hpp).
Measure allocation and fill time, unused tails and retained bytes after
reset. Charge unused backing to the budget and release it under pressure.

## 8. Reserve growth capacity before admission

**Complete with a 32-position window.** Parallel Qwen4
[admission](../src/serve/admission.cpp) protects the prompt, the next
decode window and speculative lookahead. On the three-slot replay,
enforcement added 0.146 ms to mean admission time. Turns per second
stayed within 0.3% of allocation-time checks alone.
NVFP4 and FP32 both use the same physical page planner. Only eligible
NVFP4 text forks can subtract immutable attention rows. Index state
still uses absolute positions. A single slot keeps its existing path.

The [reservation ledger](../src/serve/growth_reservations.cpp) samples
host and cgroup headroom, leaves the existing 1 GiB margin and subtracts
outstanding claims. A slot owns its claim until lease release. Before
changing a layout, the [GPU runner](../src/runner/kv_growth.cpp) checks
the actual split and adjusts the claim if an expected hit disappeared.
Before crossing the protected end it accounts for the next window.
The transaction debits each participating owner only after all mappings
succeed. A rollback leaves the claims intact. Release returns any unused
balance on success, cancellation or error.

Under pressure the queue looks for existing backing on another idle
slot, then drops one optional checkpoint at a time and retries. The
[queue head](../src/serve/prefill_queue.cpp) waits without a slot or
scheduler turn if an active claim blocks it. Capacity changes wake the
queue. A shortfall after reclamation that exceeds available headroom
even without competing promises returns HTTP 503 with the missing byte
count. External memory use can still change after admission. Each
mapping retains its driver and memory checks.

[Adaptive prefill](agent-replay.md#adaptive-prefill) addresses a
separate latency issue observed during these measurements. The original
512-token policy lowered token-gap p95 from 1,756 to 967 ms on the
tested arrival. Mean throughput fell 3.0% and the incoming request
waited 0.76 seconds longer for its first token. The admission-window
benchmark retains the original scheduler for reproducibility.
[Row 12](#12-recover-throughput-during-adaptive-prefill) revisits this
tradeoff for resident NVFP4.

The first measurements exposed wasted memory at the context limit.
The [sequence allocator](../src/ze/paged.cpp) now bounds the final
mapping by the addressable rows rounded to the smaller supported page.
At 7,680 positions, the 7,282nd row added 2.5 MiB across the 20 NVFP4
K/V buffers, down from 40 MiB. Full interior chunks still grow by 2 MiB.
See the [boundary measurements](agent-replay.md#final-mapping-size).

[Queue tests](../src/serve/growth_admission_test.cpp) exercise exact
capacity, competing requests, cancellation, release and optional
reclamation. [GPU tests](../src/runner/kv_growth_test.cpp) cover a
lost hit, failed renewal and partial mapping rollback. See the
[replay procedure](agent-replay.md#enforcing-admission) for the live
decoder workload and window comparison.

Adapt [vLLM's reserved blocks and admission watermark](https://github.com/vllm-project/vllm/blob/de5288c690f70872de0bf3be58e6498661351c51/vllm/v1/core/kv_cache_manager.py#L645-L737)
to Zero's unified RAM accounting. A free execution slot can still lack
memory for the next prompt. Start by logging what each admission would
reserve without changing scheduling. Compare predicted and actual peak
growth before enforcing the decision.

1. Use the row 7 planner to estimate incremental physical bytes for the
   incoming prompt, private tails, auxiliary state, restore overlap and
   first decode step. Count shared backing once. Revalidate the hit and
   its reservation together before allowing any mutation.
2. Protect the next bounded growth window of each active sequence,
   including speculative lookahead and possible private page copies.
   Compare a one-step reservation with a larger measured window. Include
   the existing memory reserve once. Deduct outstanding reservations
   from available capacity without charging bytes already committed.
3. Give each reservation an owner. Convert it to committed bytes during
   allocation and release the unused balance on completion, rejection,
   cancellation or error. Recalculate before each growth window. Never
   reserve every slot's entire configured context at startup.
4. If the arrival would consume protected space, reclaim optional storage
   and recheck. Keep a temporarily blocked request queued in FIFO order.
   Wake it when capacity changes. Hold no slot or scheduler turn while
   waiting. Return a checked shortfall for a request that cannot fit even
   alone. A finite reservation cannot guarantee an unbounded generation.

Run the admission fixture with two live decoders and one long incoming
prompt. Check just below, exactly at and just above the available budget.
Race two admissions against the same free pages and cancel the queue head.
Compare current checks and both reservation windows on inter-token latency
of existing streams, time to admit the new request, total turns/s, missed
growth estimates, failed allocations and unused reserved bytes. Recheck
that reservations drain to zero after reset and unload.

## 9. Park conversations between turns

**Implemented.** [Request parsing](../src/serve/request.cpp) and both
replay transports now use the [UUIDv4 helper](../src/serve/session_id.cpp).
[Admission](../src/serve/admission.cpp) uses the ID to break a tie when
the full live history is a proper prefix of the incoming prompt. The
hint belongs to a successfully delivered turn and expires when the slot
is erased or starts another generation. No ID lookup can bypass token
comparison. The [GPU routing check](../scripts/check_session_routing.sh)
compares both a returning conversation and a rewritten history with cold
execution.

The [parking implementation](../src/serve/parking.cpp) defers capture
until the next request would overwrite the completed state. It reuses
the prefix comparison made by [generation](../src/serve/generate.cpp)
before rewind or restore. Live continuations pay no copy cost. The
server skips an extra snapshot if a local or shared boundary is fewer
than 64 tokens behind. Otherwise a parked checkpoint uses spare RAM
under the existing per-slot count and global byte limits. It can be
evicted ahead of required checkpoints. Its lifetime and lookup depend
on the immutable checkpoint and exact tokens. There is no separate
UUID-to-state table to race on a late return.

The [Qwen4 backend](../src/serve/backend_qwen4.cpp) enables this policy
for named conversations with parallel text slots, RAM checkpoints and
no disk cache, prompt file, vision or speculation. The existing
checkpoint path serves other configurations. See the [policy comparison
and reproduction commands](agent-replay.md#conversation-parking) and
[concurrency and failure tests](../src/serve/parking_test.cpp).

An execution slot already returns to the server when a request finishes.
Preserve that behavior. Retain a resumable conversation independently of
the slot that happened to run it. Start with ordinary clients that resend
the full transcript. Use exact rendered input for identity.

Use an optional `session_id` in UUIDv4 form. Generate it once per logical
conversation, reuse it across turns on any slot and give each fork its own
UUID. Keep the parent checkpoint reference separate. Clients that omit it
retain ordinary prefix lookup. Validate supplied IDs before admission,
including the hexadecimal groups, version 4 and RFC variant bits. Normalize
accepted IDs to lowercase. Keep request IDs independent.

Scope session lookup to the caller's existing cache namespace. A UUID is a
lookup hint, never a credential or proof of a matching prefix. Different
IDs may share verified prefixes within that namespace. Test missing and
malformed IDs, wrong version or variant, independent forks, concurrent
returns, edited histories under the same ID and reuse across a trust
boundary. Keep raw IDs out of metric labels.

1. **Finish a turn.** Establish the last committed model position from
   actual consumed tokens. The final emitted token may still be pending,
   and speculative verification may have advanced beyond visible output.
   Keep the latest safe checkpoint. Never label speculative or unconsumed
   output as the saved transcript. Fall back to an earlier boundary when
   exact alignment is unavailable.
2. **Release the slot.** Compare taking a snapshot at turn completion with
   deferring it until displacement. Keep the fast live continuation when
   possible. Transfer ownership of reusable state without retaining an
   entire runner, scratch workspace, parser or GPU scheduling turn per
   parked conversation. Bound parked entries and their metadata.
3. **Resume.** Render and validate the incoming history, acquire any
   eligible slot, pin the best matching boundary, attach or restore state
   and evaluate the remainder. Reapply this request's seed, penalties,
   grammar, reasoning budget and stop policy through the normal path.
   Re-tokenized tool calls, edited messages and compaction may shorten the
   reusable prefix. A cache miss always permits ordinary prompt processing.
4. **Handle concurrent returns.** Two requests from the same parent get
   independent writable state. A late completion cannot replace a newer
   branch by conversation label alone. Cancelled or failed work may retain
   only previously validated immutable boundaries. Drain leases and wake
   waiters on disconnect, model unload and shutdown.

Run the ten-agent tool loop on two and four slots. Compare ordinary eviction,
eager capture and capture on displacement. Report time from tool result
arrival to first token, return hit rate, replayed tokens, eviction count,
slot occupancy, peak retained bytes and the slowest conversation. Confirm
that tool waits never hold an execution slot and unrelated clients progress.
Keep [slot save, restore and erase](slot-control.md) semantics intact.
Mid-generation preemption would require saving pending output, RNG, parser
and stream state. Keep it outside this turn-boundary design.

## 10. Reclaim memory and preserve persistence

The [pooled checkpoint implementation](../src/runner/checkpoint_eviction.cpp)
now runs all four rankings on the same [scan and tool workloads](agent-replay.md#checkpoint-eviction).
Saved time per reclaimable MiB stays the [server default](server.md#parallel-checkpoint-eviction)
for eligible parallel NVFP4 text sessions. It kept all three scan prefixes
and replayed the fewest tokens on the tool trace. LRU covers other
configurations. Recent-session preference and recurrent rebuild cost
remain benchmark options. Neither earned a change to the default.

When no single victim frees storage, [group reclamation](../src/runner/checkpoint_reclaim.cpp)
finds all eligible owners of a backing allocation, including distinct
slices and shared segments. It skips externally held storage and minimizes
the number of required checkpoints lost, then total removals. Under
admission pressure the scheduler [trims idle mappings](../src/runner/kv_growth.cpp)
only after trying every eligible destination. It preserves live rows,
the first mapping and immutable prefixes. Admission checks headroom
again before consuming optional checkpoints or rejecting a request.

[Disk caching](disk-cache.md#parallel-eviction-and-restart) stays opt-in.
The writer coalesces identical pending spills and drains on unload.
Payload reads, file publication, trimming and explicit prompt saves run
outside the index and admission locks. The file format is unchanged.
Run [the eviction comparison](../scripts/bench_checkpoint_eviction.sh)
and [the disk check](../scripts/bench_checkpoint_disk.sh) separately
with all experts resident. The following criteria describe how to retest.

Use global LRU as the control. Reclaim unused pooled mappings and idle
tails that can safely be rebuilt. Compare each policy below independently
against the same trace, memory limit and capture schedule.

- **Soft session preference.** Follow [SGLang's session-aware eviction](https://github.com/sgl-project/sglang/blob/0b94cf75c00d132d76dcf49b8f18009cf97d1d25/docs/docs/advanced_features/session_radix_cache.mdx).
  Prefer recently resumed branches over one-off requests. Track observed
  paths internally, expire stale preferences and allow reclamation under
  pressure. Only active readers, writers and in-flight transfers require
  hard lifetime protection. Keep client labels out of identity checks.
- **Recurrent rebuild cost.** Adapt [SGLang's state-only policy](https://github.com/sgl-project/sglang/blob/0b94cf75c00d132d76dcf49b8f18009cf97d1d25/docs/docs/advanced_features/radix_eviction_policy.mdx#state_cost-parameters).
  Keep KV in recency order while ranking recurrent snapshots by the
  measured time to reconstruct from their nearest retained ancestor.
  Update estimates when that ancestor disappears. Age unused states.
  Verify that surviving KV without matching recurrent state cannot produce
  a false hit.
- **Saved time per MiB.** Adapt [Basalt's conversation eviction score](https://github.com/jesdga95/basalt/blob/007731b70f02ef0e036abf8fd9b6dc5301442f4c/include/basalt/core/conversation_cache.hpp#L845-L882).
  Estimate future reuse from hits and idle time. Weight it by the replay
  time avoided after restore costs. Divide by the MiB actually reclaimable
  if this entry leaves. Skip zero-yield victims when immediate capacity is
  needed and evaluate shared groups together if no single entry frees space.

Test a scan of unique prompts against frequently resumed conversations,
then switch the hot branches. Measure time to recover, replay cost,
per-agent tail latency, victim-selection overhead and bytes actually freed
per eviction. Combine policies only after measuring each on its own.

Preserve [memory fitting](memory-fitting.md), reserve checks and explicit
limits. Budget for growth while a restore or spill is in flight. If a
snapshot cannot be retained, skip it and continue from valid live state.
If a request itself cannot fit after reclaiming optional storage, return a
checked error with the shortfall. Never evict active pages, change model
precision, reduce context or stream experts to hide pressure.

Exercise the [disk prompt cache](disk-cache.md) only after RAM-only results
are stable. Keep the default off. Reuse existing serialization of verified
tokens, state bytes and compatibility data. Never serialize process pointers
or physical handles. Preserve the current file format where contents are
unchanged. Version any incompatible layout and treat stale files as misses.
Avoid duplicate spill jobs when several slots drop the same entry. Keep
writer staging bounded and pinned through completion. Do not wait on I/O
while holding the admission or cache mutex.

Benchmark RAM hit, pending write, disk hit, cold miss and restart separately.
Include save latency, queue stalls, bytes written and read, time to drain
and observed replay saved. Test a corrupt file, incompatible identity,
write failure, disk limit, cancellation and unload during spill. Recheck
explicit prompt files and named slot controls with a shared parent and
unrelated sibling. Keep the existing server trust model and private file
permissions. Do not expose another conversation through cache inspection.

## 11. Define multimodal cache interfaces

The cache-project portion of row 11 is complete. Native cross-slot
vision reuse and ASR integration remain with their respective projects.
The [HTTP handler](../src/serve/api.cpp) now takes an immutable
[visual lease](../src/model/vision_cache_identity.cpp) from the current
mtmd projector before entering the slot queue. It validates the complete
position map, ordered spans, marker IDs and finite FP32 rows. Each
projector load has its own scope. The session can share the compressed
key without keeping the host row buffer after synchronous upload.
[Queue tests](../src/serve/vision_queue_test.cpp) cover eviction while
waiting, cancellation, upload lifetime, changed scope and slot erasure.
The [replay procedure](agent-replay.md#visual-cache-ownership) compares
the current implementation against the row 10 build.

**During the cache project**, exercise the existing mtmd implementation
through [VisionPrompt and VisionIdentity](../src/model/vision.hpp) and
[the visual runner](../src/runner/vision.cpp). Specify how the consumer
validates identity, holds ownership until GPU completion and charges
retained buffers. Preserve FP32 KV, the non-speculative path and the
current same-slot visual backup. Keep visual state out of automatic
text restores, token-only disk files and named saves.

Check image order, duplicates, same-sized different images, altered bytes,
eviction while queued, a failed batch, cancellation and a text request with
matching placeholder IDs. Compare position maps, logits and IDs with the
original path. Time fresh images, projector hits and same-slot follow-ups
through first token, plus concurrent text pp and tg. Require no additional
full image or embedding copies. Verify a text-only build and zero allocation
for absent modalities.

**During [native Qwen-VL integration](../src/qwen-vl/PLAN.md#5-switch-callers-and-remove-the-dependency)**,
implement cross-slot visual state reuse. Include projector and preprocessing
identity, ordered compressed bytes, grid spans, positions, PLE mapping and
tokens in compatibility checks. Reuse only complete matching image spans.
Compare a private cross-slot copy with a stable shared prefix. Measure a projector
hit separately from a decoder checkpoint hit. Retain projected rows only
through their last consumer and account for queued references after eviction.

**During [Qwen-ASR integration](../src/qwen-asr/PLAN.md#5-expose-one-engine-to-callers)**,
account for ASR buffers and outstanding work in the same admission budget.
Keep the audio encoder and ASR decoder state separate from Qwen4. Feed
completed transcripts through ordinary text rendering and exact prefix
matching. Test concurrent transcription, cancellation and tool-loop
resumption. Measure transcript latency alongside Qwen4 pp, tg and peak RAM.
Neither native project is a prerequisite for releasing the cache changes.

## 12. Recover throughput during adaptive prefill

The [implementation and replay commands](agent-replay.md#yield-between-layers)
cover the 40-layer Qwen4 model with resident experts and paged NVFP4 KV.
The two 512-token calls repeated the most expensive expert projections.
Keeping all 1,024 rows together lets both halves reuse the original
activation storage. Only compatible sibling decode steps can run between
the lists. Another prefill, a control call or a checkpoint cannot observe
the unfinished graph. The 512-token slicing path remains available for
partial pieces, shared KV layouts, other backends and the replay control.

The default now yields after 19 layers on the 40-layer trunk when
eligible. Compared with 512-token slices, mean arrival latency dropped
from 16.03 to 15.63 seconds and throughput rose from 0.12309 to 0.12502
turns/s. Both measures were within the variation of uninterrupted prefill.
In two diagnostic runs, p95 stayed below one second and the worst gap
remained within the range of the slice controls. The number of pauses
over 500 ms during prefill stayed at 30. The full graph must drain before
the caller observes cancellation. Mixed prefill and decode remain unneeded
for this workload.

### Investigation and acceptance criteria

Reproduce the [adaptive prefill comparison](agent-replay.md#adaptive-prefill)
with `scripts/bench_prefill_gaps.sh --adaptive` after row 11. Use the same
7,280-token arrival alongside two decoding agents. Remeasure the 1,024-token
control, the 512-token default and the 256-token latency comparison on the
same build before changing the implementation.

In one diagnostic run, cumulative time inside prefill calls rose from
12.81 to 13.69 seconds at 512 tokens. Other time before the first token
rose from 2.29 to 2.34 seconds. Prefill calls accounted for about 94% of
the extra wait in that run. They include host preparation and GPU completion.
Separate those costs before choosing a kernel to tune.

Try one change at a time. Apply the acceptance loop after each and stop
when the throughput and latency targets are met.

1. **Optimize 512-token execution.** Compare two 512-token calls with one
   1,024-token call over the same prompt range and starting context.
   Measure dispatch, synchronization and per-kernel time separately. Tune
   the largest measured loss first. The diagnostic suggests a target of
   roughly 7% higher prefill throughput at 512 tokens.
2. **Yield between layers.** If smaller calls still cost too much, keep
   the 1,024-token batch and let waiting decoders run at safe layer
   boundaries. Preserve live activations across the yield, account for
   scratch storage and keep partial state private until the batch commits.
3. **Batch prefill and decode together.** If needed, test whether processing
   prompt rows and other agents' decode rows together saves weight reads.
   Keep attention, positions, recurrent state and KV writes isolated per
   sequence. Measure packing and synchronization costs in the same replay.

Require bit-identical logits, token IDs and committed KV and recurrent
state against cold execution. Test cancellation, partial final batches
and the return to full width when the last decoder finishes. Check peak
memory against the admission budget. In repeated unprofiled runs with
resident experts, target the control's turns/s and incoming TTFT within
run-to-run variation. Retain the 512-token policy's p95 and worst token
gaps for existing streams, count pauses over 500 ms and recheck solo
`zero bench` pp and tg. Keep the current policy if no candidate passes.

## Release checks and rollback

Follow [AGENTS.md](../AGENTS.md). Use C++23 with exceptions disabled,
checked factories, `[[nodiscard]]` results and RAII. Keep interfaces small
and tests next to their modules. Run the fast gates after each implementation
change from the repository root.

```sh
cmake -S . -B build
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
```

Extend [session tests](../src/serve/session_contract_test.cpp),
[concurrent request tests](../src/serve/sequences_test.cpp),
[checkpoint tests](../src/runner/checkpoints_test.cpp) and
[disk tests](../src/runner/disk_cache_test.cpp). Use deterministic barriers
for eviction and cancellation races. Include mock allocation and mapping
failures. Keep performance samples out of correctness tests.

Run the opt-in [RAM parity check](../src/runner/ram_check.cpp) with and
without MTP, [sequence checks](../src/runner/sequences_check.cpp) and
[joint checks](../src/runner/joint_check.cpp) on the real device. Update
assumptions about per-slot budgets only after adding assertions for unique
bytes, per-slot membership and global limits. Repeat the full trace matrix
through the public server with caching disabled, current behavior and
the candidate. Verify queue completion, explicit slot controls, metrics,
idle unload, restart and stable memory after repeated branch churn.

Ship only the variants that passed their row and the integrated comparison.
Run the release checks on the installed driver with 6c disabled. Verify
that stable prefix sharing works when a second mapping is unavailable.
If shipping 6c, test it separately and verify automatic fallback when
the driver rejects a mapping. Keep the newer driver optional.
Keep an independently tested private-copy path for unsupported devices
and diagnosis. If a regression appears, disable the smallest affected
optimization and rerun its previous baseline. Update the [server guide](server.md),
[checkpoint guide](disk-cache.md), [cache identity](cache-identity.md),
[memory estimates](memory-fitting.md) and [agent workflow](agentic.md) with
measured results, remaining limits and the exact configuration used.
