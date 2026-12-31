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

## Loads sent earlier (2026-12-27): `panels-as-freed-dpasw-acts` shipped

Shipped in `8e555d6c`: the kernel in `shaders/` is this variant with two comments corrected. In this section `shipped` means the kernel before it. In the
model (`zero bench --generate`, MTP) the gain is within the noise: 46.03 and 46.01 t/s (code) and 25.97 and 25.93 (prose), against 45.89 and 25.92
with the old kernel. Not soaked in the model when it was committed, although the load order changed.

The engine does not call 12,288 rows: in the MTP check `src/runner/prefill_record.cpp` records two dispatches a layer, 8,192 rows (Q, K, V) and 4,096
rows (the gate, weights 8,192 rows on). Time them with `timing/engine.cpp` (`engine ROUNDS DIR...`, the first DIR is the bit reference; env `TOKENS`,
`SHAPES` 0 both dispatches, 1 8,192, 2 4,096, 3 12,288, other numbers that many rows; `CHECKS=0` skips the bit compare).

    g++ -O2 -std=gnu++23 -fno-exceptions -I src studio/dense_q5k_verify/timing/engine.cpp -o engine \
      build/libqwen4_ze.a build/libzero_ze.a build/libzero_core.a build/librapidyaml.a -lze_loader

The winner is the shipped kernel with three changes:

1. The next block's panels 0, 1 and 2 are sent one by one, after chunks 1, 3 and 5, as soon as their registers were read for the last time (the
   shipped kernel sends the three together after chunk 6's start).
2. Chunk 0's activations of a block are sent at the end of the block before.
3. `dpasw`: threads 2p and 2p + 1 load half of each activation tile.

Same `.ze_info`, arguments and host grid. Bits: exact and `same` in the four test cases (5 repeats), across the 4 GiB boundary, and against the
shipped kernel with fresh weights at 1-8 tokens (32, 64, 4,096 rows, both engine dispatches, one 12,288). `check_ze_waits`, `_pointer`, `_carry`,
`pair_jumps.py` (with `--jmpi`) pass; the tokens were checked by hand.

us a layer, 20 rounds, two runs, 2, 3, 4 and 8 tokens:

| Dispatch | shipped | winner | speed |
|---|---:|---:|---:|
| 8,192 rows | 189-192 | 183-186 | 1.033-1.034 |
| 4,096 rows | 105-106 | 99-101 | 1.055-1.058 |
| both | 292-297 | 280-285 | 1.041-1.043 |

Studio cases (`bench/m{2,8}-n{32,4096,8192}.yaml`, 30 repeats): 32 rows 1.06x, 4,096 1.045-1.049x, 8,192 1.03x. With the weights held in the cache
(a probe copy reading one block over and over, so arithmetic sets the pace) it is 1.02-1.07x at 1,024-12,288 rows. With the real weights it is
1.16x at 1,024 rows (8 tokens), a size the engine does not dispatch.

What each change gave at 4,096 and 8,192 rows: `panels-as-freed` alone 1.02-1.05x; the activations ahead about 1 % more; `dpasw` nothing at the
memory limit (1.00-1.015x) and 1.01-1.04x with cached weights (it also halves the activation loads).

## Tried without gain (2026-12-27)

All same bits. Speed against the shipped kernel at the engine's two dispatches unless said.

| Variant | What | Speed |
|---|---|---|
| `dpasw-shared-tiles` | `dpasw` alone | 1.00-1.015x |
| `acts-block-ahead` | change 2 alone | 0.975-1.00x (1.01-1.02x with cached weights) |
| `dpasw-acts-ahead` | changes 2 and 3 | 0.98-1.02x |
| `panels-as-freed-dpasw`, `panels-as-freed-acts` | two of the three | 1.015-1.06x |
| `weights-block-ahead` | the whole next block (header, fifth bits, panels) loaded a block ahead into `r178`-`r221`, 22 `mov` | 0.93-0.97x |
| `header-block-ahead` | header and fifth bits sent with the panels after chunk 6, into `r180`, moved at the end | 0.99x |
| `header-staged` | winner plus header and fifth bits sent after chunk 1, moved at the end | 0.6-1 % below the winner |
| `panels-at-block-end` | panels 0-2 sent with the header | 0.96-0.98x |
| `fewer-threads-slm16k`, `-slm32k` | unused SLM, timed at 8 tokens only | 0.93-0.98x, 0.89-0.93x |
| `weights-cache-0`, `-1`, `-6` | cache setting of the weight loads (shipped: 5), on the winner | level with the winner |
| `acts-cache-4` | cache setting 4 on the activation loads, on the winner | level |
| `stores-cache-6` | cache setting 6 on the stores, on the winner | level |

