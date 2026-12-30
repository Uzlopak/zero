# ple_conv_batch

The engram's convolution for m tokens at once: residual[t][c] += gated[t][c] + silu(sum over 4 taps), taps 3 tokens apart, the 9 rows before the
first token from the history. It runs for prompt pieces (1,024 tokens, 8,192 channels) and for checking drafts (2 to 8 tokens). Plain decoding
uses `ple_conv_decode`, which must give the same bits.

**Ships: `c16-t1`** (2026-12-23): 16 channels of one token a thread, grid (channels / 256, tokens). The kernel before it is
`variants/shipped-simd8`, called "before" below.

## Variants (2026-12-23)

Names: channels a thread, tokens a thread. All give the same bits in every case, as does `ple_conv_batch.cl`. GPU time in us with warm caches, from repeated runs:

| tokens | before | **`c16-t1`** | `c16-t1-block` | `c16-t4-keep` | `c16-t8-keep` | `c16-t16-keep` | `c32-t8-keep-g256` |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 7.8-8.2 | **7.9-8.3** | 8.3-8.4 | 9.3-9.7 | 9.4-9.8 | 8.6-9.2 | 9.2-9.6 |
| 4 | 16.4-17.8 | **16.1-17.4** | 16.1-17.3 | 16.6-17.0 | 17.6-17.9 | 16.8-17.2 | 17.4-17.8 |
| 8 | 24.5-24.8 | **23.4-24.0** | 23.4-24.1 | 23.5-23.8 | 24.6-24.9 | 24.2-24.3 | 28.4-29.1 |
| 1,024 | 2,602-2,685 | **1,878-1,956** | 1,880-1,945 | 1,878-1,897 | 1,883-1,891 | 1,901-1,905 | 1,875-1,885 |

- The kernel before gave a thread 8 channels of every token: 32-byte loads, 32 KiB apart. Splitting by token is the whole gain.
- A prompt piece moves 134 MB (normed, gated, residual in and out): 1.88 ms is about 71 GB/s, the memory limit.
- `-keep` loads every input row once and holds it in registers. No gain: the rows the taps share come from the cache, not from memory.
- `c16-t8`, `c64-t32`, `c64-all`, `c16-all` (several tokens a thread, all rows from memory): slower for a prompt.
- `-short`, `-rows`, `-block`, `-g8` change the start, the order of the loads, the weight loads and the group: no difference, or slower for one token.
- `simd16` and `grf256` won the old `1g` case (8,192 tokens), a shape the engine never runs. At four tokens both lose.

The studio's own times for few tokens are far higher (55-90 us for four), because it resets the residual before every run and leaves the caches cold.

The old and the new engine give identical answers (2,675 prompt and 160 generated tokens): NVFP4 KV greedy, sampled, with MTP and with DFlash 2, and
f32 KV greedy. All 453 tests pass (`ze_metrics` skipped). `zero bench` was not run: about 0.7 ms of a 2.3 s prompt piece is too little for it. Not
compared: images, checkpoints, `zero serve`.

## Deviation from the CPU reference

Only the SiLU deviates; every sum has the reference's bits (16.8 million values). Over every float the GPU's SiLU is at most 4.5 ulp off the exact
value and the FP32 reference at most 2.4 (results below the normal floats left out). Whole kernel on noise: RMS error 3.6e-8 on the GPU, 3.4e-8 for the reference.
The cases are `loose`: 8.2e-7 relative (both errors together), plus the same times the largest |gated + residual| (8) for outputs that cancel.
Errors near 1e-6 in a constant of `exp` pass that limit; only the comparison with the shipped bits catches them.

The variants use a shorter SiLU: held at -105 below, the input itself above 105, one fixed scale for the reciprocal. It has the old kernel's bits for all
4,294,967,296 inputs.

## A review of `c16-t1` (2026-12-23)

- **0 taps loop 4 billion times: true**, fixed: they return at once. The model loader already demands two taps or more.
- **Memory bound: true** for prompts.
- **Keep rows and weights over 4 or 8 tokens: built, no gain** (`-keep`). It assumed dilation 1; the model's is 3, so four tokens share little.

Channels must be a multiple of 256 (512 for the `c32` and `c64` variants); the kernel before took any number. The engine has 8,192.

## `banks` (2026-12-30): shipped, `banks` findings of `asm-check --report`

The two sums moved from `r32`/`r33` (the registers of the loaded pair) to `r47`/`r46`, so that no `mad` reads three registers of one
parity, the two in the tap loop included; the `rndz` results of the sigmoid moved from `r38`/`r41` to `r48`/`r50`. 11 findings to 0,
`asm-check --renamed`: 0 differ. Same bits in all ten tests and `1g`, 1 GB 1.000x (0.995-1.006).
