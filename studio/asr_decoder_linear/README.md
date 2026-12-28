# asr_decoder_linear

The four linears of a Qwen3-ASR decoder layer (`src/qwen-asr/decoder.cpp`): mode 0 `qkv` (4,096 channels),
1 `out` (1,024), 2 `gate_up` (6,144), 3 `down` (1,024). Prompts (`step` 0) take up to 128 rows, generating takes one
row. 30 MB of weights a layer, 28 layers. Not tuned or run in the model; all numbers below are `ze_studio` times
on the Arc 140T, 2026-12-27, with other kernel work queued on the same machine.

## Variants

- `rows-first`: the shipped dump with five edited lines, so row tiles are the fastest grid axis. Grid
  `{(rows + 15) / 16, 1, width / 64}`. Step path unchanged.
- `rows-in-lanes`: hand-written. A prompt thread takes 8 channels of 16 rows with the rows in the lanes, one round
  of loads ahead. A step thread takes 8 channels with the parts in the lanes, without local memory or barrier; grid
  `{width / 64, 1, 1}`.
- `block-weights`: `rows-in-lanes` with the weights read by 32-byte block loads, 8 input pairs a round.
- `two-ahead`: `rows-in-lanes` with the prompt loop unrolled twice and two rounds under way.
- `two-ahead-step`: `two-ahead` with the same in the step loop.
- `two-ahead-step-l1s`: `two-ahead-step` with cache setting 5 (L1 stream, L3 uncached) on the step's weight loads.
- `x-lines-split`: `two-ahead` where each of the 8 threads of a group also loads the 64-byte x pieces of two rows,
  two rounds before the group gathers them, so the threads do not miss one line together.

Beside `variants/` (not built by `scripts/studio_build.sh`; assemble with `ocloc asm` into a scratch folder):

- `prompt-only`: `two-ahead` without the step path, `barrier_count` and `slm_size`; a step call returns at once.
- `prompt-only-x-split`: the same with the lines of `x-lines-split`. **The one to ship.**
- Losing: `weight-lines-ahead-too` (also loads the weight lines partner threads share, one thread of the two each),
  `x-lines-one-round` and `x-lines-four-rounds` (other distances).

All give the shipped kernel's bits (`exact`, `same`) on rows 1, 17, 28, 30, 47, 128 and steps at row 0, 130, 300.
`two-ahead` was also exact across a 4 GiB address boundary (`--boundary 1`, rows 1, 17, 30, 47, 128, steps 0, 130,
300) and in six rounds of the test cases. No soak beside other kernels and no model run.

## Times

Milliseconds for `qkv` / `out` / `gate_up` / `down`, one dispatch each.

**Order matters:** in one `ze_studio` run the first variant after the shipped kernel timed up to 5 % slower than the
same binary in a later place (four copies of two binaries in turn). Compare in an order with a warm-up copy first and
the variants repeated. The table below was taken that way (2 x 40 repeats a variant, `prompt-only-x-split`); the
older tables further down were not.

| Prompt rows | shipped | `two-ahead` | `prompt-only-x-split` | against shipped |
|---|---|---|---|---|
| 128 | 0.875 / 0.394 / 2.220 / 0.557 | 0.447 / 0.264 / 0.571 / 0.377 | 0.439 / 0.232 / 0.566 / 0.319 | 1.99 / 1.70 / 3.92 / 1.75 |
| 30 | 0.389 / 0.204 / 0.579 / 0.276 | 0.271 / 0.165 / 0.362 / 0.235 | 0.260 / 0.144 / 0.361 / 0.193 | 1.50 / 1.42 / 1.60 / 1.43 |
| 17 | 0.369 / 0.195 / 0.559 / 0.265 | 0.250 / 0.143 / 0.345 / 0.198 | 0.247 / 0.136 / 0.350 / 0.182 | 1.49 / 1.44 / 1.60 / 1.46 |
| 8 | 0.261 / 0.187 / 0.358 / 0.259 | 0.240 / 0.137 / 0.334 / 0.189 | 0.240 / 0.132 / 0.331 / 0.182 | 1.09 / 1.42 / 1.08 / 1.42 |
| 1 | 0.343 / 0.173 / 0.524 / 0.240 | 0.234 / 0.123 / 0.328 / 0.171 | 0.234 / 0.119 / 0.332 / 0.166 | 1.47 / 1.46 / 1.58 / 1.45 |

`block-weights` against `prompt-only-x-split` in that run: `out` and `down` at 8 rows 0.124 and 0.177 (6 % and 3 %
better), `gate_up` at 17 rows 0.338 (3 % better), `down` at 1 row level; everywhere else level or worse, at 128 rows
by 20-35 %.

`prompt-only-x-split` was exact and the shipped kernel's on rows 1, 17, 47 and `order-16`, and across a 4 GiB
boundary on rows 1, 17, 47, 128 and `order-16`. `x-lines-split` was exact on all six test cases (steps included).

