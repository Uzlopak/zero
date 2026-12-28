# qsa_select

The cell list of each token of a run: the `blocks` blocks of 32 positions with the largest scores, in position order,
and the tail. Shipped: compiled from `qsa_select.cl`, an 8-bit radix select with an SLM atomic histogram and a barrier
a step. At decode it is one group a token and 10 calls a token (about 54 us each in the 2026-12-24 profile, 0.54 ms).

## Variants

| variant | what | state |
|---|---|---|
| replicate | compiler: four histogram copies | earlier trial |
| rank | compiler: the rank's digit found by one scan | earlier trial |
| both | the two above | earlier trial |
| block-search | hand edit of the shipped loop: the serial histogram search replaced by a suffix search over block loads | |
| register-select | hand-written from the start: the keys stay in registers, one SLM exchange and barrier a pass | |
| zero-threshold | register-select with 1 as the second threshold | part of the shipped decode kernel |
| wide-thresholds | first pass: 0, 1, 2^-12, 2^-10, ... 2^14 | part of the shipped decode kernel |
| prefix-mask | the loop over earlier threads replaced by masking the count matrix and summing it | part of the shipped decode kernel |
| skip-range-masks | no range masking for a group that is fully in range | part of the shipped decode kernel |
| rotated-flags | the counting `cmp`s take turns on f0.0, f0.1, f1.0, f1.1 | part of the shipped decode kernel |
| sign-count | counts by `add` and `asr` instead of `cmp` | lost to rotated-flags |
| four-flags-wide-thresholds | the four changes above that are in the shipped kernel, plus `zero-threshold`'s 1 | **shipped as `qsa_select_decode`** |
| threads-32, threads-64 | the shipped decode kernel with 32 or 64 threads a group (256 or 512 items), the count matrix read 16 rows at a time | not shipped: slower at 2,100-6,000 |

Every case file must list `threads-32` and `threads-64` with their own group: with the shipped group of 16 threads they
read rows of local memory nobody wrote, and the search may never end.

`register-select` needs its own `.ze_info` (`require_disable_eufusion: true`: threads loop different counts). The host
arguments, grid and group are the shipped kernel's, so shipping it is the dump folder alone.

Cases: `tests/qsa_select.yaml`, `_single`, `_decode`, `_noise`, `_wide` (stride 16384, more keys than a thread's
register window), `_ties` (all scores equal), `_few` (7 blocks, rows narrower than 32). Bench: `bench/decode.yaml`,
`decode-long.yaml`, `1g.yaml`.

## Results (2026-12-25)

Speed against the old compiled kernel (`variants/shipped-serial-search`), same bits in all seven test cases:

| variant | one token (`decode`) | one token, long (`decode-long`) | prompt | prompt, long |
|---|---:|---:|---:|---:|
| `register-select` | 4.10x | 1.98x | 1.88x | 1.16x |
| `both` | 3.25x | 1.46x | 2.70x | 1.52x |

So two kernels ship: `both` as `qsa_select` (prompts; the `.cl` with its two switches in `ze-options`) and `register-select`
as `qsa_select_decode` (one token). `block-search` gives other bits and does not ship.

## One token, back to back (2026-12-28)

`chain/check.cpp` calls a kernel 10 times on the plain list, as the engine records it, and compares cells. The winner
depends on the scores: `register-select` searches until a threshold has exactly `blocks` keys above it, and a tie at the
cut costs it every pass. The radix kernel does four passes whatever the scores are. Median µs a call, three runs (ranges
where they differ by more than 1 %), 512 blocks kept, same cells everywhere:

