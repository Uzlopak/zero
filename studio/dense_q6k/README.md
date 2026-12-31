# dense_q6k

## `bank-free` (2026-12-31): shipped, level

The bank and wait findings of `asm-check` are gone, same bits:

- One value of each colliding pair in the sum tree moved to one of the free registers `r117..r126`; each has one reader.
- The loop head waits `A@1` on `acc0` behind the back edge's `jmpi`, where only the jump gave the time.

Level at 64-4,096 rows and on 1 GB (0.997-1.001x). Left: `shared`, `lanes`, `pairs`, `diverge`, `cache`.

## The `shared` findings (2026-12-31): no gain to take, and the exchange is slower

Both threads of a pair load the same 128 bytes of `x`. There is no `dpas`, so only local memory could share them. Probes in `probes/`, k = 2048 at
512 to 8,192 rows and k = 4096 on 1 GB, two rounds of `--repeat 100 --plain 8`:

- `x-once` (wrong output): the odd thread loads no `x`, which is more than sharing could save. 0.99-1.02x, as the control copy.
- `pair-x-slm` (exact): each thread loads half of a block, stores it in local memory, waits at a group barrier and loads the other half.
  0.63-0.64x at 512 and 2,048 rows, 0.98x at 8,192, 1.025x on 1 GB. **Only for row counts that are a multiple of 16**: other threads never reach the
  barrier, so it must not become a variant, which the tests would run on partial groups.
- `barrier-per-block` (exact, same limit): the barrier alone gave 1.00x at 512 and 2,048 rows, 1.015x at 8,192 and 1.028x on 1 GB; `nop-control`
  (four `nop`s in its place) 1.000x. So the barrier itself helps here. Not followed up: the engine does not dispatch this kernel for Qwen4.

Not tried: one copy of all of `x` into local memory a group, with one barrier, or gathers that load the lines ahead, split among the threads
(`dit_attn`); with the odd thread loading nothing already level, neither is expected to help.

## The jump around the lane-0 store (2026-12-31): removed

`variants/no-lane0-jump`: everything between the `goto` and its `join` is `(W)`, so it ran for the whole thread anyway; the `cmp` and the
`goto` are gone. Every case exact, 1.000x on `1g`, two rounds. Shipped (it clears the `diverge` note).
