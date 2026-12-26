# What the Alchemist PRM says about our kernels

The PDFs beside this file are Intel's manual for Alchemist (ACM), the nearest documented chip. The Arc 140T is Xe-LPG+, so a rule here
is a lead and the GPU decides (`studio/_opcodes`). Read with `pdftotext -layout`. Compliance checked on 2026-12-26 against `shaders/`.

## Rules

| Rule | Where | Our kernels |
|---|---|---|
| `jmpi` with a non-uniform predicate must not be used with EU fusion | vol. 2a, `jmpi` | Two kernels broke it, both fixed; see below |
| `dpasw`: no partial fused thread groups, no divergence inside a pair | vol. 2a, `dpasw` | Kept by all 25 kernels that use it |
| A macro (`{Atomic}`) keeps one `src1` register | vol. 2a, `dpas`, `dpasw` | 15 pairs differ, as Intel's compiler emits them. Probed: each instruction reads its own `src1` |
| `dpas`: `(8\|M0)`, depth 8, no predication, indirect or accumulator operands, `src1` at `.0`, `dst`/`src0` subregister a multiple of 8, `src2` subregister a multiple of depth x ops per lane, `{Atomic}` only before a `dpas` | vol. 2a, `dpas` | Kept, 1,232 lines (all `dst`, `src` subregisters are 0) |
| Float to BF16 conversion: no predication, condition, saturation or source modifier | vol. 2a | None found |
| The end-of-thread `send` reads `r112`-`r127` | vol. 2a, `send` | Kept; with 256 registers the kernels use `r240`-`r255` |
| No indirect operand together with an accumulator destination on a fused pair (hang) | vol. 14, stepping A0 | `dit_attn_pack` does it in four `mul` lines, and has run that way without trouble |
| Track write-after-write between extended math and `dpas` | vol. 14, stepping A0 | Not checked |

## Speed leads

| Lead | Where | State |
|---|---|---|
| Systolic mode lowers the maximum clock ("to avoid ICC current issues") | vol. 2a, `PIPELINE_SELECT` | Not measured. 58 kernels declare `has_dpas`. Whether the driver toggles it per kernel, and what a toggle costs, is unknown |
| Up to 8 dwords of arguments arrive as inline data, without a load | vol. 2a, walker command | Already used: every `.ze_info` has `inline_data_payload_size: 32`, the arguments sit in `r1` at the start |
| `dpas` sources read together should not collide in a bank or bundle | vol. 2a, `dpas`, `dpasw` | Not measured. Intel's compiler takes bank = register mod 2, bundle = register mod 16 |
| Extended math runs at 2 per EU and clock, `mad` at 8 | vol. 4 | Known from timing |
| On a single-tile GPU a device-wide fence should take the scope `Tile` | vol. 2b, `DP_FENCE_SCOPE` | Nothing to change: all fences in `shaders/` have threadgroup scope (745 `fence.slm`, 13 `fence.ugm`) |
| `dpas` on INT8 runs at twice the FP16 rate | vol. 4 | 77 TOPS for this GPU |

## The `jmpi` rule

The skill's `pair_jumps.py --jmpi` follows the thread number through every fused kernel: 257 kernels, 688 conditional `jmpi`, 117 of
them in 34 kernels depend on the thread number. That alone is no violation, as `thread >> 1` or `row & ~1` are equal in both threads
of a pair. All 117 were read on 2026-12-26 (28 of them decide whether a `dpasw` runs):

- **Split a pair on every dispatch, fixed:** `hc_pack` (threads 0 and 1) and `moe_router_decode` (threads 256 and 257). Both had
  worked, so the pair evidently went the even thread's way.
- **Equal only by the arguments:** `typical_probe` (two jumps) needs a vocabulary size `mod 16` in 0-7 once it is above 2,048;
  Qwen4's 248,320 is. `dense_q5k_prefill` needs a row count that is a multiple of 32; the engine's are multiples of 128.
  `dit_heads` needs a hidden size that is a multiple of 128; the DiT requires 256.
- **Equal in both threads:** the rest.
- The tool also reports what it cannot see through: indirect reads, `a0` as one unit, a `send` that reads only part of its source
  registers, and paths through `goto`/`join` that no lane takes. It reports such jumps, fixed ones included; read them.

    python3 -I .claude/skills/tune-kernel/pair_jumps.py --jmpi $(find shaders -name '.text.*.asm')

Not probed: what the hardware does with a split `jmpi`.
