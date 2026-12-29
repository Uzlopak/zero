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

## Variant `renamed-registers`: no bank collisions in 256 registers (2026-12-28): no gain

The shipped kernel's instructions with other register numbers only. The sums of tile t are in `r112+16t` (gate) and `r120+16t` (up), the gate
scales in `r56`, the up scales in `r52`. `asm-check` no longer reports `banks` (shipped: 144 lines, 104 of 388 float `add`/`mul`/`mad` colliding,
40 with three registers of one parity, an estimated 59 clocks a pass in the loop). Its other warnings are the shipped kernel's (44 `tokens`, 7
`pairs`), and the `.bin` has the same size.

Same bits: both test cases, and `timing/threads_in_pairs.cpp` at 64 to 2,048 tokens. Time against shipped: 0.999-1.002x. A second pair of copies
with all activation loads at one address and the K-step and panel-block advances at 0 (old and new alike, results not checked) gave 0.997-1.006x
in three runs, two of them with the sides swapped: the collisions do not set the pace there either. `compare/beside.cpp`, `bench/m1024.yaml` and
the model were not run.

It uses 240 registers against the shipped kernel's 232: the sums no longer lie on registers that only the setup needs. 128 registers are out of
reach with 8 rows a thread, as the sums of the eight tiles alone take 128.

## Tuning from `renamed-registers` (2026-12-28): 16-lane codebook gathers ship, a small gain

`renamed-gather16` is now the kernel; `shipped-gather8` is the one before. A K step's 64 gathers of the codebook at 8 lanes are 32 at 16 lanes
(`0x04200500`, two address registers each), with the wait structure of the older `gather16` variant and one `sync.allrd` more before the
fourth group of each block. Same bits in both test cases, at 64 to 2,048 tokens, with `--boundary 1` and in `compare/beside.cpp` (0 of 4,000
dispatches differ). The `.bin` went from 51,720 to 50,504 bytes; `asm-check` reports what it reported before.

| Tokens (23 paired runs, `timing/threads_in_pairs.cpp`) | 64 | 256 | 512 | 1,024 | 2,048 |
|---|---:|---:|---:|---:|---:|
| Speed, mean | 1.002 | 0.997 | 0.999 | 1.006 | 1.008 |

The pairs spread over 0.94-1.06 at 256 tokens and 0.99-1.02 at 2,048, most of it in runs on a busy machine. In the three quiet runs against the
shipped binary, 64 to 512 tokens were 0.999-1.002x, 1,024 1.005-1.006x and 2,048 1.006-1.009x. The gain stays with both kernels shifted by 1-3
`nop`s. `bench/m1024.yaml` and `bench/1g.yaml`: level (1.000-1.002, 68.6-69.3 GB/s).

The other variants, all with the same bits, against the shipped kernel:

| Variant | Change | Speed |
|---|---|---|
| `renamed-dpasw-pairs` | each tile's four `dpasw` as two `{Atomic}` pairs | 0.996-1.002x |
| `renamed-slm4k`, `renamed-slm8k` | `slm_size` 4096 and 8192 | level, about 0.99x at 2,048 |
| `renamed-act-l1uc` | activation loads L1UC/L3C | 0.99x at 512, 0.96x at 1,024, 0.93x at 2,048 |
| `renamed-act-l1c` | activation loads L1C/L3C | level in three runs |
| `renamed-panel-l1default`, `renamed-panel-l1stream` | weight panels at the default and at L1S/L3C | level |
| `renamed-store-l1uc`, `renamed-store-stream` | output stores L1UC/L3C and L1S/L3C | level |

Probe, no variant: the code compacted by `libiga64` (23,440 bytes for 26,944) ran at 0.999-1.007x on the same bits.

`moe_iq4xs_row`, `moe_iq4xs_verify` and `moe_iq4xs_f16` still gather at 8 lanes (128, 64 and 32 sends); the change was not tried there. With it in `shaders/` the full `ctest` passed (593 of 593). Not run for this kernel: the model and `zero bench`.

## Arithmetic: the codebook gathers and SLM banks (2026-12-28): 1.16x without memory traffic, 1-2 % slower with it, not shipped

At full clock the kernel is memory-bound, so arithmetic was measured on a copy whose activation loads keep one address and whose tile and panel
pointers do not advance (wrong results, 11 MB read for 319 MB). At 1,024 tokens (`bench/m1024.yaml`):

| Copy | Time | Stalls |
|---|---:|---:|
| shipped | 3.42 ms | 66 % |
| no gathers (a `mov` instead) | 1.52 ms | 30 % |
| lane `l` gathers address `4l` (16 banks) | 1.59 ms | 34 % |
| all lanes gather address 0 (one bank) | 2.31 ms | 52 % |
| variant `table-copies` | 2.94 ms | 57 % |

So the gathers set the arithmetic's pace, by bank conflicts: 16 random indices put about three requests on the fullest of the 16 banks.
`slm_size` without any other change, on the bank probe: 8 KB kept the thread occupancy (91 %), 16 KB halved it, 32 KB quartered it.

