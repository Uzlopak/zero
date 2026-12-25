# greedy

The highest logit's id: one pass over tiles of 1,024 logits, one that merges the tiles. Runs after every head (248,320 logits, 243 tiles, 1 MB):
once a decoded token, twice a screened MTP draft, and over up to 8 rows in a verify round.

**Ships: `tile-a-thread-short`** (2026-12-25), with 8 work-items a group instead of 128. The kernel before is `shipped-128-items`, "before" below.

GPU time in us right after the projection that writes the logits: scan / merge / from the projection's end to the choice. Medians of 97 rounds, the versions in
rotating order (`compare/check.cpp`); the first of three runs, as the clock fell in the third:

| rows | before | `simd16` | `tile-a-thread` | `-compacted` | **`tile-a-thread-short`** | `-short-compacted` |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 21.6 / 2.8 / 26.9 | 18.4 / 4.0 / 25.0 | 17.6 / 5.4 / 25.7 | 18.1 / 5.0 / 25.7 | **18.1 / 3.9 / 24.7** | 18.3 / 3.7 / 24.7 |
| 2 | 39.4 / 2.9 / 44.8 | 35.6 / 4.0 / 42.1 | 31.2 / 5.4 / 39.1 | 31.6 / 5.0 / 39.2 | **31.6 / 4.1 / 38.3** | 32.0 / 4.1 / 38.6 |
| 4 | 75.9 / 2.9 / 81.5 | 65.4 / 5.5 / 73.8 | 59.4 / 5.4 / 67.7 | 59.6 / 5.1 / 67.4 | **59.9 / 4.1 / 66.7** | 60.7 / 4.1 / 67.4 |
| 8 | 144.6 / 3.0 / 150.4 | 120.4 / 5.5 / 128.5 | 116.5 / 5.4 / 124.7 | 117.3 / 5.1 / 125.3 | **117.6 / 4.2 / 124.9** | 119.4 / 4.1 / 126.7 |

- One row gained 8-14 % over the three runs (26.9-28.6 to 24.7), 2 to 8 rows 15-24 %. At one row it is 2-4 us of a token of about 40 ms: not to be seen in tg.
- The scan is at the memory limit: 1 MB a row at 69.5 GB/s is 14 us, 114 us for 8 rows. No other scan can be much faster.

## What changed

- A group is one thread: no shared memory, barrier, local ids or loaded arguments (`tiles` is worked out from vocab). The logits lie in a row, so block loads replace an
  address a lane.
- Four instructions for 16 logits: compare, take value and id, and a compare under its own flag that stays set while every value is <= FLT_MAX. That finds NaN and +inf.
- Neighbouring groups run as a pair, so all jumps depend on vocab and mode only. A block past the end reads block 0 again, which changes nothing.
- `tile-a-thread` is straight-line code. Its merge took 5.4 us. `-short` does the same in loops with 244 instructions instead of 384 and takes 3.9: a single thread waits
  for code it runs for the first time. The merge before took 2.8 with 16 threads.
- `-short` reads 512 bytes a message, and its merge's last block overlaps the one before instead of a separate tail.
- `{Compacted}` where possible: 5 % less code. The merge gained up to 0.4 us and the scan lost as much.
- `dpasw`: does not apply, there is no matrix product.

## Bits

2,720 comparisons with the kernel before, none wrong: NaN of both signs, infinities, both zeros, denormals, ties, 1 to 248,320 logits, 1 to 8 rows, NaN around the
logits and guards around the outputs. The `.cl` gives the same bits (340 comparisons).

## Since then

The heads keep their best score themselves (`studio/head_choice/`), so plain decoding, the MTP check and the draft screen no longer run this kernel. It stays for
logits that change after the head (penalties, grammar, filters) and for head shapes that `dense_q6k_head` does not take.

Not tried: one dispatch for both passes, which could save up to about 5 us at one row.

## A review's claims (2026-12-25): no change

- "Three lines use the number of tiles where the row is meant" (`mul r5.4 ... r2.2 ...`): false. Subregister numbers count in the operand's type:
  `r2.2:ud` is the tiles, but `r2.2:uw` is word 2, the low half of the dword `r2.1`, which is the row. The suggested edit squares the row in two lines
  and reads the upper half of `r2.0` in the third. With it, `tests/greedy-rows.yaml` (three rows) shows `WRONG`.
- `sync.allwr` before the end message: not needed. A store writes no register, the barrier between dispatches makes it visible, and Intel's compiler
  adds none for `greedy.cl`.
