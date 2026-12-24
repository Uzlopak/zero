# conv_commit

After an MTP check, moves the accepted tokens' inputs into the convolution history of a DeltaNet layer: 8,192 channels, the last three values each.
Runs once in each of the 30 DeltaNet layers of a round.

## Only the last three tokens (2026-12-24): `all-tokens-loop` replaced

The old kernel read every accepted token one after the other and shifted the history each time, although only the last three can stay. Now:

- It reads rows `tokens - 3` to `tokens - 1`, all at once.
- The old history is loaded only for one or two tokens. An earlier version loaded it before it knew the token count and was slower at 0 tokens.
- The thread's place comes from `r0.2`, not from local ids in memory.

Same bits as the old kernel in 16 cases: 0, 1, 2, 3, 4, 5 and 8 tokens, also with 17, 1,000 and 8,000 channels (`timing/bits.cpp`). GPU time a layer in us, 30 layers in a row
with their own inputs, three runs of 40 rounds (`timing/layers.cpp`); an unchanged copy gave 0.997-1.005:

| Accepted tokens | old | shipped | speed |
|---:|---:|---:|---:|
| 0 | 2.2-4.6 | 2.2-4.6 | 1.00 |
| 1 | 6.1 | 6.0 | 1.01 |
| 2 | 6.7 | 6.6 | 1.02 |
| 3 | 7.2 | 5.7 | 1.26 |
| 4 | 7.7 | 5.7 | 1.35 |
| 5 | 8.2 | 5.7 | 1.44 |
| 8 | 9.7 | 5.7 | 1.70 |

That is at most 0.12 ms of a round of about 90 ms. In the model: `studio/moe_iq4xs_joint/README.md`.

`sg8` (eight lanes) was 2-7 % slower than the old kernel.
