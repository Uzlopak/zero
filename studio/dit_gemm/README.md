# dit_gemm

The DiT's projections. Ships as `dit_proj_q4k` (`u4-weights`) and `dit_proj_q5k` (`wide-unpack-q5k`) since 2026-12-24; the old kernel is in `studio/_archive/dit_gemm`. The cases in
`tests/` belong to the old one and its companion `dit_pack`.
Checked with `studio/dit_block/check.cpp`, alone on the GPU, 4,096 image tokens; every variant gives the old kernel's bits.

4096 -> 4096, 4,096 tokens; old kernel 48.4 ms (Q4_K), 49.5 (Q5_K):

| Variant | ms | |
|---|---:|---|
| `shared-line-loads` | 6.9 | lines split among the threads and loaded ahead |
| `u4-weights` | 6.5-6.7 | ships; nibbles straight into `dpasw` |
| `u4-all-rows` | no gain | a thread loops over all rows |
| `u4-byte-scales` | about 1 %, noise | 1,216 bytes a piece instead of 1,536 |
| `u4-scales-in-acc` | no gain | |
| `u4-threads-in-step` | 9.57 | split barrier each step |
| `u4-in-step-4` | 7.28 | each 4 steps |
| `u4-in-step-8` | 6.91 | each 8 steps |
| `shared-activations-q5k` | 8.60 | Q5_K |
| `wide-unpack-q5k` | 7.98 | ships; Q5_K |

Copies of an earlier version with a part removed: without any loads 5.70 ms, without the activation loads 6.19, whole 6.61.
