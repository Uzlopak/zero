# Does the register of a loop counter or bound cost a `mad` chain clocks?

Asked 2026-12-31. intel-graphics-compiler pull request 495 reports 21 % on Xe2 (BMG) for a loop counter in the bank of an
invariant `mad` operand, in loops of one or two dependent chains.

**Not on the Arc 140T** (2026-12-31, five runs, EU clocks a turn, one thread / median of all threads). SIMD8 FP32, one chain;
FP16 and SIMD16/32 `mad` were not tried.

| Loop | Clocks |
|---|---|
| 2 `mad` chain, counter in any of 8 registers (slots 1-8) | 62.0 / 69.0-69.1 |
| 8 `mad` chain, counter in any of 8 registers (slots 9-16) | 116.0-116.4 / 123.0-123.4 |
| 2 `mad` chain, bound in 6 registers (slots 17-22) | 62.0-62.4 / 69.0-69.6 (the most: `r17`) |
| Control: 8 `mad` chain with a collision in the `mad` (slot 23) | 123.0 / 133.7 |

So the register of the counter or bound does not matter here, and `asm-check` needs no rule for it.

`.text.opcodes_timing.asm` is a copy of `../../timing` with other loops; the slots are listed at its top. It keeps the
kernel's name and arguments, so `ze_opcodes_timing` runs it: assemble it, put the `.bin` as both `DIR/timing/base` and
`DIR/timing/wide`, and run `build/ze_opcodes_timing --kernels DIR --runs 1 --raw`. Only the raw turns mean anything here
(both columns are the same kernel); the table after them is all zero.
