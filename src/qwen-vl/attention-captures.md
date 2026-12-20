# First-block attention captures

`vision_capture_attention` is a development-only executable linked to the pinned
mtmd build. It records each FP32 intermediate in its own evaluation callback,
before the graph allocator can reuse that storage. `projection` is selected by
the multiplication consuming `kqv_out-0`; `projection_bias` is the bias input
of `attn_out-0`. The capture test checks the two separately rounded additions.
The projection callback also captures its FP16 `[1152,1152]` weight. Its bytes
match across the two fixtures. The test does not establish that a native
attention kernel matches mtmd.

On the existing fixtures, the 500×500 PNG has merged grid 16×16 and the
640×488 newspaper has merged grid 20×15. A 1×1 RGB fixture resizes to a 3×3
merged grid. The respective large-fixture `input` captures
matched `block-proof/png.input.f32` and `block-proof/newspaper.input.f32`
byte for byte. Two captures per fixture matched byte for byte for all six
recorded intermediates, including projection and bias.

The reference graph casts K and V to FP16 before flash attention, then projects
and adds bias and the block input in separate operations. A separate PNG run
with `ONEDNN_VERBOSE=1` identifies the backend as oneDNN `ocl:micro:reusable`
SDPA with FP16 Q, K, V, scale and output. All captured `kqv_out` values on
both fixtures are exactly representable in FP16. The native attention kernels
match all three captures bit for bit; a conventional CPU softmax remains a
mathematical reference rather than a bitwise oracle. Verbose timing is diagnostic.

The row 6 input contract is merged patch order, FP32 QKV `[P,3,16,72]`
with element strides `[3456,1152,72,1]`, and a separate FP32 residual
`[P,1152]`, where `P=4*grid.width*grid.height`. Both are borrowed through the
last GPU read. The output is contiguous FP32 `[P,1152]`, live through the next
block. Projection weights and bias remain resident. The caller-owned interleaved
K/V workspace is `622592*ceil(P/128)` bytes, written by the pack dispatch and
read through the attention dispatch. For P<32 the fallback does not use it.
QSLM uses 23,296 bytes per workgroup, SIMD8 and 128 GRFs. There is no global
`[P,P]` score allocation. These lifetimes and sizes do not establish a final
performance choice for the integrated pipeline.

`vision_attention_baseline` replays the corresponding pinned ggml graph using
captured rotated Q/K, a strided V view of captured QKV, the captured FP16 weight,
bias and residual. It checks every final output bit outside the timed interval.
With two warmups and seven unprofiled samples, the 1024-patch run had a median
of 4736.38 µs (range 3963.14–8813.03 µs) and the 1200-patch run 4898.82 µs
(range 3796.91–8679.22 µs). These are preliminary measurements with substantial
spread; there is no performance acceptance yet. The
standalone replay begins with resident Q/K and QKV and includes casts, attention,
projection, bias, residual, submission and completion. Diagnostic readback
occurs outside its timer.

A first exploratory SIMD8 kernel using ordinary FP32 softmax and FP16 input
and output rounding failed exact comparison on the 1024-patch fixture: 116534
of 1179648 values differed, with first mismatch at index 15 (actual
`0xb87d8000`, expected `0xb877c000`). It was removed from the production source
tree; its experiment files are under `build/qwen-vl/row6/`.
Rounding normalized probabilities to FP16 increased the mismatch count to
171921, so that variant was also discarded.
Following the pinned oneDNN source more closely—subtracting the unscaled
maximum, using scaled `native_exp2`, rounding the unnormalized exponential to
FP16 for the V product, and normalizing at the end—reduced mismatches to
53792. It also failed exactness and was discarded.
Using the oneDNN Xe-HPG 128-key online tiles reduced mismatches to 5555; using
SIMD8 FP16 DPAS for QK and the V product with a fresh FP32 V sum per tile
reduced them to 1726. Those experiments failed exactness and were discarded.
The remaining difference was the runtime GPU native reciprocal of the
FP16-rounded divisor: folding it at compile time changes the bits. Preserving
that reciprocal and the separate tile accumulations produced exact matches.

For P<32, the pinned backend selects a different TILE implementation with
FP16-rounded Q/K products, FP16 fused V accumulation and FP32 output. The
`vl_attention_small_slm` fallback reproduces it. Tests against controlled
real-QKV ggml probes pass for P=4,8,…,28, and the QSLM path passes at P=32.
The product SLM round-trip prevents the compiler from eliminating FP16
rounding. The fallback uses SIMD8, 128 GRFs and 4,608 bytes of SLM with no
reported private or spill allocation.

