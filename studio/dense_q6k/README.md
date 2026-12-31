# dense_q6k

## `bank-free` (2026-12-31): shipped, level

The bank and wait findings of `asm-check` are gone, same bits:

- One value of each colliding pair in the sum tree moved to one of the free registers `r117..r126`; each has one reader.
- The loop head waits `A@1` on `acc0` behind the back edge's `jmpi`, where only the jump gave the time.

Level at 64-4,096 rows and on 1 GB (0.997-1.001x). Left: `shared`, `lanes`, `pairs`, `diverge`, `cache`.
