# vae_attn_values

Attention values of the VAE decoder: 4,096 tokens and 1,152 channels at 1024x1024.

| Variant | What it changes |
|---|---|
| `shipped-simd8` | the shipped kernel as a variant |
| `dpasw-pairs` | two threads a group: thread t takes channel group `2 * group_y + t`, and both share the weight rows (`dpasw`) |

Studio, 2026-12-26, 20 rounds, `bench/1024px.yaml`: shipped 34.4 ms, `dpasw-pairs` 17.8 ms (**1.93x**), same bytes (`tests/` five rounds).
Memory read per call falls from 2.35 to 1.23 GB. Both are at the memory limit (about 69 GB/s), so reading each value fewer times would gain more;
not tried.

`dpasw-pairs` is the candidate. It needs half the groups along y. Only 1024x1024 is timed; the engine is unchanged.
