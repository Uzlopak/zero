# gdn_decode

One token. Ships `rows4-a64` (2026-12-23), see "Rows a thread". The softplus is log1p(e) = log(w) * e / (w - 1) with w = 1 + e, which keeps the digits `log(1 + e^x)` loses for very
negative x. At ssm_a -237 the decay error falls from 1.3e-5 to
3.1e-6 (`tests/gdn_decode_softplus.yaml`). Its bits must match `gdn`, `gdn_replay` and `gdn_prefill`.

| variant | speed against `log2` (`bench/1g`, the model's shape) | |
|---|---|---|
| log2 | 1.00 | shipped before |
| log1p | 1.00 | shipped until `rows4-a64` |
| grf256 | 0.93 | the bits of `log2` |
| tree-simd4 | not timed | wrong output, see its `BROKEN` |

## By hand (2026-12-23)

None of these is faster. All give its bits; speed against it in `bench/1g`, over three runs of 1500
rounds and one of 300 (the run-to-run spread is about 0.01):

| variant | speed | instructions (266) |
|---|---|---|
| log1p-a0: the first three surfaces in a0.0, a0.2, a0.4 | 1.00 | 266 |
| log1p-bank1: key and query one register up, the other parity from the state | 1.00 | 266 |
| log1p-bank2: two registers up | 0.99-1.00 | 266 |
| log1p-tree: the pair sums as vectors | 1.00 | 256 |
| log1p-wide: 16 float4 words a message, so half the loads and stores, all loads in flight at once | 0.99-1.00 | 253 |
| log1p-wide-tree: both | 0.99-1.01 | 243 |

## Where the time goes

Memory. A run reads 2.2 MB and writes 2.1 MB, the whole state, and takes 0.127 ms. Launching the threads without any work takes
0.012 ms. The compute units are active 1.6% of the time and stalled 56%, so fewer or better paired instructions do not show.

- Writing `a0.0` with `{A@1}` waits for the previous ALU instruction, not for the previous message to finish.
- A float instruction cannot read every second lane into packed lanes here; `log1p-tree` gathers them with integer moves first,
  so it takes 9 instructions for 14, not 6.
- The two gates and two deltas are in separate buffers, so one load cannot fetch them all. The deltas already share one.

## Rows a thread (2026-12-23)

`log1p` and the variants above take two rows a thread and address the buffers through surfaces. These use 64-bit pointers and
give the same bits. Speed against `log1p`, seven runs of 500 to 2000 rounds:

| variant | rows, grid | speed |
|---|---|---|
| rows2-a64 | 2, (4, 32) | 0.98-1.01 |
| **rows4-a64 (ships)** | 4, (2, 32) | 1.00-1.03, median 1.01 |

In `gdn` pointers saved 4 to 5 us a dispatch. Here the gain is 1 to 2 us of 127: the state still has to be read and written.

## Cache (2026-12-23)

The state never comes from the GPU's cache: a run right after another kernel that read the same state still reads 2.2 MB from
memory, with every cache hint, and is no faster than after one that read a different buffer. So prefetching it in the kernel before
cannot help. A run that follows another kernel takes 0.081 ms, not the 0.127 of `bench/1g`, whose kernel runs alone.

`store-uncached` writes the state past the caches (0x04023584): 1.03-1.04, same bits, also for a second kernel that reads the
state right after. Other hints on the loads or stores: 0.99-1.00. Ships since 2026-12-24
(measured again: 1.036-1.037, an unchanged copy 0.997-1.004); `store-cached` is the version before. About 4 us a layer.
