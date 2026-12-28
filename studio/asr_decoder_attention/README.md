# asr_decoder_attention

Self-attention of the Qwen3-ASR text decoder. The engine (`src/qwen-asr/decoder.cpp`) dispatches grid `{rows, 16, 1}`,
group 128, SIMD8 (16 threads, one group a row and head): `rows` is the prompt piece (at most 128) or 1 while generating,
`first + rows` the keys. All numbers here: Arc 140T, studio only, no model run.

## Result (2026-12-27): `variants/clamp-no-dead-code`

`values-prefetch-two-fold` (reviewed) with three changes on top: the reciprocal store without `(W)`, the value addresses
clamped only for the last batch, and the never-run loops removed. Same bits as the shipped kernel. The three changes are
reviewed at shipping (both value turns clamp the batch that is the last one). Ships since 2026-12-27; `shipped-compiled` is the kernel before. Median ms, three runs of 31 repeats; ratio = shipped / variant.

| Case (keys, rows) | shipped | clamp-no-dead-code | ratio | over `two-fold`, same runs |
|---|---:|---:|---:|---:|
| decode-end9 (9, 1) | 0.029-0.031 | 0.015-0.017 | 1.88-1.93 | +10-12 % |
| decode-end175 (175, 1) | 0.115-0.127 | 0.029-0.032 | 3.81-4.01 | +7-9 % |
| decode-end600 (600, 1) | 0.307-0.358 | 0.059-0.076 | 4.73-5.21 | level |
| prefill-rows15-first0 (15, 15) | 0.058-0.066 | 0.027-0.031 | 2.10-2.13 | +7 % |
| prefill-rows30-first128 (158, 30) | 0.406-0.408 | 0.084 | 4.82-4.87 | +2-3 % |
| prefill-rows128-first0 (128, 128) | 0.617-0.622 | 0.169-0.173 | 3.60-3.65 | +3 % |
| prefill-rows128-first384 (512, 128) | 4.38-4.39 | 0.680-0.686 | 6.41-6.50 | +2 % |
| prefill-rows128-first2048 (2176, 128) | 22.98-23.02 | 3.22-3.26 | 7.09-7.14 | 0-1 % |

Bits: all 14 `tests/` cases `exact` and `same`, three times over, and with only that binary as the kernel and
`--boundary 1`.

## Follow-up on the review

- **Proof gap closed.** `tests/cancel-rows40.yaml` and `tests/first384-rows128.yaml` added (from the review). A copy with
  keys 1 and 2 swapped in the value sum passed the old 12 cases; `cancel-rows40` calls it `WRONG` (3.1e-02).
- `store-unmasked`: the reciprocal's SLM store without `(W)`, so the fused partner no longer stores its own `r69` there.
  Time level in every case. In `clamp-no-dead-code`; the shipped kernel has the `(W)` too.
- `early-value-loads`: value threads ask for batch 0 before the third barrier while thread 0 sums the stripes. **Loses**:
  end9 0.017 to 0.022 ms, end175 0.031 to 0.034, others level to 6 % slower.
