# `sample`

**Shipped 2026-12-27** (`walks-no-barrier`, which is `grf-first-pass` with modes 2 and 4 without the barrier); the old kernel is `variants/shipped-waited-gathers`. zero bench with NVFP4: level (commit 4940b9c9); soaked in the model with the old hashes and tokens. Where the text below says
"not shipped" or compares with "shipped", it speaks of the old kernel.

Temperature and top-p sampling over the vocabulary. Modes: 0 init, 1 histogram, 2 narrow (1 and 2 run six times),
3 mass inside the boundary, 4 choose a chunk, 5 pick the token. 128 work-items (16 SIMD8 threads), grid x = 4,096-id
chunk in modes 1 and 3, grid y = row (1-8). Plain decode runs modes 0, 1, 2, 4 here and takes `sample_mass` and
`sample_pick_pairs` for 3 and 5; MTP verification runs all modes here.

## Winner: `variants/grf-first-pass` (2026-12-27, not shipped)

Same `state`, `partial` and `result` bits as `shaders/common/sample`. Hand-written, 1,993 lines, no spills, 32 KB of SLM
(shipped: 50,048 B).

- Modes 1, 3, 5: a thread sends its 32 gathers 16 ahead; the scores become the bit patterns of `d` in registers
  (`(peak + 0 - logit) * scale` where that has the bits of the frexp/ldexp form, else the general form).
- Mode 1, first pass (shift 25): each round is converted as it arrives and added into 64 bins a lane in registers
  (`r64`-`r127`, indirect VxH), then written to SLM for the unchanged fold.
- Mode 1, later passes: gather, add, scatter in SLM rows.
- Modes 2 and 4: rows loaded ahead, sums in registers. Mode 3: per-lane sums, one SLM exchange. Mode 5: SLM blocks
  double-buffered, zero blocks skipped.

GPU ms, studio, 248,320 ids of noise logits, medians of three runs of 30 repeats (range over all of them under 6 %
except the sub-0.02 ms passes, 0.002-0.004 ms):

| | 1 row: shipped -> new | 8 rows: shipped -> new |
|---|---|---|
| mode 1, pass 1 | 0.138 -> 0.051 (2.7x) | 1.035 -> 0.245 (4.2x) |
| mode 1, passes 2-6 | 0.134-0.138 -> 0.040-0.043 (3.2-3.4x) | 1.00-1.04 -> 0.208-0.221 (4.7-4.8x) |
| mode 2 (each of six) | 0.034-0.039 -> 0.013-0.016 | 0.032-0.038 -> 0.013-0.017 |
| mode 3 | 0.109 -> 0.035 | 0.800 -> 0.202 |
| mode 4 | 0.026 -> 0.017 | 0.026 -> 0.017 |
| mode 5 | 0.263 -> 0.070 | 0.258 -> 0.072 |
| this kernel's sum, a token | 1.06 -> 0.36 (modes 0,1,2,4) | 7.39 -> 1.69 (all) |

Against the two kernels plain decode uses instead (1 row, shipped builds): mode 3 here 0.035 against `sample_mass`
0.031; mode 5 here 0.070 against `sample_pick_pairs` 0.251. `qwen4_sampling_test` passes with this `sample.bin` beside
the shipped other two, so both paths give the same token and state.

Noise logits put many ids in range in the later passes; real logits were not timed. No `zero bench` or model run.

### Shipping

Copy `.text.sample.asm`, `.ze_info` and `.rel.text.sample` to `shaders/common/sample/` (the other files are equal).
`.ze_info`: `slm_size` 32768, no per-thread payload; the two relocations are gone. No host change: same arguments,
grids and group. Then `scripts/check_ze_asm.sh` and ctest `qwen4_sampling`.

## Proof of bits

- `check.cpp`: the old kernel against a variant, `state`, `partial` and `result` word for word. The old kernel is
  `variants/shipped-waited-gathers` (a copy of `shaders/common/sample` as it was; the program refuses two equal
  binaries). Both sets are needed:
  - random, compared after every dispatch: vocabularies 1 to 248,320, 1-8 rows; logits with ties, NaN, infinities,
    all -inf, huge, denormal, tiny peak, signed zeros, random bit patterns; `inverse_exponent` -1023..1074 and
    `inverse_fraction` outside (0.5, 1] (the general form). 700 cases, 11,200 dispatches, 0 words differ.
  - `edges`, one batch a case: tied and sparse logits, draws k/8, top-p 1, 3/4, 1/2, 1/4, 1/8, 1 to 61 chunks, so that
    running sums meet the cutoff, target and residual exactly. 378 cases, 0 words differ.

      cd build && g++ -O2 -std=gnu++23 -fno-exceptions -march=native -ffp-contract=off -I../src ../studio/sample/check.cpp \
        -o sample_check libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a \
        libjinja_template_json_writer.a libsimdjson.a librapidyaml.a -ldl -lze_loader
      O=studio/sample/shipped-waited-gathers V=studio/sample/walks-no-barrier
      ./sample_check $O $V edges && ./sample_check $O $V 1 400 10001 && ./sample_check $O $V 401 300

  `SAMPLE_CHECK_ALL=1` prints every differing word.

  Wrong copies (one compare changed, addresses still valid), cases that differ:

  | Copy | random, seeds 1-60 | `edges` |
  |---|---:|---:|
  | mode 4 walk `lt` -> `le` | 0 | 18 of 378 |
  | mode 5 walk `lt` -> `le` | 0 | 21 of 378 |
  | mode 2 walk `ge` -> `gt` | 12 of 60 | 0 |
  | mode 1 fold, two rows exchanged | 6 of 60 | 0 |
