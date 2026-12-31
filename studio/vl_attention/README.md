# vl_attention

## Lines whose result nothing needs (2026-12-31)

`variants/no-unused-lines` drops four `mov`s into `r31` in loops.
No studio case; checked by the engine tests.
`asm-check --renamed` against the kernel before: 0 differ. No new findings. Shipped; not timed.
