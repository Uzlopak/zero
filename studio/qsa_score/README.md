# qsa_score

## Bank collisions (2026-12-30), shipped

`asm-check --report` listed eight lines. No register is free over the whole kernel, but `r112`-`r127` are free inside the block loop.
The `pooled` load of `c = 2` goes to `r120`-`r123` instead of `r30`-`r33` (five collisions, no `mov`), and one address and three
temporaries to `r112`-`r116` (`variants/banks/`). Exact against the CPU on both cases, same bits as before; 1.001x (0.996-1.004) on the
plain list, 18.9 ms at 49.6 GB/s.
