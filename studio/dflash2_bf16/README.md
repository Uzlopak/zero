# dflash2_bf16

The DFlash 2 drafter's projections: BF16 weights, FP32 rows, `y[t * n + r] = dot(w[r], x[t])`. Callers: `src/dflash2/ze_pass.cpp`
(block pass, ingest) and `ze_draft.cpp` (selector gates). The studio `.cl` is the reference implementation.

## Shapes the engine dispatches

| Call | rows m | k | n |
|---|---|---|---|
| Ingest, fc | 1-64 (a draft step 1-8) | 10240 | 2048 |
| Ingest, a layer's k and v | 1-64 | 2048 | 256 |
| Block pass | 8 | 2048 | 256, 512, 2048, 6144 |
| Block pass, down | 8 | 6144 | 2048 |
| Selector gates | 7 | 2048 | 256 |

## What sets the pace (2026-12-27)

- Wide outputs at m <= 8 read their weights once and run near the memory limit (fc: 42 MB in 0.6 ms).
- Shipped, grid rows first: from m = 16 every token tile reads the weights again (336 MB an ingest call of 64 rows).
- All 8 threads of a group load the same activations and miss L1 together.
- Narrow outputs (n = 256) wait for loads: about 1 us a 64-column round, one group or sixteen. In copies with every load at a fixed
  address the case m 8, k 2048, n 256 took 0.013 ms against 0.041; without loads 0.011.
- Many rows: L1-to-register traffic of the activations (two output rows share each register).

## Variants

Grids are `[ceil(m/8), n/16]` (tokens on x). Each one below is built on the one before it unless said.

**Bits.** `bf-weights` and everything built on it (`prefetch-*`, `four-rows*` without `-converted`, `ahead`) keep shipped's
bits except where a NaN in `x` meets a NaN in `w` with another payload in one `mad`: `:bf` can only be `mad`'s src1, so the
weight stands where shipped has `x`, and its payload stays instead. `tests/nan-payload.yaml` fails for all of them. Do not
ship them. The `-converted` variants and `tiles-first` shift the weights to FP32 as shipped does, keep shipped's operand
order and pass it. That costs nothing (`bf-weights` was level).

| Variant | Change | Result |
|---|---|---|
| `tiles-first` | grid order swapped | fc-64 2.85x, fc-32 2.45x, fc-16 1.83x, kv-64 2.6x; m <= 8 level |
| `bf-weights` | `mad` reads the weights as `:bf`, no conversion | level |
| `ahead` | loop twice, weights and activations a round ahead in registers | **loses**: 0.73-0.83x for narrow outputs; cause unknown |
| `prefetch-acts`, `-d1`, `-d4`, `-d8` | each thread of a group gathers one token's next activations into L1 (2, 1, 4, 8 rounds ahead) | d1 best: narrow 1.1-1.3x over `bf-weights` |
| `prefetch-acts-weights`, `prefetch-acts1-weights4`, `-weights8` | own weights gathered ahead too | kv-64 1.1x over d1, fc-32 and fc-64 0.85-0.9x, narrow level or lower |
| `prefetch-acts-d1-streaming` | d1, weight loads streaming in L1 (cache setting 6) | see the table below |
| `four-rows` | 4 output rows a thread, 4 threads a group, 256 registers | fc-64 4.2-4.3x, fc-32 3.3x; narrow outputs less than d1, kv-1 0.89x |
| `four-rows-weights`, `-weights-narrow` | weights gathered 4 rounds ahead (always, or n <= 512) | narrow level, `-weights` loses at fc-64 (3.7x) |
| `four-rows-short-tile` | tokens 4..7 left out in tiles of 4 or fewer | no gain at kv-1 (0.91x against 0.90x) |
| `four-rows-weights-past-l1` | weight loads past L1 (cache setting 2) | level |
| `four-rows-weights-streaming` | weight loads streaming in L1 (cache setting 6) | fc-64 4.47x against 4.21x of `four-rows`, else level |
| `prefetch-acts-d1-streaming-converted` | `tiles-first` plus the changes of `prefetch-acts-d1-streaming`: converted weights | shipped's bits; as fast as the `:bf` one |
| `prefetch-acts-d1-narrow-weights-converted` | the above, and for n <= 512 the thread's own weights gathered 2 rounds ahead into L1 | **ship**: with cold weights 1.08-1.14x over the above at kv 1, kv 8, gate and block k |
| `four-rows-weights-streaming-converted` | `four-rows-weights-streaming` with the weights shifted into r128..135 | shipped's bits; level or slightly faster |
| `mixed-banks` | `-narrow-weights-converted` with the 32 sum registers permuted: fewer register bank collisions | same bits, whole kernel level, arithmetic alone up to 1.09x; **ships** |

## Times with the weights out of the L2

