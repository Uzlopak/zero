# dense_proj_q8

Q8_0 weights times one token of FP32 activations, for attention and the shared expert in decode. 16 lanes, two rows a thread.

## Tiles of eight rows (2026-12-24)

The weights come in tiles of eight rows (`studio/q8_xmx_a16/README.md`). Four versions for the new order, all with the shipped bits, against the
kernel that read rows in order. One large allocation, as in the engine:

| Version | 4,096 x 2,048 | 2,048 x 8,192 | 2,048 x 512 | 512 x 2,048 | 256 x 8,192 |
|---|---:|---:|---:|---:|---:|
| **shipped**: 16 lanes, two rows a thread | 1.00x | 1.03x | 1.04x | 1.00x | 1.02x |
| `simd8-one-row` | 0.945x | 1.02x | 0.98x | 0.935x | 0.99x |
| `simd8-two-rows-ahead`: loads the next piece early | 0.994x | 1.03x | 0.99x | 0.96x | 0.99x |
| `simd8-four-rows-ahead`: the same, 256 registers | 0.996x | 1.03x | 1.00x | 0.954x | 0.98x |

SIMD8 is preferred here, but 16 lanes stay because no SIMD8 version was as fast at every shape. A `(16|M0)` instruction runs as two halves, so
eight lanes save no arithmetic. What counts is how many rows share one load of the activations, and whether loads overlap the arithmetic.

With separate buffers under 2 MB, `simd8-one-row` looked 1.06x faster. That was wrong: such buffers get small pages.
