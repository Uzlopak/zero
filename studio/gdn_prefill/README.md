# gdn_prefill

Ships `store-uncached` (2026-12-24, see the last section): `log1p-tree-a0` from "By hand" whose final stores skip the caches. The shipped softplus is log1p(e) = log(w) * e / (w - 1) with w = 1 + e, which keeps the digits `log(1 + e^x)` loses for very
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

## Uncached state stores: ships (2026-12-24)

`store-uncached` writes the final state past the caches (0x22023504), as nothing reads it until the next chunk or MTP round. Same bits.
Speed against `log1p-tree-a0`, 60 rounds a run:

| variant | 8 tokens | 64 | 128 | 256 | 512 | 1024 |
|---|---|---|---|---|---|---|
| **store-uncached (ships)** | 1.06 | 1.04-1.05 | 1.04 | 1.01 | 1.01 | 1.00-1.01 |
| state-uncached: the state's loads skip L1 too | 1.07 | 1.04-1.05 | 1.04 | 1.01 | 1.00 | 1.00-1.01 |
| unchanged copy | 1.02 | 1.00-1.01 | 0.99 | 1.00 | 1.00 | 1.00 |

## Rows in the lanes, and the arithmetic (2026-12-24)

Same bits, none ships:

| variant | 64 tokens | 256 | 1024 |
|---|---|---|---|
| rows-in-lanes: lane = row, so the sums need no moves (40 instructions fewer), K and Q in two block reads each | 0.98 | 0.94-0.95 | 0.94-0.95 |
| vector-gates: decay and steps copied to whole registers instead of scalar operands | 1.01 | 0.99 | 0.99 |
| decay-second-bank: the eight `mul`s that read `r30` with a state register of its bank read a copy instead | 0.99 | 1.00 | 1.00 |
| update-by-channel: the state update goes channel by channel, eight `mad`s in a row read the same K register | 1.02 | 1.00 | 1.00-1.01 |

Why `rows-in-lanes` is slower is open. Not the reads: with K, Q and the values always from the cache both layouts were no faster at 1024 tokens (0.95-0.97).
Not the size of the K and Q reads (128 or 256 bytes, the same). Not the scalar operands as such (`vector-gates`). Its registers already avoid shared banks;
without that it lost 2 % more.

So loads do not set the pace from 256 tokens on. The 512 `mul` and `mad` a token need about 1.43 cycles each in the loop measured for the skill, which is
nearly all of the time at 1024 tokens. What is left to gain is fewer of them, which would change the bits.

Counters of the shipped kernel (before / after `store-uncached`):

| tokens | compute units active | stalled | occupied |
|---|---|---|---|
| 8 | 6 / 6 % | 56 / 85 % | 61 / 80 % |
| 64 | 27 / 28 % | 38 / 55 % | 63 / 77 % |
| 512 | 67 / 68 % | 21 / 23 % | 86 / 89 % |

## `chain-spread` (2026-12-29): slower, not shipped

`asm-check --report` estimates up to 87 clocks of dependency waits a token. The variant spreads the softplus result's chain of eight dependent
scalar instructions, `math.exp` included, one every six `mad`s of the dot product behind it: the estimate drops to 55, same bits, and it
is slower, 0.974-0.989 at 1,024 tokens and 0.983-0.987 at 256 (`bench/`, plain list). Other threads fill those waits already.

## A load beside its address (2026-12-31)

`variants/load-beside-address` builds the address of its first load in `r10`, not in the register the load answers in: Intel's compiler never lets a `send` answer over its payload on this
chip (`asm-check`, `forms`). Same bytes as the shipped kernel on every `bench/` and `tests/` case (`bench/1g` misses the reference before and after). `asm-check --renamed`: 0 differ. Shipped; not timed.
