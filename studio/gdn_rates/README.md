# gdn_rates

The beta and alpha rows of a delta-net layer (64 x 2,048, Q8_0) for prompts, eight tokens a group.

Since 2026-12-24 it reads tiles of eight rows (`studio/q8_xmx_a16/README.md`), with the same bits: 0.97x at 8 tokens, 1.005x at 512, 1.009x at 1,024.
The variant `grf256` reads rows in order and is in `studio/_archive/gdn_rates/`.
