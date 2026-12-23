# ple_gate_old

The gate alone: gated = value * sigmoid(r(key . query / sqrt(width))), r(x) = sign(x) * sqrt(max(|x|, 1e-6)), between three `hc_norm` runs.
Shipped as `ple_gate` until 2026-12-23, when one kernel with the norms built in took the name (`studio/ple_gate/README.md`). The kernel in
these files is still called `ple_gate`; `variants/shipped-simd16` is the one that shipped, `ple_gate_old.cl` its baseline.

`check.cpp` compares the merged kernel with these four kernels, bits and GPU time. Not part of the build; it needs a kernel folder with `hc_norm.bin`
and this folder's `ple_gate.bin`. To run the cases again, move the folder to `studio/ple_gate_old` and rename the kernel.

## Variants (2026-12-23)

Median us of two runs (30 rounds for the prompt, 200 for the others); all have the shipped bits.

| variant | group | prompt, 1,024 tokens | 4 tokens | 1 token |
|---|---:|---|---|---|
| `shipped-simd16` | 128 | 1,664-1,666 | 17.5 | 19.0 |
| `t8` | 64 | 1,588-1,597, 1.04-1.05 | 11.9-12.0, 1.46-1.47 | 9.5, 2.01-2.02 |
| `t4` | 32 | 1,561-1,563, 1.07 | 12.3, 1.42-1.43 | 10.6-10.7, 1.78-1.80 |
| `t4-g256` | 32 | 1,550-1,559, 1.07 | 12.3-12.4, 1.42 | 10.6-10.7, 1.79 |
| `t2` | 16 | 1,607-1,610, 1.03-1.04 | 12.7-13.0, 1.35-1.38 | 12.0-12.1, 1.59 |
| `t2-g256` | 16 | 1,598-1,605, 1.04 | 12.4-12.6, 1.39-1.41 | 10.9-11.0, 1.74 |
| `t1` | 8 | 1,563-1,564, 1.06-1.07 | 17.0-17.1, 1.02-1.03 | 18.7-19.0, 1.00-1.02 |
| `t1-g256` | 8 | 1,555-1,556, 1.07 | 15.0-15.2, 1.15-1.16 | 16.4-16.6, 1.15-1.16 |
| `block16` | 128 | 1,620-1,626, 1.02-1.03 | 17.0-17.1, 1.03 | 18.4, 1.03 |
| `block16-grf256` | 128 | 1,537-1,538, 1.08 | 17.0-17.1, 1.03 | 18.4, 1.03-1.04 |

Block loads and fewer address instructions give the short runs their gain; the prompt is limited by memory.

## Deviation from the CPU reference

`WRONG` in the output column is not a defect: the GPU's `sqrt`, `exp` and reciprocal are approximate, and the exponential enlarges a rounding of its
argument. Over 262,144 sums from -2,000 to 2,000 (width 128) the shipped gate is at most 1.2e-6 (relative) off the exact value, worst for gates that are almost
closed; the CPU reference in FP32 is itself up to 9.3e-7 off. The studio cases show at most 3.5e-7. Every variant and the fused kernels differ equally.

## A trap met here

The first variants moved the carry of the 64-bit address from `acc0.0` to `r5.4`. It arrives only in the same lane (`.0`); the wrong lane held leftovers, mostly
0, so the kernels failed only now and then, after the GPU had been idle, with parts of the sums missing. Extra waits did not help.

## A review of `t8` (2026-12-23)

- **"The values are loaded one by one after the barrier": wrong.** All 48 loads, the 16 of `value` too, are sent before it.
- **"Eight threads each read all 8 KB of `value`": wrong.** Each reads its own eighth. The four streams do read it four times, but it stays cached.
- **128-byte messages for `t8`: not possible** without other chains, so other bits: a thread has 64 neighbouring bytes of every 512. `t4` is the kernel with
  128-byte messages and half as many a thread: 1.78 against 2.01 for one token, 1.07 against 1.05 for a prompt.
- **The full wait before the branch is needless: true**, but it costs nothing measurable; see `t8-nowait` in the merged kernel's README.
- **Several streams a group, to load `value` once: not built.** The merged kernel moves a prompt's bytes at the memory limit (143 MB in 2.13 ms, 67 GB/s), and fewer
  threads a token were slower for short runs.
