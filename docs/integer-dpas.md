# Integer DPAS with exact low-bit weights

Status: proposal, 2026-12-21. Nothing is implemented or measured, and nothing
has been agreed.

This document covers feeding quantized weights to the Arc 140T matrix engine
as exact integers, and choosing the activation width separately: FP16, INT16
in two passes, or INT8. It sets out what Zero already does, where the approach
could still pay off (Qwen4 prefill and the Qwen-Image DiT), and what it would
cost in precision.

## Matrix-engine rates

128 EUs (8 Xe cores × 16) issue a `dpas.8x8` about every 16 clocks per EU, at
up to 2.35 GHz. The clock swings between 770 and 2298 MHz from run to run
(memory note `arc140t-measurement`). The depth per instruction depends on how
many operand values fit in a 32-bit channel.

| Operands | Values per channel | `dpas.8x8` depth | Peak | Evidence |
| --- | ---: | ---: | ---: | --- |
| FP16 / BF16 | 2 | 16 | ~38 TFLOPS | measured ~17 G `dpas.8x8`/s ≈ 35 TFLOPS |
| s8/u8, and u4/s4 × s8 mixed | 4 | 32 | ~77 TOPS | Intel's GPU figure |
| INT16 as two s8/u8 passes | 4 | 32, twice | ~38 effective | the A16 kernels below |
| u4/s4 × u4/s4, u2 | 8 | 64 | ~154 TOPS | estimate, unmeasured |

TechPowerUp lists FP16 and BF16 at 77 TFLOPS, INT8 at 77, and INT4 and INT2 at
308. Our measured FP16 contradicts its FP16 row. Its INT4 figure assumes 4× INT8,
where 8 four-bit values per channel give 2×. Its INT2 = INT4 does match the
channel arithmetic.

`ocloc asm` accepts `dpas.8x8` with u4×u4, s4×s4, u4×b and u2×u2 for `arl-h`,
as tested on a scratch copy of `screen`. The draft screen already runs u2×b on
this GPU. `dpasw.8x8` with u4 weights and 8-bit
activations takes as long as with 8-bit weights and saves widening them: it runs in
`dit_proj_q4k`, `dit_heads_q4k` and `dit_swiglu` (2026-12-24).

## Exact integer weights

| GGUF type | Value per 32-value block | Integer operand | Exact |
| --- | --- | --- | --- |
| Q8_0 | `d · q`, q ∈ s8 | s8 | yes |
| Q4_K | `(d·sc) · q − dmin·m`, q ∈ 0..15 | u4 directly, offset as `dmin·m · Σa` | yes |
| Q5_K | as Q4_K with q ∈ 0..31 | u8 (5 bits do not fit u4) | yes |
| IQ4_XS | `d·(ls−32) · kvalues[q]`, a 16-entry table −127…113 | s8 after a table lookup | yes |

The scale and offset apply once per 32-value block, after the integer dot. A
block of 32 is exactly one s8 `dpas` deep. The only precision choice is the
activations.

## What Zero already does

Batched Qwen4 prefill already works this way, with INT16 activations where it
is used:

- `q8_xmx_a16` (attention, DeltaNet output, the shared expert) and
  `moe_iq4xs_a16` (layer 0 routed gate/up) split each activation into a signed
  high byte and an unsigned low byte. Two integer `dpas` passes rebuild the
  exact INT16 dot, and the scales apply once per block (`q16_pack`,
  `moe_tile_a16`).
- `moe_iq4xs_joint` (routed gate/up, layers 1–39) multiplies the s8 table
  entries held exactly in FP16 by FP16 activations.
- `moe_q4k_f16` (routed down) already multiplies the raw 4-bit q, converted
  to FP16, exactly. It applies `d·sc` in FP32 per 32, and a second `dpas`
  against ones gives the activation sum for the `dmin·m` offset. **Q4_K has
  little decoding left to remove**: per weight and tile, there is one
  nibble-to-FP16 conversion.
- `dense_q5k_prefill` (DeltaNet and attention inputs) uses FP16
  activations.

History: INT8 activations with per-32 scales (`q8_pack`, `q8_xmx`) were the
default for batched Q8_0 projections until 2026-12-16. That day, d97f1da added
INT16 as opt-in `--precise-prefill`, and 2316afb made INT16 the only path and
deleted the INT8 kernels. `docs/task.md` likewise rules out adopting
inferzero's INT8 activation approximation. **INT8 activations for Qwen4 would
reverse that decision**, so they are not proposed here.