`next-acts-mid-chunk` is the winner with chunk 0's activations of the next block sent in chunk 7, right after its sum `dpasw` (behind their
own jump), not after the header loads; it also has two corrected comments. Same bits (test cases 10 times, 4 GiB boundary, 1-8 tokens). Three runs,
2, 3, 4 and 8 tokens, against the winner: 0.99x at 8,192 rows, 0.985-0.99x at 4,096 and 0.99x for both dispatches. It is faster where the engine
does not dispatch or the weights are cached: 1.02-1.05x at 32 and 1,024 rows, 1.00-1.02x in the cached probes. Not the one to ship. The two comments
are stale in the winner's variant folder and corrected in the shipped kernel: the activations of a tile half take four registers, not eight, and the
panels are no longer loaded before chunk 6.

So more requests in flight do not help, earlier ones into free registers do. Why the panel order matters at the memory limit is not known.

Computing the activation sums once instead of in every thread was not built: a copy without the sums' `dpas` and `add` is level at the memory
limit and only 2-3 % faster with cached weights, and sharing them would need local memory and a barrier a group.

Not tried: a 128-GRF version (the registers do not fit without rebuilding the unpacking), `{Compacted}`, a second register set by unrolling the
block loop, rows split so that 4,096 rows fill more than one round of threads (splitting the blocks instead would change the order of the sums).

Outside the kernel: both dispatches together take 280-285 us a layer with the winner, one dispatch of 12,288 rows 263-268 us. Recording one
dispatch (the gate rows follow Q, K, V in the matrix, but its output is another buffer) is a host and argument change, not made.

## `bank-free` (2026-12-31): shipped, level

The bank findings of `asm-check` are gone, same bits:

- The eight token sums moved from `r160..167` to `r193..200`: they take the `dpasw` sums with the same parity, so whatever register held the scales,
  three were of one parity. The scales and minima are in `r184` and `r186`, out of the sums' banks.
- The integer ones as in `dense_q5k_row` `bank-free`: decode constants in `r84`, a copy of the nibble mask in `r76` for the block that reads `r34`,
  the last block's masked bits two registers up, and `bfn` for the fields of groups 4-7.

Level at 2-8 tokens and 32-12,288 rows (0.999-1.001x; 1.01x at 2 tokens, 32 rows). Left: `cache` (tried above), `chain` (`dpas-alternated`, no
difference), `stall` (not tried), `lines`, and 8 `tokens` warnings the shipped kernel had too.

## `exit-wait` (2026-12-31): shipped, level

The 8 `tokens` warnings of `asm-check` are gone. They were false: the last pass of the loop asks for no panel, so none is under
way behind it. One `sync.allwr ($2,$3,$4)` at the loop's exit, once per thread, says so. Same bits (15 cases), level in five
bench cases.

## `chains-in-turns` (2026-12-31): shipped

The two independent sums of each tile take turns (`dpas-alternated` again, on the current kernel; no sum is split). Every test and bench case
exact. 2 and 8 tokens at 32 rows 1.031-1.038x, 4,096 and 12,288 rows 1.001-1.003x, two rounds.

## A load beside its address (2026-12-31)

`variants/load-beside-address` builds the address of two loads in `r92`, not in the registers they answer in: Intel's compiler never lets a `send` answer over its payload on this
chip (`asm-check`, `forms`). Same bytes on every `bench/` and `tests/` case. `asm-check --renamed`: 0 differ. Shipped; not timed.
