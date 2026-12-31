# gdn

The same recurrence and output bits as `gdn_prefill` and `gdn_decode`, for any head count; those two are fixed at 32 value
heads and 16 key heads. The engine runs `gdn` only for other head counts, so not for Qwen4 itself. The tests use it as the
reference of `gdn_prefill` and `gdn_replay`.

Ships `rows4-plain` (2026-12-23): a thread takes four rows and shares the gates, K and Q between them, so a head takes 2 groups.

## Without the deferred mode (2026-12-23)

`gdn` had a flag that left the state alone and recorded each token's delta, for the verify passes. `gdn_replay` took that over, so
`rows4-plain` is `rows4-a64` without the flag and the `deltas` argument. Bit-identical to it over 32/16, 9/3 and 4/2 heads and 0 to
1024 tokens; speed 0.998 to 1.008 of it at 1, 4, 32 and 1024 tokens, which is noise. The older variants take the old arguments, so
they are marked `BROKEN` and not built; they last worked at 3769353d, as did the cases behind the tables below (`m2`, `m4`, `m8`).

## Rows a thread (2026-12-23)

`log1p` is the kernel before: one row a thread, 8 groups a head, as compiled but for the softplus. All variants give its bits.
Speed against it, deferred, 32 value heads and 16 key heads, the range over two or three runs:

| variant | rows, registers | addresses | 2 tokens | 4 | 8 |
|---|---|---|---|---|---|
| rows2 | 2, 128 | surfaces | 0.94-0.96 | 0.96-0.99 | 1.06-1.10 |
| rows4 | 4, 128 | surfaces | 0.99-1.02 | 1.01-1.04 | 1.13-1.17 |
| rows8 | 8, 256 | surfaces | 0.86-0.87 | 0.88-0.91 | 1.04-1.08 |
| rows2-a64 | 2, 128 | 64-bit pointers | 1.04-1.06 | 1.02-1.04 | 1.10-1.12 |
| **rows4-a64** | 4, 128 | 64-bit pointers | 1.03-1.04 | 1.09-1.10 | 1.22-1.24 |
| rows8-a64 | 8, 256 | 64-bit pointers | 0.90-0.91 | 0.93-0.95 | 1.12-1.13 |

Surface addressing costs 4 to 5 us a dispatch before any work: 0.016 to 0.017 ms with no tokens against 0.012 to 0.013 ms.

Speed against `rows4-a64`:

| variant | 2 tokens | 4 | 8 |
|---|---|---|---|
| rows4-self: K and Q overwrite their own addresses, so no wait before the gates | 0.98-1.00 | 1.00-1.01 | 1.00-1.02 |
| rows4-late: that wait moved to where the address registers are reused | 0.98-1.01 | 0.99-1.00 | 0.99-1.00 |
| rows4-wide: 16 float4 words a message, half the messages | 1.00-1.01 | 0.97-0.99 | 0.98-1.01 |
| rows4-block: K and Q as blocks of 64 words, transposed in place | 0.98-0.99 | 0.94-0.95 | 0.95-0.96 |

`sync.allrd` waits until the loads have read their addresses, not for their data, so K, Q and the values are in flight together
in `rows4-a64` already.

`rows4-block` replaces 8 loads and 40 address instructions a token by 4 loads and 10. But the sums need one component a register
and a block arrives in memory order, so it adds 64 moves of four words. They come after the data, in the way of the products,
where the address instructions run ahead of the loads. At 1024 tokens (`1g`) it is at 0.92.

## Softplus

The softplus is log1p(e) = log(w) * e / (w - 1) with w = 1 + e, which keeps the digits `log(1 + e^x)` loses for very
negative x. At ssm_a -237 the decay error falls from 1.3e-5 to 3.1e-6 (`tests/gdn_softplus.yaml`).

| variant | speed against `log2` (`bench/1g`) | |
|---|---|---|
| log2 | 1.00 | shipped before |
| log1p | 1.00 | shipped until `rows4-a64` |
| as-compiled | 1.01, within noise | the bits of `log2` |
| stateful32 | 0.74 | the bits of `log2` |

`gdn`, `gdn_replay`, `gdn_decode` and `gdn_prefill` must give the same bits, so a softplus change goes into all four.

## State stores past the caches (2026-12-24)

`store-uncached`: same bits, 0.999 in `bench/1g`. It ships in `gdn_prefill`, `gdn_decode` and `gdn_replay`; here it gains nothing.

## A math result in its own register (2026-12-31)

`variants/math-result-apart` moves three results to `r13`, `r16` and `r17`, so that no other dword of a result's register is read while the
`math` runs: Intel's compiler waits for the whole register there (`asm-check`, `tokens`). Nothing was seen to go wrong before. No wait
added. `asm-check --renamed`: 0 differ. Same bytes on every `bench/` and `tests/` case. Shipped. Timed old against new (`ze_studio --repeat 30`) at 8, 512 and 16,384 tokens: old/new 0.993-1.000, level.