## Where it could pay off

**Qwen4 generation: no.** One token tile decodes each weight once while it
streams in. The projections run at 67–70 GB/s against the 69.5 GB/s ceiling.
The expert kernels' 47–60 GB/s did not respond to an 8 % instruction cut, so
decoding is not their limit either.

**Qwen4 prefill: maybe, but only modestly.** GPU profile of a 552-token prompt
(prefill-investigation.md):

| Kernel | ms | Share | Activations now |
| --- | ---: | ---: | --- |
| IQ4_XS joint gate/up | 201.17 | 20 % | FP16 |
| Q5_K tiled | 113.25 | 11 % | FP16 |
| Q4_K expert down | 107.30 | 11 % | FP16 |
| Q8/A16 | 105.69 | 10 % | INT16 |
| total | 1,019 | | |

A16 needs as many `dpas` as FP16 and moves the same number of activation
bytes, so moving these kernels to it would not raise the matrix rate. What it
could save:

- the nibble-to-FP16 conversion in Q4_K down, by feeding u4 directly;
- half the register footprint of decoded IQ4_XS B operands (bytes, not
  halves), which leaves room for larger token tiles;
- FP16 overflow risk, since a scaled INT16 block cannot overflow.

These gains are unmeasured and could be smaller than the cost of the per-block
FP32 rescale that the A16 path adds. Results also change: INT16 with per-32
scales is not bit-identical to FP16, although it is the higher-precision
direction you chose on 2026-12-16. That needs a yes before it is tried.

**Qwen-Image DiT: yes.** The model is new, so there is no baseline to keep
bit-identical, and the GEMMs are compute-bound (~57 of ~66 TFLOP per 1024²
step). Each weight is used by 4096 or more tokens, so decoding is repeated for
every token tile.

| DiT activations | Peak | Weight decoding | Precision |
| --- | ---: | --- | --- |
| FP16 (D1 default) | ~38 | nibble → FP16 per tile | 11-bit mantissa, can overflow (sd.cpp forces `to_out` to F32 on some GPUs) |
| INT16, two passes | ~38 | none for Q4_K (u4); Q5_K as u8 | ~15 bits under a per-32 scale, no overflow |
| INT8 | ~77 | none | 7 bits under a per-32 scale, needs your explicit yes |
| INT4 | ~154 (est.) | none | rejected: 16 levels cannot hold DiT activation outliers |

INT16 is a candidate default next to FP16. It runs at the same rate, skips
weight decoding and cannot overflow, and it matches the precision choice
already made for Qwen4. INT8 would double the peak, but it is an approximation
and needs your explicit yes and a drift check.

## Experiments

Each experiment is a timing run, so ask first. Run them through
`scripts/benchmark_gpu_guard.sh`, compare back to back in one batch, and filter
by clock.

1. **Rates.** Time `dpas.8x8` alone in FP16, s8×s8, u4×s8, u4×u4 and the
   two-pass A16 form. This settles 154 against 308 and confirms that mixed
   u4×s8 runs at the INT8 rate.
2. **DiT GEMM prototype.** 4096 tokens × 4096 → 24576, Q4_K, in FP16, A16 and
   (if agreed) A8. Report TOPS per kernel and the gap to the ~50 % tile ceiling
   (others.md I17).
3. **Qwen4 Q4_K down in A16 (if agreed).** Measure per-projection GPU time
   first, then unprofiled `zero bench` pp512 and pp1024 against the current
   build. Check KL against the FP32 reference, and check all logits and state
   for drift. Keep it only if pp improves across repeated runs.
4. **Qwen4 IQ4_XS joint in A16 (if agreed and 3 wins).** As in 3, with larger
   token tiles in the freed registers.

## Not proposed

- INT8 activations for Qwen4, which reverse 2316afb.
- Re-quantizing IQ4_XS to Q4_K, which changes the weights and makes them 6 %
  larger (4.5 against 4.25 bits per weight).
- FP16 copies of the weights decoded at load. A 7B DiT needs 14 GB, and the
  copies double the operand bytes per `dpas`, the limit I17 found.
- FP4 or FP8 formats (NVFP4, E4M3 matrix inputs), which the 140T matrix engine
  does not have.
