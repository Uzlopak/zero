# dense_iq4xs

## `bank-free` (2026-12-31): shipped, `asm-check` findings

- The upper eight lane sums go to `r8` and four of them to `r9` in the last reduction, and two converted scales to `r23` and `r25` (`banks`).
- Waits at the loop head and before the reduction reach the integer pipe (`A@1`, 8 `waits` reports); the loads say `.ca.ca` (`cache`).

Exact on `tests/` and across a 4 GiB boundary; level at 768 x 320, 2,048 x 512, 4,096 x 1,024 and `1g` (plain list, 0.999-1.004x, control copy
1.000-1.003). Left: `pairs` 4 (`(W)` sends in a `goto` region), `shared` 3, two integer `banks` reports, one `diverge`.
