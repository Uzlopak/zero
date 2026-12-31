# moe_tile_a16

## Shifts computed twice (2026-12-31): `variants/no-repeated-sums` shipped

Five `shl` lines computed the lane offsets `r4` and `r7` again while the registers still held them. Deleted, and four wait
distances that counted past them now name the same producers as before. `asm-check --renamed`: 0 differ, but it does not
follow what goes through `a0`; `r4`, `r7` and their inputs have no other writer between the first shift and the last
deleted one. Same bits as before in both cases. Not timed.
