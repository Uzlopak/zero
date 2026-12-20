# First vision block development

The pinned projector is `/home/aras/models/Qwen4-35B-A3B-GGUF/mmproj-F16.gguf`
(SHA-256 `3805de49141d2695d7d399ec67766b9f9d5f7b00050c1f3e78b3793be77ac6`).
The raw mtmd captures are `build/qwen-vl/block-proof/newspaper` (20×15 merged,
1200 patch rows) and `build/qwen-vl/block-proof/png` (16×16, 1024 rows).
`vision_capture_block` captures intermediate tensors at their own callbacks:
mtmd reuses buffers, so reading their predecessors at a later callback is unsafe.
Both captured first-block inputs match the preceding patch output bit-for-bit.

LayerNorm consumes FP32 `[P,1152]`, preserves its input, and writes the same
shape. The 1024-thread SIMD8 candidate implements mtmd's logical subgroup-16
XOR reduction with 8,704 bytes of shared local memory. Its reduction uses the
reference's arithmetic behavior, while its affine multiplication and addition
remain separately rounded. It matches all normalized and affine FP32 bits for
both captures and passes guards, rejection and changed-bias replay tests. An
unprofiled six-pair comparison against the real standalone GGML GPU graph showed
2.71×/2.81× newspaper and 2.84×/2.62× PNG speedups (reversed orders), with
resident inputs and full output checks outside the timer. These stage results
are not image-inference throughput.

A separate profile found 32 bytes per thread of private storage in the initial
compiler version. The maintained assembly was hand-edited to retain the rounded
affine product in a register; the final profile reports SIMD8, 128 GRFs,
8,704 bytes SLM, zero private and spill bytes. Exact captures still pass, and
paired timings against the compiler version were indistinguishable in both
orders for both images. An otherwise equivalent 256-GRF 1024-thread binary
failed `zeKernelCreate` and was rejected before timing. Assembly comment stripping
and assembly checks pass. Use `flock build/qwen-vl/gpu.lock` around all GPU runs.

QKV's first native version writes `[P,3,16,72]` with element strides
`[3456,1152,72,1]`, converting the reference FP32 activations to FP16 for the
pinned GGML matmul. Both real captures match every biased QKV FP32 bit. Its
performance fails the gate: 0.27–0.30× GGML on newspaper and 0.28–0.32× on PNG.
A separate trace reports SIMD8, 128 GRFs, zero private and spill bytes; a
convert-once workspace trial is in progress. Do not select the slow candidate
for production. RoPE and row 5 integration remain unfinished.

The 64-row cooperative SLM QKV trial stages `[64,8]` packed words (2 KiB)
per K16 iteration with uniform barriers. Against the 32-row candidate, its
paired inclusive activation-pack+QKV speedups were 1.20–1.21× on both images.
Against actual GGML QKV it was slower/indistinguishable on newspaper and
indistinguishable/1.06× faster on PNG, so QKV alone remains a mixed result.
Its separate trace reports SIMD8, 128 GRFs, 2 KiB SLM and zero private/spill.
The 64-row bias-hoist alone and the 32-row hoist had no stable gain. Four K
blocks staged at once (8 KiB SLM) lost to the 2 KiB path by 14–17%. A one-time
F16 weight reorder into `[72,432,8,8]` enabled contiguous subgroup block reads,
but gave no stable warm gain and cost roughly 4.7–6.1 ms for 7,962,624 bytes
of host packing; it did not retain a duplicate device weight allocation.
Four packed activation words per work item emitted `load.d32x8` and
`store.d32x4` but tied the original in isolated and inclusive tests. The
separate two-descriptor assembly edit also tied in isolation and tied/slowed
in the inclusive path. All were checked against the real workspace/output bits.

LayerNorm→F16 packing fusion removes a dispatch and FP32 intermediate while
preserving each affine rounding and the residual. Its hand-edited SIMD8 assembly
has zero private/spill. In paired resident LayerNorm+QKV comparisons against
separate native stages it was faster/tied on newspaper (1.07×/tie) and
1.16–1.18× on PNG. Against the equivalent actual GGML graph it was tie/1.08×
on newspaper and 1.19×/tie on PNG. These are operator-chain measurements.

In-place vision RoPE rotates all 72 Q/K channels as pairs `(i,i+36)`; pairs
0–17 use y and 18–35 use x with the frequency index restarted. Every captured
Q/K bit matches for both fixtures, V is unchanged, and changed-input replay
passes. The joint Q/K kernel shares each computed angle and was 1.08–1.17×
faster than the separate-Q/K native kernel in paired waves on both fixtures.
A separate trace reports SIMD8, 128 GRFs, zero private/spill and no SLM. The
same work at 256 GRFs lost in all four waves (0.88–0.91×). A separate GPU
angle table tied the joint kernel after including table generation and was
rejected. The combined resident LayerNorm→QKV→RoPE chain matched all Q/K/V
capture bits and was indistinguishable from GGML in both newspaper orders;
PNG was 1.10× faster/tied. The prepared `record_block_input` batch also matches
a different same-grid inverted-RGB mtmd capture on replay, preserving residual.

These comparisons do not yet include row 4, attention's consumer layout,
integrated image inference, or fresh model startup. They do not establish the
full row 5 performance gate. `vision_rope_reference` uses GGML's separate Q and
K outputs whereas native uses in-place strided QKV; compare the actual attention
consumer before deciding whether any repacking is beneficial. Capture fixtures
and raw paired logs remain under ignored `build/qwen-vl/block-proof`.

Combining the weight reorder with the 64-row SLM schedule produced a better
QKV-only result: 1.08×/tie on newspaper and 1.09–1.18× on PNG against the
ordinary-weight 64-row candidate. Against GGML it tied both newspaper orders and
was 1.11× faster in both PNG orders. It used SIMD8, 128 GRFs, 2 KiB SLM and no
private/spill. However the complete fused LayerNorm→QKV→RoPE chain was 1.03×/tie
on newspaper and tied both PNG orders, while retaining the per-layer startup
reorder. The ordinary-weight path is retained pending stronger end-to-end
benefit. A direct activation layout `[tile, K block, row, lane]` was exact for
all words and QKV outputs including min/odd/max-cell tails, but its 128-GRF
consumer spilled 160 bytes per thread; its spill-free 256-GRF version was only
0.49–0.50× of the row-major 64-SLM path with packing included and is rejected.
