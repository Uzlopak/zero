# Arc 140T kernel and batching investigation

The model runs used Qwen4-35B-A3B UD-IQ4_XS, BF16 engram, NVFP4 KV,
all experts resident and the Level Zero backend. The reference build includes
the vision attention fix in `879ae0d`. Trials used the same kernel directory
apart from the candidate being measured. The projection screens below use
synthetic inputs with production shapes. They measure parts of a request.

## PLE row IDs

Keep unsigned remainder for this GGUF. The [Zero hash](../src/model/ple_hash.cpp)
matches llama.cpp `18e1bd7e5`, `src/models/qwen4exp.cpp` lines 1696–1705.
The XPU implementation at `bade725`, `csrc/xpu/qwen4_exp/qwen4_exp_ops.cpp`
lines 116–148, bit-casts the mixed word to signed and normalizes a negative
remainder. Both multiply and XOR in unsigned 64-bit arithmetic.

The loaded model's embedding table has 248,320 rows. Its multipliers are
23,703,573,157,769, 20,109,073,645,365 and 8,052,911,324,071. The largest
possible product is 248,319 × 23,703,573,157,769 = 5,886,047,582,964,040,311,
below 2⁶³. Every product has bit 63 clear, so every XOR does too. This covers
the PLE EOS (248044), tokenizer EOS (248046) and image ID (248056).
The PLE EOS still participates in its own row and pads the history of later
tokens. The [fixture](../src/model/ple_hash_test.cpp) checks the first head
of both gram lengths across that boundary. For synthetic high-bit inputs
the contracts differ. With modulus 17, the bits of INT64_MIN and −17 give
unsigned residues 9 and 1 versus signed-normalized residues 8 and 0.
Recheck the product bound for different metadata.

## QSA selection

A 24,614-token decode trace attributed 0.977 ms/token (2.0% of GPU time)
to selection, slightly more than sparse attention at 0.910 ms/token.
The [benchmark](../src/bench/qsa_selection.cpp) compares 24 dispatches per
arm, alternating order. It checks every cell and the unused space against
the independent CPU selector before timing. Each of eight lengths covers
one through eight simultaneous rows. Distribution 0 uses broad scores,
1 all equal scores, and 2 eight score levels plus negative zero, NaN and
positive infinity. Consecutive rows vary the unfinished tail.

The four-way histogram trial stripes updates by lane and folds the copies
before the original search. The parallel search instead assigns two
descending bins to each work-item and scans their counts. Only the pair
crossing the target rank writes the digit and residual rank. Neither change
touches the final ordered tie scan. Each was tested separately before
combining them. The installed Xe assembly is unchanged.

| Single query, broad scores | Original | Parallel search | Time change |
|---|---:|---:|---:|
| 4,096 tokens | 63.86 µs | 15.60 µs | −75.6% |
| 24,576 tokens | 88.30 µs | 56.26 µs | −36.3% |
| 65,536 tokens | 166.82 µs | 137.70 µs | −17.5% |
| 262,144 tokens | 658.53 µs | 631.70 µs | −4.1% |

These are paired screening samples. The fixed 256-bin walk matters less as
the number of visible blocks grows. Four histogram copies increased SLM
from 2,208 to 8,352 bytes and produced inconsistent timings. Parallel search
used 2,272 bytes and 128 GRFs without spills.

Six unprofiled measurements per arm at 4,096 tokens of prior context gave
the following rates. The launch order was original, scan, scan, original,
original, scan, with two repetitions per launch. Every result reported
zero cache slots, a null expert cache file and profiling disabled.

| Tokens/s | Original median | Scan median | Original mean | Scan mean |
|---|---:|---:|---:|---:|
| PP512 | 549.39 | 549.31 | 548.06 | 543.09 |
| TG96 | 22.11 | 22.32 | 22.12 | 22.31 |

The decode gain was small and prefill showed more variance with the scan.
Keep this as an experiment. A promotion decision needs repeated throughput
at the intended long context. The 262,144-token result above covers only
the selector.

Run from the repository root with `MODEL` and `PLE` set to the model files.
The script compiles control, scan, replicated and combined variants under
`build/qsa-selection` and leaves the installed modules alone.

