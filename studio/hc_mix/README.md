# hc_mix

## Bank collisions (2026-12-30), shipped

`asm-check --report` listed one `mad` reading three even registers (`r8`, `r18`, `r4`). The broadcast mix weight now goes to `r33`
instead of `r18` (`variants/banks/`, three lines). Same bits as before on the test case (error 2.4e-7 against the CPU). Timed on the
1 GB case, plain list of 20 dispatches, 40 repeats: 1.001x (0.994-1.006), 15.0 ms at 71.6 GB/s, so memory sets the pace.