The cases in `bench/` repeat one kernel, so a small `w` stays in the L2 between rounds. In the engine it does not. For these
times each round ran three stages: `dense_bf16_prefill` over 42 MB of its own buffers (grid `[1, 32, 1]`, group 64, args
`fx fw fy 4 10240 2048`) to evict, `add` writing `x` (grid `m * k / 256`, group 256), then the kernel of the `bench/` case.
The case files are not in this folder on purpose: `ze_studio --variants build/studio` runs the built variants of every stage's
kernel with that stage's grid, so they need a `--variants` folder that holds `dflash2_bf16` alone. Median of 30 rounds, speed
against shipped (2026-12-27).

| Case (m, k, n) | shipped ms | `-d1-streaming` (`:bf`) | `-converted` | `-narrow-weights-converted` | `four-rows-...-converted` |
|---|---:|---:|---:|---:|---:|
| kv 1 (1, 2048, 256) | 0.023 | 1.00x | 1.03x | **1.17x** | 0.85x |
| kv 8 | 0.031 | 1.37x | 1.40x | **1.51x** | 1.15x |
| kv 16 | 0.058 | 2.36x | 2.36x | 2.42x | 2.06x |
| kv 64 | 0.140 | 2.21x | 2.24x | 2.21x | 2.65x |
| gate (7, 2048, 256) | 0.031 | 1.32x | 1.37x | **1.48x** | 1.12x |
| block k (8, 2048, 256) | 0.031 | 1.33x | 1.36x | **1.47x** | 1.13x |
| block dyn (8, 2048, 512) | 0.039 | 1.12x | 1.12x | 1.11x | 1.08x |
| block q (8, 2048, 2048) | 0.132 | 1.08x | 1.08x | 1.08x | 1.08x |
| fc 8 (8, 10240, 2048) | 0.656 | 1.08x | 1.08x | 1.08x | 1.09x |
| fc 64 | 5.59 | 3.03x | 3.00x | 3.00x | 4.3-4.45x |

An unchanged copy of shipped measured 1.00-1.03x, except at fc 64, where it reads 1.12x in both runs: ratios against
shipped there are uncertain by that much. `prefetch-acts-weights` (`:bf`, weights ahead at every n) is as fast as the narrow
variant at narrow outputs and loses at fc 8 (1.04x) and fc 64 (2.54x): hence the n <= 512 condition.

Warm cases (15 or 30 rounds): `-converted` and `-narrow-weights-converted` agree within the run-to-run range (about 0.1 at
the short shapes) everywhere except kv 64, where the weights ahead give 3.3x against 2.9x. fc 32 / fc 64: 2.70x / 3.09x
(`four-rows-...-converted` 3.42x / 4.53x).

## Times of the `:bf` candidates, warm

Median ms of 12 rounds, speed against shipped with its range, all variants built then interleaved in the case (2026-12-27).
The `-converted` variants were as fast in the reruns above.

| Case (m, k, n) | shipped ms | `prefetch-acts-d1-streaming` | `four-rows-weights-streaming` |
|---|---:|---|---|
| fc 1 (1, 10240, 2048) | 0.595 | 0.596, 1.00x (0.98-1.01) | 0.595, 1.00x (0.99-1.01) |
| fc 2 | 0.598 | 0.597, 1.00x (0.99-1.01) | 0.596, 1.01x (1.00-1.02) |
| fc 4 | 0.615 | 0.598, 1.03x (1.02-1.04) | 0.597, 1.03x (1.01-1.04) |
| fc 8 | 0.657 | 0.609, 1.08x (1.05-1.09) | 0.599, 1.09x (1.09-1.10) |
| fc 16 | 1.298 | 0.641, 2.04x (2.00-2.05) | 0.620, 2.10x (1.99-2.12) |
| fc 32 | 2.516 | 0.945, 2.66x (2.52-2.71) | 0.762, 3.31x (3.27-3.36) |
| fc 64 | 5.681 | 1.869, 3.04x (3.00-3.08) | 1.288, 4.43x (4.31-4.50) |
| kv 1 (1, 2048, 256) | 0.026 | 0.030, 1.05x (1.01-1.08) | 0.035, **0.87x** (0.81-0.91) |
| kv 8 | 0.041 | 0.032, 1.30x (1.27-1.32) | 0.036, 1.12x (1.08-1.16) |
| kv 16 | 0.069 | 0.026, 2.39x (2.24-2.47) | 0.032, 2.03x (1.90-2.22) |
| kv 64 | 0.159 | 0.053, 2.96x (2.87-3.05) | 0.052, 3.11x (2.88-3.21) |
| gate (7, 2048, 256) | 0.039 | 0.032, 1.25x (1.17-1.30) | 0.036, 1.07x (1.05-1.12) |
| block dyn (8, 2048, 512) | 0.042 | 0.038, 1.10x (1.03-1.14) | 0.039, 1.08x (1.02-1.09) |
| block k (8, 2048, 256) | 0.041 | 0.032, 1.34x (1.26-1.40) | 0.035, 1.15x (1.10-1.18) |
| block q (8, 2048, 2048) | 0.133 | 0.123, 1.08x (1.07-1.09) | 0.123, 1.07x (1.06-1.08) |
| block up (8, 2048, 6144) | 0.368 | 0.360, 1.03x (1.02-1.04) | 0.360, 1.03x (1.01-1.04) |
| block down (8, 6144, 2048) | 0.388 | 0.359, 1.08x (1.07-1.08) | 0.356, 1.09x (1.08-1.09) |

