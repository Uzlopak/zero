# moe_iq4xs_verify

Gate and up projection of the routed experts in the MTP check (IQ4_XS, 2 to 8 tokens).

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 2 | 276 | 269 | 1.02 |
| 3 | 407 | 400 | 1.02 |
| 4 | 531 | 521 | 1.02 |
| 8 | 995 | 979 | 1.02 |

Pairs are safe: the jump on the route is the same for a whole group. A new jump on something that differs between the two threads of a pair would need the setting back.

## Scales built as floats (2026-12-25): no gain

A scale is six bits `s`, meaning `s - 32`. Two variants build the float from its bits, without the integer subtraction and the conversion:

- `float-bias-scales`: `s` goes into the mantissa of 2^23, then 2^23 + 32 is subtracted. Exact for all 64 values.
- `float-bias-rotated-scales`: `s` goes to mantissa bits 17-22 of 64.0, then 96 is subtracted. One rotation and one shift bring the two
  bit fields into place, which also saves the shifts and masks of the shipped code.

Same bits as the shipped kernel. Timed on a quiet machine beside an unchanged copy, five studio runs and `threads_in_pairs.cpp` at 2, 3, 4 and 8 tokens.
Studio: 0.998-1.003x for both, 1.000-1.002x for the copy.
