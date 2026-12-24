# moe_iq4xs_joint

Gate and up projection of the routed experts in a prompt (IQ4_XS, 2,048 to 512 channels, 256 experts), once per layer except the first.
The time program takes the expert lists of a real prompt from `studio/moe_q4k_f16/timing/routes.txt`; run it from the repository root.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 64 | 2,305 | 2,277 | 1.01 |
| 256 | 3,212 | 2,916 | 1.08-1.10 |
| 512 | 4,154 | 3,350 | 1.23-1.24 |
| 1,024 | 5,976 | 4,293 | 1.39 |
| 2,048 | 10,044 | 6,796 | 1.48 |

Pairs are safe: every jump depends on the expert, its list length or the loop, which are the same for all threads of a group. A new jump on something that differs between the two threads of a pair would need the setting back.

### In the model

`zero bench` with `nvfp4`, all experts resident, runs in the order old, new, new, old. "New" is this kernel and the twelve others changed the same day (`moe_q4k_f16`,
`moe_iq4xs_a16`, `moe_iq4xs_row`, `moe_iq4xs_verify`, `moe_q4k_row`, `q8_xmx_a16`, `q8_xmx_row`, `q8_xmx_verify`, `gdn_rates`, `dense_q5k_row`, `dense_q5k_verify`, `conv_commit`):

| Test | old | new | gain |
|---|---:|---:|---:|
| pp384 | 566.9, 569.0 | 602.7, 600.5 | 5.9 % |
| pp512 | 677.1, 676.9 | 739.2, 739.3 | 9.2 % |
| pp1024 | 699.3, 698.5 | 761.7, 761.5 | 9.0 % |
| pp2048 | 663.2, 665.8 | 718.6, 719.1 | 8.2 % |
| tg128 | 22.97, 22.99 | 23.02, 23.08 | 0.3 % |
| MTP decode, code prompt | 45.5, 45.4 | 46.4, 46.3 | 2.0 % |
| MTP decode, prose prompt | 26.8, 26.8 | 27.3, 27.3 | 1.9 % |

The MTP runs of both builds gave the same tokens.
