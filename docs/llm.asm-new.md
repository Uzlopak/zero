# llm.asm ideas for zero

Source survey: 2026-12-20, local llm.asm checkout `59a1a82`. This is a source
and documentation review, not a new experiment or a measured speedup for zero.
Source links below point to the neighboring `~/workspace/llm.asm` checkout.

llm.asm runs the same Qwen4-35B-A3B family using hand-assembled NVIDIA SM86 /
SM120 and AMD RDNA kernels. Its [target table](../../llm.asm/00-engine/README.md)
lists Intel Xe as unimplemented. Its machines, memory hierarchy, instructions,
execution width, model paths and numerical behavior differ from zero's Arc
140T Level Zero runner. Its [Qwen3.5 report](../../llm.asm/00-engine/kernels/sm86/qwen35-moe/REPORT.md)
is not a Qwen4 benchmark; its RTX 3090 Qwen4 numbers and RX 6600 numbers are
not Arc 140T speedups. The RX 6600 Qwen4 configuration described in its README
uses CPU experts for much of the model, so it is not comparable to zero's
resident-expert benchmark.

The local checkout's [MITNC-1.0 license](../../llm.asm/LICENSE) has special
conditions, including notice and flow-down terms for copies, substantial
portions and derivative work, and an exclusion concerning Anthropic. This note
identifies techniques and links to the source; it does not incorporate source
code. Before copying code or creating a derivative, review the applicable
license terms and compatibility with zero. This is a practical licensing
checkpoint, not a legal conclusion about any particular implementation.

Transfer only ideas that preserve zero's established results and contracts.
The 140T executes SIMD8 natively; logical subgroup size remains a per-kernel
choice. New quantization, lower-precision state, approximate model calculations
and other numerics changes require explicit user agreement. Per-token model
work, including embedding, sampling, draft preparation and acceptance, stays
on the GPU. Use zero's hand-kept Xe assembly and never regenerate source
assembly from a binary.

## Shortlist

| Priority | Candidate | Source observation | Relationship to zero |
| --- | --- | --- | --- |
| 1 | QSA radix selection with subgroup-private histograms and uniform-bin shortcut | RDNA2 kernel keeps scores in registers and uses private histograms | Zero's selector uses a shared histogram and lane-zero bin walk |
| 2 | Static/dynamic Xe assembly hazard auditing | SM86 toolchain checks dependencies, waits and paths in addition to byte assembly | Zero checks assembly-byte equivalence, resources and functional results |
| 3 | Pipeline expert weight/header/activation loads | SM86 IQ4_XS gate/up and Q5_K GEMV keep several independent loads in flight | Zero already has paired lookup, interleaved weight layouts and scheduled prefetch |
| 4 | IQ4_XS scale bit construction and exact integer-to-float conversion | SM120 path folds packed high/low scale bits into a floating-point bias | Zero extracts exact scale bits; compare actual Xe instruction cost |
| 5 | Reuse activations in fused MoE gate/up and grouped prefill | SM86 fuses gate/up and SwiGLU, with shared gathers and compact expert tiles | Zero already uses fused expert paths and grouped routing |
| 6 | Overlap GPU decode with token delivery | Optional one-step-ahead greedy serving path fences before a command or cancellation | Zero has joint scheduling and asynchronous I/O, but needs a critical-path audit |
| 7 | Tune attention load concurrency and split geometry | RDNA2 prefetches V loads; NVIDIA has split attention and an ordered merge | Zero already has split QSA and several reuse/packing variants |
| 8 | Stream-K and partial-tile correctness checks | A recent SM86 fix masks both operands of unpaired tails | Apply the test pattern to zero's tiled kernels, without adopting a new reduction order |
| 9 | GPU sampling fast-path boundary checks | Its opt-in top-2 path detects uncertain numerical boundaries | Zero already samples on GPU and supports richer filters |
| 10 | Use its per-layer diagnostics to find model discrepancies | The RDNA2 backend dumps per-layer tensors and compares against a separate reference | Zero already has per-kernel and CPU-reference checks |

## 1. QSA threshold selection: private histograms and uniform buckets

