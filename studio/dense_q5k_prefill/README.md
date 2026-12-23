# dense_q5k_prefill

Called `dense_q5k_f16_tiled` until 2026-12-23; commits and the archive use that name.

Q5_K projection of DeltaNet in prompts, on the matrix units. The activations come as an FP16 value and its FP16 rounding error. The engine calls it in slices
of 512 tokens, once for QKV (8,192 rows) and once for the gate (4,096 rows), with 2,048 channels. Single tokens use `dense_q5k_row`, the MTP check
`dense_q5k_verify`. A layer spends about 4.9 ms per 1,024 tokens here, roughly a tenth of prompt time (30 layers against about 1.5 s for 1,024 tokens).

One thread computes 64 tokens for 16 rows, 16 threads share the activations through shared local memory.

## What limits it (2026-12-23)

512 tokens, 8,192 rows, with parts removed (results are then wrong, only the time counts):

| Copy | Time |
|---|---:|
| shipped before | 1.66 ms |
| without weight loads | 1.38 ms |
| without stores | 1.43 ms |
| without any memory access | 1.17 ms |
| also without shared local memory | 1.12 ms |
| also without barriers | 1.12 ms |
| products and decoding only | 1.01 ms |

- About 0.5 ms is memory. A call moves 38 MB (22 read, 17 written), which takes 0.55 ms at 69.5 GB/s. The results alone are 17 MB.
  The kernel moves about 24 GB/s, a third of the limit. Arithmetic alone takes 1.12 ms, so it cannot reach the limit; but 1.12 and 0.55 ms add up to
  the time measured, so the two hardly overlap. With full overlap it would take about 1.15 ms. Not solved.
- Shared local memory and barriers cost almost nothing.
- Even alone, the matrix units are only 43 % busy, 26 % in the real kernel: a product that adds to the one before it waits for its result.

## What ships

- **One 64-byte store a token** instead of two of 32. The 16 results of a token are exactly one cache line.
- **Dependent products are kept apart.** The products of the two row sets alternate, and the sums of the previous tile stand between the products of the next.
  The order within each sum is the same, so are the bits.

Medians of four runs of 20 rounds, ms, and the speedup in each run. An unchanged copy gave 0.99-1.02x.

| Tokens, rows | Before | Now | Speedup |
|---|---:|---:|---|
| 512, 8,192 | 1.64 | 1.60 | 1.019, 1.017, 1.025, 1.021 |
| 512, 4,096 | 0.88 | 0.85 | 1.034, 1.023, 1.032, 1.032 |
| 64, 8,192 | 0.30 | 0.29 | 1.021, 1.011, 1.015, 1.026 |

This predicts about 0.2 % for prompts. Not measured in the model.

## Variants

- `half-line-stores-products-chained`: the kernel shipped before.
- `products-chained`: only the new store, 1.01x (512 tokens, 8,192 rows).
- `half-line-stores`: only the new order of the products, 1.01x.
- `prefetch-next-block`: requests the next 176-byte weight block of every row while the current one is used. No gain at 512 tokens, 1-2 % slower at 64.
- `sums-in-acc`: the scale product goes to `acc0`-`acc7`, two register reads fewer. 1 % slower than what ships; the float unit is only 17 % busy.

Built and dropped: scale and minimum in swapped odd and even registers (no difference). `tighten_waits.py` finds no wait to shorten.

Tried before 2026-12-23 (`docs/simd8-performance.md`, `docs/prefill-investigation.md`): 32 tokens x 24 rows and 24 x 32 lost 0.7 % and 3.0 % on a 512-token
prompt; slices of 1,024 tokens were slower than 512, slices of 256 no different.

## Bits

Every case is `exact`: the kernel gives the bits of the CPU reference, without a tolerance.

Until 2026-12-23 it showed `WRONG` by up to 1.2e-03 because the reference added the 16 products of a matrix instruction one after the other. The Arc 140T
does it differently, and that changes the rounding. The rule was measured and is now in `src/studio/dpas.hpp`, for every reference of an FP16 matrix kernel:

- Sum A starts from the value so far and takes channels (0,1), (4,5), (8,9), (12,13). Sum B starts from zero and takes the rest. The result is A + B.
- A pair and its sum are added in one step. Each term is first rounded down to 27 bits below the largest exponent, then the total is rounded once to
  FP32. The exponent of a product is the sum of its factors' exponents.

`compare/` holds the evidence. Both programs take `tree.cl`, compiled:

- `tree.cpp` finds the grouping by adding +big, -big and a tiny number in all combinations.
- `dpas.cpp` compares the rule with the matrix unit on random inputs: 0 of 15,360,000 results differ over three seeds.

The old reference was no less accurate, only different: kernel and old reference were both off by at most 9.9e-08 of the size of the terms added
(`exact.cpp`, against double).

Tame inputs hide such differences. With values and rounding errors of similar size most partial sums fit into FP32 without rounding, and a kernel with
its products in the wrong order still passed. The errors are therefore filled with `fp16_low`, about 1,000 times smaller, as in the engine.
