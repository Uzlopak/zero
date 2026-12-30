# moe_iq4xs_joint_rows

`moe_iq4xs_joint` reading each entry's activation from the token's own FP16 row, found through the route list. A prompt
then needs one FP16 copy of its rows (`f16_pack`) where it needed a token/slot tile copy (`moe_tile_f16`, about 2.6 % of
prompt GPU time). Shipped in `shaders/qwen4/moe/moe_iq4xs_joint_rows` (2026-12-29); since 2026-12-30 it is the variant
`panels-past-l2-up-to-64` (below), and `shipped-cached-panels` is the first version.

Arguments: those of `moe_iq4xs_joint`, with the rows in place of the tiles and the list (`order`) as argument 9. It
assumes eight routes a token. The output is the same token/slot tiles.

## Probes before building it

In `studio/moe_iq4xs_joint/probes/`, both with wrong output, timed with that kernel's `m1024` case on the plain list:

| Probe | Asked | ms | Against shipped (4.74 ms) |
|---|---|---:|---|
| `one-tile` (tile strides zeroed) | what does reading the activations cost at most? | 4.35 | 1.09x |
| `row-gather` (d64 gathers of scattered rows in 4 MB) | is reading rows in list order slower than tiles? | 4.55 | 1.04x |

Scattered rows were no slower, so the tile copy could go.

## Where the engine uses it

Prompt layers 1 and up, single and adjacent chunks, resident and cached experts. Not used:

- layer 0, which reads A16 rows (`moe_iq4xs_a16`);
- the MTP check with resident experts, where `moe_iq4xs_verify` reads tiles;
- one token at a time (`moe_iq4xs_row`).

## Bits

`ctest` `qwen4_ze_moe_joint` compares it with `moe_tile_f16` + `moe_iq4xs_joint` at token counts from 0 to 1,025, with
resident lists and with cached-style lists (weights one slot past the expert's number, `order` in the second half of its
buffer). The first run failed at 2 tokens: the row size was read from `r247.3:uw` instead of `r247.6:uw`. `asm-check`
had passed that version.

In the model (`--nvfp4`), `qwen4_ze_check --batched` gave the same KL as without the kernel at 1,183 and 2,413 tokens,
and `paired_prefill_bench` passed plain and with `--edges`.

## `zero bench` (all experts resident, NVFP4 KV, 100 W, builds taken in turn)

"Before" is commit 3b22f750; "conv" adds `gdn_conv_prefill`; "both" adds this kernel to that. Means of the runs' t/s.

| | before | conv | both | this kernel's share |
|---|---:|---:|---:|---:|
| pp1024, 3 runs each | 1,006.2 | 1,014.3 | 1,031.9 | +1.7 % |
| pp2048, 2 runs each | 1,016.0 | 1,024.8 | 1,042.6 | +1.7 % |
| tg128, 3 runs each | 23.96 | 23.92 | 23.93 | level |

## Weight panels past the L2 for experts of one block (2026-12-30): shipped

Timed with `timing/joint_rows.cpp` (`ROUNDS OLD_DIR NEW_DIR`, from the repository root): a layer with the expert counts of
real prompts (`studio/moe_q4k_f16/timing/routes.txt`), old and new in turn, and a bit compare. `EVEN=1` gives every
expert the same count, `EMPTY=1` none. Starting the grid alone takes 15 us of a layer at 64 tokens and 100 us at 1,024.

Where the time went, at 1,024 tokens (4.15 ms):

- With every row offset 0 (`probes/rows-at-one-address`) a layer takes 3.28 ms. The rows lying exactly 4,096 bytes apart
  is not the reason: 4,160 and 4,224 bytes (`probes/rows-*-apart`) changed nothing.
- The counters gave about 25 MB more read from memory than the probe, for 4 MB of rows: the 192 MB of weights a layer
  push the rows out of the 8 MB L2, and each row is read again for the next expert that takes its token.

A group reads an expert's weights once for every 64 entries. An expert with 64 entries or fewer has one group for them,
so caching them gains nothing: its panel loads now go past the L2 (`0x2282F500`, L1 and L3 uncached). A larger expert's
panels stay cached (`0x2284F500`), as its other groups read them again. The count is kept in r248, which is free in the
loop, and a `jmpi` picks the pair of sends; it is the same in both threads of a pair.

| Tokens | 64 | 256 | 512 | 1,024 | 2,048 |
|---|---:|---:|---:|---:|---:|
| Real counts, us a layer, before | 2,270 | 2,840 | 3,254 | 4,151 | 6,440 |
| after | 2,256 | 2,768 | 3,097 | 3,994 | 6,340 |
| speed | 1.006 | 1.026 | 1.050 | 1.039 | 1.016 |

With 256 experts of equal count (at most 64 entries each) it was 1.07x at 1,024 and 2,048.

The same bits: the timing program's compare at 64 to 2,048 tokens, `ctest` `qwen4_ze_moe_joint`, all 600 tests, and a
soak in the model (80 rounds each of 300, 1,024 and 2,413 tokens, NVFP4 KV, the logits of the old kernel every time).

`zero bench` (all experts resident, NVFP4 KV), old and new in turn, mean of three runs each:

| | pp512 | pp1024 | pp2048 | tg128 |
|---|---:|---:|---:|---:|
| before | 940.5 | 1,033.4 | 1,047.3 | 23.94 |
| after | 949.1 | 1,041.9 | 1,050.5 | 23.94 |

Variants that lost:

