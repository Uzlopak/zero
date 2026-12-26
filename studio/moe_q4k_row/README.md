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

## `dpasw.8x1` (2026-12-25)

There is one token, so each `dpas.8x1` takes one activation row, and every thread needs all of it. There are no rows to split between two threads, as the
eight rows of `moe_iq4xs_joint` are. What is left to try: whether `dpasw.8x1` reads the activation register of one thread of a fused pair for both. The
other thread then need not load the activations (1 KB a thread, from the caches, not from memory).

**Not run.** Only `dpasw.8x8` is proven on this GPU; `dpasw.8x1` needs the user's yes and then one run in a tiny kernel of its own
(`build/decode-tune/C/probe/`). The folders `dpasw-both-load`, `dpasw-poisoned` and `dpasw-one-loads` are marked `BROKEN` and are not built.

Gain if it works: the loads saved come from the caches, and the kernel already streams its weights at the memory limit, so about 0 %, and at most the
few percent left below 69.5 GB/s. The probe is assembled and passes the static checks.

## Pointers, message cache settings, compaction (2026-12-25): no gain

Engine shape, 30 layers with their own weights, machine alone. The shipped kernel runs at 73.5-73.6 us a call (`timing/threads_in_pairs.cpp`) and
74 us in the studio (`bench/1g.yaml`). Speed against it, all bits the same:

| Variant | speed | runs |
|---|---:|---:|
| `a64-pointers` (also exact across a 4 GiB boundary; 0.985 in the studio) | 0.995-0.996 | 3 |
| weights L1 uncached, L3 by surface | 1.003-1.006 | 1 |
| weights L1 streaming, L3 uncached | 1.000-1.001 | 1 |
| weights L1 uncached, L3 cached | 0.986-0.993 | 1 |
| store L1 streaming | 0.999-1.001 | 1 |
| compacted instructions (IGA automatic, 14,944 to 13,136 bytes) | 0.995-1.000 | 1 |

The last five are the shipped binary with other descriptors or instruction bytes, not variant folders.

## Not built: one kernel with `moe_iq4xs_row`

The two kernels of a layer read 13.6 MB of weights: 195 us at 69.5 GB/s, against about 205 us measured (74 + 131) plus the gap between the dispatches.
One dispatch could remove one gap and one start, at most about 10 us a layer (0.4 ms a token, under 1 % of a token), less what the threads of a route
lose waiting for each other between the two projections. It needs a new kernel for both and new engine arguments.

## The FP16 bias subtraction at 16 lanes (2026-12-26): shipped

`add (8|M0)` on `:hf` fills half a register, so each weight register took two of them. One `(W) add (16|M0)` does both (the PRM
gives an EU twice as many FP16 lanes a clock as FP32 lanes): 256 adds became 128. The kernel stays SIMD8. The one before is
`variants/shipped-8-lane-add`.

Same bits in the test cases. Against the old kernel: the 1 GB case 1.000-1.005x; the small case, weights in the cache, 1.016x on average over 12 runs (faster in 10, slower in 2). Not soaked in the model.
