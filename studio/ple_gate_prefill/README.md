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

## Sums computed twice (2026-12-31): `variants/no-repeated-sums` shipped

13 lines computed a block address (`r18` = `r25` + 4096, `r5.5` = `r9.7` + 0) that the register still held. Deleted, nothing
else changed. `asm-check --renamed`: 0 differ; same bits as before. Not timed.

`bench/prompt-32.yaml` and `prompt-256.yaml` report `WRONG` for every kernel: their `elements` is 1,024 tokens' worth, more
than their grids write. With `elements` matched, 32 tokens are right (1.1e-6) and 256 give the 3.0e-6 of `prompt.yaml`.
The three prompt cases here and `ple_gate/bench/prompt.yaml` are over the 2.2e-6 tolerance for the shipped kernel too.
