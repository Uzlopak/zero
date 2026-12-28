# dit_rows

The DiT's (and Qwen-VL's and the text encoder's) row operations, one thread a row. `variants/shipped-simd8` is the shipped assembly.

**Shipped 2026-12-27:** `variants/block-loops-slm4k`, and **`norm-out/`** (`dit_norm_out`), one kernel
for the last gated add and the final LayerNorm of a pass. Every engine shape has the shipped bits.

## What sets the pace of the shipped kernel

Every loop loads 32 bytes, waits, computes eight floats, and loads the next 32 bytes: two waited gathers a trip, plus
a chain of mode tests. Rows are contiguous, so whole 256-byte blocks can be read ahead with one message.

## `variants/block-loops`

One loop per mode over 64-float blocks loaded ahead (`d32x64t`), dispatched once after the constants. Taken where `w` is a
multiple of 64 (every engine shape); any other `w` and mode 8 (time embedding) run the shipped loops unchanged.

- Norms (0, 1, 9): the sums read four blocks in flight, adding in the shipped order; the output loop holds four blocks of
  `x` and `p`.
- `y += x`, `y += p[0] x` (10, 5): four blocks of `x` and `y` in flight.
- SiLU, GELU, `y += tanh(p) x` (2, 3, 4): one block computed while the next loads; GELU and mode 4 share one tanh.
- Transposes (6, 7): eight gathers or scatters in flight a block.
- New mode 11, `y += p[i] x` (any `w`): an add can read `tanh(gate)` from row 7 of `factors` (offset `7 * hidden`)
  instead of computing it for every element.

`block-loops-slm2k`, `-slm4k`, `-slm8k` are the same code with `slm_size` in `.ze_info`, so that fewer threads run at once.
LayerNorm reads each 16 KB row three times; with every thread busy the rows left the 8 MB L2 in between.

2026-12-27, after review: the norms' first float write to `r31` now waits (`{A@1}`) for the integer `mach` that writes
`r31.0` two instructions before, in every variant. The subregisters are apart and the shipped code has such pairs
without a wait, so no wrong value was seen; bits and checks were repeated.

## Times

ms, median of 20, one session after the GPU resets of 2026-12-27 08:27; `x` is shipped / slm4k in the same run
(p10-p90 of the ratio in brackets). Shapes are `[m][w]`. The 512-row cases are from a later run of the same day.

| Case | Shape, mode | Shipped | block-loops | slm2k | **slm4k** | slm4k x | slm8k |
|---|---|---:|---:|---:|---:|---|---:|
| layer-norm | 4096x4096, 0 | 7.65 | 4.79 | 3.70 | **2.96** | 2.57 (2.42-2.89) | 2.93 |
| layer-norm-vision4608 | 1024x4608, 0 | 3.18 | 1.89 | 1.40 | **1.02** | 3.12 (3.02-3.17) | 1.00 |
| layer-norm-vision1152 | 4096x1152, 0 | 1.61 | 1.02 | 0.98 | **0.96** | 1.67 (1.63-1.72) | 0.95 |
| gated-add | 4096x4096, 4 | 5.52 | 4.18 | 4.08 | **4.19** | 1.34 (1.24-1.40) | 6.18 |
| gated-add-factors | 4096x4096, 11 | (mode 4: 5.52) | 3.99 | 3.72 | **3.86** | 1.43 against mode 4 | 3.88 |
| silu | 1x4096, 2 | 0.272 | 0.098 | 0.099 | **0.098** | 2.76 (2.58-2.82) | 0.099 |
| gelu | 64x4096, 3 | 0.429 | 0.288 | 0.272 | **0.272** | 1.59 (1.56-1.60) | 0.272 |
| gelu-512 | 512x4096, 3 | 0.920 | 0.498 | 0.484 | **0.722** | 1.27 (1.25-1.29) | 1.098 |
| rms-norm | 64x4096, 1 | 0.353 | 0.132 | 0.123 | **0.127** | 2.85 (2.59-2.90) | 0.124 |
| rms-norm-plain | 64x4096, 9 | 0.409 | 0.134 | 0.122 | **0.122** | 3.39 (3.11-3.46) | 0.121 |
| add | 64x4096, 10 | 0.304 | 0.124 | 0.127 | **0.128** | 2.38 (2.22-2.47) | 0.127 |
| add-time | 4x4096, 10 | 0.264 | 0.037 | 0.038 | **0.037** | 7.13 (6.74-7.41) | 0.038 |
| gated-add-time | 8x4096, 4 | 0.520 | 0.218 | 0.218 | **0.218** | 2.38 (2.32-2.41) | 0.218 |
| gated-add-512 | 512x4096, 4 | 0.990 | 0.688 | 0.708 | **0.832** | 1.19 (1.02-1.27) | 1.056 |
| euler-channels | 4096x64, 5 | 0.252 | 0.171 | 0.202 | **0.205** | 1.22 (1.16-1.29) | 0.211 |
| euler-time | 8x4096, 5 | 0.261 | 0.042 | 0.044 | **0.046** | 5.85 (4.81-6.40) | 0.046 |
| to-rows | 4096x64, 6 | 0.233 | 0.147 | 0.132 | **0.122** | 1.90 (1.80-2.06) | 0.127 |
| to-planar | 4096x64, 7 | 0.218 | 0.168 | 0.179 | **0.193** | 1.14 (1.10-1.18) | 0.217 |
| time | 1x256, 8 | 0.040 | 0.043 | 0.045 | **0.044** | 0.91 (0.84-0.94) | 0.042 |

