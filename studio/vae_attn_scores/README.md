# vae_attn_scores

Attention scores of the VAE decoder, 512 tiles of 8 queries and keys at 1024x1024.

| Variant | What it changes |
|---|---|
| `shipped-simd8` | the shipped kernel as a variant |
| `dpasw-pairs` | two threads a group: thread t takes key tile `2 * group_y + t`, and both share the query rows (`dpasw`) |

Studio, 2026-12-26, 20 rounds, `bench/1024px.yaml`: shipped 31.5 ms, `dpasw-pairs` 32.9 ms (**0.96x**, it loses), same bytes (`tests/` five rounds).
It reads more, not less: 2.24 GB a call against 2.06 GB. Both are at the memory limit. Nothing ships.
