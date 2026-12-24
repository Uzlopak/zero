# conv

The causal convolution over QKV before every DeltaNet: 64 heads of 128 channels, the first 32 (Q and K) L2 normalized, one dispatch in each of the
DeltaNet layers, for 1 token (decode), 1-8 (MTP) and up to 1,024 (prompts).

Ships `block-messages` (2026-12-24). `lane-addresses` is the version before.

## Results (2026-12-24)

GPU time a layer in us, 30 layers in a row with their own taps and history (`timing/layers.cpp`); an unchanged copy gave 0.997-1.003, once 0.985 at 1024.
The studio resets the buffers before each run, which leaves the caches cold: one token takes 40 us there and 8 here.

| tokens | lane-addresses | **block-messages** | block-messages-simd8 | token-ranges |
|---|---|---|---|---|
| 1 | 8.3 | 8.1 (1.02-1.03) | 1.02 | 0.83 |
| 2 | 9.5 | 9.0 (1.05) | 1.05 | 0.83 |
| 3 | 10.7 | 10.0 (1.06-1.07) | 1.06 | 0.83 |
| 4 | 11.9 | 11.0 (1.08) | 1.07 | 0.84 |
| 8 | 16.3 | 14.6 (1.12) | 1.11 | 0.96 |
| 64 | 80 | 66 (1.20) | 1.20 | 1.10 |
| 256 | 270-287 | 251-258 (1.09-1.13) | 1.12 | 1.06 |
| 512 | 534 | 492 (1.08-1.09) | 1.05-1.06 | - |
| 1024 | 1073 | 1005 (1.06-1.07) | 0.99-1.01 | 0.98 |

- `block-messages`: x and y as whole 64-byte lines through scalar pointers instead of a 64-bit address a lane, the next token's x loads as soon as the
  window has moved on, no local ids, plain jumps. 1,024 tokens run at 67 GB/s, close to the limit of 69.5.
- `block-messages-simd8`: 16 threads of 8 channels, half a line a message. Level up to 256 tokens, 3-6 % behind at 512 and 1,024.
- `token-ranges`: a thread takes all 128 channels of a head for a range of tokens, so it needs no barrier and no shared memory. Short runs wait for one
  long chain of loads instead of eight short ones.
- `grf256`: 256 registers for `lane-addresses`, 0.99 in `bench/1g`.

Not worth a variant, on top of `block-messages`:

- Four tokens a barrier: the barrier costs nothing that could be saved. Without normalized heads, so without any barrier, 64 tokens take 66.0 us against 66.5.
  The same for `block-messages-simd8` with its 16 threads: 1,068 us without a barrier and 1,067 with one at 1,024 tokens.
- `{Compacted}` on all 27 of 138 instructions that allow it: 2,208 to 1,992 bytes, same bits, 0.997-1.003 at every size in three runs.
- Cache hints. y past the caches (setting 1): 0.86 at 1 token, 0.30 at 1,024. y with setting 6: 0.97-1.01. x with setting 1: 0.99-1.02.
  History past the caches: 0.85 at 1 token, 1.00 from 64 on, unlike the DeltaNet states.

## Tolerance

SiLU and the norm use the GPU's approximate exp2, reciprocal and rsqrt. The kernel is off by 2.0e-7 to 2.4e-7, so the limit is 5e-7 (loose). It still
shows a swapped tap and an exp2 factor of 1.4427 instead of 1.442695 as WRONG. Another order of the sum is within it: that shows only as `differs`
from the shipped kernel. `timing/compare.cpp` compares two versions bit by bit at any shape.
