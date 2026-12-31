# dit_swiglu_q8

See `studio/dit_proj_q8/README.md`.

## A load beside its address (2026-12-31)

`variants/load-beside-address` builds the eight addresses of its first load in another register than the one that load answers in: Intel's compiler never lets a `send` answer over its payload on this
chip (`asm-check`, `forms`). No studio case; checked by the engine test. `asm-check --renamed`: 0 differ. Shipped; not timed.
