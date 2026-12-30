# attn_prep

## Bank collisions (2026-12-30), shipped

`asm-check --report` listed three scalar `add` / `mad` lines whose sources shared a bank or a parity. Three partial sums moved to other
registers (`variants/banks/`: `r2` to `r36`, `r15` to `r38`, `r13` to `r40`). `r3` could not be renamed: the barrier message sends all
of it. Same bits as before on the test case (error 3.3e-5 against the CPU). Timed on the 1 GB case, plain list of 20 dispatches,
40 repeats: 1.000x (0.994-1.006).
