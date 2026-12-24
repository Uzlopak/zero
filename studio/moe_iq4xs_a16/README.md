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
