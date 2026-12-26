# hc_pack

Called `hc_pack_f32` until 2026-12-23.

Runs in the prompt path, before every `hc_down_prefill` that `moe_hc_pack` does not already serve: once a layer after attention, and at the start of layers 0 and 1. It adds the attention
output to the residual (`combine`) and writes one norm per stream. Until 2026-12-26 it also wrote residual x norm weight in a
rearranged copy (`packed`); the sections below from before then describe that kernel.

## At the memory limit (2026-12-23): nothing shipped

Times in a loop with warm caches, three runs each, 128 threads a stream as in the engine:

| tokens | combine | time | bytes moved | rate |
|---|---|---|---|---|
| 1,024 | yes | 1.58-1.61 ms | 109 MB | 69 GB/s |
| 1,024 | no | 0.94-0.95 ms | 67 MB | 71 GB/s |
| 256 | yes | 0.39-0.40 ms | 27 MB | 69 GB/s |
| 8 | yes | 19 us | 0.9 MB | 45 GB/s |

The limit is about 69.5 GB/s, so faster instructions give nothing. That is why `grf256`, `grf256-stateful` and the three `sq-*` orders were all level or slower.
Only moving less data can help. Without the packed copy, or without the residual's store, it takes 1.06 ms.

## Together with hc_down_prefill (1,024 tokens, combine)

| what | pack | down | pair | bits |
|---|---|---|---|---|
| shipped | 1.59 ms | 1.65-1.67 ms | 3.24-3.26 ms | |
| `no-packed-store` + `residual-input` | 1.08 ms | 2.14-2.16 ms | 3.22-3.25 ms | same (8, 32, 104, 256, 1,024 tokens) |
| the same with the residual stored in the packed order | 1.08 ms | 1.85-1.86 ms | 2.94-2.95 ms | timing only |

- `residual-input` reads the residual and multiplies by the norm weight itself. It reads every token 33 times, once per 8 output rows. Its
  loads must rearrange the data (+0.27 ms), the multiplications cost 0.04 ms, and the weights take the registers of the fourth token
  buffer (the rest). At 256 tokens the pair is 1-6 % slower.
- With the residual stored in the packed order the loads are plain block loads again. That needs a new layout in every kernel that
  touches the residual. Not built.
- Full fusion was not built. All 33 groups would repeat the addition and the norms, and the residual still has to be read and written once.
- Slices of 32 to 512 tokens that reuse a small packed buffer, so that it stays in the cache, were slower: 5.3 ms at 128 tokens and 4.9-5.1 at
  512, against 4.8 whole (with `hc_up_mix_batch16` behind them). Two buffers that let pack and down overlap did not help either.
- Timing such versions in turn in one process made the whole version look 1 ms slower. Alone, it was the fastest.

## Loose for the gate and the norm

Two steps use GPU functions that round differently from the CPU. Everything else is exact. Measured with the kernel itself over 16 million inputs each
(`compare/gate.cpp`), worst relative error:

| | Kernel to reference | Kernel to exact | Reference to exact |
|---|---:|---:|---:|
| gate, 2 / (1 + exp(-low)) | 3.1e-07 | 2.7e-07 | 1.5e-07 |
| norm, 1 / sqrt(mean square + epsilon) | 1.2e-07 (one float step) | 1.0e-07 | 6.0e-08 |

Gates of 0 and 2 (inputs below -105 and above 60) match exactly.

| Case | Checks | Limit |
|---|---|---|
| `hc_pack-plain` | x is left alone without combine | exact |
| `hc_pack-gate-one` | x + block with a gate of exactly 1 | exact |
| `hc_pack-norms` | norms of 64 streams | 1.2e-07 relative |
| `hc_pack` | the real gate | 4e-07 relative + 4e-07, as x + block x gate can cancel out |

Mistakes put in the shipped kernel's place, each `WRONG` in at least one case: gate factor 2.000002, exp without the low part of ln 2, 1.442694 instead of
1.442695, the gate of another stream, one channel taken twice, one part of the norm taken twice, no epsilon, and the norm's scale off by one millionth.
Only `hc_pack-norms` finds the last two. A gate error below about 4e-07 is left to the "same as shipped" mark.

## Packed rows only below 128 tokens (2026-12-25): shipped

The shipped kernel skips the two packed stores from 128 tokens, decided by the group count. From there `hc_down_prefill_long` reads the residual
itself (`studio/hc_down_prefill_long`, with the timings). `pack-always` is the kernel that wrote the copy at every size; the cases of 54,000 streams
no longer compare `packed`.

`below-128/check.cpp`, m = 1, 7, 8, 32, 64, 127, 128, 129, 200 and 1,024, with and without combine, launched directly and with the group count read
from memory: residual and norms have the bits of `pack-always`; packed has them below 128 tokens and stays untouched from there on. The same for
`moe_hc_pack`. `qwen4_ze_hc_tiled` requires both.

## No packed copy at any count (2026-12-26): shipped

Since `a85d1dc3` the short down kernel reads the residual too (`studio/hc_down_prefill_xmx`), so nothing read the copy below 128 tokens
either. The shipped kernel no longer loads the norm weights, multiplies or stores the copy; `w` and `packed` are still arguments, unused.
`shipped-copy-below-128` is the kernel before. The norm's four groups of four squares, until now interleaved with the products, are four
accumulator chains side by side, added in turn: the same order of additions. The same change is in `moe_hc_pack`.

Bits: every case here and in `moe_hc_pack` says `same` for the residual and norms, as do both `.cl` baselines. `below-128/check.cpp` at
m = 1, 7, 8, 32, 64, 127, 128, 129, 200 and 1,024, with and without combine, direct and indirect: residual and norms as `pack-always`,
packed untouched. Not soaked in the model yet.

`hc_pack` + `moe_hc_pack`, one pair a layer, 20 layers a batch on the same buffers (median of 60 runs, six passes):

| tokens | copy below 128 | no copy |
|---:|---:|---:|
| 8 | 8.8-10.0 us | 7.1-8.1 us |
| 40 | 31.0-31.3 us | 23.8-24.2 us |
| 64 | 103-108 us | 35-45 us |
| 120 | 463-465 us | 200-203 us |

From 64 tokens this loop's buffers fall out of the 8 MB L2 with the copy and not without it, so those rows overstate what the model gains.
The copy is m x 32 KB a kernel: 4.2 MB a layer at 64 tokens, about 2 ms over 40 layers at the memory limit (arithmetic, not measured).

## The pair jumps alike now (2026-12-26)

The jump that leaves the norm to thread 0 split the fused pair of threads 0 and 1, which the PRM forbids for `jmpi`
(`docs/references/README.md`). It worked, so the pair evidently went thread 0's way. Now threads 0 and 1 both go on and store the
same norm; the jump takes threads 2 and up. One compare value changed. The kernel before is `variants/shipped-thread-zero-jump`.

All four cases `same` in three rounds, 544 of 544 tests. Time against the old kernel at 1, 8 and 1,024 tokens (4 streams each,
combine, three processes of 30 runs): 25 and 25 us, 56-58 and 55-60 us, 1.87-1.88 and 1.86-1.87 ms, no difference. Not soaked in the
model.
