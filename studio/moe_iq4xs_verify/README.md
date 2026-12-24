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