| scores | position | `qsa_select` (`both`) | `qsa_select_decode` | `rank` |
|---|---:|---:|---:|---:|
| `positive` (shaped like qsa_score's) | 2,100 | 8.5-8.8 | 16.0-16.2 | 7.8-8.2 |
| | 6,000 | 15.5-15.9 | 13.4 | 15.2-15.5 |
| | 30,000 | 51.4-52.1 | 33.0 | 53.8 |
| | 130,000 | 253 | 165 | 214 |
| `uniform` (ze_studio's noise) | 2,100 | 8.6-9.1 | 7.9-8.5 | 7.9-8.5 |
| | 6,000 | 15.5 | 13.4 | 15.0-15.2 |
| | 30,000 | 52 | 39.4 | 54.3 |
| | 130,000 | 253 | 165 | 216 |
| `ties` (1,001 magnitudes) | 2,100 | 8.5-10.0 | 7.8-9.2 | 7.8-9.4 |
| | 6,000 | 15.3-15.5 | 19.0-19.4 | 15.2-15.5 |
| | 30,000 | 52 | 58 | 55 |
| | 130,000 | 253 | 213 | 219 |

`positive` at 2,100: 525 blocks see 512 kept and about one score in 16 is exactly 0, so the cut falls among the zeros.
Whether the model's scores have exact zeros or many ties has not been measured. The studio's `decode` cases (one
dispatch, uniform noise) give 1.25x and 1.35x for `register-select`, in line with the `uniform` rows.

`Qwen4ZeAttn::record` (`src/layers/attn.cpp`) calls `qsa_select` for one token too: only the prefill recording picks
`qsa_select_decode`.

`asm-check --report` on the kernel above (2026-12-28), no errors. The `LPRE` loop is gone now (`prefix-mask`); the rest
is untried:

- Worth a variant: the 8 key loads of a window are waited at once (matters past 4,096 blocks, where a thread reloads
  every pass, and with 256 registers two windows would stay resident up to 8,192 blocks); EU fusion off (needs the jumps
  at `LHALF1`, `LNEXTGRP`, `LFLOOP` and the thread-0 splits made equal in a pair); the indirect copy of each group's keys.
- Small: cache settings of 11 messages, 4 local loads waited early, 16 integer adds with a bank collision.
- Not real here: the `tokens` warnings (a counting pass never follows a final pass, which the rule cannot see), the
  predicated stores (`edges`), the jump reported as `cold` (the code behind it runs every pass but the last).

## Tuned for one token (2026-12-28)

The table above is the kernel before this change. Each variant changes `register-select` in one place; all gave the
reference's cells on the ten test cases. Times are `chain/check.cpp`'s, two runs, against the decode kernel as it was:

| variant | positions 2,100-6,000 | 30,000 | 130,000 |
|---|---:|---:|---:|
| zero-threshold | 1.00x (`positive` at 2,100: 3.5x) | 1.00x | 1.00x |
| wide-thresholds | 1.00-1.26x (`positive` at 2,100: 3.5x) | 1.01-1.24x | 1.00-1.17x |
| prefix-mask | 1.10-1.20x | 1.04-1.05x | 1.01x |
| skip-range-masks | 0.99-1.00x | 1.00-1.01x | 1.02x |
| rotated-flags | 1.10-1.21x | 1.36-1.42x | 1.49-1.51x |
| sign-count | 1.04-1.08x | 1.14-1.17x | 1.18-1.19x |

`rotated-flags` was the large one: 32 `cmp`s in a row wrote f0.0, and each waited for the one before.

The combined kernel (`four-flags-wide-thresholds`, now `shaders/qwen4/attn/qsa_select_decode`), same harness:

| scores | position | against the old decode kernel | against `qsa_select` |
|---|---:|---:|---:|
| `positive` | 2,100 | 3.9x | 2.1x |
| | 6,000 | 1.6x | 1.8-1.9x |
| | 30,000 | 1.7x | 2.7x |
| | 130,000 | 1.55x | 2.4x |
| `uniform` | 2,100 | 1.3x | 1.4x |
| | 6,000 | 1.6x | 1.9x |
| | 30,000 | 1.5x | 1.9x |
| | 130,000 | 1.8x | 2.7-2.8x |
| `ties` | 2,100 | 1.5x | 1.7x |
| | 6,000 | 1.6x | 1.3x |
| | 30,000 | 1.7x | 1.5x |
| | 130,000 | 1.8x | 2.1x |

At several tokens a dispatch it is still behind `qsa_select` (0.80x on `bench/prompt.yaml`, 0.92x on `prompt-long`;
`register-select` was 0.65x and 0.75x), so prompts keep the radix kernel.

Checks: `tests/qsa_select_zeros.yaml`, `_small` and `_bits` (new, for the first pass's thresholds); the same cells as
`qsa_select` in 303 `chain/check.cpp` runs (101 positions from 0 to 131,071, three score distributions); ctest 594 of
594. Not run with the model, and `zero bench` was not run: only the NVFP4 path calls this kernel.

## Threads a group (2026-12-28)

A token is one group on one Xe core, and 16 threads leave most of its thread slots empty. Against the shipped
16-thread `qsa_select_decode`, two runs of `chain/check.cpp` (`KERNEL.bin@256`, `@512`), over the three score
distributions, same cells everywhere:

| position | 32 threads | 64 threads |
|---:|---:|---:|
| 1,000 | 1.10-1.26x | 1.10-1.25x |
| 2,100 | 0.86-0.98x | 0.48-0.64x |
| 6,000 | 0.77-0.83x | 0.49-0.55x |
| 16,000 | 1.05-1.08x | 0.79x |
| 30,000 | 1.15-1.20x | 0.93-1.03x |
| 65,000 | 1.29-1.33x | 1.22-1.29x |
| 130,000 | 1.36-1.38x | 1.38-1.42x |

The expected gain from idle threads is mostly not there: four times the threads give 1.4x at best. The exchange grows
with the square of the threads (each reads all rows: 16 KB a pass at 16 threads, 256 KB at 64), which fits the loss
at short contexts; why 32 to 64 gains nothing at 130,000 was not measured.

Untried: totals by SLM atomic adds, 16 words read a thread, would make the exchange linear. The final pass needs the
counts of earlier threads at `lo` and `hi`, which today come from the matrix of the pass that set them.
