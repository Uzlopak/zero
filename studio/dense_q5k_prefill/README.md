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

- It does not reach the memory limit: a call moves 38 MB (22 read, 17 written) at about 24 GB/s, a third of 69.5 GB/s.
- Main memory costs about 0.17 ms: with the same messages, but all weights and results in the cache, it takes 1.42 ms. The other 0.25 ms of memory time is
  traffic between threads and cache.
- Counters (`unitrace -q`), million clocks: shipped 4.1, without writes 3.5, weights and results cached 3.3, no memory access 2.8. The products alone
  keep the matrix units busy for 1.1 (0.48 ms). Even without memory access they work only 40 % of the time.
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

- `staggered-start`: groups of the first round start up to three steps apart, so that they do not write together. 1.00-1.02x at 512 tokens, 8,192 rows, 0.97-0.99x
  at 64. Shorter delays change nothing, longer ones cost 2-17 %.
- `two-row-sets-per-thread`: a thread goes on with the next rows while its writes drain. 0.99-1.00x at 512 tokens, 0.80x at 64, where half of the threads are
  missing. Four sets are slower still.
- `swapped-store-order`: every other pair of threads writes tokens 32-63 first. 0.99-1.00x.
- `exact-sum-waits-wide-adds`: the sums wait only for what they read, and the decoder subtracts 1,024 from 16 values at once instead of 8. 0.96-1.01x together,
  no difference alone.
- `early-activation-loads` (2026-12-24): the second pair of activation loads of a tile starts as soon as the products have read the old values, 16 sums
  earlier. 0.99-1.01x at 512 tokens, 8,192 rows, 0.98-1.01x at 4,096 rows, 0.98-1.00x at 64 tokens; three runs each.
  Separate wait ids for the value and the error products cannot help: all of them read the same `r92`-`r107`, which the wait protects.
- `dpasw-activations` (2026-12-25, shipped the same day, see below): the loop's 64 `dpas` are `dpasw`, so threads 2n and 2n + 1 share each activation tile.
  A thread loads four of its eight token rows (128 B from shared local memory instead of 256, at `r6.7` = `r3.5` + 128 for the odd thread). Same bits,
  also in the test case (70 tokens, 384 rows, half a row group). Speed against the shipped kernel, 40 rounds a run, alone on the GPU:
  1.017-1.040x at 512 tokens, 8,192 rows (five runs), 1.017-1.032x at 4,096 rows (four runs, one more 0.98x with the clock unsteady), 1.008x at
  64 tokens. It is 11.4 % of prompt GPU time (profile of 2026-12-25), so about 0.2 % of a prompt. Not measured with `zero bench`.

So the time of the writes does not depend on when they happen. Nor on where: a contiguous 4 KB block a thread or 64 KB a group instead of lines 32 KB apart gave
1-2 %, with 1 % for an unchanged copy, and would need another reader. Decoding is not the brake either: a copy without it was no faster.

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

## Read pattern, cache settings and grid (2026-12-23)

Speed against the shipped kernel, two rounds. An unchanged copy varied by up to 2 %.

| Change | 512 x 8,192 | 512 x 4,096 | 64 x 8,192 |
|---|---:|---:|---:|
| Eight rows interleaved word by word, one contiguous read each (`packed`) | 1.10-1.11x | 1.09-1.10x | 1.14-1.15x |
| `packed`, writes streamed past L1 | 1.12-1.13x | 1.13x | 1.19x |
| Writes streamed past L1 only (cache setting 6) | 1.01-1.02x | 1.03x | 1.01-1.03x |
| Writes with cache setting 7 only | 1.01x | 1.03x | 1.01-1.02x |
| Writes with cache setting 2 or 4 | 1.00x | 1.00x | 1.00-1.01x |
| Other cache settings for activations or weights | 0.99-1.00x | 0.99-1.01x | 0.98-1.01x |
| Groups of 512 rows sharing the activations | 0.90-0.93x | 0.95x | 0.94x |
| Grid with rows first | 0.71-0.73x | 0.93x | 1.00x |