- The SLM size costs where the rows are many and the arithmetic sets the pace: at 512 rows of 4096, `slm4k` takes
  0.72 instead of 0.50 ms for GELU and 0.83 instead of 0.69 for mode 4 (also measured by the reviewer), and `slm8k`
  falls below the shipped kernel. `slm2k` keeps both, and leaves LayerNorm 4096x4096 at 3.70 instead of 2.96.
- `slm4k` also costs `euler-channels` and `to-planar` 0.03 ms a dispatch against `block-loops`.
- With `norm-out` shipped, the DiT's 4096x4096 LayerNorm leaves `dit_rows`, and `slm4k` against `slm2k` then rests on
  the vision norms (1024x4608: 1.02 against 1.40 ms) against the 512-row cases.
- `time` is 4 us slower (it runs the old loop after more branches, in a binary of 50 KB instead of 32).

## `norm-out/`: the last gated add and the final LayerNorm in one kernel

At the end of a pass the engine adds the last MLP to the stream, `h += tanh(gate) x`, and then writes `LayerNorm(h) *
(1 + s)` to `x`. Only that LayerNorm reads `h`. `dit_norm_out` computes `h + g x` (`g` = row 7 of `factors`), stores it
over `x`, sums it, and normalizes `x` in place; `h` is not written. It moves three rows a token instead of five.

It is `dit_norm_pack` (the same arguments and passes; its third pass writes floats instead of packed words). Grid (m),
group 8, 256 registers, `k` a multiple of 128, `slm_size` 8192.

ms, median of 21 (p10-p90), `[m][4096]`, the three in turn in one program (`check.cpp ... time`); a second run agrees.
Compare within this table only: its timer is not the studio's.

| m | shipped, two steps | new `dit_rows`, two steps | **fused** | against shipped | against new two steps |
|---:|---|---|---|---:|---:|
| 256 | 0.945 (0.93-1.20) | 0.350 (0.33-0.55) | **0.235** (0.23-0.36) | 4.0x | 1.49x |
| 1024 | 2.52 (2.50-2.83) | 1.28 (1.27-1.33) | **0.756** (0.75-0.77) | 3.3x | 1.69x |
| 4096 | 9.99 (9.93-10.03) | 4.98 (4.97-5.02) | **2.95** (2.93-2.97) | 3.4x | 1.69x |
| 6400 | 15.75 (15.69-15.99) | 7.78 (7.75-7.88) | **4.61** (4.58-4.63) | 3.4x | 1.69x |

At 4096 tokens that is 68 GB/s for the three transfers: the memory limit.

`slm_size`, the same code (kept in `norm-out/slm-*`), ms at m 256 / 1024 / 4096 / 6400: none 0.21 / 1.16 / 4.86 / 7.83;
4096: 0.21 / 0.85 / 3.16 / 4.98; **8192: 0.24 / 0.76 / 2.95 / 4.60**; 16384: 0.26 / 0.79 / 2.96 / 4.60. Without it the
rows leave the L2 between the passes and the fused kernel gains nothing over two new steps.

Bits (`norm-out/check.cpp`): the fused result equals shipped mode 4 then mode 0, for m 1 to 256, k 128, 384 and 4096,
inputs within 1e-18 to 1e18 and of any 32 bits: 20.8M floats, 0 differences, NaN payloads included; `h` is unchanged and
nothing is written past `x`. The one difference class is that of mode 11 below (a NaN attention gate), which the test
leaves out. `--boundary 1` on `[17][4096]`: same (`cases/boundary.yaml`). `check_ze_waits`, `check_ze_pointer.sh`,
`check_ze_carry.sh`, `pair_jumps.py --jmpi` and `check_ze_asm.sh` pass; tokens read by hand. Its `acc0` chains carry no
waits of their own, as in `dit_norm_pack`.

