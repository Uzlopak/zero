# dense_q6k_head

## `banks` (2026-12-30): shipped, `banks` findings of `asm-check --report`

The running sum moved from `r20` to the odd `r29`: with `r108` and `r104` it made three registers of one parity in the first `mad` of
each block. `asm-check --renamed`: 0 differ. Same bits (`tests`, `1g`), 1 GB 1.000x (0.995-1.008).
