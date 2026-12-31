
## `bank-free` (2026-12-31): shipped, level

The bank and wait findings of `asm-check` are gone, same bits:

- The compiler had put each block's scale and minimum in neighbouring registers, which share a bank. One of each pair moved
  to another of the free registers `r117..r126`, and so did one value of each colliding pair in the sum tree.
- The two `addc` at the loop head wait `A@1`: they write `acc0` behind the back edge's `jmpi`, where only the jump gave the time.

Level at 64-4,096 rows of k = 4096 and on 1 GB (1.000-1.002x), 1.007-1.016x at 2,048 rows of k = 2048. Left: `shared`,
`lanes`, `pairs`, `diverge`, `cache`, and integer bank collisions.

## Integer bank collisions (2026-12-31): shipped

`variants/bank-free-int`: the constant 15 that 34 `bfn` read beside `r15`, `r46`, `r47` and `r79` is also in `r88.6`, which shares no bank with them. `asm-check --renamed`: no value differs; every case exact; 1.000x on `1g`, two rounds. Shipped as a bank-free version that is nowhere slower.

## The jump around the lane-0 store (2026-12-31): removed

`variants/no-lane0-jump`: everything between the `goto` and its `join` is `(W)`, so it ran for the whole thread anyway; the `cmp` and the
`goto` are gone. Every case exact, 1.000x on `1g`, two rounds. Shipped (it clears the `diverge` note).