`packed` needs repacked weights: dword `d` of row `r` in a block goes to dword `8 * d + r % 8` of a 1,408-byte block for eight rows.
On repacked weights `packed` and `packed` with streamed writes gave the shipped bits in six shapes, 8 to 512 tokens and 128 to 8,192 rows.

### The other readers of these weights (2026-12-24)

Four more kernels read them and would have to change too. All versions below gave the shipped bits: 12,288 rows of 2,048, four layers with weights of
their own, four runs. Speed against the shipped kernel, medians of 40 to 100 interleaved rounds; an unchanged copy was within 0.2 %.

| Kernel | Version for the new order | Speed |
|---|---|---:|
| `dense_q5k_row` | contiguous reads | 1.02x |
| `dense_q5k_verify`, 2, 4, 8 tokens | contiguous reads | 1.00x, 1.00x, 1.01x |
| `dense_q5k_gdn` | one row a thread, scattered reads | 0.93x |
| `dense_q5k_gdn` | eight rows a thread, one a lane | **0.96-0.97x** |
| `dense_q5k_m8`, 1, 2, 4, 8 tokens | one row a thread, scattered reads | 0.95x, 0.92x, 0.82x, 0.78x |
| `dense_q5k_m8`, 1 to 5 tokens | eight rows a thread, one a lane | 0.98x, 0.98x, 0.98x, 0.99x, 1.00x |
| `dense_q5k_m8`, 6, 7, 8 tokens | eight rows a thread, one a lane | 1.04x, 1.14x, 1.25-1.30x |

`dense_q5k_gdn` runs at the memory limit (71 GB/s); with eight rows a thread it reads about 69. Two thirds of the gap is the read pattern, one third
arithmetic between the reads. These did not close it: reading two panels ahead, reads of 64, 128 or 512 bytes, cache settings, groups of 1, 8 or 16
threads, other row strides, fetching the next thread's weights. The order in the next section does.

### Pieces of 32 bytes: no kernel loses more than 0.7 % (2026-12-24)

Each row keeps 32 bytes in a row, and eight rows still share one 1,408-byte block. A kernel can then give each thread one row again, and
`dense_q5k_prefill` still reads 256 contiguous bytes for eight rows. For row `r`, `l = r % 8`, the block starts at `(r / 8 * blocks + b) * 1408`:

| Bytes of the Q5_K block | Place in the shared block |
|---|---|
| 0-15, header | `16 * l` |
| 16-47, fifth bits | `128 + 32 * l` |
| 48-175, nibbles, piece `p` of 32 bytes | `384 + 256 * p + 32 * l` |

All versions gave the shipped bits. Same set-up as above, medians of 60 rounds; an unchanged copy was within 0.3 %:

| Kernel | What changed besides the addresses | Speed |
|---|---|---:|
| `dense_q5k_prefill`, 512 x 8,192 and 64 x 8,192 | writes streamed past L1 | 1.11-1.15x and 1.17-1.22x |
| `dense_q5k_row` | weights read with cache setting 5 | 1.01x |
| `dense_q5k_verify`, 2, 4, 8 tokens | weights read with cache setting 5 (default: 0.98-0.99x) | 1.01-1.02x, 1.01x, 1.01x |
| `dense_q5k_gdn` | activations 16 lanes wide | 1.00x |
| `dense_q5k_m8`, 1 to 5 tokens | two pieces per 16-lane load, activations 16 lanes wide | 0.996x, 0.993x, 0.998x, 0.997x, 0.999x |
| `dense_q5k_m8`, 6, 7, 8 tokens | the same | 1.01x, 1.04x, 1.02x |
| `dense_q5k_m8`, 6, 7, 8 tokens | eight rows a thread, 256 registers | 1.03x, 1.12x, 1.25x |

Other piece sizes: 64 bytes gives `dense_q5k_m8` 1.00x at 1 to 5 tokens, but `dense_q5k_gdn` 0.99x and `dense_q5k_prefill` only 1.05-1.13x. 128 bytes gives
0.99x, 0.99x and 1.01-1.08x. One whole cache line per row for all parts gives `dense_q5k_gdn` 0.98x and `dense_q5k_prefill` 1.02-1.09x.