The RDNA2 [QSA selection generator](../../llm.asm/00-engine/kernels/gfx1032/tools/gen_qsasel.py)
describes a four-pass radix selection over nonnegative score bits. It loads a
bounded set of scores into registers once, uses wave-private local-memory
histograms, recognizes uniform buckets, and emits selected blocks in original
block order. Its stated geometry is one 256-thread group, wave32, up to 32,768
pooled scores and a 200-VGPR allocation. Those limits and wave instructions
are AMD-specific.

Zero's [QSA selector](../shaders/qwen4/attn/qsa_select.cl) uses one SIMD8
128-work-item group per token, a shared 256-bin histogram per pass, atomic
increments for scores matching the prefix, and a lane-zero threshold search.
It already preserves ascending block order and lower-block tie priority. This
is the clearest potential new algorithmic lead. The related inferzero
[histogram aggregation idea](inferzero-new.md) uses run aggregation and a
parallel bin search; private histograms are another candidate to measure.

Investigate separate pieces rather than combining them blindly:

1. **Private bins.** Partition counts by logical subgroup or a smaller number
   of groups, then sum them before choosing a digit. Fewer contended atomics
   cost more SLM, initialization, reads and a reduction. Size SLM for the
   actual number of logical subgroups and verify bank layout.
2. **Uniform-bin fast path.** If the currently eligible keys all have the
   same next digit, update the prefix without building a general histogram.
   The test itself must be cheaper than contention on realistic scores and
   must handle the final pass and all-equal inputs.
3. **Keep scores resident.** Cache some scores in registers across radix
   passes only where the actual visible range and register budget fit; a
   200-VGPR AMD design cannot be assumed suitable for 128/256-GRF Xe. For
   longer contexts use a bounded streaming fallback.
4. **Parallel threshold search.** Reduce or scan bins while retaining the
   exact rank, threshold and remaining tie count. This overlaps the inferzero
   candidate and should be compared independently.

Keep zero's key interpretation, NaN and signed-zero behavior, lower-index
tie selection, ordered cells, unfinished four-token tail, capacity checks and
all per-row visibility. Test all-equal and clustered scores, nonfinite values,
cutoff ties, partial blocks, the 2,048-cell transition, maximum contexts and
multi-row verification against the independent CPU reference and the current
kernel. Measure score selection in a separate profile, then full unprofiled
PP/TG, especially at long context. Require the exact same selected cells and
no spills/fills.

## 2. Assembly dependency and hazard audits

llm.asm's [SASS toolchain](../../llm.asm/00-engine/tools/sass-toolchain/README.md)
separates byte-level assembly/disassembly checks from scheduling analysis.
Its static audit reports possible dependency, scoreboard, register-bundle and
bank-conflict sites; its emulator follows executed paths and checks variable
latencies, waits, masked lanes and memory-source register lifetimes. Findings
have different severity, and its documentation says static estimates do not
prove runtime behavior. Recent fixes add waits for a Qwen4 PLE clamp and for
unpaired stream-K tails, demonstrating why numeric tests on a small set of
inputs and binary round-trips are not a complete scheduling audit.

Zero's [assembly check](../scripts/check_ze_asm.sh) verifies that removing
comments does not change assembled bytes. Its tests also check outputs,
subgroup sizes, resources and spills. Those checks do not claim to model every
Xe instruction dependency. A **separate** Xe-aware audit or instrumented
emulator could be valuable for hand-edited assembly, provided its instruction
semantics and dependency rules are grounded in the actual target and driver.

A staged, independently implemented investigation:

- Inventory the Intel assembly instructions and dependency-control fields
  used by zero, and distinguish documented semantics from assumptions or
  inferred latencies. Do not copy SM86 scoreboard rules to Xe.
- Start with a conservative static check for invalid operand ranges, malformed
  branch targets and obvious register lifetimes; report unsupported
  instructions explicitly. Model send-response and source-register reuse only
  when their Xe dependencies are understood.
- If a dynamic interpreter is worthwhile, implement a small instruction subset
  and run real assembled kernels on adversarial small fixtures. Compare against
  independent CPU reference and GPU results. Emulation is not a substitute for
  real-device stress, cache visibility or full numerical behavior.
