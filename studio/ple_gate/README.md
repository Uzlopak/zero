# ple_gate

The engram's gate with the norms around it, per token and stream; norm(x, w) = x * rsqrt(sum(x^2) / width + epsilon) * w:

    gated  = value * sigmoid(r(norm(key, norm_key) . norm(residual, norm_query) / sqrt(width))),  r(x) = sign(x) * sqrt(max(|x|, 1e-6))
    normed = norm(gated, norm_conv)

It runs once per token batch in the engram layer: prompts (4,096 rows for 1,024 tokens), plain decoding (4 rows) and checking drafts (4 rows a token).

**Ships: `t8`** (2026-12-23): SIMD8, eight threads a row, 128 registers. It replaced three `hc_norm` runs and the old `ple_gate`
(`studio/_archive/ple_gate_old`), which wrote two buffers only to read them back.

## Against the four kernels

The bits are the same for widths 128 to 4,096, 1 to 4 streams, tiny, large and zero inputs, and width 0. GPU time in us, median of two runs:

| tokens | four kernels | **`t8`** | `t8-g256` | `t4-g256` |
|---:|---:|---:|---:|---:|
| 1 | 39.8-39.9 | **17.5-17.6** | 17.2 | 21.4-21.5 |
| 2 | 36.3-36.5 | **16.0-16.3** | 16.1-16.3 | 18.6-18.7 |
| 4 | 40.4-40.6 | **18.8-18.9** | 18.7 | 21.0 |
| 8 | 57.5-57.8 | **28.0-28.2** | 27.8-28.7 | 28.5-29.2 |
| 1,024 | 4,623-4,638 | **2,129** | 2,103-2,104 | 2,080-2,093 |

In the engine this is about 2.5 ms of roughly 2,300 a prompt piece (0.1 %) and 22 us of a token of 49 ms (0.05 %).

- `t8-g256` is 1 to 2 % faster, but 256 registers halve the threads the GPU can hold.
- `t8-nowait` (three runs each) drops the wait for the reciprocal before the branch to other widths: 0.997-1.002 for a prompt, 0.993-1.005 for four tokens, 0.977-1.008 for
  one. No difference: the reciprocal is ready long before the loads are.
- A prompt is at the memory limit: 143 MB in 2.13 ms is 67 GB/s.

The answers of the old and the new engine are identical (2,675 prompt and 160 generated tokens): NVFP4 KV greedy, sampled, with MTP and with DFlash 2, and
f32 KV greedy. All 453 tests pass (`ze_metrics` skipped). `zero bench` was not run: the gain is too small for it. Not compared: images, checkpoints, `zero serve`.

## Memory

The engine gives `normed` the raw key's memory. That is safe: a thread writes only the places it alone read, after its last read.
`qwen4_ze_ple_batch` checks it. The dropped `query` buffer frees nothing for prompts: attention's `qkv` had the same memory. Each of the four exchanges between threads has its own shared places, because a slower thread may still read
those of the exchange before.

## Deviation from the CPU reference

The cases are `loose`, tolerance 2.2e-6 (edge values and width 0 match exactly and stay strict): the GPU's `sqrt`, `exp` and reciprocal are approximate, and
the exponential enlarges a rounding of its argument. Over 262,144 sums from -2,000 to 2,000 (width 128) the gate is at most 1.2e-6 (relative) off the exact
value, worst when it is almost closed; the FP32 reference is itself up to 9.3e-7 off. The cases show at most 8.2e-7. The old kernels differ equally.

## A trap met here

The first variants moved the carry of the 64-bit address from `acc0.0` to `r5.4`. It arrives only in the same lane (`.0`); the wrong lane held leftovers, mostly
0, so the kernels failed only now and then, after the GPU had been idle, with parts of the sums missing. Extra waits did not help.

## `ple_gate_prefill` compacted (2026-12-28): no gain

The shipped text assembled with the skill's `igacompact` (1,183 instructions, 31 % less code) gives the same bits and the same time at
128 and 1,024 tokens; at 32 tokens it is 1-2 % (about 1 us) faster in three runs. Not shipped.

## The prompt gate (2026-12-25): `t4-g256` ships as `ple_gate_prefill`

`t4-g256` and `t8-nowait` predated the address-carry fix; `t4-g256` now has it (`t8-nowait` is BROKEN). Same bits, also across a
4 GiB boundary. Speed against `ple_gate` by token count:

| tokens | 1 | 8 | 16 | 32 | 64 | 128 | 256 | 1,024 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `t4-g256` | 0.84 | 0.97 | 1.00 | 1.055 | 1.015 | 1.038 | 1.057 | 1.054 |

So prompt pieces from 32 tokens take `ple_gate_prefill`; decode, draft checks and shorter pieces keep `ple_gate`. `grf256`
(`ple_gate` with 256 registers) is 1.01-1.02x on long prompts only, which the new kernel covers, so `ple_gate` is unchanged.

## Sums computed twice (2026-12-31): `variants/no-repeated-sums` shipped

13 lines computed a block address (`r14` = `r21` + 4096, `r5.5` = `r9.7` + 0) that the register still held. Deleted, nothing
else changed. `asm-check --renamed`: 0 differ; same bits as before in all ten cases. Not timed.