Shipped on 2026-12-24. The loader makes the order once (`Qwen4ZeWeights::interleaved`, `qwen4_ze_interleave_q5k`), for `attn_qkv_gate` only.
`dense_q5k_m8` still ships in the old order for the MTP draft's own weights; its version for the new order is `dense_q5k_gdn_verify`.
The kernels in the new order are in `shaders/`. `compare/interleaved-32/` keeps the one that does not ship, `dense_q5k_m8` with eight rows a thread.

The studio's cases and references use the new order. The older variants read the weights row by row and are in
`studio/_archive/dense_q5k_prefill/`.

## In the model (2026-12-24)

`zero bench`, all experts resident, old and new build alternating; median of the ratios of the rounds. Same text and same accepted drafts in eight
modes (nvfp4 and f32: greedy, MTP, DFlash 2; nvfp4 sampled; f32 n-gram with MTP).

| | old | new | change by round |
|---|---:|---:|---|
| nvfp4, 2,048-token prompt | 647 | 655 tokens/s | +1.1 to +1.3 %, 4 rounds |
| nvfp4, 512-token prompt | 662 | 672 | +1.1 to +1.7 % in 6 of 7 rounds, one disturbed (-5.5 %) |
| nvfp4, 64 generated | 22.6 | 22.8 | +0.7 to +1.3 %, 4 rounds; unexplained, the one-token kernel is level |
| f32, 2,048-token prompt | 660 | 662 | +0.3, -3.1, +1.5 %: unclear, repeats stopped |
| f32, 64 generated | 23.9 | 24.0 | 0.0 to +0.5 %, 3 rounds |
| MTP nvfp4, code / prose | 33.8 / 22.8 | 34.0 / 22.9 | +0.2 to +1.1 %, 3 rounds each |
| MTP f32, code / prose | 36.5 / 24.4 | 36.6 / 24.4 | -0.3 to +0.4 %, 3 rounds each |

## Shipped (2026-12-25)

`dpasw-activations` is now the kernel in `shaders/`; the one it replaced is `variants/shipped-dpas`. In the model the logits equal
the old kernel's at prompts of 200, 1,000, 1,048 and 2,040 tokens with NVFP4 (200 and 1,048 with f32 too).

## Copy-ahead (2026-12-25, shipped)

Each step's barrier now guards tiles that were written one step earlier:

- Three buffers of 8,704 bytes in shared local memory instead of two (`slm_size` 26,112). Step `k` reads buffer `k % 3` and writes step `k + 1`'s tiles to
  buffer `(k + 1) % 3` right after the barrier. The next barrier then has a whole step of time, not the decode of 16 rows.
- The next step's activations are loaded at the start of a step into `r116`-`r123` and `r244`-`r251`, which the decode does not use. Three weight-load
  address registers moved out of that range (`r118`, `r120`, `r122` to `r72`, `r74`, `r224`).
- Step 0's tiles are copied before the loop; the last step loads and copies nothing.

Same bits: the test case, 45 runs at 8, 64 and 512 tokens, the 4 GiB boundary check, and `ctest` (532 of 532). The old kernel is
`variants/shipped-copy-own-step`. Studio times, ms, alone on the GPU (the 512 x 8,192 run had a slow mode up to 2 ms for every variant, so it gives p10
of the flush probe, six alternating processes):

| Tokens x rows | Before | Copy-ahead |
|---|---:|---:|
| 8 x 8,192 | 0.204 | 0.201 |
| 64 x 8,192 | 0.245 | 0.235 |
| 128 x 8,192 | 0.397 | 0.375 |
| 512 x 4,096 | 0.708 | 0.676 |
| 512 x 8,192, p10 without write-back | 1.260-1.270 | 1.212-1.252 |
| `1g` (262,144 tokens, 256 rows) | 11.50-11.82 | 11.54-11.74, no difference |

### In the model