- Include intentionally hazardous fixtures, divergent/masked paths,
  consecutive dispatches, alternate execution orders and scratch reuse. Keep
  the script implementation in shell or compiled C++, as required by zero's
  repository rules.

A correctness tool should state its coverage and unknowns. Do not claim a
kernel is hazard-free merely because an incomplete analysis emits no warning.

## 3. Expert gate/up: load scheduling and exact scale conversion

The SM86/SM120 [IQ4_XS gate/up kernel](../../llm.asm/00-engine/kernels/sm86/qwen35-moe/kernels_qwen4.asm)
uses the same activation for the gate and up projections, retains packed block
headers for their lifetime, and in an SM120 variant pipelines four groups of
activation and nibble loads before consuming/refilling each slot. This is
useful as a dependency and register-lifetime diagram, not a directly portable
32-lane schedule.

One exact bit-manipulation detail is worth testing against zero's current
instructions. An IQ4_XS sub-block scale is an unsigned six-bit integer `s`
from packed low and high fields, interpreted as `s - 32`. In the cited path,
the extracted bits are combined with the FP32 encoding of `2^23`; because
all integers from `2^23` through `2^23 + 63` are exactly representable, viewing
that pattern as a float and subtracting `2^23 + 32` yields `float(s - 32)`
exactly. This may replace an integer conversion on hardware where bit insertion
and subtraction are cheaper. It is not a different quantization. It only
preserves the full result if the subsequent multiplication by the original
block scale and all accumulations occur in exactly the same order as before.

Zero's [IQ4_XS path](../shaders/qwen4/moe/moe_iq4xs.cl) already shares each
activation across eight rows and gate/up, interleaves weights at load, and uses
a local table of two decoded values per byte. Its actual assembly may have
more specialized scheduling than the baseline `.cl`. Inspect the current
assembly before proposing either the scale trick or another pipeline. Measure
instruction count, register pressure, send dependencies, occupied threads and
projection time on real layer shapes. Zero's [decode report](decode-performance.md)
records earlier prefetch changes that did not win; a longer pipeline is not a
presumed improvement.

Exercise all 64 packed scale values, every nibble and sign, FP16 scale
endpoints, zero and nonfinite cases accepted by the existing format contract,
partial row groups and separate gate/up blocks. Compare decoded values and
full per-row results bitwise with zero's current path and independent oracle.
For SLM packing, preserve the repository's comments and lane/word/bank mapping.

## 4. Packed weight layout and reuse

The RDNA2 [engine notes](../../llm.asm/00-engine/kernels/gfx1032/README.md)
describe load-time layouts with separate Q8_0 scales, reorganized K-quant
nibble panels and unpacked IQ4_XS scale bytes. Their stated purpose is aligned
vector loads and fewer repeated decode operations. The exact byte layout and
alignment issues are particular to that driver and architecture; some layouts
also consume more storage than the GGUF representation.

Zero already repacks or interleaves supported weights at upload and documents
its own [paired-codebook and exact packed-integer identities](simd8-performance.md).
Its earlier Q8/FP16 integer construction already uses a related bias technique,
so the source's FP16 magic-bias conversion is not a new standalone idea.
Compare the *actual* per-projection bytes, cache lines, instruction count and
repack cost for a specific remaining bottleneck. A lossless rearrangement of
existing stored weight values is a candidate; additional quantization is not.
Include startup time, peak unified RAM, all formats used by the target model,
validated offsets and block tails. Preserve bit-identical output and the
Q4_K decoder's offset/scale/nibble/index-unit comments.

## 5. Grouped expert projection and routed accumulation

The SM86 [Qwen3.5 implementation report](../../llm.asm/00-engine/kernels/sm86/qwen35-moe/REPORT.md)
describes compacting occupied expert tiles, sharing gathered activations
between gate and up, fusing SwiGLU before the store and adding expert outputs
in top-k rank order. It reports 35B pp512 grouped gate/up 28.568 → 21.512 ms
and down 16.078 → 12.257 ms between its two NVIDIA versions; these are
instrumented Qwen3.5 figures, not Qwen4 or 140T measurements. Its separate
Qwen4 IQ4_XS kernel also fuses gate/up and SwiGLU.