| Variant | Change | Bits | Against shipped, with memory |
|---|---|---|---|
| `table-copies` | eight copies of the table in 8 KB, lane `l` reads copy `l & 7`: at most two requests a bank; one `add` a address register | same | `bench` 1.00x; `timing/` 0.99x at 1,024 and 0.98x at 2,048 tokens, level to 512 |
| `table-copies-simd16` | the same addresses from one 16-lane `shl` and `add` for two registers | same | the same: 0.99x and 0.98x (arithmetic not measured) |
| `table-copies`, `slm_size` 16384 | | same | 0.90x at 1,024 |
| shipped, `slm_size` 8192 | the memory alone | same | 0.997x at 1,024, 0.99x at 2,048 |

The loss taken apart (`timing/`, three runs, shipped against probes with wrong output; memory read is the same, 319 MB at 1,024):

| Slower than shipped by | 1,024 tokens | 2,048 tokens |
|---|---:|---:|
| shipped with `slm_size` 8192 | 0.4 % | 0.9 % |
| `table-copies` with the shipped lookup addresses (`shl` by 2, `add` 0): 8 KB and the added instructions | 0.6 % | 1.3 % |
| `table-copies`: the lanes also read the eight copies | 1.0 % | 2.0 % |

Why the memory size and the spread addresses cost anything is not known. Sixteen copies would end the conflicts but need
16 KB. Integer `mad` as `l4 + byte * 32` gives wrong values with the byte as second (`<4;0>:ub`) and as third source (`<4>:ub`):
`studio/_archive/moe_iq4xs_joint_table-copies-mad`. 16-bit SLM addresses (`load.slm.d32.a16`, 16 addresses in one register) are
out: the probe kernel that sent them reset the GPU (`studio/_opcodes`, `slm_a16`).

The arithmetic would bind below about 1,650 MHz for the shipped kernel and 1,400 MHz for `table-copies` (from 3.42 and 2.94 ms at 2,290 MHz
against 4.75 ms of memory, taking the memory rate as unchanged); neither was timed at a low clock. A memory-bound kernel timed right after the
memory-free copies ran up to 1.5x slower, so time the two apart.

## The scales worked out behind the lookups (2026-12-28): shipped, a small gain

32 lookups a thread were waited for within 12 instructions (`asm-check`, `latency`), and a local load takes about 30 clocks. The panel's scales
(about 20 instructions that need no lookup) now run after the first two groups of gathers, before their wait, in r240..246; the second panel's
header is kept in r252..255. 16 lookups are still waited for that soon. Same bits (`tests/`, `bench/`, `timing/` from 64 to 2,048 tokens), all
593 `ctest` tests pass.

| Variant | Real kernel | Memory traffic removed |
|---|---|---|
| `scales-behind-lookups` (shipped) | level up to 512, 1.001-1.005x at 1,024, 1.004-1.008x at 2,048 | 1.001-1.008x |
| `scales-around-lookups`: the scales' second half behind all four groups, 8 lookups left | the same | the same |

`bench/` is level (0.999-1.002x). With `nop`s before the loop that move the code by 3 and by 17 instructions, for both kernels, the gain stayed
(1.002-1.008x at 1,024 and 2,048). So waiting soon was not what held the lookups back; most likely their bank conflicts do (above).

## `codebook-stores-merged` (2026-12-29): shipped, the `merge` and `pairs` findings

- The four 64-byte SLM stores of the codebook are one 256-byte store (`merge`).
- With width 0 the kernel ends at once. Before, it jumped past the loop to the epilogue, which reads `r0` values that only the loop's start
  sets, and jumped on them in a thread pair (`pairs`). The host never passes width 0.

Same bits at 64 to 2,048 tokens and the same time (0.997-1.002, `timing/threads_in_pairs.cpp`). No gain was expected: both are once per thread.

## `table-copies` in the model (2026-12-29): level, not shipped

The studio's arithmetic gain was tried where the clock is under a power limit. `zero bench` with `ZERO_KERNELS` pointing at a copy of
`build/ze` with the variant's binary (built on the kernel of 2026-12-28), shipped and variant in turn, 5 repetitions each, NVFP4,
100 W charger: pp1024 1001 and 1001 t/s shipped against 997 and 998; pp256 733 and 740 against 740 and 740. Not ported.

The model's profile shows fewer GB/s than the studio for this kernel and `moe_q4k_f16`, because the profile counts weights only and
the studio also counts activations and outputs. That is not a gap by itself.

## Is it slower in the model than in the studio? (2026-12-29): no, not to speak of

The model's counters gave about 52 GB/s and `bench/m1024.yaml` about 68. These are not comparable: the case gives all 256 experts 32
entries each. A real 1,024-token layer uses 164-227 experts, a fifth to two fifths of them with 8 entries or fewer and the largest with
170-450. Studio cases with the counts of four real layers (starts rounded up to 8), counters as in the model:

- They run faster than the even case, 3.9-4.6 ms against 4.8, as fewer experts mean fewer weights.
- Time against memory read: model (117 dispatches, `unitrace`) 1.76 ms + 1.07 ms per 100 MB; studio 2.04 + 0.87. At the model's mean of
  189 MB they differ by about 3 %, at 290 MB by about 7 %, and the studio has no point under 219 MB.
- The part that does not depend on the bytes is why layers with few experts show few GB/s.
