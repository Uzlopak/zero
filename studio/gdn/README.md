# gdn

The same recurrence and output bits as `gdn_prefill`. What only `gdn` can do is defer: with flag 2 it leaves the state alone and
records each token's delta, so that `gdn_accept` can apply just the accepted tokens. That is its job in the engine, the verify
pass of a speculative round of up to 8 tokens (`verify_record.cpp`, `verify_joint_states.cpp`): `bench/m2`, `m4` and `m8` count,
`1g` is no engine shape. It also takes any head count; `gdn_prefill` and `gdn_decode` are fixed at 32 value heads and 16 key heads.

Ships `rows4-a64` (2026-12-23): a thread takes four rows and shares the gates, K and Q between them, so a head takes 2 groups.

## Rows a thread (2026-12-23)

`log1p` is the kernel before: one row a thread, 8 groups a head, as compiled but for the softplus. All variants give its bits.
Speed against it, deferred, 32 value heads and 16 key heads, the range over two or three runs:

| variant | rows, registers | addresses | 2 tokens | 4 | 8 |
|---|---|---|---|---|---|
| rows2 | 2, 128 | surfaces | 0.94-0.96 | 0.96-0.99 | 1.06-1.10 |
| rows4 | 4, 128 | surfaces | 0.99-1.02 | 1.01-1.04 | 1.13-1.17 |
| rows8 | 8, 256 | surfaces | 0.86-0.87 | 0.88-0.91 | 1.04-1.08 |
| rows2-a64 | 2, 128 | 64-bit pointers | 1.04-1.06 | 1.02-1.04 | 1.10-1.12 |
| **rows4-a64 (ships)** | 4, 128 | 64-bit pointers | 1.03-1.04 | 1.09-1.10 | 1.22-1.24 |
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

`gdn`, `gdn_accept`, `gdn_decode` and `gdn_prefill` must give the same bits, so a softplus change goes into all four.
