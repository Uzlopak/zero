# dit_attn

`shared-line-loads` ships as `dit_attn_pack` since 2026-12-24 and serves the DiT. The older `dit_attn` serves the text encoder, which has fewer key heads than query heads; `tests/` belong to it.
Checked with `studio/dit_block/check.cpp`, alone on the GPU, 4,096 image tokens; every variant gives the old kernel's bits.

| Variant | ms |
|---|---:|
| old `dit_attn` and `dit_pack` | 126 |
| `shared-keys` | 32.8 |
| `shared-prefetch` (prefetch messages) | no gain |
| `shared-line-loads` | 12.0 |

Untested: a split barrier, another load distance.

## Text encoder: `dpasw-pairs`

Two threads a group: thread t takes query tile `2 * group_x + t` of a head, and both read the same keys and values, four rows each (`dpasw`).
The shipped bytes in `tests/` (causal, image, pairs), five rounds, 2026-12-26.
Studio, 20 rounds: 1.025 (1.007-1.049) at 40 tokens (`bench/text40.yaml`), 1.007 (1.002-1.011) at 1,024 (`bench/text1024.yaml`).
It needs half the groups along x. The text encoder takes 0.19 s of a picture of about 47 s, so the gain is worth about 1 ms. Not shipped.
