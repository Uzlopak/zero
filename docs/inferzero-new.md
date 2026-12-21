# Inferzero ideas for zero

Source survey: 2026-12-20, inferzero checkout `822d6d6d`. This note compares
its current sources and recorded results with zero's current code; it is not a
new benchmark or implementation. The older [cross-engine survey](others.md)
contains useful background, but its inferzero status table was checked on
2026-12-13 and does not include subsequent changes. References to inferzero
below point to the neighboring `~/workspace/inferzero` checkout.

The main target is Qwen4-35B-A3B on an Arc 140T with all experts resident,
Level Zero, and zero's hand-kept Xe assembly. Inferzero uses a different
runner and OpenCL kernels compiled for the driver. Its `fast` and `precise`
paths, weight formats, prompt chunk sizes, cache placement and benchmarks do
not necessarily match zero. An inferzero improvement, including one measured
on a 140T, is evidence for an experiment, not evidence that the same change
will improve zero. Its bit-identical checks compare inferzero paths; zero must
compare with its own current behavior and independent reference.

New or lower precision, changed attention selection, altered model arithmetic
and other approximation require explicit user agreement. Per-token model work,
including draft preparation, acceptance and sampling, stays on the GPU. Keep
subgroup size, GRFs, hardware execution width, host dispatch and shader lane
mapping consistent, and verify zero spills and fills.

## Priorities

| Priority | Candidate | Evidence and scope | Relationship to zero |
| --- | --- | --- | --- |
| 1 | Audit speculative GDN preparation / saved-state traffic | 140T, Qwen4 MTP: 19.03 → 20.22 tok/s (+6.3%) | Zero already defers updates and writes commit inputs; two initial trials did not show a gain |
| 2 | HC mix / normalization / packing fusion | 140T, Qwen4 PP4096: +14.6% fast, +6.1% precise for inferzero's two steps | Zero has several related fusions; identify remaining passes rather than duplicating them |
| 3 | Reduce QSA radix histogram contention | 125H, long context: selection −55%; reported generation +1.7% | Zero's parallel bin search was already screened without a model-level gain; run aggregation remains untested |
| 4 | Wider prefill reuse across chunks or a layer-major segment | 125H, resident IQ2_XXS, ~10.5K prompt: +1.5%, extra memory | Zero processes chunks and already groups experts; architecture and exactness need study |
| 5 | Verify-row projection geometry, stacking and expert-down reuse | 125H and A770 results, model- and mode-dependent | Zero already has multi-row kernels and selected stacked projections |
| 6 | Safe barrier reduction for independent launches | A770 recorded lists, Qwen4 +1.3–2.9% in cited modes | Zero already records whole lists and sometimes omits barriers; dependency audit first |
| 7 | DFlash2 / MTP adaptive fallback with periodic probes | Earlier inferzero measurements on other Qwen workloads | Both drafters exist but are currently alternatives in zero |
| 8 | Wide cooperative copies and load-ahead in expert kernels | 125H per-kernel improvements, mixed or unproven end-to-end | Zero's weight layout and direct decode differ materially |
| 9 | Quantify engram I/O and, if justified, warm its file cache | B70 cold-row wait reduced; 125H did not show a gain | Zero reads engram rows on demand and overlaps some reads |
| 10 | Audit attention, occupancy and GEMM limits using hardware-specific evidence | Inferzero's 140T roofline and negative results | Zero has extensive current 140T tuning; use to identify gaps, not to reset defaults |

## 1. QSA radix selection: reduce hot-bin atomics

Inferzero's [`ARC_QSA_SCAN` change](../../inferzero/docs/before-after.md)
addresses contention in four-pass radix selection. For each pass, a thread
counts runs of the same histogram bin locally and emits one atomic update per
run. The work-group searches histogram bins in parallel rather than leaving the
search to one thread. The threshold and the tie policy are kept unchanged.

On a Core Ultra 5 125H, Qwen4 UD-IQ4_XS fast, after a 29,284-token prompt,
64-token generation, inferzero reports `qsa_select` 68.67 / 67.97 ms down to
30.88 / 30.46 ms over off/on/on/off runs. Reported generation moved from
16.50 to 16.79 tok/s (+1.7%); logits matched in the cited checks. The per-kernel
numbers are profiled and the GPU is not the 140T, so neither the selection nor
the end-to-end gain is a zero result.