- Repeated-output check: prompts of 8, 64 and 200 tokens 100 times each, 1,000 and 2,040 tokens 80 times each, NVFP4 cache. All 460 rounds gave the
  logits of the old kernel (4 rounds a length).
- `zero bench`, NVFP4 KV, all experts resident, old and new kernels in alternating processes, two rounds pooled. No loss; the expected gain, about 0.4 %,
  is below the scatter. The GPU hit its peak power limit in about two thirds of the samples (`reason_pl4`, 1.7-2.0 GHz), and run medians differed by up to
  17 %.

| Tokens/s, median | Old | New | Samples each |
|---|---:|---:|---:|
| prompt, 512 | 821.1 | 828.1 | 50 |
| prompt, 1,024 | 895.7 | 900.5 | 50 |
| prompt, 2,048 | 895.9 | 903.6 | 50 |
| generation, 128 | 22.67 | 22.89 | 20 |

## What limits it (2026-12-25)

Parts removed from the kernel before copy-ahead (`studio/dense_q5k_parts`), 512 x 8,192, studio times: whole 1.325 ms, without stores 1.203, barrier
1.262, weight loads 1.275, activation loads 1.280, all of these 1.118.

- **The matrix units set the pace.** A saturated probe does 15.9 billion `dpas` a second (`studio/xmx_rate`), so the kernel's 16.8 million need 1.09 ms.
  The "43 % busy, 26 %" above is wrong: the counter `xmx%` reads about 42 at full load, and the kernel was about 82 % busy.
- Half of the `dpas` are for the rounding errors, so the floor moves only with the numbers.
- **A studio time includes a write-back of the caches.** The timing event signals at host scope. `studio/dense_q5k_parts/flush_probe.cpp` times the same
  dispatch both ways: 0.250 against 0.219 ms at 64 tokens, 1.311 against 1.270 ms at 512. The engine's command lists without events do not pay it.
  So part of the "cost of the writes" above is the write-back, not the kernel.
- Reading x16 and x16lo in every thread, without shared local memory and barrier, is 1.34x slower (`dense_q5k_parts/variants/direct-loads`).

