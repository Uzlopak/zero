# attn_prep_split_nvfp4

## Lines whose result nothing needs (2026-12-31)

`variants/no-unused-lines` drops one line of a loop (the `add` into `r40.5`).
Same bits on every `bench/` and `tests/` case. `1g` misses its reference both before and after.
`asm-check --renamed` against the kernel before: 0 differ. No new findings. Shipped; not timed.
