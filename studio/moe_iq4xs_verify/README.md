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

## What limits it (2026-12-30): memory

`timing/threads_in_pairs.cpp` (of `studio/moe_iq4xs_joint`), 30 calls a batch, 25 rounds, `build/ze` against a copy of itself:

| Tokens | 2 | 3 | 4 | 8 |
|---|---:|---:|---:|---:|
| us a call | 268 | 398 | 520 | 976 |

Each expert's gate and up weights are 1.11 MB and are read once, so this is about 65.5 GB/s of at most about 69.5. Kernel work can
gain about 6 % of the wall time at most. The times below "arithmetic alone" are of copies whose blocks all read the group's first
block, so the weights come from the cache (wrong values).

| Copy | Question | Speed at 2 / 3 / 4 / 8 tokens |
|---|---|---|
| `probes/weights-cached` | arithmetic alone, against the shipped kernel | 1.44 / 1.44 / 1.47 / 1.53x |
| `variants/gather16`: one 16-lane codebook gather for two of 8 lanes, as in `moe_iq4xs_joint` (same bits) | fewer lookup messages | 1.00 / 1.00 / 1.00 / 1.00x |
| the same, `probes/weights-cached-gather16` against `weights-cached` | the same, arithmetic alone | 1.00 / 0.99 / 1.00 / 1.00x |
| `probes/no-lookups` against `weights-cached-gather16` | arithmetic alone, without the gathers (ceiling) | 1.57 / 1.63 / 1.81 / 2.13x |

So the codebook lookups set the pace of the arithmetic, and their number of messages does not. `moe_iq4xs_joint` found bank
conflicts to be the cause there; eight copies of the table gave it 1.16x without memory traffic and lost 1-2 % with it, so it
did not ship there. Not tried here. `gather16` is not shipped: no gain.
