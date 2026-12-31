# attn_g8: dense attention with an FP32 key/value cache

**Shipped 2026-12-27** (`keys4-lines-by-tokens-early-exit`); the old kernel is `variants/shipped-waited-keys`. zero bench with NVFP4: level (commit 4940b9c9); soaked in the model with the old hashes and tokens. Where the text below says
"not shipped" or compares with "shipped", it speaks of the old kernel.

Per group (grid x = kv head, y = token, z = run): 8 query heads of 256 dimensions against the run's chunks of 64 keys, 16
SIMD8 threads. Partial sums, peak and total per (head, run) go to `partials` (1,032 bytes), which the merge kernel reads.

The engine's grids: decode `{2, 1, 32}`, MTP check `{2, up to 8, 32}`, prompts `{2, slice up to 256, min(32, chunks)}`
(with FP32 KV).

## What set the pace

- The shipped kernel waits for each key row and value row (eight global round trips a key) and reduces and stores the 8 head
  sums one by one. On a 2,048-token chunk: FPU active 36-43 %, XVE stall 31-41 % (`unitrace`); `keys4-ahead` 63-74 % and
  17-28 %.
- The partial stores (135 MB per 256-token dispatch) start anywhere in a 64-byte line, as 1,032 is no multiple of 64. A copy
  without them was 1.7x faster on chunk2, and one that rounded the addresses down to 64 bytes 1.45x (both with wrong output,
  timing only).

## Variants

| Folder | What it does | Verdict |
|---|---|---|
| `keys4-ahead` | 4 keys a thread, query once in SLM, key and value rows asked ahead, one reduction and one `d32x8t` store a key | base of the rest; best at 24 keys |
| `keys4-lines` | plus: partial sums pass through SLM and are stored as whole 64-byte lines | one token: 0.88x, 1.13x, 1.06x at 1, 24, 256 keys (`keys4-ahead` 1.08x, 1.42x, 1.20x); chunk2 1.41x |
| `keys4-lines-by-tokens` | plus: 1 token stores directly; from 32 tokens the lines go past the L3 (cache setting 5) | as the winner, but 1.00x at 1 key |
| `keys4-lines-by-tokens-early-exit` | plus: a run past the visible keys ends next to the start, not after a jump to the far end | **ship this** |
| `keys4-lines-by-tokens-early-exit-direct-first` | plus: the one-token store path lies before the lines path | no gain (0-4 % slower at 1 token) |
| `keys4-lines-by-tokens-early-exit-own-end` | plus: that path has its own end message | level with the winner; longer |
| `grf256`, `stateless` | build options only (older) | 0.65-0.99x and 0.97-1.08x |

All have the shipped arguments, grid and group, so no host change. `.ze_info` of the `keys4` family has no local ids and no
per-thread payload; `slm_size` stays 10336.

## Timing (2026-12-27)

`keys4-lines-by-tokens-early-exit` against shipped, one run of the studio per case (30 repeats; `first`, `chunk1`, `chunk2`
10). The range is the studio's 10th to 90th percentile. Runs made across the GPU resets of that morning were thrown away.

| Case | Tokens x keys | ms shipped | ms winner | Speedup | `keys4-ahead` |
|---|---|---|---|---|---|
| token-1 | 1 x 1 | 0.026 | 0.020 | 1.29 (1.27-1.31) | 1.06 |
| token-24 | 1 x 24 | 0.029 | 0.022 | 1.29 (1.27-1.32) | 1.41 |
| token-256 | 1 x 256 | 0.048 | 0.041 | 1.17-1.28 (two runs) | 1.20-1.31 |
| token-1263 | 1 x 1,263 | 0.089 | 0.087 | 1.02 (1.00-1.04) | 1.03 |
| token-2048 | 1 x 2,048 | 0.140 | 0.133 | 1.05 (1.03-1.07) | 1.05 |
| token-2051 | 1 x 2,051 | 0.135 | 0.130 | 1.04 (1.02-1.05) | 1.03 |
| token2-1263 | 2 x 1,263 | 0.106 | 0.091 | 1.16 (1.09-1.17) | 1.14 |
| token4-1263 | 4 x 1,263 | 0.128 | 0.105 | 1.22 (1.11-1.24) | 1.18 |
| token8-1263 | 8 x 1,263 | 0.197 | 0.139 | 1.41 (1.38-1.43) | 1.36 |
| piece8-512 | 8 x 520 | 0.096 | 0.069 | 1.38 (1.29-1.41) | 1.35 |
| piece32-512 | 32 x 544 | 0.326 | 0.165 | 1.97 (1.92-2.02) | 1.67 |
| first | 256 x 512 | 1.241 | 0.705 | 1.77 (1.74-1.79) | 1.27 |
| chunk1 | 256 x 1,024 | 2.758 | 1.460 | 1.88 (1.86-1.91) | 1.23 |
| chunk2 | 256 x 2,048 | 5.785 | 3.002 | 1.95 (1.85-1.96) | 1.21 |