Tried on the same day, no gain: `weight-prefetch` (the next step's nibbles to L2 ahead; level at 64 and 512 tokens). `stores-l3-uncached` and
`stores-uncached` (cache settings 5 and 1 on the stores) are 1.2x and 1.8x slower.

## The FP16 bias subtraction at 16 lanes (2026-12-26): shipped

`add (8|M0)` on `:hf` fills half a register; one `(W) add (16|M0)` does two (`studio/dense_q5k_row`). 64 adds became 32. The one
before is `variants/shipped-8-lane-add`. Same bits in the test case. Three rounds of 30 runs against the old kernel: 512 tokens
1.008-1.021x, 128 tokens 0.997-1.020x, 64 and 8 tokens 0.997-1.008x, the test case 0.993-1.000x. Not soaked in the model.

## Odd scale register (2026-12-28): no gain, not shipped

`variants/scale-odd-register`: the first row set's scales are in `r113` instead of `r114`, and the second set's decode uses `r114` as its scratch. Then no `mad`
reads three registers of one parity (30 lines before), and `asm-check --only banks` counts 22 lost clocks a loop step instead of 38. The 38 collisions of two
registers stay: no register is free across the loop.

Same bits (`asm-check --renamed`, the test case, every bench shape). Three runs of 30 rounds a shape against the shipped kernel, medians, with an unchanged
copy beside it:

| Tokens x rows | `scale-odd-register` | Unchanged copy |
|---|---:|---:|
| 8 x 8,192 | 0.999x | 1.000x |
| 64 x 8,192 | 0.998x | 0.996x |
| 128 x 8,192 | 1.000x | 0.997x |
| 512 x 4,096 | 0.998x | 0.999x |
| 512 x 8,192 | 1.002x | 0.998x |

The matrix units set the pace, so fewer clocks on the float unit do not show.

## `asm-check` findings (2026-12-28): shipped

`variants/uniform-jumps-bfn-banks`, on top of `scale-odd-register`, shipped; the kernel before is `variants/shipped-jumped-guards`. Same bits.

- **The two jumps that could split an EU pair are gone.** A row slice past the count was skipped with a `jmpi`, and so were the final stores. The first is a
  predicated `mov`, the second a predicate on each store.
- **One `bfn` for each two-instruction logic expression.** On this chip `bfn.0xF8` is `(src0 & src1) | src2`.
- **Fewer float bank collisions:** the token sum is in `r97` instead of `r108`, and two pairs of accumulators swapped places. `asm-check --only banks`: 38 to
  22 collisions, 22 to 12 clocks a loop step. The rest are a scalar against an accumulator, and the 64 accumulator pairs cover every bank class.
- **The integer collisions of the bias `bfn` are gone**, and 48 of the accumulator zeroings fill the waits of the setup, with `{I@n}` for the three `{A@1}`
  waits there.

`variants/early-tile-loads` adds one more step: the next step's sums are computed before the barrier, so that the first tile's five loads go out as soon as
it opens. Same bits (also 60 runs in a row), no faster than the above, and the `latency` note stays. Not shipped.

Medians against the old kernel; three runs of 30 rounds, and six more of 40 from 128 tokens on. The controls are an unchanged copy and
`probes/shifted-copy`, the old kernel with 32 `nop`s in front (does code position explain a small gain?).

| Tokens x rows | Shipped | `early-tile-loads` | Unchanged copy | Shifted copy |
|---|---:|---:|---:|---:|
| 8 x 8,192 | 1.002x | 1.002x | 1.000x | |
| 64 x 8,192 | 1.003x | 1.000x | 1.000x | |
| 128 x 8,192 | 1.004x | 1.006x | 1.001x | 0.999x |
| 512 x 4,096 | 1.002x | 1.004x | 0.999x | 0.998x |
| 512 x 8,192 | 1.002x | 1.001x | 0.999x | 0.999x |

About 0.3 %, close to what this timing resolves. Not measured with `zero bench`.

Left as they are: `passes` (the engine already gives this kernel 512 tokens at a time, whose 4 MB of activations stay in the L2), `cache` (the settings
were timed, above), `barrier` (groups of 512 rows were 0.90-0.95x) and `latency`.

## No float bank collisions (2026-12-28): no gain alone, shipped on 2026-12-29 with the next section

`variants/sums-off-scalar-banks` renames 29 registers of what shipped then, so that `asm-check` has no `banks` line left (22 collisions before). Banks 8 and 14
hold the values every tile reads: the token sum (`r112`), the scales (`r113`, `r16`) and the minima (`r29`, `r253`). The fourteen row tiles that were in
those banks moved to registers that held addresses and scratch values, and those took their places. `asm-check --map` shows no register free across the
loop, so it is a swap. The second minima in `r28`, an even register, gave 64 `mad`s with three registers of one parity; `r29` has none.

Same bits (`asm-check --renamed` against what ships, the test case, every bench shape). Medians against what ships; three runs of 30 rounds, and six more
of 40 from 128 tokens on:

| Tokens x rows | `sums-off-scalar-banks` | Unchanged copy |
|---|---:|---:|
| 8 x 8,192 | 0.998x | 0.999x |
| 64 x 8,192 | 0.998x | 1.000x |
| 128 x 8,192 | 1.001x | 1.002x |
| 512 x 4,096 | 0.999x | 1.000x |
| 512 x 8,192 | 1.001x | 1.000x |

Is the float code faster and only hidden? Probes, each alone in its process, 512 tokens, wrong results on purpose; the fast clock's time in ms:

| 4,096 / 8,192 rows | What ships | `sums-off-scalar-banks` |
|---|---:|---:|
| no `dpas`, `dpasw` | 0.485 / 0.908 | 0.487 / 0.909 |
| no `dpas`, `dpasw`, global load or store (`probes/alu-only-*`) | 0.327 / 0.642 | 0.329 / 0.646 |

No: the collisions cost nothing that shows here.

## Cache setting and decode tail (2026-12-29): shipped

`variants/decode-tail-after-loads` shipped, with the `{Compacted}` tags below; the kernel before is `variants/uniform-jumps-bfn-banks`. Same bits,
no faster. On top of `sums-off-scalar-banks`:

- The activation loads take cache setting 4 (cached at both levels, `0x0288F580`) instead of the default.
- The last 16 decode `add`s of rows 8..15 run behind the five loads of the first tile, not before the barrier.

`asm-check --report` shows only `passes` and `barrier`. `passes` needs a third grid dimension and a host change, and the engine already gives the
kernel 512 tokens at a time, whose 4 MB of activations stay in the L2. `barrier` names every barrier in a loop, so only another design removes it;
group sizes were tried (groups of 512 rows: 0.90-0.95x).

Medians against the kernel before (three runs of 30 rounds, nine of 40 from 128 tokens on):

| Variant | 8 x 8,192 | 64 x 8,192 | 128 x 8,192 | 512 x 4,096 | 512 x 8,192 |
|---|---:|---:|---:|---:|---:|
| `decode-tail-after-loads` | 0.998x | 1.000x | 1.003x | 1.000x | 1.001x |
| `activations-cached` (setting 4 alone) | 1.000x | 1.000x | 0.999x | 0.999x | 1.001x |
| `activations-cached-loads-early` | 0.998x | 0.998x | 0.999x | 0.993x | 0.998x |
| `loads-before-decode-tail` | 0.997x | 0.998x | 0.996x | 0.991x | 1.001x |
| `activations-past-l1` (setting 2, on the line above) | 0.977x | 0.993x | 0.997x | 0.972x | 0.987x |
| unchanged copy | 0.998x | 0.998x | 1.001x | 1.002x | 0.999x |

`loads-before-decode-tail` computes the next step's sums before the barrier, so that the first tile's loads go out right behind it. It clears the
`latency` line too, but it is slower at 512 x 4,096 in two runs, probably because every thread now waits for those two products at the barrier.

### `{Compacted}`: shipped

`variants/compacted` is what ships: `decode-tail-after-loads` with 570 more `{Compacted}` tags, added by `scripts/studio_add_compacted.sh`. The code is
18,992 instead of 23,552 bytes. Same bits.

The position test: both kernels as they are and with 32 `nop`s in front of the fifth instruction (`probes/shifted-*`), against the kernel without the
tags. The `nop`s stand behind the third instruction, where the kernel's one relocation points; whether the driver writes there is not known.

| Tokens x rows | `compacted` | shifted `compacted` | shifted, no tags | Unchanged copy |
|---|---:|---:|---:|---:|
| 8 x 8,192 | 1.004x | 1.004x | 1.000x | 1.003x |
| 64 x 8,192 | 1.003x | 1.003x | 1.001x | 1.002x |
| 128 x 8,192 | 1.002x | 0.997x | 0.996x | 0.999x |
| 512 x 4,096 | 1.005x | 1.002x | 0.999x | 0.998x |
| 512 x 8,192 | 1.003x | 1.006x | 0.999x | 1.002x |

An earlier run gave 1.002-1.006x. So 0.2-0.5 %, about what this timing resolves, and no size slower at either position. A later edit that adds an
instruction needs no tag; one that changes a tagged instruction into one that cannot be compacted makes `ocloc asm` stop with "unable to compact
instruction", without a line number.

Not measured with `zero bench`.

## `dpas-macros` (2026-12-31): no gain, not shipped

The two chains of a tile (`r116`, `r244`) issued as `{Atomic}` pairs, 16 macros, with a `sync.nop {$9.dst}` between the two pairs of a
group. Same bits in the test case and five bench shapes, no `waits` or `tokens` finding. Plain `ze_studio` timing, two rounds: 64 to 512 tokens
0.993-0.996x beside an unchanged copy at 0.999-1.001x. Xe-Forge gate (`studio_gate.sh`, 512 x 4,096): INDISTINGUISHABLE, p10 0.991,
p90 1.030. Trial tree: `build/xe-forge/trials/dense_q5k_prefill`.
