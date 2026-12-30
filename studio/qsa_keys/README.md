# qsa_keys

## Bank collisions (2026-12-30), shipped

`asm-check --report` listed seven lines. Operands moved to other registers (`variants/banks/`: scalars to `r47`, `r50`, `r52`, the sum
`r55` to `r56`). One `add` of the two halves of `r2.0`-`r2.7` took the upper half from `r3`, which shares the bank. It now takes a
second copy in `r51`: the first copy in `r3` stays, as the barrier message sends `r3`, and a float instruction writing `.0` cannot read
`r2.4` directly. One `mov` more, 16 bytes of code.

Same bits as before on both test cases (errors 1.3e-7 and 3.8e-6 against the CPU). Timed on the 1 GB case, plain list of 20 dispatches,
40 repeats: 1.002x (0.985-1.011).

The 1 GB case reports `WRONG` (0.24) against the CPU for the shipped kernel as well. Its positions run to 327,680; `math.sin` and
`math.cos` are right only up to 65,536, which is a likely cause (not checked here).
