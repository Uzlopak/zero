# gdn_accept

Applies the accepted tokens of a verify round to the DeltaNet state: once per speculative round and layer, and for short prompt
pieces when DFlash is off (with it they use `gdn_prefill`). A round commits 1 to 8 tokens, so `bench/m1`, `m4` and `m8` count; `m1024` and `1g` are not engine shapes.

Ships `log1p-ahead` (2026-12-23). Its bits must match `gdn`, `gdn_decode` and `gdn_prefill`. All variants below except `log2` give
the same bits.

## Softplus

The shipped softplus is log1p(e) = log(w) * e / (w - 1) with w = 1 + e, which keeps the digits `log(1 + e^x)` loses for very
negative x. At ssm_a -237 the decay error falls from 9.3e-6 to 4.5e-7
(`tests/gdn_accept_softplus.yaml`). `log2` is the code before; `log1p` changes only the softplus, at the same speed.

Leaving out ln 2 * log2 e, which nearly cancel, moves 14% of the softplus values by one ulp, away from the other gdn kernels,
and is no faster.

## By hand

The update has no sum over columns, so state and key stay in memory order and move as 256-byte blocks. Speed against `log1p`:

| variant | 1 token | 4 | 1024 |
|---|---|---|---|
| log1p-block: one token at a time | 1.06 | 1.06 | 1.18 |
| log1p-ahead: the next token loads while this one is applied (ships) | 1.05 | 1.12 | 1.47 |

`log1p-ahead` is at 0.90 in `bench/1g`.

Speed against `log1p-ahead`:

| variant | 1 token | 2 | 4 | 8 | 1024 |
|---|---|---|---|---|---|
| log1p-bank: the decay in an odd register | 1.00 | | 1.00 | | 1.00 |
| log1p-hoist: each load as soon as its register is free | 1.00 | | 1.00 | | 1.01 |
| log1p-ahead3: three tokens in flight | 1.00 | 0.99 | 1.02 | 1.04 | 1.11 |
| rows4: 4 rows a thread, 128 registers, grid (2, heads) | 0.94 | 0.96 | 0.97 | 1.01 | |
| rows8: 8 rows a thread, 256 registers, grid (1, heads) | 0.94 | 0.92 | 0.94 | 0.98 | |

`rows4` and `rows8` also need the engine to launch fewer groups; it launches 8 a head.

## Where the time goes

Memory, not arithmetic. With no tokens, launching the threads and loading the 2 MB state takes 0.063 ms of the 0.12 ms at one
token; most of the rest is the store. The compute units are active 2 to 4% of the time at 1 to 4 tokens.

## Uncached state stores (2026-12-23)

`store-uncached` writes the state past the caches, as in `gdn_decode`. Same bits, but 0.40-0.41 at 4 tokens: these stores are
256-byte blocks.

## Replaced in the engine (2026-12-23)

`gdn_replay` now applies the accepted tokens at the start of the next verify pass (`studio/gdn_replay/README.md`), and this
kernel is gone from `shaders/`. It last shipped in 3769353d, byte for byte `variants/log1p-ahead`. The cases here need it as
their baseline, so they no longer run.
