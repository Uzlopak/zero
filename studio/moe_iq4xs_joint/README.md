# moe_iq4xs_joint

Gate and up projection of the routed experts in a prompt (IQ4_XS, 2,048 to 512 channels, 256 experts), once per layer except the first.
The time program takes the expert lists of a real prompt from `studio/moe_q4k_f16/timing/routes.txt`; run it from the repository root.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 64 | 2,305 | 2,277 | 1.01 |
| 256 | 3,212 | 2,916 | 1.08-1.10 |
| 512 | 4,154 | 3,350 | 1.23-1.24 |
| 1,024 | 5,976 | 4,293 | 1.39 |
| 2,048 | 10,044 | 6,796 | 1.48 |

Pairs are safe: every jump depends on the expert, its list length or the loop, which are the same for all threads of a group. A new jump on something that differs between the two threads of a pair would need the setting back.

### In the model

`zero bench` with `nvfp4`, all experts resident, runs in the order old, new, new, old. "New" is this kernel and the twelve others changed the same day (`moe_q4k_f16`,
`moe_iq4xs_a16`, `moe_iq4xs_row`, `moe_iq4xs_verify`, `moe_q4k_row`, `q8_xmx_a16`, `q8_xmx_row`, `q8_xmx_verify`, `gdn_rates`, `dense_q5k_row`, `dense_q5k_verify`, `conv_commit`):

| Test | old | new | gain |
|---|---:|---:|---:|
| pp384 | 566.9, 569.0 | 602.7, 600.5 | 5.9 % |
| pp512 | 677.1, 676.9 | 739.2, 739.3 | 9.2 % |
| pp1024 | 699.3, 698.5 | 761.7, 761.5 | 9.0 % |
| pp2048 | 663.2, 665.8 | 718.6, 719.1 | 8.2 % |
| tg128 | 22.97, 22.99 | 23.02, 23.08 | 0.3 % |
| MTP decode, code prompt | 45.5, 45.4 | 46.4, 46.3 | 2.0 % |
| MTP decode, prose prompt | 26.8, 26.8 | 27.3, 27.3 | 1.9 % |

The MTP runs of both builds gave the same tokens.

## Two threads share a tile (`dpasw`, 2026-12-24): shipped 2026-12-25

Every thread loaded all eight token rows of a tile (256 bytes). With `dpasw.8x8` the threads of a pair load four rows each and both calculate with all
eight. Changes: 64 `dpas` became `dpasw`, 32 tile loads became half as large, and odd threads start 128 bytes further on. Shipped in `efbba840`;
variant `dpas` is the kernel before. GPU time a layer in us, layers with their own weights:

| Tokens | `dpas` | `dpasw` | speed |
|---|---:|---:|---:|
| 8, 32, 128, 256 | | | 1.00-1.01 |
| 512 | 3,481 | 3,406 | 1.02 |
| 1,024 | 4,559 | 4,266 | 1.07 |
| 2,048 | 6,944 | 6,145 | 1.13-1.14 |

- Bits: no word differs at 8 to 2,048 tokens. `compare/beside.cpp` runs two small projections beside each dispatch: 0 of 2,000 dispatches differ.
- In the real model eight prompt lengths (8 to 1,016 tokens after 1,035 cached ones) give the same state hash with both kernels. Not timed with `zero bench`.
- 16 registers are free now. They could hold a further tile ahead (not tried).

One group of threads for more rows of an expert (shipped: 32 rows) gained nothing with 128 rows and lost with more. Speed against 32 rows, before `dpasw`:

| Tokens | 128 rows | 256 rows | 512 rows |
|---|---:|---:|---:|
| 256 | 0.997 | 0.985 | 0.970 |
| 1,024 | 0.996 | 0.935 | 0.859 |
| 2,048 | 0.999 | 0.908 | 0.804 |

## Scales built as floats (2026-12-25): no gain

A scale is six bits `s`, meaning `s - 32`. Two variants build the float from its bits, without the integer subtraction and the conversion:

- `float-bias-scales`: `s` goes into the mantissa of 2^23, then 2^23 + 32 is subtracted. Exact for all 64 values.
- `float-bias-rotated-scales`: `s` goes to mantissa bits 17-22 of 64.0, then 96 is subtracted. One rotation and one shift bring the two
  bit fields into place, which also saves the shifts and masks of the shipped code.

Same bits as the shipped kernel. Timed on a quiet machine beside an unchanged copy, five studio runs of `m1024` and `timing/threads_in_pairs.cpp` at 64 to 2,048 tokens.
Studio: 0.998-1.002x for both, 0.999-1.003x for the copy. The memory limit sets the pace (67.6 GB/s), and the scales are a small part of the
instructions of a step.

## Variant `early-matrix`: the first tile's gate starts before the last gathers (2026-12-25): slower

From a review of the `dpasw` kernel. The two gate `dpasw` of the first tile in a K step go out while the last wave of codebook gathers is on its way.
The review wanted them right after the second wave; in the second half of the loop that overwrites `r75`-`r78`, which still hold indices for the third
and fourth wave, so they go after the address calculations. Same bits at 64 to 2,048 tokens. Speed against the shipped kernel, `timing/threads_in_pairs.cpp`:

| Tokens | 64 | 256 | 512 | 1,024 | 2,048 |
|---|---:|---:|---:|---:|---:|
| `early-matrix` | 1.00 | 0.99 | 0.97 | 0.93-0.96 | 0.93-0.94 |

The variant also waits for the third `dpasw` before it asks for the next tile, which the shipped kernel does not. How much of the loss that is was not tested.

Other claims of the same review:

- Pairing `math.exp` and `math.inv` of two tiles: not built. A copy with all 128 of them replaced by moves ran at 0.96-1.03x, the spread of the
  unchanged kernel against itself, so there is nothing to gain.
- `sync.allwr` before the end message: not needed. A store writes no register, the barrier between dispatches makes it visible, and Intel's compiler
  adds none.
- Odd first source register of `dpasw` (`r119`, `r111`): works, bit for bit.
- "`dpasw` takes half the matrix time": no. Each thread does the same matrix work; only the activation loads are halved.