Build and run (from the repository root; the studio scripts skip the folder):

    ocloc asm -file dit_norm_out.bin -dump COPY_OF_norm-out -device arl-h
    check build/ze NEW_ROWS_DIR COPY_OF_norm-out [time]
    build/ze_studio studio/dit_rows/norm-out/cases/smallest.yaml --kernels COPY_OF_norm-out

## Tried and not taken

- `stores-past-l1` (store cache setting 6): no difference beyond noise at any shape.
- `mode11-four-blocks` (four blocks of `x` and `y` in flight instead of two): 3.96 ms against 3.99; the add is at the
  memory limit (`add-large`, `y += x` at the same shape, takes 3.8 ms).

Mode 11 gains less over the new mode 4 than derived (4.19 to 3.86 ms): with the loads ahead the add is bound by the
192 MB it moves, not by `tanh`.

Not built: 256 registers for `dit_rows`; loads ahead in `dit_norm_out` (it is at the memory limit from 1024 tokens).

## Proof of bits

- `tests/` and `proofs/`: every mode at `w` 8 to 4096, one to 64 rows, in place as the engine runs SiLU, GELU and Euler,
  inputs of any bits. All new variants give the shipped bits (31 cases, 1,230 result rows, none differ, after the
  review's fix). The wide cases (`w` 320 and more) are in `tests/`, so that ctest covers the block loops.
- Mode 11 (`mode11-*.yaml`) equals the reference's `fma` exactly. The shipped kernel has no mode 11, so ctest is `WRONG`
  in the three `tests/mode11-*.yaml` until the winner is in `shaders/`.
- `--boundary 1` with the winner as the kernel: same.
- `check.cpp` compares the last add of a pass both ways: shipped mode 4 (tanh of the gate computed per element) against
  mode 11 reading row 7 of `factors`, which the shipped time step wrote. Same bits for every modulation, any 32 bits
  included, but one: where the attention's gate (modulation row 1) is NaN, `NaN * 0` reaches row 7 and mode 11 gives NaN
  where mode 4 does not. `dit_norm_pack` already reads that row for the MLP gates of blocks 1 to N-1, so such a
  modulation has broken the image before. A gate of exactly `-0` with `y` exactly `-0` would also differ in sign.
- Built by hand, against `libqwen4_reference`, `libzero_ze`, `libreference_ops`, `libzero_core` and their libraries
  (as `studio/gdn_replay/README.md`), and run as `check build/ze NEW_DIR`.

Checked on the winner: `scripts/check_ze_asm.sh` (same bytes as timed), `check_ze_waits`, `check_ze_pointer.sh`,
`check_ze_carry.sh` and `pair_jumps.py --jmpi` (no thread-dependent jumps), tokens read by hand.

## Shipped (2026-12-27)

`check.cpp` and `norm-out/check.cpp` take the old side from a kernel folder: give them one with the kernels from before
(`variants/shipped-simd8` as `dit_rows`), not `build/ze`, or they compare the new kernel with itself.

`dit_rows` is `variants/block-loops-slm4k/`. Same arguments, grid and group.

`dit_norm_out` (instead of an engine use of mode 11):

- `shaders/qwen-image/dit/dit_norm_out/`: the files of `norm-out/` without `check.cpp`, `cases/` and `slm-*`.
- `CMakeLists.txt`: add `dit_norm_out` to the DiT's `zero_ze_kernel` list beside `dit_norm_pack` and to the
  `add_dependencies` of `qwen_image_ze`.
- `dit_gpu_state.hpp`: a `norm_out_kernel` in `Kernel` and `"dit_norm_out"` at the same place in `names`.
- `dit_gpu_blocks.cpp`: `run_blocks` ends without the gated add (`return {};`), and in `record_step`'s `pass` the
  `row_op(Rows::layer_norm, *h, *final_scale, *normed, image, hidden)` becomes

      dispatch("dit_norm_out", norm_out_kernel, {image,1,1}, {*h, *normed, *factors, *final_scale,
          ZeArg::u32(image), ZeArg::u32(hidden), ZeArg::u32(7*hidden), ZeArg::u32(0)})

  `7` is `run_blocks`' `gate_mlp`; the scale offset is 0, as `final_scale` holds exactly `hidden` floats (the sixth
  argument of `row_op` is the width, not an offset); `normed` is read and written; `h` is left as before the add, and nothing reads it
  (the next pass writes it anew). `hidden` must be a multiple of 128, as for `dit_norm_pack`.
- `qwen_image_dit_gpu` then runs it (whole steps against the CPU reference, to a tolerance); the bit check stays
  `norm-out/check.cpp`, as there is no studio test with a CPU reference for it.
