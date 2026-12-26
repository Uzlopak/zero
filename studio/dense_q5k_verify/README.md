# dense_q5k_verify

Q, K, V and gate projection of a DeltaNet layer for 2 to 8 tokens in the MTP check with an `nvfp4` cache, on the matrix units: 12,288 rows of 2,048. The
activations come as an FP16 value and its rounding error. With an `f32` cache the engine uses `dense_q5k_gdn_verify`, so neither replaces the other.

## What limits it (2026-12-24)

Memory, at every token count. The time hardly depends on the tokens, 25 rounds, three runs:

| Tokens | 2 | 3 | 4 | 8 |
|---|---:|---:|---:|---:|
| ms | 0.283-0.287 | 0.284-0.287 | 0.285-0.287 | 0.289-0.291 |
| GB/s | 61-62 | 61-62 | 61 | 61 |
| `products-before-sums` | 0.99-1.00x | 1.00x | 1.00x | 0.99-1.00x |

`dense_q5k_row` reads the same weights for one token in 0.267-0.269 ms. Why this kernel needs 6 % more is open.

## Variants

- `products-before-sums`: the minimum products of the next 32 channels start before the 16 sums of the current ones, so that matrix and float unit work
  side by side. They need registers of their own (`r176`-`r191`), because the sums still read `r112`-`r119`. Same bits, no gain.

## Token counts

It returns without output for 0 tokens and writes one row for 1 (`tests/m1.yaml`). Until 2026-12-24 it always wrote two. The engine never asks for fewer than two.
The number of rows must be a multiple of 32; `src/runner/prefill_record.cpp` checks that.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 2 | 275 | 269 | 1.02 |
| 3 | 276 | 270 | 1.02-1.03 |
| 4 | 277 | 270 | 1.02-1.03 |
| 8 | 282 | 273 | 1.03 |

Pairs are safe: the jumps are the loop and the token count. A new jump on something that differs between the two threads of a pair would need the setting back.

## `dpas-macro`, `dpas-alternated`, `dpas-alternated-macro` (2026-12-26): no difference

`{Atomic}` between the two independent `dpas` of each tile (`dpas-macro`), the two chains taking turns (`dpas-alternated`), and both. Same bits.
20 rounds, 2, 3, 4 and 8 tokens at 12,288 rows: 0.99-1.00x (about 63 GB/s, near the memory limit). Smaller row counts were not timed. Not shipped.

## The FP16 bias subtraction at 16 lanes (2026-12-26): shipped

`add (8|M0)` on `:hf` fills half a register, so each weight register took two of them. One `(W) add (16|M0)` does both (the PRM
gives an EU twice as many FP16 lanes a clock as FP32 lanes): 256 adds became 128. The kernel stays SIMD8. The one before is
`variants/shipped-8-lane-add`.

Same bits in the test cases. Against the old kernel: 2, 3, 4 and 8 tokens at 8,192 and 12,288 rows 1.002-1.009x (three rounds of 30 runs). Not soaked in the model.