- `clamp-last-batch` (on `two-fold`): +1-2 % on long prompts, end9 0.017 to 0.019 ms, level elsewhere. On the trimmed
  layout (`clamp-no-dead-code` against `no-dead-code`) it is level to 4 % faster in every case, end9 included, so the
  end9 loss was layout. The tests cannot see a missing clamp (a partial batch's extra keys are never added), only reading
  the jumps can.
- `no-dead-code` (on `store-unmasked`): the old key, stripe and value loops deleted by hand (2,681 to 1,429 lines). The
  deletion assembles to the same bytes as the same text inside `/* */`. Deleting alone was 4-29 % slower; with one
  compacted `sync.nop` where the key loop was and 17 `nop` where the stripe loop was it is level to 7 % faster than
  `two-fold`. Paddings of 0-3 `nop` and 1-2 cache pages were tried; this one was level or best in every case.
- **Alignment (host, not changed here).** `load.ugm.d32x16t` needs a 4-byte address for the values buffer (and the `d32`
  key and look-ahead gathers likewise), but `src/qwen-asr/decoder.cpp:24` rejects only odd addresses. The shipped
  kernel's `d32` loads have the same need. Read from the load forms, not tested.

## First round: `values-prefetch-two-fold`

`two` is `values-prefetch-two` (with the normalise pass), `fold` is `values-prefetch-two-fold`.

| Case (keys, rows) | shipped | fold | fold ratio | two ratio |
|---|---:|---:|---:|---:|
| decode-end9 (9, 1) | 0.030 | 0.017 | 1.73-1.75 | 1.69-1.73 |
| decode-end175 (175, 1) | 0.114-0.116 | 0.031 | 3.69-3.78 | 3.74-3.81 |
| decode-end600 (600, 1) | 0.359-0.360 | 0.074-0.075 | 4.82-4.85 | 4.77-4.79 |
| prefill-rows15-first0 (15, 15) | 0.058 | 0.029 | 1.97-1.99 | 1.94-1.97 |
| prefill-rows30-first128 (158, 30) | 0.408-0.410 | 0.085 | 4.77-4.84 | 4.75-4.77 |
| prefill-rows128-first0 (128, 128) | 0.618-0.621 | 0.174-0.178 | 3.48-3.55 | 3.48-3.54 |
| prefill-rows128-first384 (512, 128) | 4.40-4.42 | 0.683-0.693 | 6.38-6.49 | 6.45-6.56 |
| prefill-rows128-first2048 (2176, 128) | 22.98-23.08 | 3.22-3.30 | 7.02-7.20 | 6.98-7.15 |

`fold` against `two`: 1-2 % faster at 9 and 600 keys and at 15 and 30 rows, about 1 % slower at rows128-first384,
level elsewhere.

Bits (both variants): every `tests/` case of that round (12; partial tiles, odd rows, 1 key, 2176 keys, denormals, NaN and infinity)
`exact` and `same`, three times over; also with only that binary as the kernel and `--boundary 1`. Bench cases compare
with `reference/` too.

Folding the normalise pass into the value threads needs both round blocks (`r104` and `r105`), and the reciprocal is
loaded by the value threads only, after the other threads have left (no thread ends with a load outstanding). The same
load was moved in `lines-fold-normalise`, which then passed the 12 cases again.

## What the variants change, each on top of the one before

| Variant | Change |
|---|---|
| `values-batched` | value loop: eight keys a time, two batches in turn (A loads while B is added) |
| `keys-d32x8-values-batched` | key loop: query loaded once a thread, eight d32x8 gathers a key row, loaded one row ahead |
| `keys-d32x8-values-lines` | value loop: four threads, 32 elements each, one 64-byte block a key (`d32x16t`), four `acc` chains; twelve threads end early |
| `lines-fewer-barriers` | each thread takes the maximum of the thread maxima itself; one barrier less around the stripe sum |
| `lines-fold-normalise` | no normalise pass and no barrier after it: the value threads round their weights themselves |
| `stripe-blocks` | (on `lines-fewer-barriers`) thread 0 sums the stripes by 32-weight blocks, four under way |
| `values-prefetch` | a gather of one dword a key, result unused, one batch further ahead than the block loads |
| `values-prefetch-two` | the same, two batches further |
| `values-prefetch-two-fold` | `-two` with the fold of `lines-fold-normalise`: **best** |
| `values-prefetch-three` | three further: level with two |
| `keys-values-prefetch`, `-far` | the same look-ahead for the keys (four gathers a round, two or three rounds on): **slower** |
| `values-prefetch-trim` | `-two` without its 63 unused setup additions: **slower** at decode (layout, below) |
| `store-unmasked` | (on `-two-fold`) reciprocal store without `(W)`: level |
| `early-value-loads` | (on `store-unmasked`) batch 0 asked for before the third barrier: **slower** |
| `clamp-last-batch` | (on `-two-fold`) value addresses clamped for the last batch only: mixed |
| `no-dead-code` | (on `store-unmasked`) the never-run loops deleted, padded: level to 7 % faster |
| `clamp-no-dead-code` | `no-dead-code` with the clamp of `clamp-last-batch`: **best** |

Median ms (runs differ, compare within a row by a few percent only):

| Case | values-batched | keys-batched | lines | fewer-barriers | fold-normalise | stripe-blocks | prefetch-two | keys-values |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| end9 | 0.030 | 0.017 | 0.017 | 0.018 | 0.017 | 0.017 | 0.018 | 0.021 |
| end175 | 0.047 | 0.035 | 0.036 | 0.037 | 0.036 | 0.034 | 0.031 | 0.034 |
| end600 | 0.104 | 0.092 | 0.094 | 0.093 | 0.096 | 0.088 | 0.076 | 0.078 |
| rows15 | 0.053 | 0.031 | 0.030 | 0.030 | 0.028 | 0.029 | 0.029 | 0.032 |
| rows30 | 0.180 | 0.110 | 0.093 | 0.091 | 0.092 | 0.087 | 0.086 | 0.088 |
| rows128, first 0 | 0.350 | 0.203 | 0.193 | 0.185 | 0.182 | 0.172 | 0.175 | 0.179 |
| rows128, first 384 | 1.74 | 0.91 | 0.79 | 0.78 | 0.80 | 0.69 | 0.67 | 0.71 |
| rows128, first 2048 | 8.65 | 4.75 | 3.96 | 3.97 | 4.02 | 3.29 | 3.23 | 3.68 |

## What sets the pace (throwaway copies, on `stripe-blocks` or `-two`; bits wrong on purpose)

At 2176 keys and 128 rows (about 3.3 ms), and at 600 keys and 1 row (about 0.085 ms):

- Value loads all from one key (hits L1): 3.30 to 2.70 ms, 0.088 to 0.056 ms. Hence the look-ahead, which got part of it.
- Key gathers all from the first round (hits L1, on `-two`): 3.21 to 2.82 ms, 0.075 to 0.055 ms. The look-ahead with real
  gathers did not get it: it costs more than it brings.
- Without key loads at all: 3.28 to 2.91 ms, 0.088 to 0.064 ms. Without the exp pass: 3.28 to 3.11 ms, 0.088 to 0.086 ms.
- Without the stripe sum (before `stripe-blocks`): 3.98 to 3.36 ms. Hence the blocks.

## Code layout matters

`values-prefetch-trim` removes 63 additions that nothing reads (setup of the old key loop) and was 16-20 % slower in decode
(end175 0.037 against 0.031). With 63 `nop` in their place it was level again, so the cause is where the loops lie, not the
additions. With 3 `nop` (a shift of 960 bytes) it was in between. Shifting the loops of `-two` by 16, 32, 64 or 128 bytes
changed a case by 0-5 %, except 128 bytes at 64 keys (+14 %). The offsets of `-two` were the best or level.

## Shipped (2026-12-27)

`variants/clamp-no-dead-code` is the shipped file; the three
changes on top of `two-fold` (the reviewed fallback) were read again then. `.ze_info`, arguments, group, GRF and SLM are
unchanged, so no host or other kernel changes. No model run has been made with it.

The unused `add3` constants of the setup (`r43.6` to `r54.5`) are still there: removing them alone was slower (below).

## Not tried

- 256 registers with the key gathers two rounds ahead.
- The exp pass with scores loaded ahead or two steps at once (about 5 % of a long prompt at most).
- More than one group's worth of keys in one pass, or two heads a group (host grid change).
- Removing the unused setup constants on the trimmed layout, with its own padding.
