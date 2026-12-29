# ple_gate_prefill

The prompt gate from 32 tokens on. How it came to be is in `studio/ple_gate/README.md`. The cases here are the `ple_gate` cases with this
kernel's grid (four threads a row).

## `sum-banks` (2026-12-29): shipped, `banks` findings of `asm-check --report`

The eight sums add values four registers apart, and each sum sat in a bank of the same parity as its values. Four swaps inside `r10`-`r17`
put them in the other parity, with each reduction pair in two banks. Collisions 242 to 198, clocks lost 180 to 139 a row. `--renamed`: the
same values reach every message; the outputs match the old kernel's in all cases, the width 2,176 path too. Level on the plain list:
1.000 at 1,024 tokens, 0.999-1.001 at 256, 0.999-1.003 at 32.

Left: most remaining lines multiply two loaded values 64 registers apart (`k[i]*q[i]`, value times gate). Those sit where the block loads
put them; clearing them means moving a whole block of loads.
