# Row 1 checkpoint transfers

The [transfer benchmark](../src/bench/checkpoint_transfers.cpp) exercises
the production [checkpoint operations](../src/runner/state.cpp) on two
idle Qwen4 slots. One slot prefills the deterministic input. The other
restores its checkpoint. The benchmark drops references to live segments
between samples so every cross-slot restore needs the full KV range.
A subsequent restore on the same slot copies only recurrent state.

## Reproduce

Use the [row 0 setup](agent-replay-results.md#setup) and run from the
repository root. Set `MODEL` and `PLE` to the GGUF and its BF16 engram.
The benchmark selects NVFP4 K and V and requires resident experts.

```bash
cmake --build build --parallel 4 --target qwen4_checkpoint_bench
export ZERO_KERNELS="$PWD/build/ze"
out=$(mktemp -d build/checkpoint-transfer.XXXXXXXX)
for tokens in 320 8192; do
  build/qwen4_checkpoint_bench "$MODEL" "$PLE" "$tokens" 15 > "$out/$tokens.jsonl"
  jq -s '[.[] | select(.sample > 0)] | group_by(.phase) |
    map({phase: .[0].phase, copies: .[0].copies, waits: .[0].waits,
         bytes: .[0].bytes, median_us: (map(.us) | sort | .[7])})' "$out/$tokens.jsonl"
done
```

For the synchronous comparison, build the same client with
`src/runner/state.cpp` from `b42a2d5` in a separate source tree.
Keep the remaining sources and build options identical. Discard sample
zero and compare the following 15 calls for each phase. Timing starts
at function entry and includes allocations, recording, submission and
completion. The executable counts successful runs using Level Zero
linker wrappers. Each synchronous immediate append waits for completion.
The batched path measures queue waits directly. For regular lists
`record_us` covers the first append through the start of submission.
The first and last samples check all saved bytes against the original
device state and both restored states outside the timer.

For the [replay comparisons](agent-replay.md), set `before` and `after`
to the directories containing the two builds. Each needs the replay and
cache TTFT executables. Export `MODEL`, `PLE` and `ZERO_KERNELS` first.

```bash
for name in solo tools tail; do
  "$after/qwen4_agent_replay" --fixture "$name" 320 4 > "$out/$name.json"
  slots=4
  extra=()
  if [[ $name == solo ]]; then slots=1; fi
  if [[ $name == tools ]]; then extra+=(--closed); fi
  scripts/bench_agent_replay.sh "$before" "$after" "$out/$name.json" \
    "$slots" 1024 "$out/$name" "${extra[@]}"
done
for slots in 2 4; do
  "$before/qwen4_cache_ttft" "$MODEL" "$PLE" "$slots" --resident > "$out/before-$slots.csv"
  "$after/qwen4_cache_ttft" "$MODEL" "$PLE" "$slots" --resident > "$out/after-$slots.csv"
  diff <(cut -d, -f1-6,8- "$out/before-$slots.csv") <(cut -d, -f1-6,8- "$out/after-$slots.csv")
done
```

To observe an active peer, run this diagnostic on each build with
two slots and a context of 512. Check the actual overlap in the turn
records, since a fixed arrival time cannot guarantee it on another GPU.

```bash
"$after/qwen4_agent_replay" --fixture admission 320 4 | jq -c '
  .turns as $a | .turns=[$a[2],$a[0],$a[2]] |
  .turns[0].arrival_ms=0 |
  .turns[1].arrival_ms=1800 | .turns[1].after=0 | .turns[1].max_tokens=80 |
  .turns[2].arrival_ms=3000 | .turns[2].after=0 | .turns[2].parent=0
' > "$out/active.json"
for dir in "$before" "$after"; do
  "$dir/qwen4_agent_diagnostics" "$MODEL" "$PLE" 2 512 "$out/active.json" |
    jq -c 'select(.kind=="turn") |
      [.turn,.slot,.source,.cached,.first_ms,.end_ms,.apply_ms,(.inter_token_ms|max)]'
done
```

## Transfer lifetime and order

Each runner owns a [copy batch](../src/ze/copy_batch.cpp) with a lazily
created queue and command list. Calls borrow the source and destination
until the queue drains. Validation precedes recording, and a recording
error discards the entire list. A cancelled call cannot publish new
state. The list resets after completion so it holds no previous bindings
when an allocator reuses its storage.

Capture writes directly into slices of the existing host block. KV
materialization skips segments that already have host rows. Restore
skips the live prefix shared with the checkpoint and places a barrier
between segments so the later MTP or pooled row wins at an overlap.
The runner updates token, segment and draft state only after completion.
The existing synchronous copy API remains available to other callers.

The [GPU test](../src/ze/copy_batch_test.cpp) checks invalid and empty
ranges, write ordering, device-to-device dependencies, host-buffer reuse,
cancellation and driver errors during append, submission and wait.

## Arc 140T measurements

The [row 0 setup](agent-replay-results.md#setup) and installed driver
were unchanged. The frozen engine at `b42a2d5` and the candidate used
the same model, kernels and precision. Raw commands, logs, binaries and
measurements live under `build/multi-agent-cache/1/`. The benchmarks
ran one at a time, with profiling off. Every comparison used resident
experts. The fixed and replay reports showed zero expert cache slots
and a null expert cache file.

The first change batched only recurrent capture. Its two 320-token
run medians fell from 3.99 and 4.31 ms to 2.90 and 2.93 ms. The next
change batched missing KV rows. Only then did the restore path change.
Each phase transferred the same number of bytes and regions in both
builds. All four phases now wait once apiece.

| Tokens | Phase | Bytes | Waits before | Baseline ms | Batched ms |
| ---: | --- | ---: | ---: | ---: | ---: |
| 320 | Capture | 66,158,592 | 61 | 4.047 | 2.897 |
| 320 | Materialize KV | 3,584,000 | 40 | 1.255 | 0.937 |
| 320 | Same-slot restore | 66,158,592 | 61 | 3.672 | 3.279 |
| 320 | Cross-slot restore | 69,742,592 | 101 | 4.005 | 3.443 |
| 8,192 | Capture | 66,158,592 | 61 | 4.104 | 2.968 |
| 8,192 | Materialize KV | 91,750,400 | 40 | 13.230 | 13.618 |
| 8,192 | Same-slot restore | 66,158,592 | 61 | 3.550 | 3.733 |
| 8,192 | Cross-slot restore | 157,908,992 | 101 | 6.949 | 6.627 |

These are pooled medians across three processes per build at 320 tokens
and four at 8,192. Each process contributed 15 timed samples per phase.
At 8,192 the batched same-slot run medians ranged from 3.23 to 5.43 ms.
Baseline KV materialization ranged from 12.55 to 27.21 ms. The clearest
repeatable gain was capture. Building the list took 0.5–2.9% of median
phase time across the instrumented runs. Reuse the empty command list
and record current addresses each time. This avoids retaining pointers to
evicted host blocks or replaced device mappings.

### Inference controls

The [fork oracle and ten-agent verifier](agent-replay.md#correctness)
matched cold requests for tokens, full logits and finish reasons. Both
logit files also matched row 0 byte for byte, including fixed-seed
sampling in the fork oracle.

Both serial ten-agent verifications evaluated 4,134 tokens, replayed
1,977 matching tokens and restored 2,590,148,608 bytes across 40 requests.
The final snapshots each held 2,097,000,960 unique host bytes and
167,772,160 committed bytes of paged device state. These counts exclude
driver allocations for queues and lists.

The [long fork](agent-replay.md#gpu-sweep) used two slots and 16,404
positions. Both children skipped 16,384 tokens and evaluated 16. The
concurrent run restored 249,671,552 bytes across slots for one child and
66,158,592 bytes locally for the other. IDs and finish reasons matched
row 0. A separate serial verification also matched all three cold runs
and the saved row 0 logit file byte for byte.

The allocation tracker reported identical peak bytes in both builds.
Host and device columns show the split at the combined peak. These are
tracked Level Zero allocations, excluding process and driver overhead.

| Diagnostic | Host and shared | Device | Combined |
| --- | ---: | ---: | ---: |
| Serial ten-agent verification | 2,390,903,800 | 21,680,357,376 | 24,071,261,176 |
| Serial 16,384-token verification | 1,417,184,248 | 22,015,901,696 | 23,433,085,944 |
| Concurrent 16,384-token fork | 533,324,408 | 22,015,901,696 | 22,549,226,104 |

The replay counter `queue_waits` counts explicit queue synchronizations.
It rose from 64 to 72 on the concurrent fork because synchronous
immediate appends wait inside the driver. The isolated benchmark above
counts those implicit waits as well. Transfer bytes matched in each
direction on all three diagnostics.

The [fixed controls](multi-agent-cache.md#reproducible-controls) ran in
candidate, baseline, baseline, candidate order. Each run used five
repetitions. Generation differed by less than 0.2% across the two means,
within the spread of individual samples.

| Build | pp512 run 1 | pp512 run 2 | tg128 run 1 | tg128 run 2 |
| --- | ---: | ---: | ---: | ---: |
| Baseline | 634.91 | 632.47 | 22.569 | 22.569 |
| Batched | 650.69 | 656.57 | 22.520 | 22.537 |

One diagnostic run per build put an 80-token generation on slot 1 and
repeated a 320-token request on slot 0 during that decode. Both restored
319 tokens, evaluated one and emitted identical IDs. Apply took 3.69 ms
before and 3.36 ms after batching. The longest gap between tokens on the
other slot was 116.2 and 119.8 ms respectively. The gaps include
scheduling and other model work.

### Paired replay

Each build ran one discarded warmup and five measured waves in alternating
order. Each wave used a fresh process. Workflow time shows the median and
range across waves. TTFT pools the visible first tokens. A dash indicates
fewer than 100 observations. The ten-agent workload starts the next turn
after the tool delay. Solo and unrelated arrivals follow the trace clock.

| Workload | Build | Workflow median (range), s | Turns/s | TTFT median / p95, ms | Request p95, ms |
| --- | --- | ---: | ---: | ---: | ---: |
| Solo, 1 slot | Baseline | 2.04 (1.85–2.14) | 1.963 | 179 / — | — |
| Solo, 1 slot | Batched | 1.91 (1.89–2.12) | 2.096 | 175 / — | — |
| Ten agents, 4 slots | Baseline | 28.09 (27.28–28.55) | 1.424 | 5,581 / 7,181 | 8,481 |
| Ten agents, 4 slots | Batched | 27.93 (27.25–28.28) | 1.432 | 5,674 / 7,426 | 8,300 |
| Unrelated, 4 slots | Baseline | 24.43 (24.12–24.98) | 0.982 | 2,035 / 3,553 | 5,685 |
| Unrelated, 4 slots | Batched | 24.68 (24.31–24.73) | 0.972 | 2,054 / 3,349 | 5,530 |

Every solo wave evaluated 355 tokens. The ten-agent waves evaluated
3,294 or 3,608 tokens depending on admission order. Each build had
three waves at the lower count and two at the higher count. Of 200 turns
per build, 105 produced a visible first token within the four-token
generation limit. Batching finished sooner in four pairs. The 0.6%
difference in median workflow time falls within the observed variation.
Median and p95 visible TTFT rose by 93 and 245 ms respectively. The
slowest agent's median total request time fell from 28.01 to 27.85 s.

All 120 unrelated requests per build missed. Each wave evaluated 7,680
tokens. Median queue time was under 0.003 ms in both builds. Median TTFT
rose 19 ms and p95 fell 203 ms. The candidate finished sooner in two
pairs. These results support a reduction in capture cost without showing
a consistent end-to-end speedup.

### Forced rotation

Each process ran a discarded warmup and five measured waves. Cold
requests restored zero tokens. Same-slot and cross-slot requests
restored 320 of 321. All IDs, slot assignments and boundaries matched
between builds. The table pools 10 observations per condition at two
slots and 80 per condition at four slots.

| Slots | Build | Cold median ms | Same-slot median ms | Cross-slot median ms |
| ---: | --- | ---: | ---: | ---: |
| 2 | Baseline | 968.52 | 86.80 | 89.16 |
| 2 | Batched | 979.81 | 86.08 | 87.38 |
| 4 | Baseline | 1,735.89 | 181.10 | 171.67 |
| 4 | Batched | 1,802.57 | 178.54 | 162.70 |

At four slots, run the batched build first in pairs 1 and 3 and the
baseline first in pairs 2 and 4. The batched same-slot median was
higher in the first two pairs and lower in the next two. The four
baseline medians were 175, 160, 154 and 190 ms. The corresponding
batched medians were 195, 182, 138 and 188 ms. Cold medians also
varied, with means across all 80 cold requests of 1,763 and 1,762 ms.

## Decision

Keep batched transfers for row 1. Capture took about 28% less time at
both tested lengths, with one completion wait and no extra state copy.
The long-context logits, output IDs, transfer bytes and measured peak
allocations matched. Repeated controls showed no consistent loss in
solo responsiveness, unrelated-request p95 or fixed pp and tg.
The ten-agent first-token increase and variable four-slot medians
remain worth tracking during row 2. Use the same frozen row 1 binaries
and traces for that comparison. Keep the synchronous baseline available
under `build/multi-agent-cache/1/baseline/` for rollback.
