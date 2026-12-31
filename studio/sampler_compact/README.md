# sampler_compact

## Lines whose result nothing needs (2026-12-31)

`variants/no-unused-lines` drops two saves of `f0.1` into `r2.0` that nothing read. A `cmp` that counted back over one
went from `I@2` to `I@1` and the fence from `A@5` to `A@4`: `asm-check` does not see a flag read by `mov`, so these are by hand.
No studio case; checked by the engine tests.
`asm-check --renamed` against the kernel before: 0 differ. No new findings. Shipped; not timed.
