# dit_swiglu

Ships as `dit_swiglu` (`u4-weights`) since 2026-12-24. `kernel` and `shared-line-loads` widen the nibbles first.
Checked with `studio/dit_block/check.cpp`, alone on the GPU, 4,096 image tokens; every variant gives the old kernel's bits.
Numbers: `studio/dit_block/README.md`.

## A load beside its address (2026-12-31)

`variants/load-beside-address` builds the eight addresses of its first load in another register than the one that load answers in: Intel's compiler never lets a `send` answer over its payload on this
chip (`asm-check`, `forms`). No studio case; checked by the engine test. `asm-check --renamed`: 0 differ. Shipped; not timed.
