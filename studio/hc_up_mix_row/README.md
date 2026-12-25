# hc_up_mix_row: decode tuning (2026-12-25)

`prefetch-mix` asks for the mix-phase data before the group barrier. Same bits. It is 1.06x on the synthetic `1g` case and
0.99x at the shape the engine runs (hidden 2,048, 260 low rows, 40 layers with their own weights, `check.cpp`), so it does
not ship.
