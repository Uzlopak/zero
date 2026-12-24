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
