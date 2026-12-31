# dense_q4k

## `bank-free` (2026-12-31): shipped, `asm-check` findings

The upper eight lane sums go to `r7` and four of them to `r9` in the last reduction (`banks`); the first instruction after each jump or join waits
with `A@1` (`waits`); the loads say `.ca.ca` (`cache`). Exact on `tests/` and across a 4 GiB boundary; level at 1,024 x 320, 2,048 x 512,
4,096 x 1,024 and `1g` (plain list, 0.998-1.001x, control copy 0.998-1.000). Left: `diverge` 5, `latency` 4, `pairs` 4.
