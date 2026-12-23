# moe_hc_pack

Runs in the prompt path. Its two jumps never differ within a pair of threads, so it does not need `require_disable_eufusion: true`.

## EU fusion on (2026-12-23): no difference, nothing shipped

`fused` is the shipped kernel without that setting. Same bits in 20 check runs. 1,024 tokens, three runs of 40 rounds:

| variant | time | speed |
|---|---|---|
| shipped | 2.54-2.56 ms | 1.00 |
| fused | 2.55-2.57 ms | 0.995-0.997 |
| grf256 | 2.62-2.64 ms | 0.96-0.97 |
| grf256-stateless | 2.59-2.63 ms | 0.98 |

The studio marks every version WRONG against the CPU reference, the shipped one included (error 5.6e-06 in the test, 1.5e-05 at 1,024 tokens).
