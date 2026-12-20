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

1. Prioritize independent prompt segments. [Scheduled feeds](../src/serve/scheduler.hpp)
   currently own the prefill turn. Existing prefix reuse can skip matching
   rows, and yielding can admit decoding, but neither combines unrelated
   multi-token segments. Start with two ready, disjoint text segments and
   no delay for a lone request. Share projections and expert work while
   keeping each segment's positions, attention, recurrent state, PLE history,
   checkpoint boundaries and cancellation independent. Compare final logits,
   queue wait, first-token latency, decode gaps and memory against serial feeds.
2. Then batch MTP proposals at the same draft depth. The [joint runner](../src/runner/joint.cpp)
   builds proposals per participant, verifies together and follows accepted
   tokens per participant. The trace shows both proposal segments before the
   shared target. Preserve per-slot caps, acceptance, RNG draws and rollback.
   Test zero-draft peers, uneven acceptance and early exits.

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

These are isolated projection results. Full transcription, image encoding
and concurrent request speedups remain unmeasured.