Zero already groups expert routes, shares activations, fuses gate/up and has
specialized paths for different token widths. Its [SIMD8 notes](simd8-performance.md)
describe those mechanisms and the route-order contract. Audit only remaining
redundant input gathers or temporary traffic for a particular width. Short
lists and sparse expert occupancy may prefer a different tile, but a general
larger tile can waste work or spill. Preserve each expert's output, routing
weights and the ordered final summation; algebraically combining the shared
expert, routed sum or SiLU can change rounding. Compare per-projection GPU
time and then both PP and TG with all experts resident.

## 6. Overlap one greedy decode with token delivery

The optional llm.asm [greedy pipe lookahead](../../llm.asm/00-engine/kernels/sm86/qwen35-moe/README.md)
submits the next greedy step while the CPU detokenizes and writes the current
token. It waits for the in-flight work before handling cancellation, EOF or a
new command; one step can be wasted on cancellation. Its documented path
excludes MTP and sampling. The source does not establish a zero performance
gain.

Zero already has a scheduler, multiple slots, GPU-selected tokens and some
I/O overlap. Trace the time from GPU completion through detokenization, stop
checking, emission and the next submission. Only consider lookahead if that
host gap is measurable and overlaps useful GPU work. Maintain correct behavior
for end-of-sequence, stop strings split across tokens, output limits, client
cancellation, grammar, error and session reuse. A prematurely executed token
must never become visible or be committed to a reused session after a stop;
ensure asynchronous buffers and snapshots survive until the fence. Include
slow and disconnected clients, multiple slots, exact visible token IDs and
finish reasons, and work wasted per cancellation. Compare inter-token latency
and total throughput with the current scheduler. Do not silently extend the
idea to sampled or speculative modes without proving their RNG and state
semantics.

## 7. Attention load pipeline and split/merge

An RDNA2 change in llm.asm explicitly keeps more value loads in flight in its
attention kernel. The SM86 report also describes splitting a long single query
across independent key stripes and merging per-stripe softmax partials. It
reports a 7.13× attention-stage comparison at 8,192 positions between that
FP16 split path and a different FP32 path on an RTX 3090; both the split and
the stored precision differ, so this is not an isolated split-K speedup.

Zero already has counted selected-cell lists, split QSA kernels and merge
paths for its existing KV formats. It also documents query/key reuse and
prefetch experiments. The portable question is whether a current kernel stalls
on value loads and can issue the next contiguous group earlier without
exceeding register/scoreboard capacity. Profile by selected length, run count,
KV representation and query width. Preserve the same selected cells, causal
mask, online-softmax update and merge order. A different partition or
rescaling tree can change bits even if the formula is equivalent; retain the
existing partition unless exact parity is demonstrated. Check empty segments,
partial tails, sparse and dense inputs, and long-context byte parity.

## 8. Tiled tails, barriers and last-use tests

llm.asm recently fixed an SM86 stream-K tail where *both* TF32 operands needed
masking, and its emulator tests vary CTA launch order to reveal incorrect
cross-tile assumptions. These are useful general test patterns. Zero's
prompt/verify kernels contain partial tiles, padded rows, packed halfwords and
conditional routes. An implementation should validate both sides of a masked
multiply: a zero or masked activation does not make an invalid weight read
safe, and vice versa.

For zero, exercise widths immediately below, at and above each tile boundary,
odd row counts, inactive routes, final K blocks, minimum and maximum context,
and nonzero sentinel data beyond valid ranges. Compare all output rows and
persistent state; guards must catch unintended loads or stores. For shared
scratch, test consecutive dispatches without clearing and alternative legal
workgroup orders where the test framework can express them. Verify SLM barriers
and host-visible event scopes separately from register dependency controls.
Do not change a reduction tree simply to mirror stream-K.

## 9. Sampling near numerical decision boundaries

