# moe_iq4xs_row

Gate and up projection of the routed experts for one token (IQ4_XS), on the matrix units. Cases: `tests/moe_iq4xs_row.yaml` checks against
the CPU reference, `bench/token.yaml` is the engine's shape (one token, eight experts), and `bench/m256.yaml` reads 285 MB so that nothing comes
from the cache. `iq4xs_row_bench OLD_ZE NEW_ZE` compares two kernel folders and visits all 64 scales in every position.

## One row a product (2026-12-24): `eight-row-products` replaced

There is one token, but every `dpas.8x8` computed eight activation rows and only the first was used. The shipped version uses `dpas.8x1`.
Same bits, same speed: three runs of `iq4xs_row_bench`, 1.000-1.004x, no more than an unchanged copy varies.

## Activations loaded ahead (2026-12-24): not shipped

The weights are already loaded ahead: `r32` and `r48` take turns, each 64 channels before it is used. Only the activations of a round of 256 channels were waited for
inside that round. `activations-ahead` loads each half of them for the next round as soon as it was read. Same bits. Four runs over all eight cases of
`iq4xs_row_bench`: 0.995-1.001x, an unchanged copy 0.996-1.000x.

Eight experts take about 132 us for 8.9 MB, 67.5 GB/s. That is almost the memory limit, so nothing is left to hide.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 1 | 133.0 | 131.7 | 1.01 |

Pairs are safe: the thread number decides one jump, but it splits after thread 3, between two pairs. A new jump on something that differs between the two threads of a pair would need the setting back.

## Scales built as floats (2026-12-25): no gain

A scale is six bits `s`, meaning `s - 32`. Two variants build the float from its bits, without the integer subtraction and the conversion:

- `float-bias-scales`: `s` goes into the mantissa of 2^23, then 2^23 + 32 is subtracted. Exact for all 64 values.
- `float-bias-rotated-scales`: `s` goes to mantissa bits 17-22 of 64.0, then 96 is subtracted. One rotation and one shift bring the two
  bit fields into place, which also saves the shifts and masks of the shipped code.

Both match the CPU reference exactly, and `iq4xs_row_bench` finds the bits of the shipped kernel for all 64 scales in every position.
Speed beside an unchanged copy, five studio runs a case and three of `threads_in_pairs.cpp`:

| | `token` | `m256` | `threads_in_pairs` |
|---|---:|---:|---:|
| `float-bias-scales` | 1.001-1.004 | 1.000-1.006 | 1.000-1.002 |
| `float-bias-rotated-scales` | 0.996-1.005 | 1.000-1.001 | 0.999-1.003 |
| unchanged copy | 0.999-1.009 | 0.999-1.001 | 1.000-1.002 |

`m256` reads 69.4 GB/s, the memory limit, so fewer instructions gain nothing. The times of `token` moved between 0.136 and 0.176 ms from run to
run, for all kernels alike.

## 64-bit pointers instead of surfaces (2026-12-25)

`a64-pointers` uses the 64-bit pointers instead of the surfaces, with the same arguments, `.ze_info` and prologue. It keeps the pointers in r40-r41, as r1 and r5
are reused.

## dpasw does not apply

There is one token, so each `dpas.8x1` takes one activation row, and every thread needs all of it. `dpasw` shares the eight activation rows of `dpas.8x8`
between two threads; with one row there is nothing to share.
