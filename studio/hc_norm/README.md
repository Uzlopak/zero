# hc_norm

RMS norm of one stream: y = x * rsqrt(sum(x^2) / width + epsilon) * w. The sum keeps 128 chains in a fixed order, so the bits depend on it.

## Where it runs

Rows of 2,048 values, four streams a token (one for DFlash 2). The per-layer norms are built into `hc_pack`, `moe_hc_pack` and the
`hc_down` kernels, so only these are left:

- Prompt: three times around the engram layer (4,096 rows for 1,024 tokens), and once for the last token. About 3 ms of roughly 1,700 a piece.
- One token: the same three and the output mixer, 4 rows each; the MTP block and DFlash 2 run it too.
- Checking drafts: 4 rows a token.

**Ships: `t4-keep`** (SIMD8, group 32, since 2026-12-23). The SIMD16 kernel it replaced is the variant `simd16-t8`; "shipped" in the table below is that one.

## Widths

The width must be a multiple of 128 and below 65,536 (the row's address uses 16 bits of it); the kernel ignores a remainder. Every caller is covered:
the model reader rejects 0, `Qwen4Ze` needs a multiple of 256 (which also covers checking drafts), the prompt graph exactly 2,048, the MTP prefill a
multiple of 256, `Qwen4ZeHc` and `Qwen4ZePle` a multiple of 128, and DFlash 2 exactly 2,048. Epsilon must be positive, so an all-zero row is safe.

## Variants (2026-12-23)

Median us and speed against the shipped kernel, two runs each (40 rounds for the prompt, 300 for the others). All have the shipped bits.

| variant | threads a row | registers | prompt, 4,096 rows | 4 tokens, 16 rows | 1 token, 4 rows |
|---|---:|---:|---|---|---|
| `simd16-t8`, shipped before | 8 | 128 | 989-992 | 13.7-13.8 | 13.9 |
| **`t4-keep`** | 4 | 128 | 985-988, 1.00-1.01 | 9.9, 1.39-1.40 | 8.6-8.8, 1.58-1.62 |
| `t4-keep-g256` | 4 | 256 | 969-973, 1.02 | 9.7, 1.42 | 8.8, 1.57-1.58 |
| `t8-keep` | 8 | 128 | 1,062-1,064, 0.93 | 10.1-10.2, 1.34-1.36 | 8.1, 1.72 |
| `t2-keep-g256` | 2 | 256 | 1,045-1,052, 0.95 | 11.5-11.6, 1.19 | 11.0, 1.26-1.27 |
| `t1` | 1 | 128 | 1,045, 0.95 | 18.1-18.3, 0.75-0.76 | 20.0-20.2, 0.69-0.70 |
| `t1-g256` | 1 | 256 | 1,000-1,005, 0.99 | 16.0-16.1, 0.86 | 17.0-17.2, 0.81-0.82 |
| `block` | 8 | 128 | 1,037-1,045, 0.95 | 11.1-11.2, 1.22-1.24 | 9.3-9.4, 1.49-1.51 |
| `block-grf256` | 8 | 256 | 1,027-1,038, 0.96 | 11.2, 1.22-1.23 | 9.4-9.7, 1.45-1.48 |
| `grf256` | 8 | 256 | 968-973, 1.02 | 18.5-18.6, 0.74 | 18.3-18.5, 0.75-0.76 |

- **The prompt is at the memory limit.** 64 MiB in 0.99 ms is 68 GB/s, so no shape gains more than 2 %, which is within the spread of the rounds.
- **Short runs gain from less work a thread.** Block loads need one address each instead of sixteen, and `x` stays in registers instead of being
  read twice. The threads load w before the barrier.
- **One thread a row loses** although it needs no barrier or shared memory: it reads x twice, and four rows keep only four threads busy.
- `t4-keep` is the best on balance: no loss for a prompt, and 4 to 5 us less for each short run. Such a run happens a handful of times
  a token, so that is about 0.05 % of a token of 45 ms: too little for `zero bench` to show.

The cases are `loose`, tolerance 4e-7 (the edge values and width 0 match exactly and stay strict): the CPU reference uses the exact square root, and the GPU's `math.rsqt` is not always correctly rounded. Measured over
all 16.8 million floats from 1 to 4 (two other ranges gave the same): 90.4 % are the nearest float, the rest are one float off, never more. The worst
relative error is 1.04e-7 (0.98 ulp), the average -1.7e-10, so it has no lean to either side. With the two multiplications after it, an output differs by
at most 2.3e-7 in the tests and 3.5e-7 in the 1 GB case. The limit is one float step for the root and one for each multiplication, 3 x 1.2e-7. All variants differ equally.

## A review of `t4-keep` (2026-12-23)

- **Width 0 (true, fixed).** The loop for other widths ran once even with no block, so all six new variants read and wrote one block out of bounds; the shipped
  kernel writes nothing. They now leave first. `tests/hc_norm_width0.yaml` showed it before the fix.
- **`sync.allrd` at the end of `LScale` (needed).** The y store still reads the registers that the next load of x overwrites, and waiting for that load's own
  result does not protect them. Only the store's id could be named instead; nothing else is in flight there.
- **Limited by memory at 2,048 values (true for a prompt only).** Short runs are limited by the work of a thread, which is why they gain 1.4 to 1.6 times.
- **More loads at once for 4,096 or 8,192 values (not built).** Qwen4 and DFlash 2 both use 2,048 values everywhere, and DFlash 2 refuses other widths.

## In the engine (2026-12-23)

The answers of the old and the new engine are identical: a prompt of 2,675 tokens and 160 generated ones, with NVFP4 KV greedy, sampled, with MTP
and with DFlash 2, and with f32 KV greedy. All 453 tests pass (`ze_metrics` skipped). `zero bench` was not run: the gain is too small for it.
Not compared: images, checkpoints and `zero serve`.

## Not tried

- Running the engram chain (key and query norm, `ple_gate`, convolution norm) in slices of tokens that stay in the cache. It is the only way
  past the memory limit here, and could save at most about 2 ms a prompt piece, 0.1 %.

## `banks` (2026-12-30): `variants/acc-sums` shipped

84 findings on the 2,048-value path: the sums in `r6`-`r9` shared a bank with a value they squared, and `w` lay exactly 64
registers above its `x`. The sums are now in `acc0`-`acc3`, `w` two registers higher, four rows take the scale from a copy,
and the two sums of each pair of the reduction lie in two banks. No bank finding is left; `asm-check --renamed`: 0 differ
(it now counts an FP32 accumulator as a register). Same bits in the seven tests and four bench cases; plain list, 40 rounds,
1.000x at 8, 4, 4,096 rows and 1 GB: the kernel runs at the memory limit.

## A sum computed twice (2026-12-31): `variants/no-repeated-sums` shipped

One line computed `r10` = `r17` + 4096 again while `r10` still held it. Deleted. `asm-check --renamed`: 0 differ; same bits
as before in all eleven cases. Not timed.