Attention-only probes constructed from captured Q/K/V rows also match at
P=124, 128 and 132 around the key-tile boundary and P=4096, the maximum
supported size. The test poisons the interleaved workspace and checks output
guards. These probes are not fresh-image performance measurements.

The exact QSLM attention and packed projection graph is still slower than the
mtmd graph. In unprofiled ABBA/BAAB runs with ten samples per arm, P=1024
mtmd/native medians were 3.93/4.50 ms and 3.74/5.32 ms; ranges were
3.19–6.95/4.08–5.72 ms and 3.10–5.65/4.62–7.95 ms. P=1200 medians were
4.52/6.28 ms and 3.94/6.03 ms; ranges were 3.79–6.84/5.39–7.29 ms and
3.48–6.33/5.63–9.34 ms. The P=36 comparison was indistinguishable in both
orders. These are resident-input, submit-to-completion graph timings; each
sample checks every final output bit outside the timer. No speed acceptance is
claimed. Raw samples are under `build/qwen-vl/row6/attention-pairs-*`.

## Projection isolation

The captured attention output, FP16 `[1152,1152]` weight, bias and block input
drive independent GPU projection tests. The direct and packed variants match
the raw projection, projection plus bias, and projection plus bias plus
residual bit for bit on both captures. Tests poison the packed workspace,
check output guards and replay after changing the input. The 1200-row case
also exercises the last 16 rows of a 32-row tile. The kernels report zero
spills; their comment-stripped assembly checks pass.

The packed path converts the FP32 attention output once to the same FP16
values consumed by mtmd's projection. The caller-owned workspace is
`P*1152*2` bytes: 2,359,296 bytes at P=1024, 2,764,800 at P=1200. Its first
write is the pack dispatch and its last read is the projection dispatch;
the next consumer receives only the FP32 output. The weight occupies 2,654,208
bytes, and the bias 4,608 bytes. The buffer must remain live through replay.

Xe-Forge external ABBA comparisons use two warmups and five measured samples
per process, with each output checked outside the timer. The interval includes
pack, projection, epilogue, submit and completion, but not setup or readback.
Against the original direct native projection, the packed candidate improved
the P=1024 medians from 3718.43 to 951.77 µs in one comparison. Against mtmd,
P=1024 medians were 1301.49 versus 1270.83 µs forward and 1478.67 versus
1590.98 µs reversed; P=1200 medians were 1560.06 versus 1239.17 µs forward
and 1382.97 versus 1616.06 µs reversed. The reversed comparisons were
indistinguishable by the paired-ratio quartile gate, so no mtmd speedup is
claimed. Raw results are in `build/qwen-vl/row6/projection-pairs-*`.

A split epilogue and the packed projection fused with bias and residual both
match the captures. Fused versus split medians were 1309.99 versus 1607.82 µs
at P=1024 and 1479.81 versus 1684.53 µs at P=1200 in forward order. Reversed,
the medians were 1529.37 versus 1447.05 µs and 1690.64 versus 1448.12 µs,
respectively, both indistinguishable by the same gate. The fused form saves a
dispatch and a complete output read/write; the larger pipeline still needs a
paired comparison before choosing a final interface.

To capture, initialize oneAPI and disable SYCL VMM, then serialize each GPU run
with `flock build/qwen-vl/gpu.lock`. Invoke the executable with
`MODEL MMPROJ RGB8 PREFIX WIDTH HEIGHT`, then run
`attention_capture_test PREFIX GRID_W GRID_H`. Preserve the model, mtmd build,
input bytes and environment when repeating captures or timing comparisons.

A separate trial removed the intermediate score half-rounding pass: the V
product already converts the original FP32 score directly to FP16. It matched
both image captures and the independent P=32, 124, 128, 132, and 4096 probes,
including poisoned workspace and guard checks. Paired ABBA and BAAB timings did
not establish a gain: current versus trial medians were 5803 versus 6165 µs
and 5644 versus 5973 µs for newspaper, and 4458 versus 4449 µs and 4982
versus 4747 µs for PNG. All four comparisons were indistinguishable by the
paired quartile rule. The trial is retained under `build/qwen-vl/row6/noround`.
