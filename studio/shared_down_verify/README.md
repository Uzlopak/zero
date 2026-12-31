# shared_down_verify

The shared expert's down projection (k = 512, n = 2048) when drafts are checked (`verify_record_experts.cpp`), with the
bits of `dense_proj_q8_m8`. Cases: `tests/` (1, 3, 7 and 8 drafts) and `bench/` (1, 2, 4, 8), against that kernel's reference.

## `bank-free` (2026-12-31): shipped, level

The bank findings of `asm-check` are gone, same bits:

- The eight scales moved from `r144..151` to `r228..235`. The sums of the eight tokens cover all sixteen banks, so eight
  scales that start at a multiple of 8 collide with some token in any place; 4 past a multiple of 8 collides with none.
- The second half of the last sum goes to `r25` in place of `r51`, which was in `r50`'s bank.

Level at 1, 2, 4 and 8 drafts (1.000x, two rounds).

Left: `shared` (both threads of a pair load the same `x`: 16 KB at most, so it comes from the cache, and sharing it
would take SLM and a barrier; not tried), `lanes`, `edges`, `stall`, `cache`, `cold`, and one `pairs` warning: the
`jmpi` compares a thread's first row with `n`, which is the same for both threads of a pair while `n` is a multiple of 8
(the engine's is 2048).