The shared GPU showed two speeds at the short shapes (p10 0.024, p90 0.032 ms at kv 1).

`prefetch-acts-d1-narrow-weights-converted` is slower than shipped at no shape and is the one to ship as `dflash2_bf16`.
`four-rows-weights-streaming-converted` is faster from 32 rows on (fc 64: about 1.45x over the two-row one) and slower at
narrow outputs with few rows, so it could only ship as a second kernel that the engine picks for large token counts.

## Proof

- Tests `tests/*.yaml`: 1 to 64 rows, k from 64, one to four row blocks, guard bytes behind `y`, random weight and input words
  (NaN, infinity, denormals), denormal BF16 weights, zeros, huge activations, and NaN meeting NaN with different payloads
  (`nan-payload`). The `-converted` variants and `tiles-first`: `same` on all, and `exact` where the case has a reference. The
  `:bf` variants: `same` on all but `nan-payload`.
- Static checks on every variant: `check_ze_waits`, `check_ze_pointer.sh`, `check_ze_carry.sh`, `pair_jumps.py --jmpi`.
  `check_tokens.py` (added later that day) passes all but `ahead` and `four-rows-short-tile`, two losing variants whose flagged
  sends are predicated, which the checker does not follow; not analysed further. Do not build on them without doing so.
- Three rounds of all tests with all built variants: no other difference.
- 4 GiB boundary, `prefetch-acts-d1-narrow-weights-converted` and `four-rows-weights-streaming-converted` in the shipped
  kernel's place with the swapped grid (all tests, fc 1, fc 64, kv 8, block down): `exact same`, no buffer changes the output.
- Not run: model, `zero bench`, soak.

## Shipped (2026-12-27)

`prefetch-acts-d1-narrow-weights-converted`, with the changes below; `shipped-rows-first` is the kernel before.

`mixed-banks` then replaced it in `shaders/`: the same kernel with the 32 sum registers in other places, so that 120 of the
128 `mad` of a round read no two registers of one bank group, and none reads three of one parity (`build/check_ze_banks`).
Same bits in all 9 test cases. The whole kernel is level in kv 1, 8, 64, gate, block k and fc 1, 8, 64 (0.99-1.01x). On
copies without loads and stores (`repeat 30`): block k level, kv 64 1.06x, fc 8 1.08x, fc 64 1.09x.

- Host: the grid is `{(rows + 7) / 8, n / 16, 1}` at `ze_pass.cpp` (ingest and block) and `ze_draft.cpp` (gates), and in
  `ze_projection_test.cpp`. The kernel with the old grid writes past `y`.
- Studio cases: all `tests/*.yaml` (10) and `bench/*.yaml` (17) give the shipped stage the new grid and list
  `shipped-rows-first` with the old one.
- `four-rows*` also need a group of 64 (their `.ze_info`: `reqd_work_group_size`, 256 registers), in the stage too. n stays a
  multiple of 16.
- Arguments unchanged.

## Second kernel: `dflash2_bf16_prefill` (2026-12-27)

`four-rows-weights-streaming-converted` is in `shaders/` under this name. `ze_pass.cpp` picks it for more than 8 rows into
2048 or more outputs, which is the fc projection of an ingest call. Against the shipped two-row kernel at k 10240, n 2048
(`repeat 25`):

| m | 8 | 9 | 16 | 17 | 24 | 25 | 32 | 33 | 48 | 64 |
|---|---|---|---|---|---|---|---|---|---|---|
| speed | 1.01x | 1.02x | 1.03x | 1.06x | 1.12x | 1.18x | 1.30x | 1.31x | 1.47x | 1.45x |

With narrow outputs it loses (kv 1 0.92x, kv 16 0.94x, kv 64 0.94x warm; 1.2x with cold weights in the table above), so those
stay on `dflash2_bf16`. An ingest call of 64 rows saves about 0.6 ms. `dflash2_ze_projection` compares both kernels with
`dense_bf16_prefill`.

## Not tried

