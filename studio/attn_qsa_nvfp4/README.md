# attn_qsa_nvfp4

Sparse NVFP4 attention: grid {kv heads 2, tokens, runs 32}, group 128, 2,048-2,051 selected positions, width 2,052
(`src/layers/attn.cpp`). Bits are compared with the shipped kernel (`same`); `WRONG` beside `same` is the shipped kernel's own
difference from the CPU reference (about 3e-7).

## Variants

x shipped, median of 30 runs; shipped takes 0.087 / 0.109 / 0.36 / 0.058 ms (dec1-2048 / dec1-2050 / mtp8-2050 / dec1-300).

| Variant | dec1-2048 | dec1-2050 | mtp8-2050 | dec1-300 | Note |
|---|---:|---:|---:|---:|---|
| `values-ahead` | 1.04 | 1.09 | 1.07 | 1.09 | value rows one key ahead |
| `grf256` (compiler) | 0.72 | 0.96 | 0.65 | 1.00 | loses |
| `stateless` (compiler) | 0.95 | 0.86 | 0.88 | 0.86 | loses |
| `values-eight-ahead` | 1.27 | 1.57 | 1.38 | 1.73 | eight keys a gather, lanes are keys |
| `values-all-ahead` | 1.23 | 1.50 | 1.21 | 1.67 | a chunk's values at once: loses |
| `values-first-early` | 1.29 | 1.60 | 1.44 | 1.79 | first eight asked before the softmax barrier |
| `values-two-ahead` | 1.31 | 1.65 | 1.46 | 1.70 | two groups in flight: mixed |
| `values-first-early-one-store` | 1.31 | 1.65 | 1.47 | 1.85 | also one store for the eight head sums of a key |

`pair_jumps.py --jmpi` flags the value loop's `(W&f1.1) jmpi` as thread-dependent: the number of keys left is the same in all
threads of a group, the scan only loses it through the per-thread payload address.

## Value rows asked for at the chunk's start

The 16 threads of a group read the same value rows, 8 bytes each, so each line misses L1 eight times. In `values-prefetch`
(made from `values-first-early-one-store`) each thread asks for four rows of the chunk right after the cell barrier, one lane a
64-byte line, into registers nobody reads. Lanes past the chunk's last key send nothing.

| Variant | dec1-2048 | dec1-2050 | mtp8-2050 | dec1-300 |
|---|---:|---:|---:|---:|
| `values-first-early-one-store` | 1.30 | 1.65 | 1.50 | 1.87 |
| `values-prefetch` | 1.31 | 1.62 | 1.60 | 1.68 |
| `values-prefetch-late-wait` (waited for after the key loop) | 1.29 | 1.60 | 1.59 | 1.68 |
| `values-prefetch-later-tokens` (token 0 asks for nothing) | 1.30 | 1.63 | 1.59 | 1.66 |

- About 6 % at the MTP check with a warm L2, level or 1-2 % slower at one token at 2,048. It loses 10-11 % at 1 to 300 selected
  positions, which are engine shapes: the MTP draft block (`src/speculation/draft_record.cpp:56`) runs this kernel with any count
  from 1 to 2,051. The review measured that the MTP gain goes with a cold L2 (1.74 against 1.73). Not to be shipped.
- Cache setting 4 on the value loads and the prefetch: no change (scratch probe).

## The old reduction blocks removed, and code addresses

`values-first-early-one-store` still holds the old reduction blocks behind a `jmpi`. `-trimmed` removes them (122 lines) and is
2-5 us slower, 10-30 %, at 1 and 300 selected positions, warm and cold, in every run; at 2,048 nothing changes. `-padded` puts
90 `nop`s after the key loop's last `jmpi`, so that all code behind them has the old addresses, and has the old speed. The cause
is not found. Sweep of the nops (bytes): 0 and 32 slow at both counts, 416 slower, 928 fast at 1 and slow at 300, 1,440 fast.

x shipped, median of 30 (p10-p90 narrow unless marked), one run of each case; `cold-*` has a 32 MiB add before each dispatch:

