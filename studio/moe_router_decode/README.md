# moe_router_decode: decode tuning (2026-12-25)

Built, passes the wait, carry and pointer checks, **never run** (no bits, no time): a64 (64-bit pointers in place of surfaces).

## The pair jumps alike now (2026-12-26)

Rows 256 (the shared gate) and 257 are one fused pair, and only 257 was to leave, which the PRM forbids for `jmpi`
(`docs/references/README.md`). It worked, so the pair evidently went 256's way. Now 257 goes on as well: `257 & 255` makes it row 1,
whose logit it stores a second time with the same value. One compare value changed. The kernel before is
`variants/shipped-row-257-jump`.

The case `same` in three rounds (`a64`, `rows2` and `sg16` too), 544 of 544 tests. Time against the old kernel: 31 us at 1 token and
43-44 us at 8, no difference. Not soaked in the model.

## The gate's seventeenth group (2026-12-29, nothing changed)

`hc_down` gained from splitting the one group that only had gate rows. This kernel and `moe_route_decode` have the same shape: 16
groups of experts and a 17th for the shared gate. `probes/gate-group.cpp` times the shipped binaries with 17 groups and with 16
(no gate), over sixteen router matrices in turn. 17 against 16, two runs of 2000 on a quiet machine:

| Tokens | 1 | 3 | 8 |
|---|---:|---:|---:|
| `moe_route_decode` | 0.99-1.00x | 1.06x | 1.00x |
| `moe_router_decode` | 1.01x | 1.03x | 1.04x |

That ratio is the most a better layout could give, as it still includes the gate's own work. At one token, the decode case, it is
about 1 %: not worth a new kernel.

## `banks` (2026-12-30): shipped, `banks` findings of `asm-check --report`

The second tile's weights went into `r64`-`r79`, 32 above its values in `r32`-`r47`, so every `mad` of it collided. They now go into
`r80`-`r95`; the two running sums moved from `r96`/`r97` to `r101`/`r102` (one odd, so that no `mad` reads three even registers), and the
reduction's copy of the upper half from `r13` to `r18`. 36 findings to 0, `asm-check --renamed`: 0 differ. Same bits (`tests`, `1g`),
1 GB 1.001x (0.995-1.013).
