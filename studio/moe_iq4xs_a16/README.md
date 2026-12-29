# moe_iq4xs_a16

Gate and up projection of the routed experts in the first layer of a prompt (IQ4_XS weights, INT16 activations).

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 64 | 2,909 | 2,458 | 1.18 |
| 512 | 6,032 | 4,639 | 1.30 |
| 1,024 | 9,535 | 7,065 | 1.35 |

Pairs are safe: every jump depends on values of the whole group. A new jump on something that differs between the two threads of a pair would need the setting back. It runs in the first layer only.

## Scales built as floats (2026-12-25): up to 0.5 % faster, not shipped

A scale is six bits `s`, meaning `s - 32`. Two variants build the float from its bits, without the integer subtraction and the conversion:

- `float-bias-scales`: `s` goes into the mantissa of 2^23, then 2^23 + 32 is subtracted. Exact for all 64 values.
- `float-bias-rotated-scales`: `s` goes to mantissa bits 17-22 of 64.0, then 96 is subtracted. One rotation and one shift bring the two
  bit fields into place, which also saves the shifts and masks of the shipped code.

Same bits as the shipped kernel. Timed on a quiet machine beside an unchanged copy, five studio runs and `threads_in_pairs.cpp` at 64, 512 and 1,024 tokens.

| | studio | 512 tokens | 1,024 tokens |
|---|---:|---:|---:|
| `float-bias-scales` | 1.002-1.003 | 1.002-1.003 | 1.003 |
| `float-bias-rotated-scales` | 1.004 | 1.000-1.005 | 1.003-1.007 |
| unchanged copy | 1.000 | 0.999-1.001 | 1.000 |

Runs that jumped between two speeds are left out. The kernel runs in the first layer only: about 35 us of a prompt of 1,024 tokens.
Not tested in the model.

## Float bias, rotated scales (2026-12-25): `float-bias-rotated-scales` ships

Same bits, 1.004x (`float-bias-scales` 1.002x; 256 registers and unpaired threads are slower). The old kernel is
`variants/shipped-int-scales`.

## Words at 16 lanes (2026-12-26): shipped

The byte-to-word `mov` and the 16 `or`s ran as pairs of 8 lanes, each filling half a register; one `(16|M0)` instruction does a
pair. The one before is `variants/shipped-8-lane-or`. Same bits in the test case; 1.022x on average over 12 runs of it, faster in
all 12 (48.0 to 47.0 us). The 1 GB case was not timed, the kernel was not soaked in the model.

## `acc-converted-bfn` (2026-12-29): shipped, the `bfn` and `banks` findings

- The matrix results convert into `acc0`, so each `mad` reads two registers instead of three.
- The up scale lives in `r2` and the product in `r4`: `r4` no longer shares a register pair with the scalars in `r5`.
- The eight `xor` pairs are `bfn.0x96`.

Same bits. `timing/threads_in_pairs.cpp` of `moe_iq4xs_joint`: 1.005x at 64 tokens, 1.005-1.006x at 512, 1.006-1.007x at 1,024.

Left in the report:

- `banks`: four in the loop, `r4` against the sum registers `r36`, `r37`, `r68` and `r69`. Every free register is a pair of some sum.
- `latency`: the next tile's loads are waited for at once. All 128 registers are in use, and 256 were slower here.
