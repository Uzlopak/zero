# dense_q5k_f16

The Q5_K kernel with FP16-pair activations in their untiled order. The engine does not load it: it is the bit-exact reference of the Q5_K
tests (`dense_q5k_batch_test.cpp`, `dense_q5k_pipeline_test.cpp`, `group_experts_test.cpp`), built as `NON_RUNTIME`.

## asm-check findings (2026-12-31): merged loads and bank collisions, shipped

Cases: `tests/dense_q5k_f16.yaml` (m 70), `bench/m512-n4096.yaml`. No `reference:`, the variants are compared with the shipped bits.

| Variant | What | m 512, n 4,096 (two rounds) |
|---|---|---|
| `long-loads` | 19 pairs of 128-byte local loads as 19 loads of 256 bytes (`0x0280F500`), so 19 sends and 19 adds fewer | 1.015x, 1.013x |
| `bank-free` | `long-loads` with the sums, the multipliers and the matrix results renamed; no float `mad` has a bank collision left | 1.013x, 1.015x |

Both gave the bits of the old kernel. `bank-free` shipped, under the rule that a bank-free version ships when nothing gets slower.

`build/asm-check --renamed` named one difference: the end-of-loop barrier message takes its payload in `r14`, whose words other than the
barrier's now hold another old value. The message reads only the barrier's word.

Registers: the sums of each chunk are multiplied by one of two scales (`r192`, `r252`); the matrix results are in `r211`-`r218` and
`r227`-`r234`, odd-started, so that no `mad` reads three registers of one parity.

## The `pairs` notes: no stray writes

The threads of a fused pair leave for the output stores by `thread id & 1`, so one can leave while the other stores, when `m` is not a
multiple of 64. `asm-check` notes that the thread that left may still run its `(W)` stores, which would write rows past `m`.
`dense_q5k_batch_test.cpp` now gives the output 64 rows more than `m` and checks them: with `m` 8 and 70 nothing is written there
(2026-12-31, Arc 140T). So the notes are left as they are.

## Left

- `latency` (3 loads waited for at once, in the chunk loop): needs the loop rebuilt to load a turn ahead. Not tried; only tests run this kernel.
- Integer `banks` notes, `shuffle`, `cache`, `barrier`, `passes`: not tried.