- What bounds `four-rows-weights-streaming` at fc 64 (1.29 ms against 0.6 ms of weight reads): no probe copy was timed there.
- Weights ahead other than 2 rounds in the converted variant, and in `four-rows-...-converted` with cold weights.
- Eight output rows a thread (512 `mad` a round, about 240 registers).
- A version with one output row a thread for narrow outputs.
- Full double buffering with 256 registers; why `ahead` lost.
- `{Compacted}` on the `mad`s; register bank order of the weights in `four-rows`.

## Emulator

`emulator/emu.py` runs a variant without the GPU on concrete addresses and symbolic floats: every address is bounds checked and every output is
an expression tree, so the order of each sum is compared with the shipped kernel for all `m`, `k`, `n`. `python3 -I emulator/run4.py` covers
`prefetch-acts-d1-narrow-weights-converted`; `run.py` two earlier variants. It knows only the instructions these kernels use.

## `no-bank-collisions` (2026-12-30, shipped)

`mixed-banks` still left 8 collisions in the loop (an activation in the converted weight's bank group, third and fourth quarter
of a round) and 16 in the fold (half A's and half B's sum of a row in one group). The sums now sit so that no fold `add` reads
one group twice, and the third and fourth quarter convert the weights into raw-weight registers already consumed
(`r108,109,114,115` and `r112,113,104,105`). Registers only: `asm-check --renamed` 0 differ, all 10 `tests/` give the
reference's bits. Plain list, 25 rounds, the 13 `bench/` shapes from kv 1 to fc 64: 0.999-1.006x (unchanged copy 0.997-1.002x).

## `asm-check` findings left (2026-12-30), `dflash2_bf16` and `dflash2_bf16_prefill`

- `shared` (report): both threads of a pair read the same 256 bytes of activations. The shipped kernel asks for them ahead,
  one token a thread (`prefetch-acts`), so the loads the rule sees hit the L1. `dpasw` takes BF16 or HF activations only:
  these are FP32, so it would change the numbers.
- `latency`: a round's loads are waited for right away. A round ahead in registers was tried (`ahead`): slower.
- `lines`: the output's rows share 64-byte lines between threads; whole lines need another split of the work.

The `stall` and `cache` findings were fixed the same day (below).

## `interleaved-setup` (2026-12-30, shipped): the `stall` finding

The same work in another order, once a thread at its start and at the final fold (about 100 clocks): the start-up's chains take
turns, the prefetch address now built in r98 and r99, and each output address of the fold is made between two float sums.
`asm-check --renamed`: 0 of 60 sources differ. All 17 bench cases exact and same, 0.995-1.012x. The stale `.spv` went with it.

`dflash2_bf16_prefill` got the same change (`studio/dflash2_bf16_prefill/variants/interleaved-setup`): 0 of 64 sources differ,
the four cases exact and same, 0.998-1.006x.

## `loads-ca-l1` (2026-12-30, shipped): the `cache` finding

The global loads that took the default setting now ask for L1 and L3 cached (`ca.ca`, descriptor bit 0x80000); nothing else
changes. Exact, same output and level with shipped in every bench case (0.98-1.01x, 1.0 inside each range).
`dflash2_bf16_prefill` shipped the same (`variants/loads-ca-l1` of its own folder).

## `whole-lines` (2026-12-30, shipped): the `lines` finding

A thread stores the 16 columns of one token, one whole line, not 2 columns of each of 8 tokens. The eight threads swap
their pairs through local memory (512 B) behind one barrier: thread `s` puts its pair of token `t` at `64 t + 8 s`, then
reads and stores line `s`. The goto chain that stopped at the last token is now one predicate. Same bytes in all ten test
cases. Against the kernel before (20-25 repeats, up to three rounds): `fc-32` 1.10-1.11x, `fc-64` 1.11-1.12x, the other 15
bench shapes level (0.985-1.013x). In the engine rows above 8 with 2,048 or more columns go to `dflash2_bf16_prefill`.
Left: `slots` (report), as a group with a barrier now has 8 threads.

## `two-blocks-ordered` (2026-12-30, shipped): the `slots` lead

A group of 256 (16 threads, two blocks of 16 columns), so the host dispatches `n / 32` groups across and a projection's
column count must be a multiple of 32, as every released size is. `probes/two-blocks` is the first form, with a `stall`
report; `two-blocks-ordered` makes the output stage's indices between the float folds, which removes it. Same exact bits
on every case. Against the kernel before the asm-check work (three rounds): `fc-32` 1.08x, `fc-64` 1.09x, the other 15
shapes 0.996-1.011x. `whole-lines` alone was 1.10x and 1.11x on those two shapes, which the engine gives to
`dflash2_bf16_prefill`. The cases list every older variant with its grid of `n / 16` groups.