| Case | one-store | padded | trimmed |
|---|---:|---:|---:|
| dec1-2048 | 1.35 | 1.35 | 1.32 |
| dec1-2050 | 1.64 | 1.66 | 1.68 |
| mtp8-2050 | 1.48 | 1.49 | 1.49 |
| dec1-300 | 1.87 | 1.91 | 1.67 |
| cold-1 | 1.05 | 1.09 | 0.84 |
| cold-300 | 1.90 | 1.95 | 1.73 |
| cold-2048 | 1.31 | 1.33 | 1.30 |
| cold-mtp8-2050 (spread 1.5-1.8) | 1.76 | 1.78 | 1.78 |

## Assumption of the eight-key variants

The value codes are gathered as `d64` at `values offset + cell * stride + head * 144 + 8 * subgroup`, which must be a multiple of 8.
The stride and the head's offset are multiples of 16, so the `values` argument's view offset (`buffer_offset` in `.ze_info`) must
be a multiple of 8. The engine meets it: value caches are whole allocations or 256-byte aligned arena views. `ZeBuffer::view`
allows any offset, and the shipped kernel only needs 4.

## What to ship

`values-first-early-one-store-padded`: copy its `.text.attn_qsa_nvfp4.asm` over the shipped one. `.ze_info`, grid and arguments
are unchanged. Not tested in the model. All tests (`tests/counts.yaml` has counts 255 to 2,051) and token benches said `same`,
three rounds; across a 4 GiB boundary its error against the reference equals the shipped kernel's.

Not tried: `values-two-ahead` with the one store.

## A GPU reset from a probe (2026-12-27, 08:08:45)

A scratch probe for "key codes not waited for" replaced `{$3.dst}` and `{$4.dst}` of the key loop with `{A@1}`. The registers
were read with the global loads in flight, and the tokens were reused by later local-memory loads. `mtp8-2050` hung the GPU.
Never drop a token wait to time a copy.

## Probes (wrong results, timing only)

- Query messages of one dword instead of four: no change. The query's reload per key is not what costs.
- Key codes and scales not waited for: the run that hung the GPU (above). Its numbers (about 2 % faster) are not to be used.
  Loading the key data ahead is not built: the key loop has no five free registers for a whole iteration.
- The same code with 256 registers: 1.19 / 1.63 / 1.19 / 1.88. Loses.
- Value sums without their dependency chain, and the value loop without its early exits: no change.
- Value codes and scales read from local memory: 1.56 / 2.08 / 1.82. The value reads are the largest cost left.

## `one-scale-multiply` (2026-12-31): shipped

Every code was multiplied by 2^126 and then by its scale. As in `studio/attn_g8_nvfp4`, the scales now carry 2^100 (a changed
constant), the query 2^26 (four multiplies a chunk of query rows) and the value weights 2^26 (the four `mov`s that load them are the
multiplies), so each FP32 product is the same and one multiply a code is left out: all 32 of the key loop (eight pairs keep a `mov`,
where the target was still being read or is the scale accumulator) and all 16 of the value loop. Eleven waits were shortened and one
dropped by hand (`asm-check`: no errors, the shipped kernel's 26 warnings) and the merged multiplies lost their `{Compacted}` tags.

Same bits as the shipped kernel on all four `tests/` cases and all 12 `bench/` cases. Time against it, two rounds: token-1 1.001x,
token-4 1.017-1.020x, token-8 1.003-1.006x, dec1-300 1.001x, dec1-2048 1.012-1.016x, mtp8-2050 1.010-1.013x, cold-1 1.000x,
cold-2048 0.999x (an unchanged copy: 0.998-1.002x). Not run: `zero bench`.

## Lines whose result nothing needs (2026-12-31)

`variants/no-unused-lines` drops one line of a loop (`r103.1 = 0`); the next `A@2` became `A@1`.
Same bits on every `bench/` and `tests/` case. Cases that miss their reference did so before by the same amount.
`asm-check --renamed` against the kernel before: 0 differ. No new findings. Shipped; not timed.