```bash
cmake -S . -B build
cmake --build build --parallel 4 --target zero qwen4_parallel_trace
bash scripts/bench_qsa_selection.sh
for arm in ze qsa-selection/scan qsa-selection/scan ze ze qsa-selection/scan; do
  ZERO_KERNELS="$PWD/build/$arm" ./build/zero bench -m "$MODEL" --ple "$PLE" \
    --expert-cache-max-slots 0 -ctk nvfp4 -ctv nvfp4 -d 4096 -p 512 -n 96 \
    -r 2 --seed 42 -o json
done
```

### Long-context follow-up on Arc 140T

The follow-up used the 512 → 2048 Q8 specialization described in
[decode performance](decode-performance.md), with NVFP4 KV and all experts
resident. We ran the parallel rank search again, then tested two hand-edited
Xe selectors. Both skip groups of eight bins whose cumulative count falls
strictly below the remaining rank. The original descending walk resolves
the crossing group. One implementation adds the eight counts serially.
The other reduces eight counts to four, two and one. Both use the original
2,208 bytes of SLM, 128 GRFs and no private scratch or spills.

Each variant matched the CPU cell list and guard in 192 cases spanning
2,048 through 262,144 tokens, one through eight rows and three score
distributions. The [layer test](../src/layers/qsa_test.cpp) also exercises
all 256 final radix digits with an exact cutoff and a tie across chunks.

| Single query, broad scores | Parallel rank | Eight-bin serial sum | Eight-bin tree |
| --- | ---: | ---: | ---: |
| 24,576 tokens | 92.35 → 58.14 µs | 103.58 → 74.46 µs | 106.70 → 73.42 µs |
| 65,536 tokens | 194.69 → 160.06 µs | 198.43 → 174.20 µs | 199.78 → 170.66 µs |
| 262,144 tokens | 771.26 → 720.93 µs | 814.94 → 789.88 µs | 804.86 → 753.90 µs |

Each cell compares a candidate against its own alternating control. These
are selector timings. Only the 24,576-token depth was tested for full-model
generation in this follow-up.

The unprofiled model runs used `zero bench` with NVFP4 KV, seed 42, two
timed repetitions per launch and all experts resident. For TG128 the
benchmark rebuilt the 24,576-token prefix before warmup and each timed
repetition. It excluded that prefix from the measured interval. Launch
order was control, parallel rank, eight-bin tree, control. Control runs
averaged 20.80 and 20.97 tokens/s. The four control samples spanned
20.16–21.78 tokens/s, so these data do not establish a small regression
or a model-level speedup.

| Unprofiled workload, arithmetic mean in tokens/s | Control | Parallel rank | Eight-bin tree |
| --- | ---: | ---: | ---: |
| TG128 after 24,576 tokens | 20.88 | 20.66 | 20.36 |
| PP8192 from empty context | 577.53 | 541.94 | 564.35 |

Prefill used two samples per arm in a separate run. All seven launches
reported zero expert cache slots, a null cache file and disabled profiling.
Neither trial improved mean throughput on either task. Keep the production
selector. The speedups in the isolated benchmark cover only the selection
step, which accounted for about 2% of the earlier long-context decode trace.

To repeat the long-context comparison, use the same model paths and
kernel directories as above. Run from the repository root with one GPU
job at a time. The scan is an isolated build from the existing script.

```bash
for arm in ze qsa-selection/scan; do
  for args in "-d 24576 -p 0 -n 128" "-d 0 -p 8192 -n 0"; do
    ZERO_KERNELS="$PWD/build/$arm" ./build/zero bench -m "$MODEL" --ple "$PLE" \
      --expert-cache-max-slots 0 -ctk nvfp4 -ctv nvfp4 -r 2 --seed 42 -o json $args
  done
done
```

## Projection screens

The [verification recorder](../src/speculation/verify_record.cpp) has the
two pairs of calls identified in the Granit survey. The normal resident
NVFP4 path can use a [packed trunk](../src/runner/ze.hpp) instead. Its
[recorder](../src/runner/prefill_record.cpp) already dispatches one
`gdn_rates` for both outputs on this model. It projects index K for all
positions and gates Q on sparse attention. Keep the dense K-only path.

Tests compared the two original dispatches with one paired dispatch at
each width 2–8, using 2,048 input channels. Both outputs matched byte
for byte. The original first dispatch could overlap the second. Times
include submission and completion, amortized over 32 pairs per sample.

