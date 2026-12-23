# gdn_prefill

Ships `log1p-tree-a0` (2026-12-23), see "By hand". The shipped softplus is log1p(e) = log(w) * e / (w - 1) with w = 1 + e, which keeps the digits `log(1 + e^x)` loses for very
negative x. At ssm_a -237 the decay error falls from 1.3e-5 to
3.1e-6 (`tests/gdn_prefill_softplus.yaml`). Its bits must match `gdn`, `gdn_replay` and `gdn_decode`.

| variant | speed against `log2` (`bench/m1024`, the model's shape) | |
|---|---|---|
| log2 | 1.00 | shipped before |
| log1p | 0.981 | six more instructions a token |
| log1p-parallel | 0.984 | the reciprocal runs beside the log |
| log1p-overlap | 0.988 | shipped until `log1p-tree-a0`, which starts from it: the gates run between the instructions of the first dot product, which does not need them |
| reduce-strided | not timed | wrong output, see its `BROKEN` |

## By hand (2026-12-23)

All start from `log1p-overlap` and give its bits at 1, 2, 3, 8, 64, 256 and 1024 tokens. Speed against it (`bench/m64`, `m256`,
`m1024`; the 8 tokens from a scratch case), the range over two or three runs:

| variant | 8 tokens | 64 | 256 | 1024 |
|---|---|---|---|---|
| log1p-tree: the pair sums side by side in separate registers, same 21 instructions and order | 1.00 | 0.99 | 1.01-1.02 | 1.04-1.05 |
| log1p-a0: each surface of the loop keeps its own address register | 1.00 | 1.00-1.01 | 1.01 | 1.01 |
| **log1p-tree-a0: both (ships)** | 1.00 | 1.00 | 1.02 | 1.04-1.05 |
| log1p-lazy: pointers advance later, K and Q awaited by halves | 1.00 | 1.00-1.01 | 1.01 | 1.01 |
| log1p-lazy-tree-a0: all three | 0.99-1.00 | 0.99 | 1.01-1.02 | 1.03-1.04 |
| log1p-early: the next token's K, gates and values load during the second product | 1.00 | 0.97 | 0.94 | 0.93-0.95 |
| log1p-early-tree | 1.00-1.01 | 0.97-0.98 | 0.95-0.96 | 0.95-0.98 |
| log1p-early-tree-a0 | 1.01 | 0.97-0.98 | 0.95-0.96 | 0.95-0.98 |

`log1p-early` lowers thread occupancy (94% to 82% at 1024 tokens) and reads 41 MB from memory instead of 36 MB.

`sync.allrd` after the loads waits until they have read their addresses, not for their data. The pointer increments behind it
need it: without it they could change an address before its load has read it.

## Loading K a token ahead (2026-12-23)

All start from `log1p-tree-a0` and give its bits at 0, 1, 5, 64, 256 and 1024 tokens. Speed against it, three runs:

| variant | 8 tokens | 64 | 256 | 1024 |
|---|---|---|---|---|
| log1p-late-tree-a0: only the pointer increments move, behind the state update | 1.00 | 0.99-1.00 | 0.99 | 0.99 |
| log1p-double-tree-a0: the next K loads at the top of a token into r194..209, by turns with r162..177; the loop holds two tokens | 0.95-0.96 | 0.95-0.96 | 0.92-0.93 | 0.91 |
| log1p-double-mov-tree-a0: the same, but the next K is copied into place and the loop holds one token | 0.99-1.00 | 0.97-0.98 | 0.93-0.94 | 0.91 |

r194..209 are free because the addresses of the final stores are computed again after the loop. Loading ahead does not lower the
stalls (27% at 1024 tokens with and without), and the memory traffic is the same.

## Where the time goes

| tokens | ms | compute units active | stalled |
|---|---|---|---|
| 64 | 0.23 | 26% | 39% |
| 256 | 0.47 | 47% | 33% |
| 1024 | 1.42 | 72% | 23% |

So instructions count from about 256 tokens; below that the state's load and store dominate. (`log1p-overlap`; `log1p-tree-a0`
at 1024 tokens: 1.35 ms, 76% active, 18% stalled.)

## Rows and addressing (2026-12-23)

The shipped kernel takes 8 rows a thread and addresses the buffers through surfaces. With 64-bit pointers, as in `gdn`, it is
slower at every size. Same bits; speed against `log1p-tree-a0`, three runs:

| variant | rows, registers | 8 tokens | 16 | 64 | 256 | 1024 |
|---|---|---|---|---|---|---|
| rows4-a64 | 4, 128 | 0.97-0.98 | 0.92-0.94 | 0.82-0.84 | 0.75-0.77 | 0.69-0.70 |
| rows8-a64 | 8, 256 | 0.90-0.91 | 0.89-0.92 | 0.88-0.91 | 0.78-0.79 | 0.75 |

At 1024 tokens both are stalled 33-34% of the time against 18%, and `rows4-a64` reads 45 MB from memory instead of 36. A dispatch
is long enough here that what surfaces cost at its start does not matter.

## Uncached state stores (2026-12-23)

`store-uncached` writes the final state past the caches (0x22023504). Same bits; 1.04 at 64 tokens, 1.00-1.01 at 1024.