| Variant | Change | Against shipped-cached-panels |
|---|---|---|
| `panels-past-l2` | every expert's panels past the L2 | 1.006x at 64, 0.96x at 1,024, 0.91x at 2,048 (1.07x with equal counts) |
| `rows-prefetch` | prefetch of the next step's row lines into L1, in r48..51 | 0.98x at 1,024 |
| `rows-l1uc` | row loads L1UC/L3C | 0.98x at 512, 0.94x at 1,024, 0.91x at 2,048 |
| `rows-l1c` | row loads L1C/L3C | level |
| `rows-l1stream` | row loads L1S/L3C | level to 512, 0.99x at 2,048 |

| Variant | Change | Against the shipped threshold of 64 |
|---|---|---|
| `panels-past-l2-up-to-128` | threshold 128 | 0.97-0.99x from 256 tokens |
| `panels-past-l2-up-to-256` | threshold 256 | 0.94-0.98x from 256 tokens |
| `panels-and-headers-past-l2` | the block headers past the L2 too | within 0.4 % |

Not tried: the same for `moe_q4k_f16` and `moe_iq4xs_a16`, which stream weights through the L2 as well.

## Setup waits and the loop's integer compare (2026-12-30, `variants/clean`): shipped

Two findings of `build/asm-check --report`, with the same bits and the same time:

- The setup's address chain waited for one result after another, up to 81 clocks a thread. Its lines are reordered so
  that independent work fills those waits. The `stall` rule lists nothing now.
- The loop's `cmp` read r0 and r1, which share a bank. It compares with a copy of the limit in r248.1.

`build/asm-check --renamed` against `panels-past-l2-up-to-64` finds the same value in every message and jump. Timed
against it, old and new in turn: 1.03-1.05x at 1 token, level (within 0.2 %) from 64 to 2,048.

All 600 tests pass. `zero bench` (all experts resident, NVFP4 KV), old and new in turn, mean of three runs each:

| | pp512 | pp1024 | pp2048 | tg128 |
|---|---:|---:|---:|---:|
| before | 953.3 | 1,048.4 | 1,055.8 | 23.96 |
| after | 960.1 | 1,047.6 | 1,055.1 | 23.96 |

### Lookups waited for soon (`variants/split-lookup-wait`): shipped

`clean` still waited for 16 codebook lookups a turn within 12 instructions. Two changes, in both unrolled copies:

- The end of the scale arithmetic (r56, r52) runs after the lookups sent last, so the four sent before them have 12
  instructions behind them.
- The thread no longer waits for all eight before the matrix steps. It waits for the first four, starts three steps and
  then waits for the last four, which only the fourth step reads. It first waits until their addresses have been read
  (`sync.allrd`), as the second step writes r63..70. The token rule of `asm-check` caught that wait when it was missing.

`latency` lists nothing now; `--renamed` against `clean` finds the same values. Level: 1.000-1.004x from 64 to 2,048
tokens, same bits. All 600 tests pass, and the soak gave the old kernel's logits in all 240 rounds.

| `zero bench`, mean of three | pp512 | pp1024 | pp2048 | tg128 |
|---|---:|---:|---:|---:|
| `clean` | 956.6 | 1,047.1 | 1,055.3 | 23.97 |
| `split-lookup-wait` | 961.4 | 1,047.9 | 1,055.4 | 23.97 |

### The other report findings (`variants/no-gotos-explicit-cache`): shipped

- `diverge`: every lane agrees at the three `goto`s (they test scalars), so they are `jmpi` and the `join`s are gone.
- `cache`: the row loads and block headers ask for L1C/L3C (`0x24480700`, `0x2228D500`) instead of the default.
- `tokens`: the thread took its codebook words through a0, which the rule cannot check. Predicated moves do it now.
  Their first version had 1-lane compares before 2-lane moves: the second lane read a stale flag bit and every result
  was wrong. The bit compare caught it, `asm-check` did not.
- `cold`: the rule was wrong here. The ten jumps are the early exits of the unrolled loop, so what they skip is the
  loop's own work. `asm-check` now leaves out a jump whose piece holds another jump to the same label.

Level with `split-lookup-wait` from 1 to 2,048 tokens (0.997-1.002x from 64 on), the same bits. ctest 600/600.
`zero bench` (NVFP4 KV, three runs of five each, old and new in turn, all experts resident), t/s:

| Kernel | pp512 | pp1024 | pp2048 | tg (pp1024) |
|---|---:|---:|---:|---:|
| `split-lookup-wait` | 955.4 | 1,042.2 | 1,054.3 | 23.96 |
| `no-gotos-explicit-cache` | 960.7 | 1,041.3 | 1,054.2 | 23.95 |

80 rounds each at 300, 1,024 and 2,413 tokens gave the hashes of the kernel before, with no GPU reset.

### Groups of eight threads (`variants/eight-thread-groups`): lost

For the `slots` report: 64 lanes and 64 output channels a group (`WIDE=1` of the timing program; threads 4..7 skip the
codebook build). The host would dispatch `w/64` groups. The same bits, level from 4 to 1,024 tokens except 0.996x at 512,
1.005x at 2,048, and 0.93-0.95x at 1 token in most repeats. Not shipped, so `slots` still lists this kernel.

### Eight copies of the codebook (`variants/clean-table-copies`): lost

The change of `studio/moe_iq4xs_joint/variants/table-copies`: the codebook eight times in local memory, so that a
gather's 16 lanes never put more than two requests on a bank. r249 holds the lanes' offsets.

| Tokens | 64 | 256 | 512 | 1,024 | 2,048 |
|---|---:|---:|---:|---:|---:|
| `clean-table-copies` | 1.00 | 1.00 | 0.99 | 0.98 | 0.96 |
| `probes/slm-8k`: `clean` with `slm_size` 8192 and one table | | 1.00 | 1.00 | 0.99 | 0.98 |

The same bits. The larger local memory alone costs about half of the loss or more; this kernel waits for memory, so
faster lookups buy nothing back.
