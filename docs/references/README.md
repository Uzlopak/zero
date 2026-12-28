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

The `pairs` rule of `build/asm-check` follows the thread number through every fused kernel and reports the `jmpi` (and the `goto`
around a `dpasw`) whose condition depends on it. That alone is no violation, as `thread >> 1` or `row & ~1` are equal in both
threads of a pair. All 180 reports were read on 2026-12-27:

- **Split a pair on every dispatch, fixed on 2026-12-26:** `hc_pack` (threads 0 and 1) and `moe_router_decode` (threads 256 and
  257). Both had worked, so the pair evidently went the even thread's way. No further split was found.
- **Split a pair for some vocabulary sizes, fixed on 2026-12-28:** `typical_probe` (two jumps), at `vocab % 2048` in 8-255 with
  `vocab % 16` in 8-15 (not Qwen4's 248,320). The thread taken along read up to 8 logits past its row and kept the wrong tokens.
- **Equal only by the arguments:** `dense_q5k_prefill` needs a row count that is a multiple of 32; the engine's are multiples of
  128. `shared_down_verify` needs `n` a multiple of 8; it is 2,048. `dit_heads` needs a hidden size that is a multiple of 128; the DiT
  requires 256. `dit_proj`, `dit_swiglu` and `ple_conv_batch` need the multiples their headers state.
- **Equal in both threads:** the rest.
- The rule also reports what it cannot see through: indirect reads, `a0` as one unit, a `send` that reads only part of its source
  registers, and paths through `goto`/`join` that no lane takes. Read such reports before marking them.

    build/asm-check --only pairs $(find shaders -name '.text.*.asm')

Not probed: what the hardware does with a split `jmpi`.
