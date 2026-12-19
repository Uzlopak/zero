# Row 6a private KV copies

The [runner](../src/runner/state.cpp) can restore a completed parent's
attention keys and values directly into another slot's private buffers.
The [isolated benchmark](../src/bench/private_copy.cpp) compares both
paths. The [replay harness](agent-replay.md) selects direct copies with
`--device-kv-copy`. Row 6a used shared prefill with host restores.
[Row 6b](split-kv.md) keeps this path for short or ineligible forks.

The parent publishes a weak reference to its append-only device rows.
A [copy pin](../src/runner/kv_copy_source.cpp) requires the same context,
sequence group and state layout. Reset or rewind retires the source and
waits for the synchronous Level Zero batch to drain before reusing storage.
An expired source falls back to the materialized host checkpoint.
A checkpoint holds no device allocation alive between restores.

The device copy covers only missing attention KV rows. Raw and pooled
index keys and recurrent state come from the same host checkpoint in both
variants. The [GPU test](../src/runner/kv_copy_source_test.cpp) checks
the bytes before and after the copied interval, including a 288-byte
row split across a 2 MiB page boundary.

## Reproduce

Use the [row 0 setup](agent-replay-results.md#setup). The arguments after
the model and engram are prefix tokens, child count and measured pairs.
The parent occupies one additional slot.

```bash
cmake --build build --parallel 4 --target qwen4_private_copy_bench kv_copy_source_test
cmake --build build --parallel 4 --target kv_copy_range_test checkpoint_restore_test
ctest --test-dir build -R '^(kv_copy_(range|source)|checkpoint_restore)$' --output-on-failure
export ZERO_KERNELS="$PWD/build/ze"
out=$(mktemp -d build/private-copy.XXXXXXXX)
for tokens in 4096 16384; do
  for children in 2 4; do
    f="$out/$tokens-$children.jsonl"
    build/qwen4_private_copy_bench "$MODEL" "$PLE" "$tokens" "$children" 5 > "$f" || exit 1
    jq -es '.[-1].verified and (.[0].runtime |
      .max_expert_cache_slots_per_layer == 0 and has("expert_cache_file") and
      .expert_cache_file == null and .profiling == false)' "$f" || exit 1
  done
done
```

The benchmark prefills once and captures a fresh host snapshot for each
pair. It alternates restore order and discards sample zero. Each child
appends a distinct token. The children run serially and hold their state
until the last child finishes. The warmup and final pair compare full
logit bytes for each child. The parent then appends the first child's
token and must reproduce its logits. After a parent reset, the same
snapshot must produce them again through host fallback.

## Initial isolated results

Qwen4 35B-A3B on Arc 140T, BF16 engram, NVFP4 KV, resident experts,
profiling off. Capture includes materialization and runs once per pair.
Other times are the median of five per-wave child averages. Each pair of
times lists host first and device second. Reset releases the logical
sequence and retains committed pages for reuse.

| Tokens | Children | Capture (ms) | Restore (ms) | First append (ms) | Reset (ms) | State and snapshot (MiB) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 4,096 | 2 | 14.30 | 4.65 / 4.83 | 46.12 / 45.96 | 1.30 / 1.33 | 576.13 |
| 4,096 | 4 | 16.01 | 5.06 / 4.94 | 46.15 / 46.22 | 1.46 / 1.48 | 902.31 |
| 16,384 | 2 | 30.76 | 8.90 / 8.96 | 46.16 / 46.20 | 1.30 / 1.39 | 1,127.38 |
| 16,384 | 4 | 33.58 | 9.25 / 9.17 | 48.13 / 46.71 | 1.47 / 1.46 | 1,733.56 |

Each child copied 106.84 MiB at 4,096 tokens and 238.09 MiB at 16,384.
The direct path moved 22.5 and 90 MiB respectively from the parent device
buffers. Both variants retained the full host fallback. The memory column
sums the one host snapshot, the parent and children's committed state
pages after appending, and their whole state buffer sizes. It excludes
model weights, scratch, metadata and arena padding. Four children holding
16,384 private KV prefixes duplicate 360 MiB of valid attention rows
before page rounding.

All four configurations passed the logit, parent and fallback checks.
The small restore differences changed direction across configurations.
There is no consistent speedup or reduction in allocated state here.

## Removing redundant clears

The [restore code](../src/runner/state.cpp) resets sequence metadata
and submits the full contents of each recurrent and convolution buffer
in the existing copy batch. [Reset](../src/runner/ze.cpp) uses the same
buffer classification to decide what needs zeroing on a fresh start.
If a transfer fails, the batch drains and reset clears that state before
the slot can be reused. A successful restore publishes the checkpoint
tokens, live segments and draft position only after synchronization.

The [regression test](../src/runner/checkpoint_restore_test.cpp) starts
with nonzero destination bytes and counts Level Zero fill commands. It
checks the restored bytes on the first and same-slot restore, forces a
copy error and checks for zeros after the error and after a normal reset.

### Logit and transfer checks

Use the [replay setup](agent-replay.md). For the control, use the initial
row 6a build with the redundant fills. Save each run in a fresh directory.
Add `--device-kv-copy` to the final diagnostic command to check the second
copy source on the optimized build.

```bash
bench=build/qwen4_agent_replay
diag=build/qwen4_agent_diagnostics
"$bench" --fixture cold-fork 4096 4 > "$out/fork.json"
"$bench" --fixture cold-fork 320 4 |
  jq '.turns |= map(.temperature=0.7) |
      .turns += [.turns[1] | .tokens += [11,23,42] | .parent=1 | .after=3]' > "$out/return.json"
for name in fork return; do
  ctx=1024
  if [[ $name == fork ]]; then ctx=4608; fi
  "$diag" "$MODEL" "$PLE" 4 "$ctx" "$out/$name.json" --share-prefill \
    --verify "$out/$name" > "$out/$name.jsonl" || exit 1
done
```

All nine turns matched independent cold execution. Both optimized
variants also matched the original logit files byte for byte, including
the seed-42 sampled follow-up. Selected IDs, finish reasons, restored
boundaries and evaluated token counts agreed. These diagnostics serialize
logit reads. The timings below use separate unprofiled runs.

| Diagnostic | Restores | Fill calls before / after | Bytes no longer zeroed | Host bytes replaced by device copies when enabled |
| --- | ---: | ---: | ---: | ---: |
| 4,096 greedy | 3 | 1,199 / 1,016 | 198,475,776 | 23,592,960 |
| 320 sampled plus return | 4 | 1,464 / 1,220 | 264,634,368 | 1,843,200 |

Each restore eliminated 61 fill calls covering 66,158,592 bytes. These
are avoided writes. The buffers remain allocated. Total tracked peak
allocations stayed at 24,279,730,672 and 24,062,470,768 bytes respectively
on both paths. Each trace had one cross-slot restore. The remaining
restores reused local rows.

### Isolated results after removing clears

The same benchmark ran again with one discarded warmup and five
alternating host/device pairs per configuration. The initial and
optimized builds ran in separate blocks. Host restore ranges below are
the minimum and maximum child averages over the measured waves.

| Tokens | Children | Host before (ms) | Host after (ms) | Reduction | Device after (ms) | Capture (ms) | Append, host / device (ms) | Reset, host / device (ms) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 4,096 | 2 | 4.65 (4.62–6.14) | 3.41 (3.40–3.67) | 26.7% | 3.40 | 16.22 | 45.61 / 45.72 | 1.31 / 1.32 |
| 4,096 | 4 | 5.06 (4.91–6.33) | 3.55 (3.46–3.58) | 29.8% | 3.42 | 15.16 | 46.09 / 46.23 | 1.51 / 1.47 |
| 16,384 | 2 | 8.90 (8.76–9.11) | 7.53 (7.46–7.69) | 15.4% | 7.54 | 31.62 | 46.13 / 47.10 | 1.29 / 1.33 |
| 16,384 | 4 | 9.25 (9.12–10.64) | 7.84 (7.61–7.85) | 15.3% | 7.66 | 35.23 | 46.50 / 47.23 | 1.47 / 1.46 |

The slowest optimized host restore in each configuration beat the
fastest corresponding initial restore. Copy volume and state backing
were unchanged. After the optimization, the source of the attention KV
changed median restore time by at most 0.18 ms. An advantage that small
did not consistently carry through the first append.

## End-to-end controls

Use the [row 5 traces](prefix-prefill.md) and
[paired comparison script](../scripts/bench_agent_replay.sh) with
`--prefix-pair share share` so both builds use the server policy.
The control is row 5 at `2708c01`. The candidate uses the optimized
host restore. Both use linear lookup, periodic checkpoints and the same
NVFP4 configuration. Use the [fixed benchmark](multi-agent-cache.md#reproducible-controls)
with five samples in each process, in control, candidate, candidate,
control order. Profiling is disabled and the harness checks resident
experts before the replay.

| Tokens/s | Row 5 mean / median | Optimized mean / median |
| --- | ---: | ---: |
| pp512 | 646.84 / 651.86 | 653.50 / 653.81 |
| tg128 | 22.501 / 22.499 | 22.587 / 22.607 |

The median differences were under 0.5% for both controls. These are
within the variation seen across runs. For reference, [row 0](agent-replay-results.md)
recorded mean generation rates from 22.486 to 22.554 tokens/s.

Each workflow uses one warmup and five measured pairs in alternating
order. Median workflow time includes queueing and all requests. Each
cell lists row 5 then the optimized build.

| Workload | Workflow (s) | Median TTFT (ms) | Median queue (ms) | p95 request (ms) | Evaluated tokens per wave |
| --- | ---: | ---: | ---: | ---: | ---: |
| Solo, one slot | 2.133 / 2.109 | 182 / 175 | <1 / <1 | — | 355 / 355 |
| 320 shared, four slots | 3.189 / 3.139 | 2,109 / 2,072 | 710 / 659 | — | 384 / 384 |
| Ten agents, four slots, closed loop | 26.716 / 26.715 | 5,192 / 5,109 | — | 8,068 / 8,075 | 2,887 / 2,887 |
| 30,000 shared, four slots | 60.995 / 60.578 | 60,112 / 59,522 | 56,657 / 56,217 | — | 30,064 / 30,064 |
| Unrelated, four slots | 23.947 / 24.278 | 2,019 / 2,015 | <1 / <1 | 5,201 / 5,724 | 7,680 / 7,680 |
| Unrelated, reverse order | 24.080 / 24.081 | 2,020 / 2,031 | <1 / <1 | 5,388 / 5,284 | 7,680 / 7,680 |

Use one slot and a 1,024-token context for solo. Use four slots and the
same context for the 320-token fork, ten-agent tool loop (`--closed`)
and unrelated trace. The long fork uses 30,720 positions per slot and
`--ram 512` on both builds as in row 5. P95 is omitted for fewer than
100 requests. The chat transport does not report individual queue times.

Every measured cold fork evaluated the common prefix once and four
16-token suffixes. The first and last sibling TTFT medians were
1.198 / 1.177 and 3.038 / 2.967 seconds at 320 tokens, then
58.829 / 57.366 and 60.850 / 60.396 seconds at 30,000. The long
workflow ranged from 60.835 to 62.381 seconds on row 5 and 60.169 to
61.386 seconds on row 6a. The ten-agent workflow ranges were
26.119–26.888 and 26.395–26.806 seconds. Host restore savings of
1.24–1.51 ms per child account for little of the total workflow time.

### Unrelated request latency

The first five pairs showed a 523 ms increase in p95 request latency.
Reversing the starting order for five further pairs gave a 104 ms
decrease. Pooled across 240 requests per build, median request time
was 3.880 / 3.896 seconds and p95 was 5.301 / 5.724 seconds (+8.0%).
Pooled p95 TTFT was 3.238 / 3.562 seconds. All 480 requests had zero
cache hits, so none executed the changed restore path.

The initial four simultaneous arrivals in each wave contribute most of
the slowest requests. Excluding that burst as a diagnostic leaves 200
requests per build with p95 of 5.045 / 4.974 seconds. The table and pooled
result include the burst. Keep the higher pooled p95 visible when testing
later scheduling changes. The two orders disagree on the direction of
the effect, so these runs cannot establish tail-latency parity.

## Decision

Use the optimized batched host restore as the row 6b control. Keep the
pinned device path available for direct comparison and private copies.
It leaves the same bytes resident and showed no consistent end-to-end
advantage that would justify enabling it in the server. Keep the normal
clear on reset and on recovery from a failed transfer.

Local measurements are under `build/multi-agent-cache/6a/`. The `paired/`
and `after/` directories contain the isolated measurements. The `before/`,
`after/` and `device/` directories contain diagnostic results and logits.
See `after/results/` for the unprofiled comparisons with the frozen row 5
build under `build/multi-agent-cache/5/default/`. The reversed comparison
calls row 6a the baseline in its raw files. All tables report row 5 first.