| Prompt, 128 rows | times | against shipped |
|---|---|---|
| shipped | 0.920 / 0.404 / 2.208 / 0.561 | |
| `rows-first` | 0.643 / 0.346 / 0.902 / 0.482 | 1.40 / 1.17 / 2.47 / 1.17 |
| `block-weights` | 0.554 / 0.297 / 0.769 / 0.419 | 1.68 / 1.35 / 2.90 / 1.34 |
| `rows-in-lanes` | 0.467 / 0.291 / 0.605 / 0.419 | 1.98 / 1.36 / 3.65 / 1.35 |
| `two-ahead` | 0.451 / 0.271 / 0.572 / 0.387 | 2.06 / 1.49 / 3.89 / 1.45 |

| Prompt | shipped | `two-ahead` | against shipped |
|---|---|---|---|
| 30 rows | 0.385 / 0.205 / 0.577 / 0.274 | 0.270 / 0.164 / 0.359 / 0.235 | 1.43 / 1.24 / 1.60 / 1.17 |
| 28 rows | 0.380 / 0.205 / 0.574 / 0.274 | 0.271 / 0.162 / 0.356 / 0.222 | 1.42 / 1.26 / 1.60 / 1.24 |
| 47 rows | 0.490 / 0.218 / 0.834 / 0.282 | 0.281 / 0.163 / 0.375 / 0.209 | 1.76 / 1.36 / 2.23 / 1.35 |
| 17 rows | 0.363 / 0.193 / 0.547 / 0.263 | 0.254 / 0.141 / 0.339 / 0.194 | 1.44 / 1.40 / 1.61 / 1.38 |
| 1 row | 0.243 / 0.176 / 0.342 / 0.247 | 0.225 / 0.125 / 0.323 / 0.175 | 1.08 / 1.42 / 1.06 / 1.41 |

- At 1 and 17 rows `rows-in-lanes` is 1-5 % faster than `two-ahead`. From 47 rows `two-ahead` is 3-10 % faster.
- At 30 rows `block-weights` is the best for `out` and `down` (0.148 and 0.203) and loses 20-35 % at 128 rows in
  `qkv` and `gate_up` against `two-ahead`.

| One row (generating) | times | against shipped |
|---|---|---|
| shipped | 0.224 / 0.113 / 0.315 / 0.160 | |
| `rows-first` (same step code) | 0.223 / 0.113 / 0.316 / 0.162 | 1.01 / 1.00 / 1.00 / 0.99 |
| `two-ahead` | 0.226 / 0.116 / 0.320 / 0.165 | 0.98 / 0.97 / 0.99 / 0.98 |
| `two-ahead-step` | 0.225 / 0.116 / 0.315 / 0.165 | 1.00 / 0.97 / 1.00 / 0.97 |

The new step path is 1-3 % slower than the shipped one, so it should not ship.

## What sets the pace

- Prompts were held back by the loads, not by the arithmetic: at 128 rows `rows-in-lanes` took
  0.454 / 0.305 / 0.614 / 0.419, a copy without loads 0.349 / 0.179 / 0.503 / 0.251, one without `mad`
  0.488 / 0.271 / 0.644 / 0.401, one without the weight loads 0.233 / 0.138 / 0.309 / 0.189.
- A probe with the weights as sixteen 32-byte block loads a round took 0.401 / 0.229 / 0.556 / 0.312 against
  0.491 / 0.280 / 0.676 / 0.394 with the two gathers (both without x loads and `mad`).
- Steps run at about 40 GB/s in the shipped kernel and in every variant. Without loads they take
  0.038 / 0.029 / 0.038 / 0.029. Neither 256-byte block loads (probe), two rounds under way, nor cache setting 5
  changed the time. The cause of the 40 GB/s is not found.

## Shipped (2026-12-27)

`prompt-only-x-split` runs prompts, as `shaders/qwen-asr/asr_decoder_linear_prefill` with grid
`{(rows + 15) / 16, 1, width / 64}`, group 8 and the same arguments (no barrier, no local memory). Generating keeps the
shipped `asr_decoder_linear` and its grid.

## The mode 1 order test

Random inputs cannot see a swapped lo/hi `mad` pair: a copy with the two exchanged was `exact` and `same` on rows 1 and
17 (the first add of a sum commutes; later swaps differ only by rounding). `tests/order-16.yaml` gives row `r` of
`out` the values 2^24, 1, -2^24 at pairs 0 and `16 + r` with weights 1: the right order gives 0, a swapped one 1.
Deliberately wrong copies (channel 0 pair 0, channel 5 pair 9) both fail it.

## Tried without a gain

- The weight lines that partner threads share (8 channels of 16 in a line), loaded ahead by one of the two:
  level or worse than `x-lines-split` (`down` at 30 rows 0.220 against 0.194).
- x lines one or four rounds ahead instead of two: level.
- Block loads of the weights with 32 bytes a pair (`block-weights`): see above.

## Not built

- A thread of 16 channels (64 bytes of weights a pair). It halves the threads, to 64 for `out` and `down` at up to 16
  rows, which already have only 128; block loads of both channels' 16 pairs take 16 wait ids a round; and the
  partner-line probe above found nothing to gain from not sharing lines. This is a judgement, not a measurement.
- Block loads with two rounds under way: a round of `block-weights` takes 10 wait ids, two would take 20 of 16.
- Accumulators, register bank conflicts, instruction compaction.
- `asr_decoder_linear_pair`.