| Trial | Result |
|---|---|
| GDN, two 32-row Q8 outputs sharing activation loads | 128 GRFs spilled 1,376 bytes. At 256 GRFs there were no spills, but time rose 7.8–10.1%. At width 8 the pair took 19.53 µs versus 18.11 µs. |
| QSA, four BF16 Q rows and one K row per subgroup | Eight workgroups replaced twenty. At width 8 the 128-GRF pair took 56.10 µs versus 50.62 µs. The 256-GRF version also lost. |
| QSA, one Q and K row together, remaining Q rows in pairs | Preserved twenty workgroups. Changes ranged from −0.71% to +0.52%. Keep separate dispatches. |

The hottest decode projection was [q8_xmx_row](../shaders/qwen4/dense/q8_xmx_row/.text.q8_xmx_row.asm)
at 10.465 ms/token (21.5% of GPU time). Four descriptors are set once
before the panel loop. Alternating register banks receive the next panel
and each demand load feeds the following DPAS or scaling instructions.
The final iteration skips lookahead. The trace gives no evidence of an
extra prefetch stream, so no descriptor or cooperative prefetch change
was tested. Shared activation reads alone do not quantify cache misses.

### Q8 weight layout follow-up

We tested eight output rows per SIMD8 subgroup with contiguous 256-byte
weight panels. Each panel holds eight words for each of eight rows in
`[row group][32-channel block][word][lane]` order. Each scale word holds
two consecutive FP16 scales in `[row group][block pair][lane]` order.
A second trial overlapped the next weight pair with the current DPAS.
Both left activation packing and accumulation order unchanged. The C++
fixture reconstructed the original weight and scale arrays before dispatch
and checked every output bit, finiteness and the output guard.

| Q8 projection | Production → packed, µs | Production → pipelined packed, µs |
| --- | ---: | ---: |
| 2048 → 512 | 19.45 → 21.22 | 20.59 → 26.88 |
| 512 → 2048 | 18.10 → 18.41 | 18.30 → 18.82 |
| 4096 → 2048 | 133.07 → 133.95 | 132.91 → 136.86 |
| 2048 → 8192 | 255.63 → 263.54 | 253.76 → 260.99 |

These are median GPU event times over two runs with 160 measured
dispatches per arm per shape per run. Each trial had its own production
control. At 4096 → 2048, the experimental eight-row mapping with ordinary
row-major gathers took 185–189 µs. Packing closed most of that gap, but
neither packed variant beat production on any shape. Prefill and verification
also consume the original weight layout. Keep the existing single copy and
the specialized 512 → 2048 kernel. We did not time packing as part of model
loading or deploy a second copy of these weights.

## Concurrent serving

```bash
./build/qwen4_parallel_trace "$MODEL" "$PLE" build/trace-independent \
  --independent --context 4096 --mtp --tokens 96
```

Use a new output directory. The [trace tool](../src/runner/parallel_trace.cpp)
compares both answers with an unprofiled control. Inspect the schedule and
the mixed and decode graphs separately. The two prompts diverge inside
the first user message. The observed multi-token feeds were 312 and 29
tokens for one slot, 288 and 30 for the other. Each feed ran alone. One
final prompt token joined an active decode step. The profiled run shared
35 batches versus 48 in the control, so the trace describes dispatch
structure and cannot establish throughput. Both answers matched.

### Paired prefill

The [scheduler](../src/serve/scheduler.cpp) can now submit two independent
pieces to the [runner](../src/runner/paired_prompt.cpp). It reserves both
write ranges before changing token histories. The graph shares projections
and expert work. It records segment-local PLE, convolution, DeltaNet and
[attention](../src/runner/prefill_pair.cpp) operations. It borrows existing
scratch, including the attention partials. MTP reads separate views of the
resulting residuals. Changing either slot's binding invalidates the recording.

```bash
cmake --build build --parallel 4 --target paired_prefill_bench qwen4_parallel_trace
./build/paired_prefill_bench "$MODEL" "$PLE" build/ze
./build/paired_prefill_bench "$MODEL" "$PLE" build/ze --mtp
./build/paired_prefill_bench "$MODEL" "$PLE" build/ze --edges
./build/paired_prefill_bench "$MODEL" "$PLE" build/ze --sparse --mtp
```

The [benchmark](../src/bench/paired_prefill.cpp) alternates serial and
paired execution, reverses slot order and checks both continuation logits
byte for byte outside the timed interval. With MTP it also checks draft
logits. Use iteration zero to examine initial recording costs. The table
shows mean warm wall time in ms for iterations 1–3 on Arc 140T with both
prompts starting at position zero, without MTP.

