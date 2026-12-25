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

## `dpasw.8x1` (2026-12-25)

There is one token, so each `dpas.8x1` takes one activation row, and every thread needs all of it. There are no rows to split between two threads, as the
eight rows of `moe_iq4xs_joint` are. What is left to try: whether `dpasw.8x1` reads the activation register of one thread of a fused pair for both. The
other thread then need not load the activations (512 bytes a step, from the caches, not from memory).

**Not run.** Only `dpasw.8x8` is proven on this GPU; `dpasw.8x1` needs the user's yes and then one run in a tiny kernel of its own
(`build/decode-tune/C/probe/`). The folders `dpasw-both-load`, `dpasw-poisoned` and `dpasw-one-loads` are marked `BROKEN` and are not built.

Gain if it works: the loads saved come from the caches, and the kernel already streams its weights at the memory limit, so about 0 %, and at most the
few percent left below 69.5 GB/s. The probe is assembled and passes the static checks.

## Pointers, message cache settings, compaction (2026-12-25)

Engine shape, 30 layers with their own weights, machine alone. The shipped kernel runs at 131.5-131.7 us a call (`timing/threads_in_pairs.cpp`) and
135 us in the studio (`bench/token.yaml`). Speed against it, all bits the same:

| Variant | speed | runs |
|---|---:|---:|
| `a64-pointers` (also exact across a 4 GiB boundary) | 1.005 | 3 |
| weights L1 uncached, L3 by surface | 1.000-1.001 | 1 |
| weights L1 streaming, L3 uncached | 1.000-1.001 | 1 |
| weights L1 uncached, L3 cached | 1.000-1.002 | 1 |
| store L1 streaming | no faster (the runs spread) | 1 |
| compacted instructions (IGA automatic, 9,648 to 8,256 bytes) | 0.994-1.008 | 1 |

`a64-pointers` is small and steady: 130.9-131.0 us, in the studio 1.005 (0.968-1.020), in `bench/m256.yaml` 1.000. It would be about 0.03 ms a token.
Shipping it is a copy of its `.asm`: same arguments and `.ze_info`, no engine change. The last five rows are the shipped binary with other descriptors or
instruction bytes, not variant folders.

## Shipped (2026-12-25)

`a64-pointers` is now the kernel in `shaders/`; the surface version is `variants/shipped-surfaces`. In the model its profiled time,
relative to two unchanged kernels, fell by 2-4 %, but the old and new runs overlap, so take the gain as unproven there. `zero bench`
measured it together with `q8_xmx_row`: see that kernel's README.

Soak (2026-12-25): 80 rounds of 64 one-token steps after a 64-token prompt, NVFP4, and 20 rounds with f32: no round differs, and
the logits hash equals the old kernels' (`build/decode-tune/ab/soak.cpp`).
