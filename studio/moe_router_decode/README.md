# moe_router_decode: decode tuning (2026-12-25)

Built, passes the wait, carry and pointer checks, **never run** (no bits, no time): a64 (64-bit pointers in place of surfaces).

## The pair jumps alike now (2026-12-26)

Rows 256 (the shared gate) and 257 are one fused pair, and only 257 was to leave, which the PRM forbids for `jmpi`
(`docs/references/README.md`). It worked, so the pair evidently went 256's way. Now 257 goes on as well: `257 & 255` makes it row 1,
whose logit it stores a second time with the same value. One compare value changed. The kernel before is
`variants/shipped-row-257-jump`.

The case `same` in three rounds (`a64`, `rows2` and `sg16` too), 544 of 544 tests. Time against the old kernel: 31 us at 1 token and
43-44 us at 8, no difference. Not soaked in the model.
