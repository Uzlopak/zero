# attn_g8_nvfp4

Attention with NVFP4 keys and values: 16 query heads on 2 key heads. It writes one partial result (256 sums, peak, total:
1,032 bytes) per token, head and run of 64 keys; `attn_merge_q16_compact` joins them. The engine loads it as `attn_g8` for
decoded tokens, the MTP check and prompt pieces under 32 tokens; `attn_full_prefill_nvfp4` takes longer pieces.

Cases: `bench/token-256`, `token-1263`, `token-2048` decode one token over that many keys, `bench/token8-1263` eight (the MTP
check). `bench/first`, `chunk1`, `chunk2` are 256-token prompt slices at positions 256-511, 768-1,023 and 1,792-2,047, which the
engine no longer runs with this kernel. `tests/token` and `tests/uneven` have key counts inside, at and just past a chunk, and
`uneven` empty runs. Keys and values need `fill: nvfp4`: `noise` gives scale bytes above 127, which the encoder never writes and
which the variants decode differently.

## Variants (2026-12-24, median ms, three runs)

| Variant | first | chunk1 | chunk2 | Bits |
|---|---:|---:|---:|---|
| shipped | 1.37 | 3.20-3.64 | 6.67-6.79 | |
| `tokens8-slm` | 1.12-1.14 (1.21x) | 2.49-3.10 (1.23-1.27x) | 5.18-5.21 (1.29-1.31x) | same |

`tokens8-slm`: eight tokens share a group, which unpacks each chunk of 64 keys, then of values, once into 32 KB of SLM as FP16. 256
registers; two threads a token, four heads each. The dispatch must hold a multiple of eight tokens. Not shipped: the engine would need
the old kernel for other counts.

## What sets the pace: the partial results

`chunk2` writes 134 MB and reads 174 MB in 5.2 ms, about 60 GB/s of the 69.5 the memory gives. Throwaway copies of `tokens8-slm`:

| Left out | chunk2 ms |
|---|---:|
| nothing | 5.2 |
| arithmetic of the value sums | 5.2 |
| arithmetic of the scores | 5.0 |
| half or all SLM loads of the unpacked rows | 5.2 |
| three quarters of the unpacking | 5.2 |
| loads of the query | 4.3 |
| stores of the partial sums | 3.2 |

- Faster arithmetic or unpacking cannot help before the stores shrink. Stores past L1 (setting 6): same bits, 5.0-7.3 ms, no gain.
- Open: join the runs in the kernel, so that neither the partial sums nor the merge's reads of them reach memory. The merge weighs a run by its
  distance from the highest peak, so all scores must be known before the first value is summed.

## One token: load the next values ahead (2026-12-25)

A decode trace showed 58 us a call at about 1,200 keys, 10 calls a token, 1.10 MB a call: 27 % of the memory bandwidth. The
counters on the shipped kernel read 71-90 % stall. The kernel asked for one thing at a time and waited for it.

All variants give the shipped kernel's bits on `tests/uneven` and `tests/token`; `values-ahead` also with `--boundary 1`.
One-token columns are ms at 256 / 1,263 / 2,048 keys, ranges over runs.

| Variant | Change | One token | first / chunk1 / chunk2 |
|---|---|---|---|
| shipped | | 0.046-0.052 / 0.052-0.061 / 0.064-0.075 | 1.0 |
| `values-ahead` | the next 8 values are asked for while 8 are summed | 0.029-0.033 / 0.036-0.042 / 0.049-0.058 | 1.26x / 1.32x / 1.36x |

Built on `values-ahead`, none of them better at one token:

| Variant | Change | Result |
|---|---|---|
| `values-query-ahead` | the query's four loads at once | slower: 0.042-0.045 at 1,263 (0.036-0.040 without), 0.056-0.059 at 2,048 (0.051-0.056) |
| `values-ahead-keys-l2` | the other keys' rows brought to L2 at the chunk's start | slower: 0.045 at 1,263 (0.038), 0.063 at 2,048 (0.055) |
| `values-keys-ahead` | the next key's codes and scales asked for from mid-round, into r42-r44, r76, r77 | slower: mean 0.0425 at 1,263 (0.0385), 0.0545 at 2,048 (0.0523); level at 256 keys and on slices |
| `values-ahead-max-sum-once` | peaks and totals of the 8 heads in 2 loads and 1 store, not 8 rounds | level: mean 0.0323 / 0.0387 / 0.0525 (0.0308 / 0.0398 / 0.0520) |

- In the scoring loop every register from r3 to r127 is used, apart from the value sums, which have to stay: no room for more
  accumulators. r42-r44, r76 and r77 are dead from about the middle of a round, and wait ids 6, 11 and 12 are unused.
- At eight tokens (the MTP check, 1,263 keys): shipped 0.302 ms, `values-ahead` 0.191 (1.58x), `tokens8-slm` 0.179.
- `values-ahead` ships (2026-12-25). The kernel it replaced is variant `shipped-values-waited`. The `.cl` is unchanged: the
  arithmetic is the same, only the order of the loads differs.
- Checked before shipping: 532 of 532 tests; in the loaded model, 80 rounds each of 256 prompt + 64 decoded tokens, 24 + 64,
  and 256 + 64 with MTP drafts, all with the old kernel's bits. Not run: DFlash 2 and n-gram drafts, and the prompt cache.
- `zero bench -p 1024 -n 128 -r 5 -ctk nvfp4 -ctv nvfp4`, old and new alternating, three processes each, mains power:
  pp1024 903.0 -> 903.7 and tg128 23.28 -> 23.32 tokens/s. `zero bench --generate --modes mtp`: code 33.99 -> 34.02, prose
  24.70 -> 24.87, the same tokens and acceptance. No loss; the gain (about 0.4 % of a token by the trace) is below the spread.
- A review's "`sync.allwr` before the end of the thread" is not needed: a store writes no register, and the barrier between
  dispatches makes stores visible. Its "only subgroup 0 needs the end of the kernel" is wrong: every subgroup stores its 16
  values of each head there.

## Pitfall

A float instruction that writes to `.0` read a source at `.4` or `.2` from `.0` (scores came out as 4 times lanes 0 + 1). Move the upper half down with
an integer `mov` first, as the compiler does.

## Short pieces (2026-12-25): `tokens8-slm` not shipped

It is 1.83x at 8 tokens, 2.0x at 16 and 1.66x at 24. In the engine `attn_qsa_prefill_nvfp4` takes pieces of 8 and 16 tokens
and `attn_full_prefill_nvfp4` those from 32 on, so only a piece of 24 tokens early in a prompt would reach it.

## `one-scale-multiply` (2026-12-31): shipped

Every code was multiplied by 2^126 and then by its scale. Now the scales carry 2^100 (a changed constant, no instruction), the query
2^26 (four multiplies a chunk of query rows, once a thread) and the value weights 2^26 (the four `mov`s that load them are the
multiplies), so each FP32 product is the same and one multiply a code is left out: 30 of the 32 in the key loop (two keep a `mov`, as
their target is the scale accumulator) and all 16 in the value loop. Nine waits were shortened by hand to their new distances
(`asm-check`: no errors) and the merged multiplies lost their `{Compacted}` tags.

Same bits as the shipped kernel on `tests/uneven`, `tests/token` and `bench/token-256`, `token8-1263`, `token-2048`, `first`,
`chunk2`. Time against it, two rounds: 1.000-1.007x at one token (256 and 2,048 keys), 1.012-1.014x eight tokens at 1,263 keys,
1.009-1.021x at 256 tokens. ctest 599/599. Not run: `zero bench`.

## Lines whose result nothing needs (2026-12-31)

`variants/no-unused-lines` drops one line of a loop (`r93.7 = 0`); the next `A@2` became `A@1`.
Same bits on every `bench/` and `tests/` case.
`asm-check --renamed` against the kernel before: 0 differ. No new findings. Shipped; not timed.
