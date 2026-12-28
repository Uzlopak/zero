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

## Whole lines per message (2026-12-28): shipped

**Time this kernel on the engine's list, not on the studio's.** `ze_studio` (and `ZeBatch`'s timed run) signals a host-scope event after each
dispatch, which writes the GPU's caches back. The engine's plain list only has a barrier, so `x` stays in the L2. The studio's times of sizes
that fit the L2 are 3 to 5 times too long, and ranked nothing: an earlier round today found "nothing faster" on them. `chain/check.cpp` times
the plain list and compares `x` and the norms (`check TOKENS COMBINE CALLS ROUNDS KERNEL.bin...`; its build line is at its top).

### What shipped

`whole-lines-combine-banks`; the kernel before it is `half-lines`. When combining, lane `k` reads and writes 32 bytes at 32-byte pitch, so each
message moves whole 64-byte lines (before: 32 bytes of each of eight lines). The sum of squares then picks its chains by lane parity, in the old
order of additions. When only packing, the old layout stays. Registers of the block and the gate are renamed (banks).

us a call, plain list, means of 4 runs:

| tokens | 1 | 8 | 32 | 64 | 128 | 192 | 512 | 1,024 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `half-lines`, combine | 2.93 | 4.47 | 10.04 | 16.27 | 27.52 | 41.98 | 542 | 1,072 |
| shipped, combine | 2.95 | 3.85 | 7.33 | 11.61 | 18.74 | 26.60 | 544 | 1,072 |

Without combine it is level at every size (0.98-1.01x). From about 256 tokens memory sets the pace and nothing changes.

Same bits: all four `tests/` cases three times, and `chain/check.cpp` at 1, 2, 7, 8, 64, 128 and 1,024 tokens, both forms. A copy with two adds
swapped `differs` from 8 tokens up, so the check sees the order. `ctest` 593 of 593. `--boundary 1` passes, comparing the kernel with itself.

### Tried and not taken

| variant or probe | result |
|---|---|
| `whole-line-stores(-mov16)`: whole lines for the stores only | 1.2-1.37x from 32 to 192 tokens; whole-line loads add about 10 % |
| `whole-lines(-banks)`: the new layout without combine too | without combine 7-14 % faster at 32-192 tokens, about 1 % slower at 512 and 1,024 |
| compaction (assembled with `igacompact`) | a few percent at 128-192, but uncompacted copies shifted by 64 and 192 bytes gained the same |
| `probes/block-*`, `probes/whole-line-block-loads`: transposed block messages | no better than whole-line gathers and scatters |
| `*-l1-*` cache settings, both bases | nothing; loads uncached in L1 slower |
| `probes/no-barrier` (wrong norms) | 3-4 % at 1-32 tokens, 0-2 % above: the ceiling of any replacement |
| `slm_size` | already 64 bytes, the 16 sums |
| `probes/eight-threads`: 8 threads, two pieces of 128 channels each | 0.97x at 1-2 tokens, 1.03-1.08x at 8-64, level from 128 |
| `probes/one-thread`: one thread a stream, 16 pieces in a loop, no SLM, no barrier | 0.6-0.75x at 1-8, 1.10-1.20x at 32-192, 1.04x at 256, 0.96x at 512-1,024 |

`eight-threads` and `one-thread` give the shipped bits with combine (1 to 1,024 tokens); they are probes because they have no path without
combine. Both take another work group (`check.cpp`: `KERNEL.bin@64`, `@8`). The engine records prompts once for any token count, so picking
`one-thread` for 32-256 tokens only would need both in the list with one group count set to 0.

### `one-thread`, further (with a pasted review)

Combine only, plain list, us a call, means of 3 runs. The folded and fusion copies give the shipped bits (1, 2, 7, 8, 64, 128, 1,024 tokens).

| tokens | 1 | 8 | 32 | 64 | 128 | 192 | 256 | 512 | 1,024 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| shipped | 2.94 | 3.43 | 6.83 | 10.94 | 18.79 | 26.39 | 241 | 532 | 1,062 |
| `one-thread` | 4.79 | 4.52 | 5.92 | 9.63 | 16.70 | 23.09 | 232 | 549 | 1,103 |
| `one-thread-folded-waits` | 4.69 | 4.42 | 5.93 | 9.55 | 16.41 | 23.57 | 232 | 548 | 1,104 |
| `one-thread-folded-scalar` | 4.53 | 4.34 | 5.94 | 9.55 | 16.41 | 24.03 | 232 | 549 | 1,104 |
| `one-thread-no-fusion` | 4.78 | 4.34 | 5.90 | 9.62 | 16.83 | 24.49 | 241 | 551 | 1,107 |

(The folded copies read 2-4 % slower than `one-thread` at 192 tokens; not followed up.)

| claim of the review | outcome |
|---|---|
| 12 `sync.nop` a turn can go onto instructions | the count is right; an instruction takes one token and no `A@1` beside it, so its snippet does not assemble. Folded to 2 a turn: `folded-waits` |
| add subregisters directly, without the `mov`s | wrong for 4 and 2 lanes: `one-thread-direct-regions` differs at every size (`asm-check` `forms`). The one-lane add is legal: `folded-scalar` |
| move set A's reduction behind set B's loads | they are the first instructions of a turn already |
| SIMD16 doubles the ALU rate | wrong on this chip: the units are 8 lanes wide. Two sets of 16 lanes would not fit 128 registers either |
| the inline data makes the `send.dc0` unnecessary | the arguments the kernel uses sit at bytes 48-91, and 32 bytes are inline |
| end the thread with the last store | the assembler takes it; not run, as it risks a hang to save one message a thread |

256 registers (`.ze_info` only): no change.

**Why it stays 4 % behind on long prompts is open.** It moves the same bytes to and from memory as the shipped kernel (counters at 1,024 tokens),
at 73 % occupancy against 81 %. The ratio is 0.96-0.97 at every size from 512 to 4,096 tokens, so it is not the drain at the end of a dispatch.

### A second review: one store a norm (shipped, no measurable gain)

The shipped kernel is now `one-norm-store`: subgroups 0 and 1 still both sum the part totals, as they run fused, but only subgroup 0 stores the
norm (`(W&f0.1) send.ugm`). It was stored twice with the same value. Level with `whole-lines-combine-banks`, the kernel before it, over 10
processes each: 0.996-1.008x at 2, 8, 16, 64 and 128 tokens. Same bits: the four `tests/` cases three times, and `chain/check.cpp` at 1, 2, 7, 8,
64, 128 and 1,024 tokens, both forms. `ctest` 593 of 593.

| claim of the review | outcome |
|---|---|
| `sync.allwr` before the adds stalls every pipe; put tokens on the `mad`s | it waits for messages only. `mad-token-waits`: same bits, nothing measurable |
| the waits before `Lpack` hold the sum of squares for nothing | true of the `sync.allrd` (stores reading `x`), not of the `allwr`. `sums-while-storing`: 1.04x at 8 and 16 tokens in 10 of 10 processes, 0.986x at 64 in 8 of 10; level from 128. Not shipped for the loss at 64, cause unknown |
| add the 16 part totals as a tree | changes the order of addition, so the bits; its regions also read other lanes (`asm-check` `forms`) |
| one `math.exp` is exact enough for the gate | a numerics change: the extra steps keep the rounding error of `x * log2(e)`, and `math.exp` is off by up to 2.12 ulp. Not built |
| subgroup 1 stores the norm a second time | true: `one-norm-store` |

### A third review: nothing shipped

Against `one-norm-store`, plain list, 12 processes each in rotating order, both forms; all three give the shipped bits (1, 2, 7, 8, 64, 128,
1,024 tokens). The plain form of `stores-cache-5` is unchanged code and differed by up to 2 %, so read that as the noise.

| claim of the review | outcome |
|---|---|
| put `{$2.dst}` on the `mad` of r48 and `{$5.dst}` on the next one | a race: the first `mad` reads r64, which is `$5`'s. `asm-check` `tokens` reports it; not run. `one-thread-folded-waits` is the safe form |
| `sync.allwr` at `Lpack` waits for the stores; tokens on two `mul`s | `mul-token-waits`: level (0.98-1.00x combine) |
| add `r108.4`, `r108.2`, `r108.1` directly | wrong for the first two (`one-thread-direct-regions`). The last is legal: `scalar-last-add`, one instruction a thread, level |
| the stores of `x` use cache setting 2; try 5 and 6 | they use 0. 6 was tried. 5 (`stores-cache-5`) was not, see below |

`stores-cache-5`, combine, `hc_pack` alone: 1.10x at 512 tokens and 1.02x at 1,024, but 0.39x at 8, 0.18x at 64 and 0.15x at 192. It presumably
writes past the L2. With `hc_down_prefill_long` after it (`PACK=FILE chain/slices.cpp`, same outputs), the pair:

| tokens | 128 | 192 | 256 | 512 | 768 | 1,024 |
|---|---:|---:|---:|---:|---:|---:|
| shipped / cache 5 | 1.01 | 0.89 | 0.86 | 0.95 | 0.99 | 0.99 |

Probes give wrong results and only show a time; they are not in `variants/`. To time one, copy its folder under `build/`, run
`ocloc asm -file hc_pack.bin -dump COPY -device arl-h` and give the `.bin` to `chain/check.cpp`.

### What is left

At the memory limit, only moving less data. After the combine, `hc_down_prefill` or `hc_down_prefill_long` reads `x` again at once: 32 MB per
1,024 tokens in each layer, about 0.46 ms at 69.5 GB/s.

A down kernel that took over the addition and the norms is not a plain move. `hc_down_prefill_long` multiplies every input by its stream's norm
while converting it, before the matrix product, so it would need a stream's norm before its first chunk of 256 channels. That means reading the
stream twice, or applying the norm later, which changes the rounding (not allowed without the user's word). Not built.

**Slices** (`chain/slices.cpp`: pack and down in turns over slices of a chunk, so that down finds `x` in the L2; same bits, plain list, two runs):

| slice of 1,024 tokens | whole | 512 | 256 | 128 | 64 | 32 |
|---|---:|---:|---:|---:|---:|---:|
| us | 1,866-1,934 | 1,998-2,008 | 1,975-2,016 | 2,572-2,609 | 4,028-4,060 | 6,935-7,165 |

At 512 tokens: whole 1,030 us, 256 999, 128 1,343, 64 2,141. No gain at any size.