llm.asm's optional [resident top-2 sampling](../../llm.asm/00-engine/kernels/sm86/qwen35-moe/README.md)
compares a fast FP32 device draw with an uncertainty region around the
cumulative probability boundary and returns a retry marker for its original
FP64 host sampler. This is limited to a particular top-2 configuration and
RNG. Zero already performs sampling on GPU and supports many combined
filters; its [sampling optimization notes](sampling-optimization.md) include
exact ordering, shortlist and boundary tests. A CPU per-token fallback would
conflict with zero's contract.

The transferable testing idea is to deliberately generate draws near a
threshold, where tiny arithmetic or ordering changes affect the selected
ID. Compare zero's current GPU sampler and independent reference at ties,
extreme temperatures, excluded tokens, filter boundaries, exact RNG state
and repeatable seeds. A GPU-only exact fallback might be investigated for a
measured specialized path, but must preserve zero's established sampling
semantics and is not justified by llm.asm's top-2 result alone.

## 10. Model-level diagnostics and traces

The RDNA2 Qwen4 backend offers a debug build that dumps per-layer values and
compares against an independently written reference. The SM86 toolchain also
records and compares launch traces without a GPU, in addition to GPU and
model tests. Zero already has an independent `qwen4_reference`, per-kernel
tests, production dispatch sharing and profiling. Useful additions would be
narrower diagnostic tools only where an existing failure is hard to localize:
for example, capture the first differing layer and the inputs/outputs of one
specific projection, or compare the sequence of recorded kernel names,
dimensions and dependencies across graph variants. Keep such traces separate
from performance runs and avoid treating agreement of greedy IDs as proof of
bit-identical logits or recurrent state.

llm.asm's report is also candid about unresolved reference differences on some
raw truncated Qwen3.5 prompts despite matching argmax. Preserve that distinction
when comparing engines: model revision, chat formatting, precision, tensor
layout, full logits and state all matter. Never infer zero correctness from an
external engine's token-only parity.

## Already covered or outside scope

- Zero already has GPU greedy selection and richer GPU sampling, paged KV
  growth, exact prefix/checkpoint handling, chunked prefill, MTP and DFlash2.
  llm.asm's optional paged Qwen4 path is documented as not supporting MTP or
  cross-request sharing, so it is not a direct replacement.
- The RDNA2 Qwen4 path runs some expert work on the CPU and uses discrete-VRAM
  cache strategies. Zero's per-token model work must remain on the GPU, and
  inference benchmarks must keep all experts resident.
- The optional WY DeltaNet tail and some tensor-core paths regroup floating
  point operations or use different precision. They require a separate
  numerics decision and cannot be adopted merely because they are faster on
  another GPU.
- NVIDIA SASS scoreboard numbers, AMD wave32/wave64 instructions, hardware
  barriers and memory-cache hints do not specify Intel Xe semantics. Use them
  to form hypotheses, then validate using the current Intel target.
- Bare-metal boot, network drivers and self-modifying SASS tooling are not
  needed to adapt the inference techniques above to zero's Level Zero runner.

## Evaluation and acceptance

Before implementation, identify the production baseline and the target model
shape. Write colocated tests first and use red–green–refactor. Compare candidate
outputs, intermediate values, persistent state and next-step logits against
zero's current path and independent CPU reference as appropriate. Validate
partial rows, tie ordering, cancellation, rollback, resource lifetimes,
subgroup and host/shader ABI, register use, zero spills/fills, and the
comment-stripped assembly-byte checks. Run the required CMake build and ctest
gates from the repository root.

Use the same model, engram, runtime options, prompts, harness, warmups and
timing settings for baseline and candidate. Run GPU jobs serially. Use
separate profiler runs to identify costs, and accept performance changes only
on repeated **unprofiled** `zero bench` prompt and generation throughput. Keep
all experts resident with `--expert-cache-max-slots 0`; verify JSON reports
`runtime.max_expert_cache_slots_per_layer` as 0 and
`runtime.expert_cache_file` as null. If the model does not fit, report the
memory shortfall. For serving changes also report latency, cancellation,
fairness and memory. Record negative and neutral results. An uncached image
benchmark uses a fresh image and prompt with weights already resident.
