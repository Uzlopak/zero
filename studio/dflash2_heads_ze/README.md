# dflash2_heads_ze

Normalises and rotates the drafter's q, k and v heads: grid {heads / 2, rows, 1}, group 256 (16 threads, 16 elements of one of
the group's two heads each; until 2026-12-30 {heads, rows, 1}, group 128, 8 elements a thread), 16 heads for q and 2 for k and v. 0.08 % of the GPU time of a DFlash 2 generation (2026-12-30).

`tests/` holds three stages: 16 heads at position 0, 2 heads at position 250000, and edge values. `bench/` holds a block of
8 rows (`block`), the k and v heads of a block (`kv`) and of 64 prompt rows (`ingest`).

## `predicated` (2026-12-30, shipped)

For the findings of `asm-check`:

- The seven rounds of the sum of squares ran in a `goto` region each. Now their three messages are predicated by the same
  flag (`diverge`, seven findings). With the messages outside a region, one register of each round's `add` moved from the
  bank of the other one (`banks`), as did `sin`'s result (`banks`).
- No send is left in a `goto` region (`pairs`).
- The weights and the position are loaded before the barrier wait, not after it (`barrier`).

Bits: the three test stages are exact and the same bytes, six runs. Time against the shipped kernel (two runs each):
block 1.03x and 1.07x, kv 1.08x and 1.04x, ingest 1.02x and 1.06x; the unchanged copy 0.97-1.02x. The ranges are wide
(0.84-1.22x): the kernel takes 2-5 us.

Left: `lines` (report). A thread stores 8 floats, so two threads write one 64-byte line. Whole lines would need 16 lanes a
thread.

## `whole-lines`, `two-heads`, `two-heads-interleaved` (2026-12-30, the last shipped): the `lines` finding

A thread takes 16 elements, so it stores a whole 64-byte line. It puts its x and weights into local memory, and after the one
barrier reads the head's 128 values: the sum of squares is a tree in registers, in the same order of additions as before. One
barrier instead of nine. The same bytes as before in the three test stages (also across a 4 GiB boundary).

| Variant | Group | `asm-check` | block | kv | ingest |
|---|---|---|---|---|---|
| `whole-lines` | 128, one head, 8 threads | `slots`, `stall` | 1.26-1.30x | 1.12-1.15x | 1.27-1.31x |
| `two-heads` | 256, two heads, 16 threads | `stall` | 1.28-1.32x | 1.14-1.16x | 1.22-1.29x |
| `two-heads-interleaved` | the same, start-up reordered | none | 1.27-1.30x | 1.12-1.17x | 1.25-1.29x |

Times against the kernel shipped before (three rounds, 25 repeats each). The three are level with each other; the last one
ships, as it has no findings. It needs an even number of heads and the host's `{heads / 2, rows, 1}`, group 256 (`ze_pass.cpp`,
`ze_heads_test.cpp`). `predicated` and `whole-lines` keep their own shape in the cases.
