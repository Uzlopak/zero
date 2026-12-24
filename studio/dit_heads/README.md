# dit_heads

Ships as `dit_heads_q4k` (`u4-weights`) and `dit_heads_q5k` (`wide-unpack-q5k`) since 2026-12-24. `kernel` widens the nibbles first.
Checked with `studio/dit_block/check.cpp`, alone on the GPU, 4,096 image tokens; every variant gives the old kernel's bits.
Numbers: `studio/dit_block/README.md`.
