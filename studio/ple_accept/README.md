# ple_accept

Moves the engram's history on by the n accepted tokens, in place: row r of nine becomes row r + n of the history followed by the inputs (8,192
channels, so 32 KiB a row). It runs once per prompt piece (n = 1,024: the last nine inputs) and once per round of checked drafts (n = 1 to 8). Plain
decoding shifts inside `ple_conv`.

**Ships: `no-local-ids`** (2026-12-23), the kernel before it with a shorter start. Grid, group, arguments and any number of channels stayed, so no
caller changed. The kernel before is `variants/shipped-local-ids`, called "before" below.

All 453 tests pass (`ze_metrics` skipped). The old and the new engine gave the same greedy answer with NVFP4 KV (2,675 prompt and 160 generated tokens).
At the commit the comparison of the other modes (sampled, MTP, DFlash 2, f32) was still running. Not compared: images, checkpoints, `zero serve`.

## From the shipped kernel, one change at a time (2026-12-23)

GPU time in us with warm caches, three runs. All give the reference's bits.

| n | before | `block-messages` | `running-address` | **`no-local-ids`** | `c8-short` |
|---:|---:|---:|---:|---:|---:|
| 0 (start only) | 2.9 | 2.9 | 3.0 | **2.5** | 2.5 |
| 1 | 10.9-11.0 | 10.9 | 10.9 | **10.6-10.7** | 10.5-10.6 |
| 3 | 11.0-11.3 | 11.0-11.3 | 10.9-11.2 | **10.6-10.9** | 10.5-10.9 |
| 8 | 11.1-11.2 | 11.1-11.2 | 11.0-11.1 | **10.7-10.9** | 10.7 |
| 1,024 | 11.0-11.1 | 11.0-11.1 | 10.9-11.1 | **10.7-10.8** | 10.6-10.7 |

The whole gain is the start: the channels come from the thread number in `r0.2`, so the local ids need not be read from memory by each
thread. It no longer sets the denormal mode either, so it
copies addresses only with integer moves. Block messages (`block-messages`) and running addresses (`running-address`) add nothing measurable, alone or together. The combinations were built and
measured too, but not kept: all three changes at once (10.6-10.9 us) is in effect `c8-short`.

## Written anew (2026-12-23)

Names: channels a thread. All give the reference's bits. GPU time in us with warm caches, from repeated runs:

| n | before | `c8-short` | `c16-short` | `c32-short` | `c64-short` | `c32-serial` | `c32-all` | `c64-stream` |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 (start only) | 2.9-3.0 | **2.5** | 2.4 | 2.4 | 2.3 | 3.7-3.8 | 3.7-3.8 | 3.7 |
| 1 | 10.9-11.2 | **10.6-10.7** | 10.6-10.7 | 10.7-10.9 | 11.0 | 11.2-11.3 | 12.0-12.1 | 12.2 |
| 3 | 10.9-11.3 | **10.6-10.7** | 10.8 | 10.8-10.9 | 11.0-11.1 | 11.2-11.5 | 12.1-12.2 | 12.5-12.7 |
| 8 | 11.0-11.2 | **10.6-10.8** | 10.6-10.8 | 10.7-10.8 | 10.9-11.1 | 11.2-11.5 | 12.1-12.2 | 13.3-13.5 |
| 1,024 | 11.0-11.2 | **10.6-10.7** | 10.6-10.8 | 10.7-10.8 | 10.8-11.0 | 11.2-11.4 | 12.1-12.4 | 13.3-13.6 |

- `-short`: a loop of 16 instructions with running addresses, 79 instructions in all against 102 of the kernel before.
- `-serial`: the same order with every address worked out ahead, 240 instructions. It starts 0.8 us later than the kernel before, even with nothing
  to do. Probably the longer code has to come from memory first; that was not measured directly.
- `-all`, `-stream`, `-ahead3`: several rows under way at once. Slower than one row after the other.
- Block size, threads a group (`-g4`, `-g8`) and 256 registers (`c128-all-g256`) change little.

About 8 us remain after the start in every variant. The kernel moves 590 KB, so that is about 72 GB/s, the memory limit.

## A review of the shipped kernel (2026-12-23)

- **0 taps read far outside the history: true.** rows = -dilation was read as about 4 billion. `no-local-ids` leaves at rows <= 0 (signed), which also covers one tap and
  dilation 0; tested. The suggested test `taps <= 1` alone would let dilation 0 through. The model loader demands two taps or more. `shipped-local-ids` still has the bug: never run it so.
- **48 KB moved, so mostly start-up: wrong shapes.** The model has 8,192 channels and nine rows, 590 KB. The start is 2.5-3 us of 11, the rest the memory limit.
- **128-byte blocks, 32 channels a thread: built**, `c32-short` 10.7-10.9 us against 10.6-10.8 for `no-local-ids`. No gain.
- **All loads first, then all stores: built**, `c32-all` 12.0-12.3 us. Slower.
- **`jmpi` for `goto`/`join`: built**, in every `-short` variant. No gain. The test for the channels is not uniform for counts that are no multiple of 8.
- **`sync.allwr` before the thread ends: not needed.** It waits for registers still to be written, and a store writes none. It does not make a store visible to
  other kernels; the barrier between two kernels does.

## Not tried

Fewer bytes: a history that wraps round would write only the n new rows instead of all nine. `ple_conv`, `ple_conv_m`, saved states and the
prompt cache would all have to know where it starts, for about 5 us of a round of 87 ms.

Several threads cannot share a channel: a row is read before another row overwrites it, and only the order within a thread ensures that.
The `c` variants need channels in multiples of their group's (128 for `c8-short`); `no-local-ids`,
`shipped-local-ids` and `running-address` take any number. `block-messages` needs a multiple of 8: with 300 channels it writes past the row.
