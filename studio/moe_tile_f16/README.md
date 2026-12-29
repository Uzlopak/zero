# moe_tile_f16

Prompt path: copies each token's FP32 row, as FP16, into the tiles of its eight experts, in front of `moe_iq4xs_joint` (`x16_tiles`). The engine's grid is
256 experts x 128 tiles for 1,024 tokens, so most groups have nothing to do. It was compiled from the `.cl` and had not been tuned.

## Its brake is writing (2026-12-25)

Cases at the engine's shape: `bench/engine.yaml` (256 experts of 32 entries) and `bench/dead.yaml` (every list empty). A call reads 8.9 MB (each row once
from memory, seven more times from the caches) and writes 33.6 MB, in 0.87 ms. Copies of `hand-rows`, one time each (wrong output, not kept):

| copy | ms | speed |
|---|---:|---:|
| shipped | 0.865 | 1.00 |
| without loads | 0.718 | 1.22 |
| without stores | 0.190 | 4.6 |

So the 32 MB of tiles set the pace, at about 47 GB/s. Only writing less can help, which needs another input for `moe_iq4xs_joint`.

## Variants: nothing worth shipping

All give the shipped bits (both test cases and `engine.yaml`).

| variant | speed | |
|---|---:|---|
| `hand-rows` | 1.016 (1.005-1.028) | hand-written SIMD8 path: 64 loads of 128 bytes a thread for 128 of 64, loads ahead, one run |
| `stores-l1-streaming` | 1.026 (0.989-1.037) | `hand-rows` with tile stores L1 streaming, L3 write-back; the same within the runs |
| `stores-l3-uncached` | 0.519 | `hand-rows` with tile stores past both caches |

`hand-rows` keeps the compiled kernel behind it for what its own path leaves out: the gate (`swiglu`), a divisor that is no power of two, k from 16,384
and a capacity from 65,536 rows. Its gain is about 0.05 % of a prompt.

## Empty groups

`dead.yaml` takes 46 us: the 32,768 groups that only start and end (5 % of a call). Of 32,768 groups only about 1,000 to 1,300 have entries. A grid over
the tiles that exist would avoid the rest; it needs the engine to size the grid and the kernel to find a tile's expert from `starts`. Not built: at most
0.15 % of a prompt.

## Stores L1 streaming (2026-12-25): `stores-l1-streaming` ships

`hand-rows` with its tile stores L1 streaming and L3 write-back, same bits as the compiled kernel (kept as
`variants/shipped-compiled`): 1.038x on `1g` and 1.017x on `engine`. On `dead` alone (every list empty, about 1 us) it is
0.973x; no call of the engine is only that.

## `flag-bfn-waits-at-end` (2026-12-29): shipped, from the `asm-check --report` findings

- The last two `or`s of the start test are one `bfn.0xFE` that also sets the flag (`(gt)`; `bfn` has no `(ne)`).
- `sync.allwr` before the end message: the thread could end with the next tile's loads open, unless the last round's predicate was off.

Same bits (both cases). `bench/dead.yaml` 1.018x, `bench/engine.yaml` 1.000x.

The other `bfn` finding (`and` then `or`, two shifts in between) stays: fusing it was 0.96x on `engine.yaml` and 0.89x on `dead.yaml`
(`bfn-without-flag`, `bfn-start-test`, `bfn-start-test-padded` with the code behind it where it was). Cause not found.

The `banks` and `latency` findings are all in the compiler-made code behind `Lcompiled`, which the engine does not run for this model.