- `tests/sample.yaml`, `tests/sample-categorical.yaml`: `exact` and `same`.
- Buffers across 4 GiB (`--boundary 1`, the winner as the kernel): both tests and both engine cases `exact`.
- `check_ze_waits`, `check_ze_pointer.sh`, `check_ze_carry.sh`: clean. `pair_jumps.py --jmpi` flags 36 jumps on thread
  data; read by hand: the thread-number tests are equal within a pair, the others depend on data threads 0 and 1 share.

Cases: `bench/engine-1row.yaml`, `bench/engine-8row.yaml` (the engine's whole sampler; the greedy stages need the
`greedy` variants built).

## Variants

| Variant | What | Result (mode 1, 1 row / 8 rows: pass 1; later) |
|---|---|---|
| `loads-ahead-slm32k` | the base: everything above but the register histogram | 0.058 / 0.310; 0.040 / 0.209 |
| `grf-hist` | register histogram in every pass | 0.052 / 0.249; 0.052 / 0.250 - later passes lose |
| `grf-first-pass` | register histogram in pass 1 only | 0.051 / 0.245; 0.040 / 0.209 |
| `skip-rejected` | `grf-first-pass` + `goto` over math and SLM for a register with no id in range | no difference |
| `logits-cached-2`, `-4` | logits loads with cache setting 2 or 4 | within 2 %, no clear gain |
| `walks-no-barrier` | `grf-first-pass` + modes 2 and 4 without fence and barrier, threads 2..15 end at once | mode 2 a little faster, below |
| `shipped-waited-gathers` | the old kernel, for `check.cpp` | |

### `walks-no-barrier`

Modes 2 and 4 use no SLM, and threads 0 and 1 do all their work. The other 14 now end before they load anything; the
test (mode 2 or 4, thread >= 2) is equal within a fused pair, and no thread of a group waits at a barrier in these modes
(the three barriers left are in modes 1, 3 and 5, which are unchanged). Mode 2, the six dispatches of a token together,
three runs: 1 row 0.084-0.087 -> 0.083-0.084 ms, 8 rows 0.089-0.093 -> 0.086-0.087 ms. Mode 4: 0.017 both. So 2-5 us a
token, 3-5 % of mode 2. Same bits: both `check.cpp` sets, the studio tests, `--boundary 1`, `qwen4_sampling_test`.
It can ship in place of `grf-first-pass`, with the same three files.

**Pitfall:** `mov (8|M0) r20.0<1>:f r[a0.0]<1,0>:f` (VxH indirect with a float type) gives wrong values without any
error: partial sums off in a few bins, one test `WRONG` by 1e-44. With `:ud` it is right. No shipped kernel uses the
float form. The wait, pointer and carry checks all passed with it.

## What sets the pace (mode 1, probe copies of `loads-ahead-slm32k`, ms, 1 row / 8 rows)

| Copy | Pass 1 | Later |
|---|---|---|
| full | 0.058 / 0.309 | 0.042 / 0.220 |
| no fold | 0.055 / 0.295 | 0.038 / 0.209 |
| no histogram loop | 0.035 / 0.203 | 0.035 / 0.203 |
| loads only | 0.029 / 0.192 | |
| no loads | 0.020 / 0.109 | 0.021 / 0.109 |
| 64 KB of SLM | 0.070 / 0.381 | 0.055 / 0.296 |

At 8 rows the winner's later passes (0.209) are within 10 % of the loads alone (0.192; 7.9 MB a pass, 41 GB/s).
More SLM costs time, presumably because fewer groups are resident.

## Untried

- Fewer or wider load messages (SIMD16 gathers, two rounds a message; block loads): the loads set the pace now.
- A 16 KB, two-phase SLM layout for the later passes and the fold (more groups resident).
- Loading logits before `params` and `state` have arrived (one latency a thread).
(`{Compacted}` instructions were tried on 2026-12-28: see below.)

## Compaction (2026-12-28): no gain

The shipped text assembled with `igacompact` (automatic compaction, 648 instructions, 18 % less code) gives the same bits and,
against a second copy of the shipped binary, the same time at 1 row and 0-1.5 % more at 8 and at 1 row in one of three runs.