This candidate is unusually concrete in zero: [qsa_select.cl](../shaders/qwen4/attn/qsa_select.cl)
also makes a shared atomic increment for each matching key and has lane zero
walk 256 bins. It already parallelizes the later placement of selected cells,
so the proposed target is the **histogram construction and threshold search**,
not the output scan. The source of truth for a change is the associated Xe
assembly; do not regenerate its assembly from a binary.

Investigate contention and actual time at 2K, 4K, 8K, 16K and longer contexts,
for single decode and multi-row verification. Candidate designs include
per-lane run aggregation and a parallel suffix-count scan; measure the extra
registers, SLM, synchronization and instruction overhead. Uniform or
short-context inputs may make the old path faster. Preserve unsigned key
mapping, `-0` and NaN handling, four-pass threshold calculation, lower-index
tie breaking, sorted cell order and the unfinished tail. Tests should include
all-equal and heavily clustered keys, ties around the cutoff, zeros, nonfinite
inputs, incomplete blocks, width and guard boundaries, and all supported
verification rows. Compare the selected indices byte for byte with the CPU
reference and current kernel before comparing logits and throughput.

Zero has since tested a parallel rank search and alternative bin walks on the
140T. Isolated selection improved, but the measured full-model long-context
generation and prefill did not. See the [follow-up](performance-investigation.md#long-context-follow-up-on-arc-140t).
Inferzero's run aggregation is a separate, untested candidate; the search
result alone is not a reason to promote it.

## 2. Speculative GDN: saved rows, gates and commit

### Zero audit and MTP trace

The packed verifier projects QKV and alpha directly into per-layer retained
scratch, and `conv` writes its output directly into retained scratch. It uses
`gdn_rates` for both rate projections when available. Deferred `gdn` computes
softplus, decay and beta in the recurrence and saves one delta per value row;
there is no separate gate launch or set of four buffer copies to remove. The
joint verifier retains the same inputs, partitioned by sequence. See
[prefill recording](../src/runner/prefill_record.cpp),
[deferred commit](../src/speculation/verify_record.cpp) and
[joint state recording](../src/speculation/verify_joint_states.cpp).

After the host knows the accepted prefix, a separate recorded commit batch
updates convolution history with `conv_commit` and recurrent memory with
`gdn_accept`. These dispatches are recorded without waits between them; their
outputs are independent. `gdn_accept` reads the saved convolution keys, alpha
and deltas, recomputes decay and replays the accepted state updates. It reads
and writes the persistent state once per commit. Saving all intermediate
states would avoid replay but multiply the state storage by verification width;
it is not equivalent to eliminating a copy.

One diagnostic run on Arc 140T used the existing `build/zero`, Qwen4-35B-A3B
UD-IQ4_XS, BF16 engram, NVFP4 KV, resident experts, MTP width at most 3,
greedy code prompt and 64 output tokens. Decode tracing covered 63 tokens:
45 of 56 proposals were accepted, with 1,978 ms reported GPU time and
2,063 ms wall time. `gdn_accept` accounted for 45.94 ms (2.3% of reported
GPU time), `conv_commit` 6.17 ms (0.3%), `gdn` 29.21 ms (1.5%), and
`gdn_rates` 11.38 ms (0.6%). These are profiled dispatch totals from one
short prompt, not unprofiled throughput or a speedup. The working tree had
uncommitted changes and the existing binary was not rebuilt for this audit.

The concrete candidate is to retain the already computed per-token, per-head
decay for the commit, instead of recalculating it per value row in
`gdn_accept`. This adds a retained buffer and a write during verification;
it does not remove recurrent state replay. First establish a unique writer
and preserve the exact decay bits produced by the installed assembly, including
the arithmetic sequence and rounding. Compare the extra write and reads,
register pressure and synchronization against the existing recomputation.
Check accepted-prefix state byte for byte, including joint sequences and
successive windows, then measure unprofiled MTP and DFlash2 generation as
well as PP and TG. The 2.3% profile share is a ceiling on eliminating that
dispatch in this one trace, not an estimate of the candidate's gain.

A saved-decay prototype passed the deferred-state test for every accepted
prefix in the exercised widths and the 16-key-head model shape. In four
unprofiled MTP launches on `prompts/bench-code.txt`, control, candidate,
candidate, control, each with a warmup and three 128-token samples, mean
decode rates were 38.31, 38.78, 37.63 and 39.92 tokens/s respectively.
All samples produced identical token IDs and accepted 92 of 108 drafts;
JSON reported resident experts and profiling disabled. The candidate's
apparent change is not distinguishable from run variation, so it was removed
from the production path. Its sources and raw JSON are under
`build/gdn-saved-trial/` and `build/gdn-{control,candidate}-*.json`; these
are local build artifacts, not checked-in results. The prototype was not
screened on DFlash2 or accepted as a performance improvement.

A second trial kept the original ABI and hand-edited `gdn_accept` to mask
the head index when there are 16 key heads, retaining the general remainder
for other shapes. The state fixture passed both paths, including every
accepted prefix for the model shape, and the assembly check passed. The same
unprofiled MTP comparison gave 39.00, 37.76, 36.16 and 37.80 decode
tokens/s in control, candidate, candidate, control order. Tokens and
acceptance matched across samples. This does not establish a gain, so the
original assembly remains in use. Raw samples are in
`build/gdn-mask-{control,candidate}-*.json`.

Inferzero's [`ARC_GDN_SPEC_FUSE`](../../inferzero/zero/engine_qwen.h) makes the
GDN recurrence form gates during verification, writes projection and
convolution outputs directly into retained rows, and saves convolution history
as it updates. Its previous route launched a separate gate calculation and
copied four buffers per layer to support rejected drafts. In that engine a copy
also ended a recorded command-list segment, making the cost dependent on its
batching implementation. Batched passes retain copies of shared rows.

The most relevant result is from inferzero's [140T run](../../inferzero/docs/before-after.md):
Linux, Qwen4 UD-Q4_K_XL precise, MTP, code prompt and 128 generated tokens,
off/on/on/off: 19.00 / 20.25 / 20.19 / 19.06 tok/s, 19.03 → 20.22 (+6.3%).
All runs had 125 proposals, 74 accepted and 53 passes, with the same output.
That is one workload and a different model format. Earlier A770 results were
larger with that engine's recorded-list batching; the 125H with batching off
was essentially flat. Neither result identifies zero's savings.

Zero already takes a different approach. Its [verification path](../src/speculation/verify_record.cpp)
retains the data needed by `conv_commit` and `gdn_accept`, and its
[joint path](../src/speculation/verify_joint_states.cpp) keeps per-sequence
state. The [state test](../src/runner/tokens_test.cpp) checks deferred updates
against sequential execution. Therefore do not assume there are four equivalent
copies to eliminate. Trace production verify and commit dispatches, their
buffers, bytes transferred, wait points and wall/GPU time first. Look for an
intermediate which can be written directly in the existing layout or a gate
calculation that can be folded without changing rounding or register pressure.
The current GDN path already computes some gates in the recurrence; verify
actual inputs and outputs before claiming a missing fusion.

Any candidate must leave rejected rows out of both recurrent memory and
convolution history. Compare all accepted-prefix lengths, zero accepted,
full acceptance, repeated rejection, successive windows, MTP and DFlash2,
plain and joint sequences, and sparse-attention boundaries. Check final
persistent state byte for byte and next logits, not just output text. Profile
separately, then use repeated unprofiled end-to-end MTP and DFlash2 runs.

## 3. HC combine, norm, mix and activation preparation

Inferzero's `ARC_HC_UPMIX` combines the HC up projection and gated mean;
`ARC_HC_CNORM` combines residual addition, next normalization and activation
preparation, avoiding a stored normalized-stream intermediate where the next
mixer can reconstruct it. Its [140T Qwen4 UD-Q4_K_XL PP4096 runs](../../inferzero/docs/before-after.md)
reported 563.5 → 646.1 tok/s (+14.6%) fast and 293.4 → 311.4 (+6.1%) precise,
with matching inferzero logits. On a B580 the first precise version differed
because of compiler contraction in a rounding-residual calculation; preserving
the intermediate fixed the mismatch. That is a useful warning that algebraic
fusion alone does not establish exactness.

Zero already includes [HC up and mix and HC combine and pack](simd8-performance.md),
including a 32-token up/mix tile and residual/next-norm packing. It also has
fused MoE/HC work and separate verify paths. Build a current per-mode ledger:
which kernels read or write each residual stream, norm, gate, activation and
scratch buffer; which paths already fuse them; bytes and time per call. Check
plain decode, prefill, exact-prefix and speculative/joint verification
separately. Inferzero's whole-engine gain is not a prediction for these paths.

Inferzero also fuses one-token mixed-row activation preparation into its
`hc_up1` (`ARC_HC_UP1_QUANT`). The 125H reported combined mixer-plus-preparation
time −6.4% and noisy end-to-end generation +1.8%; B70 +1.1% after 16K. In zero,
consider folding an **already existing** packing step only when the exact
values, scaling, rounding, layout and consumer order remain unchanged. Do not
introduce a new quantization. Compare intermediate values and final logits,
include the engram boundary and last partial tile, and check occupancy as well
as full PP/TG. A larger fused kernel may increase register or SLM pressure.

## 4. Layer-major prefill and expert reuse across chunks

Inferzero's [`ARC_MOE_SEG`](../../inferzero/zero/engine_moe_seg.h) runs multiple
chunks through one layer as a segment and decodes each routed expert's gate/up
weights once for that segment. With all experts cached, a 125H, Qwen4
UD-IQ2_XXS and a 10,540-token prompt (two 4,096-token chunks plus 2,348), the
reported A/B/B/A time to first token was 27,473 / 27,482 ms off versus
27,061 / 27,085 ms on: 383.6 → 389.4 tok/s (+1.5%). Decode work fell 18% in
a separate profile. It used 95 MiB extra in fast mode and 168 MiB in precise
mode; logits matched. Inferzero does not take this path with a partial expert
cache, because later routes can evict an earlier chunk's needed weights.

Zero already uses grouped expert processing within a prefill chunk, and its
[prompt runner](../src/runner/prompt.cpp) and server support chunking, cache
checkpoints and yields. Determine the real weight traffic per chunk and whether
its direct packed-weight kernels have a reusable decode stage analogous to
inferzero's. A layer-major strategy might instead share weight reads across
chunks, but requires holding more residuals, routes and state; the memory and
compute trade is different. The older [survey](others.md) notes a 1,024-token
chunk and no layer-major segment at its 2026-12-13 review; recheck current
behavior before relying on that historical statement.

Preserve token order through DeltaNet, causal attention and PLE history, plus
checkpoint boundaries, cancellation and server fairness. Distinct sequences
and independent prompts need isolated state; batching them is a separate idea
in [the Strata survey](strata-new.md). Measure long prompt TTFT, PP, peak and
resident memory, checkpoint cost and any delay imposed on active decode.
Include a short-prompt control and exact state/logit comparisons across segment
and chunk boundaries. Always use fully resident experts for acceptance.

## 5. Verify-row projections and expert down

Inferzero has several distinct ideas that use more work per loaded weight:

- **Stack related verification projections.** `ARC_MT_STACK` writes results
  from the router and shared gate/up, or GDN QKV, z and gates, from fewer
  multi-row GEMV launches. On two A770s, Qwen4 MTP code/story improved 2.3–5.5%
  depending on mode; no 140T result was cited. Tensor-split layouts have
  exclusions, and other models showed smaller gains.
- **Tune output rows per subgroup.** On the 125H, changing short multi-row
  dense GEMVs from one to two rows per subgroup improved the cited precise MTP
  run by 3.9%, with matching logits; four rows regressed. Its Q4_K expert-down
  8-row form improved the isolated kernel by 15% and fast MTP by 2.2% on the
  same laptop. These are not measurements of the 140T.
- **Tune prefill tiles per projection.** A 140T kernel kit on Qwen4 UD-Q4_K_XL
  reported some 32-token W8 tiles 7–12% faster than 16-token tiles, while other
  equal-sized projections regressed. Inferzero estimated about 1.4% of prompt
  time; the source said an end-to-end owner comparison was still pending.

Zero already has multi-row verification, grouped routed experts and some
adjacent GDN projections recorded together; its [decode performance notes](decode-performance.md)
and [SIMD8 notes](simd8-performance.md) document several of these optimizations.
Map each candidate to the actual projection and current dispatch instead of
assuming an additional fusion is absent. For each changed projection check
weight layout, valid/padded rows, independent destinations and identical
accumulation order. Benchmark gate/up and down separately, with actual model
shapes and verify widths, then confirm end-to-end PP/TG and speculative
throughput. Wider per-thread work can lower occupancy or spill even if it saves
weight reads.

## 6. Independent launches and Level Zero barriers

Inferzero's opt-in [`ARC_ZE_UNORDERED`](../../inferzero/zero/clrt.h) explicitly
groups launches whose inputs are ready and whose outputs do not overlap; it
omits barriers *within* such groups and synchronizes at their boundaries. Its
newer change supports these groups inside recorded batches. On A770 Windows
runs it reported Qwen4 gains of about 1.3–2.9%, depending on mode and card
count, with the cited logits equal. It is not a 140T measurement, and the
application explicitly declares dependencies rather than inferring them.

Zero already records [Level Zero batches](../src/ze/batch.cpp), has calls that
omit waits between independent operations, and reported a benefit from a
single command list in [decode performance](decode-performance.md). Inspect
its actual barrier placement before adding a new unordered mode. A safe audit
should list producer/consumer ranges, aliased views, indirect arguments,
sequence-local scratch, command-list and host visibility requirements. Only
remove a barrier when all readers and writers are proven independent, including
across replays, partial batches, expert-cache events and failures. Do not
replace host-scope flushes needed for device-written indirect arguments with a
plain barrier merely to reduce count.

Test deliberately delayed producers and concurrent independent launches,
repeated graph replay, mixed widths and failure handling on the actual driver.
Bitwise tests and absence of races are prerequisites. Measure a timeline for
idle gaps and overlap, then unprofiled throughput; fewer launches or barriers
alone are not proof of a gain.

## 7. Adaptive choice between DFlash2 and MTP

Inferzero's earlier implementation falls back from DFlash2 to MTP on poor
recent acceptance and periodically probes DFlash2 again. The earlier
[comparison](others.md) and [drafting notes](dflash2-others.md) identify this
as an open idea in zero. Zero already has DFlash2, MTP, adaptive DFlash2 width
and GPU n-gram lookup; [its DFlash2 path](../src/speculation/dflash.cpp) uses
the block drafter in place of MTP. A previous simple guard between drafting
and plain decode was tried and rejected, so a new policy needs evidence beyond
acceptance counts.

Investigate the cost of loading both drafters and keeping each one's state and
taps current when it is inactive. Compare milliseconds per emitted token,
including state catch-up, probes, target verification, engram I/O and memory,
not merely drafts accepted. Define deterministic switching, minimum sample
counts, hysteresis, probe cadence and reset behavior per sequence. Retain the
GPU execution contract and existing seeded sampling, grammar and acceptance
semantics. Test long transitions, rejected suffixes, context limits, slot
recycling and cold-to-warm behavior. Measure code, structured output, prose and
high-temperature traffic against each fixed drafter and plain decoding. Report
memory shortfall rather than streaming experts for the benchmark.

## 8. Expert memory instructions and load scheduling

Inferzero's December 20 `decode_w8_sl` change copies 16 bytes rather than four
per work-item per iteration when staging certain raw superblock rows into
local memory. On a 125H Qwen4 UD-IQ4_XS profiled prompt, its IQ4_XS gate/up
weight-decode component fell from 707.8 to 524.0 ms, but total prompt results
were within run-to-run drift. Applying analogous larger loads to its different
row-per-item path was slower, 487 → 536 ms. Other cards were not measured.

Inferzero also unrolls and issues one-token expert loads ahead of arithmetic
(`ARC_MOE_T1_AHEAD`), reporting on the 125H about −4% gate/up, −6.3% down and
+1.0% generation. B70 outcomes depended on the weight format and projection.
Its B70/Xe3 prefill tile work likewise shows that load-ahead, tile shape and GRF
choices are device- and projection-specific.

Zero's [IQ4_XS assembly](../shaders/qwen4/moe/moe_iq4xs/.text.moe_iq4xs.asm)
and [prefill tuning](simd8-performance.md) already decode packed weights with
a local codebook and reuse activations; they do not necessarily stage raw rows
in the same form as inferzero. Inspect current message widths, alignment,
cache behavior, outstanding reads, barriers and time before copying the idea.
Any 16-byte operation must be legal for every tail and layout. Follow the
repository's packed-SLM lane/bank comments and mapping rules. Maintain exact
output order and benchmark both PP and TG; a weight-decode microbenchmark can
improve without a model-level gain.

## 9. Engram file-cache warming

Inferzero's [`ARC_PLE_WARM`](../../inferzero/zero/engine_flashnext.h) reads the
engram table sequentially at background I/O priority after loading, subject to
an available-memory rule. Its B70 example spent 1,566 ms on cold engram rows
versus 16 ms for repeated text. On the 125H the table did not remain cached
well enough to produce a reliable gain. The source's example table is 11.5 GB
IQ4_NL; zero's supported Q8_0 and BF16 tables have different sizes and memory
pressure.

Zero already reads rows on demand and overlaps some reads with GPU work. First
measure row-read latency, cache hit behavior, TTFT and TG for fresh prompts
with model weights already resident. Distinguish cold image/prompt inputs from
cold model loading. If cold table reads are material and there is sufficient
reclaimable memory, a bounded, cancellable sequential warming experiment could
be evaluated. Account for competition with resident weights, checkpoint cache,
other processes, storage bandwidth, shutdown and cgroup limits. Warming must
not evict model weights or change which rows are read. Compare against normal
OS caching and report cases where the extra read hurts.

## 10. Resource analysis, calibration and negative evidence

Inferzero's [kernel limits](../../inferzero/docs/kernel-limits.md) and
[Xe tuning](../../inferzero/docs/xe2-tuning.md) provide a useful method: group
kernels by measured bandwidth, insufficient parallel work, memory latency or
instruction issue; compare projection throughput to a measured device ceiling;
then choose a target large enough to affect the whole run. Its 140T 128-versus-256
GRF observations show why spill-free code can still lose occupancy. Zero
already records per-dispatch resources and has a substantial
[140T tuning history](simd8-performance.md); use its own current profiles and
unprofiled measurements, not historical totals from another engine.

Inferzero recently found a cold-start XMX speed check on a 140V occasionally
selected the wrong route; untimed warmup before comparing fixed alternatives
reduced that issue. If zero ever adds runtime calibration, include warmup,
repeatability, bounded startup cost, stable tie handling and a way to inspect
the selected route. This is not a reason to add calibration by itself.

Negative results from the earlier inferzero survey remain useful hypotheses to
avoid retrying blindly: some Q/K local staging, attention prefetch, larger
attention tiles, expert fusion and register-shuffle lookup variants lost or
spilled; the older drafting guard gained nothing in zero. Recent inferzero
results also show that larger raw copies, four-row GEMVs, head-specific GDN
forms and large expert tiles can lose depending on the path. Do not treat any
of these as universal prohibitions: record the shape, device, exactness and
current implementation before revisiting.

## Speech and vision observations

Inferzero's [Qwen3-ASR notes](../../inferzero/docs/qwen3-asr.md) describe
parallel decoding of independently split long recordings: its 20:49 example
improved from 194.9 to 136.2 seconds with four slots on a 125H, at substantial
additional KV memory. This uses Qwen3-ASR 1.7B Q8_0 and a different input and
engine; it is not a comparison with zero's 0.6B safetensors model. Zero's
[ASR documentation](../src/qwen-asr/README.md) already covers its GPU pipeline
and segmentation work. Independent segment batching is worth investigating
only for long-audio throughput and only after checking split boundaries,
transcript order, language/context behavior, memory budget and the current
streaming implementation. It must not be presented as an exact streaming or
word-timestamp feature.

Inferzero's image-encoder and attention work spans other architectures, often
with changed precision or KL-based checks. Zero already has a native Qwen4
vision tower and extensive per-kernel experiments. Compare operation geometry
and existing traces before considering an exact scheduling or data-layout idea;
do not assume other models' XMX timings or quantization transfer.

## Acceptance and measurement

Before implementation, identify the production baseline, target shape and
expected scope. Write colocated tests first and use red–green–refactor. For GPU
changes compare outputs, all relevant persistent states and next-step logits
with the current path, and use independent references where appropriate.
Exercise empty, partial, boundary, rejection and multi-sequence cases. Verify
subgroup mapping, dispatch ABI, register use, no spills/fills and assembly-byte
checks. Run CMake build and ctest gates from the repository root.

For performance, use the same harness, inputs, model, engram, flags, warmups
and timing settings on baseline and candidate. Run GPU jobs serially. Use
separate profiling runs to locate costs and screen candidates, then accept only
on repeated **unprofiled** `zero bench` prompt and generation throughput. Use
`--expert-cache-max-slots 0` and verify JSON reports
`runtime.max_expert_cache_slots_per_layer` as 0 and
`runtime.expert_cache_file` as null. For concurrency or speech changes, add a
representative end-to-end benchmark with request latency and memory as well as
throughput. If the resident model does not fit, report the shortfall. Record
neutral and negative results and do not infer a 140T speedup from another GPU.