- One token from 1,263 keys on is bound by memory (64-69 GB/s).
- At 24 keys (one run active) `keys4-ahead` is 9 % faster than every `lines` variant, also with a copy of its own binary
  run last. They differ only by code that the path jumps over; cause not found. From 256 keys on all are level.
- The merge after it (`bench/piece32-512-merge`, `bench/chunk2-merge`) pays nothing for the stores past the L3: chunk2 1.978
  and 1.980 ms after shipped, 1.983 and 1.987 ms after the winner; the pair 7.9 to 5.0 ms. At 32 tokens its times jump
  between two clock speeds over the same range either way.

## Bits

- Every variant is `same` in every bench case and in `tests/`: `attn_g8` (2 tokens, 3 runs), `one-token`, `one-run` (5 chunks
  in one run, a chunk without a whole quad), `tokens-33` (uncached path, every head at another offset in a line),
  `rewrite-after-cached` (the shipped kernel writes and the merge reads the lines through the L3, then the variant overwrites
  them past it).
- The winner: 70 of 70 rows `same` over ten rounds of those cases, and `--boundary 1` changes nothing in any of them.
  `check_ze_waits`, `check_ze_pointer.sh` and `check_ze_carry.sh` pass. `pair_jumps.py --jmpi` lists three jumps on the thread
  number (`g & 0xFE`, equal within a fused pair).
- `WRONG` against the CPU reference is the shipped kernel's own difference (`math.exp`); token-1 is exact.
- Not soaked in the model (no model runs). The waits are new, so `.claude/skills/tune-kernel` asks for that before shipping.

## Tried and lost (probes, not kept as variants)

- Cache settings on the misaligned stores of `keys4-ahead`: 0x2202C704 0.77x, 0x2204C704 and 0x220CC704 level.
- Cache setting 0x2202C704 on aligned lines: level with `keys4-lines`; setting 5 (0x220AC704) is the one that pays.
- Cached lines at every token count (`keys4-lines`): chunk2 1.41x, against 1.89x with setting 5 at every token count (probe).

## Not tried

256 registers for the `keys4` family, keys more than half a part ahead, `{Compacted}`, cache settings on the loads, another
switch to setting 5 than 32 tokens (a probe with it at 8 tokens was level), and one kernel for attention and merge (as
`attn_full_prefill_nvfp4` does for NVFP4).

## `odd-value-rows` (2026-12-29): shipped, `banks` findings of `asm-check --report`

In the value sums, half the `mad`s read a sum, a value and a weight that were all odd or all even. A value row's two registers hold its
channels 0..7 and 8..15, like the two sums they go to, so each row is now loaded one register higher (`r49`-`r64`): every such `mad` reads
both parities. No instruction more. All five loads of rows move, the first one before the softmax included.

Findings 115 to 51. Same bits in the five cases of `tests/` and the bench cases. Speed level (0.998-1.002) in all of `bench/` on the plain
list (`ze_studio --plain 8`, 25 rounds).

`asm-check --renamed` reports 16 sources as different: it follows a route where the B rows' `mad`s run although they were not loaded. Those
`mad`s are reached where `r7.5 + 1 < r7.6`, which is when the rows are loaded.

Left: `r16`/`r17` and `r20`/`r21` on one bank in the key sums, and one parity in the pieces around them.

`zero bench` with all eight kernels changed that day (`attn_g8` among them), against commit c4456cde, f32 KV, four alternating runs of 10:
pp1024 953 to 962 tok/s, pp2048 906 to 911. With NVFP4 KV, which does not run `attn_g8`: 980 to 984 and 984 to 981. All within the spread
between runs.

## A math result in its own register (2026-12-31)

`variants/math-result-apart` moves one result to `r8`, so that no other dword of a result's register is read while the
`math` runs: Intel's compiler waits for the whole register there (`asm-check`, `tokens`). Nothing was seen to go wrong before. No wait
added. `asm-check --renamed`: 0 differ. Same bytes on every `bench/` and `tests/` case. Shipped. Timed old against new (`ze_studio --repeat 30`) on the 17 `bench/` cases: old/new 0.996-1.005, level. In the model (Qwen4-35B-A3B, NVFP4 KV, order new, old, old, new): `mtp` and `ngram` generation level.
