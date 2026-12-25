# moe_q4k_row

Down projection of the routed experts for one token (Q4_K), on the matrix units.

## One row a product (2026-12-24): `eight-row-products` replaced

There is one token, but every `dpas.8x8` computed eight activation rows and only the first was used. The shipped version uses `dpas.8x1`.
Same bits, same speed: three runs of 25 rounds, eight experts: 0.993-1.000x, no more than an unchanged copy varies.

## Next channels loaded ahead (2026-12-24): `loads-in-step` replaced

A thread works through 512 channels in two rounds of 256 and waited for all loads of a round inside it. Now each group of registers is loaded for the second round
as soon as it was read in the first. It still fits in 128 registers. Same bits. Three runs of 60 rounds, other experts in every dispatch, order changed; an
unchanged copy varies 0.998-1.002x:

| Experts | `loads-in-step` | **shipped** | `group-of-eight-threads` |
|---:|---:|---:|---:|
| 8, as in the engine | 69.5 us, 68 GB/s | 1.008-1.009x | 0.998-1.000x |
| 4 | 35.7 us, 66 GB/s | 1.014-1.017x | 0.998-1.001x |
| 2 | 20.3 us, 58 GB/s | 1.025-1.029x | 0.997-1.001x |
| 1 | 12.5 us, 47 GB/s | 1.027-1.030x | 0.998-1.003x |

Eight experts are almost at the memory limit, so little is left. Not measured in the model.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 1 | 74.9 | 73.7 | 1.02 |

Pairs are safe: the only jump is the loop. A new jump on something that differs between the two threads of a pair would need the setting back.

## 64-bit pointers instead of surfaces (2026-12-25)

`a64-pointers` uses the 64-bit pointers that arrive inline in r1 instead of the surfaces: every message is a flat A64 one, and the addresses carry into the
high half. The arguments, `.ze_info` and the prologue (which the loader patches) stay. Idea: surface states cost a few us a dispatch, and this kernel is short.

## dpasw does not apply

There is one token, so each `dpas.8x1` takes one activation row, and every thread needs all of it. `dpasw` shares the eight activation rows of `dpas.8x8`
between two threads; with one row there is nothing to share.
