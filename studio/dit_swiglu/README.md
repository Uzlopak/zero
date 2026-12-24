# dit_swiglu

Ships as `dit_swiglu` (`u4-weights`) since 2026-12-24. `kernel` and `shared-line-loads` widen the nibbles first.
Checked with `studio/dit_block/check.cpp`, alone on the GPU, 4,096 image tokens; every variant gives the old kernel's bits.
Numbers: `studio/dit_block/README.md`.