| Tokens per request | Serial | Paired | Time saved |
|---|---:|---:|---:|
| 32 + 32 | 281 | 201 | 29% |
| 64 + 64 | 387 | 285 | 27% |
| 128 + 64 | 459 | 365 | 20% |
| 128 + 128 | 537 | 440 | 18% |
| 256 + 256 | 865 | 761 | 12% |
| 512 + 512 | 1,523 | 1,452 | 5% |

The first version still ran each leading remainder one token at a time.
Using the packed graph's existing partial-tile support keeps those tokens
in the shared pass and pads only projection scratch. In the uneven-length
check, 30 + 29 tokens at positions 96 and 152 took 660 ms serial and
192 ms paired on a warm replay. The edge cases include different histories
and widths. `--sparse` uses a 64-position QSA limit for correctness checks.

For the serving comparison, run `qwen4_parallel_trace` as above with
`--independent --context 4096 --tokens 64` and omit `--mtp`. Compare
`baseline/metrics.prom` from the unprofiled pass of each binary. Use the
profiled schedule only to inspect the split. Across three runs per binary,
the median of the two-request mean time to first token fell from 2.215 s
at `14f3d85` to 1.623 s (27% lower). Each optimized run paired 600 rows
then 59 rows. The last two prompt tokens went through the normal selection
path. Both answer streams matched the original in every run.

Queue wait was zero. The median run's mean inter-token gap was 75.4 ms
before and 76.1 ms after, with substantial run-to-run variation. GPU
residency at the end of the requests was about 20.7 GiB for both binaries.
These are in-process API measurements on a shared machine. Some runs
overlapped CPU compilation. They exclude socket and client latency.

For the solo control, an initial comparison during compilation was noisy.
After the build finished, the candidate, control, control, candidate runs
averaged 663.6 vs 663.9 prompt tokens/s and 22.76 vs 22.88 generated
tokens/s (candidate vs control). All four runs used resident experts
and disabled profiling. Repeat with both binaries using the same kernels.

```bash
ZERO_KERNELS="$PWD/build/ze" ./build/zero bench -m "$MODEL" --ple "$PLE" \
  -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 -p 512 -n 32 -r 3 --seed 42 -o json
```

### Paired MTP proposals

The [proposal recorder](../src/speculation/propose_joint.cpp) now pairs
the vocabulary screen at each common draft depth. The other block operations
and exact rescoring remain local to each chain. See the [benchmark and
correctness checks](joint-decoding.md#paired-mtp-proposals).

## Independent media work

The following two-input screens used distinct synthetic activations and
identical weights. Both outputs matched separate calls byte for byte.
Two runs alternated order over twelve pairs each. Numbers include command
submission and completion but exclude assembling inputs and queue wait.

- **ASR first.** A two-row prototype of the 1,024 → 6,144 decoder gate/up
  step shared each weight read and preserved the step reduction tree.
  Two independent calls took 433 and 376 µs versus 232 and 194 µs paired
  (46–48% less time). The prefill branch has a different reduction order.
  Keep separate KV, positions, EOS, language, budget and stop state. Start
  with independently ready requests. [Transcription](../src/qwen-asr/transcriber.cpp)
  can carry history between chunks, so do not split dependent streams.
- **Fresh vision inputs.** Two independent QKV calls versus one call over
  concatenated packed rows saved 46–47% at 32 or 64 patches per image,
  11–13% at 300, 4–6% at 1,200 and 2.5–2.9% at 2,048. Start with small
  compatible unique misses in [projection_batch.cpp](../src/qwen-vl/projection_batch.cpp).
  Preserve ordered leases and publish only after every miss succeeds. The
  [tower](../src/qwen-vl/tower.cpp) must segment attention and reset spatial
  coordinates per image. Benchmark duplicate hits and one-image controls.

The [ASR follow-up](../src/qwen-asr/README.md#independent-decoder-batching)
measured full transcription with two independent requests. Aggregate audio
throughput rose 42.1% for two JFK clips and 14.9% for JFK plus a shorter
Chinese clip. The [vision follow-up](../src/qwen-vl/pipeline.md#fresh-image-batching)
now groups small, unique misses within a prompt. Preparing two fresh 128×128
images took 33.3 ms together versus 51.1 ms separately. The NVFP4 comparison
confirmed faster image preparation but showed no consistent gain over a full
40-token reply.
