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

Every version, the shipped one included, was WRONG against the CPU reference then: see the last section.

## At the memory limit (2026-12-25): store cache settings, nothing shipped

At 1,024 tokens (`bench/m1024.yaml`) a call reads 109.5 MB and writes 67.2 MB in 2.51 ms: 70 GB/s, the limit. Only moving less data can help. It reads
the eight expert outputs, the shared expert's output and the residual once, and writes the residual and the packed copy once.

| variant | speed |
|---|---|
| `fused` | 0.994 |
| `grf256`, `grf256-stateless` | 0.969, 0.977 |
| `stores-l1-streaming` (residual and packed stores L1 streaming, L3 write-back) | 0.999 |
| `stores-l3-uncached` (the same stores past both caches) | 0.779: the bytes written double, to 134 MB |

The same bits as the shipped kernel in all of them. The store settings were not tried on `hc_pack`, which has the same stores and is at the same limit.

## Packed rows only below 128 tokens (2026-12-25): shipped

A copy without the two packed stores, the ceiling: 2.56-2.60 to 2.03-2.08 ms per 1,024 tokens (1.25-1.27x, three runs of 20), with the same bits in
the residual and the norms. The shipped kernel does that from 128 tokens, decided by the group count; its own time is not measured. From there
`hc_down_prefill_long` reads the residual: `studio/hc_down_prefill_long`. `pack-always` is the kernel that wrote the copy at every size.
Check: `hc_pack/below-128/check.cpp`.

## Against the CPU reference (2026-12-25): the gates round, the rest is exact

The cases asked for equal bits, so every version was WRONG, the kernel before today's too. Output by output, over 200 random inputs at 3 tokens, 40 at
7,680 and 4 at 1,024:

| gate and low | `x` | `packed` | `norms` |
|---|---|---|---|
| 0, so both gates are exact | the reference's bits | the reference's bits | within one float (1.2e-7) |
| noise | off by up to 1.5e-5 | up to 6.1e-5 | up to 3.7e-7 relative |

All of it comes from the two gates: the GPU's `exp` rounds differently, and the kernel multiplies by a reciprocal where the reference divides. So:

- `tests/moe_hc_pack-gate-one.yaml` (`x`): exact.
- `tests/moe_hc_pack-norms.yaml`: `tolerance: 1.2e-7`.
- `tests/moe_hc_pack.yaml` and `bench/`: `tolerance: 4e-7`, `absolute: 8e-6`. `x` needed 3.7e-6 (3 tokens), 7.4e-6 (7,680) and 6.4e-6 (1,024) beside 4e-7.

Wrong kernels in the shipped one's place: another expert's route weight on 1 channel in 16, and the injection's 2.0 as 2.000001, are WRONG in all five
cases. Two experts added in the other order on 1 channel in 16 are WRONG only in the gate-one and norms cases: the limits of the gated cases miss it.

## No packed copy at any count (2026-12-26): shipped

The same change as in `hc_pack`, with its bits and timings (`studio/hc_pack/README.md`). `shipped-copy-below-128` is the kernel before.

## The `asm-check --report` findings (2026-12-29): `banks-gates-ahead` shipped

| variant | change on top of the one before |
|---|---|
| `banks` | registers renamed (`--renamed` proves it): the sum at r83:r98, route weights also in r80, so that no `mad` collides |
| `banks-fused` | EU fusion on |
| `banks-gates` | the four stream gates loaded and computed once, in SIMD4, before the loop |
| `banks-gates-unfused` | fusion off again |
| `banks-gates-ahead` | each stream's residual rows asked for one round early (r64:r79), the loop unrolled twice |
| `banks-gates-ahead-loads-l1-uncached` | the residual loads past L1 |

Time against the kernel before, a plain list of 40 layers (`timing/variants.cpp`), two runs each; above 1 is faster:

| tokens | 1-4 | 8 | 16-32 | 128-1,024 |
|---|---|---|---|---|
| `banks` | 1.00-1.02 | 1.00-1.02 | 1.00 | 1.00-1.01 |
| `banks-fused` | 0.98-1.00 | 1.00 | 1.00-1.03 | 0.98-1.00 |
| `banks-gates` | 1.05-1.10 | 1.07 | 1.01-1.04 | 0.98-1.00 |
| `banks-gates-unfused` | 1.05-1.07 | 1.03-1.07 | 1.01-1.02 | 1.00 |
| `banks-gates-ahead` | 1.14-1.18 | 1.03-1.05 | 1.00-1.01 | 0.99-1.01 |
| `...-loads-l1-uncached` | 1.14-1.16 | 0.99 | 0.93-0.94 | 0.99-1.00 |

A second copy of the base in the same runs read 0.99-1.03. The fusion loss at 128-1,024 tokens showed in both fused variants,
so fusion stays off and that finding stays. The L1 bypass shows one run.

Proof of the shipped one: residual, norms and the untouched packed buffer bit for bit at 1-1,024 tokens (ordinary values, both gate
clamps, specials); `SOAK=700`: 112,000 dispatches at 1-32 tokens with `moe_sum` beside each and no barrier, none differs;
`qwen4_ze_hc_tiled_test`, the 4 GiB boundary sweep (`studio/moe_sum/timing/boundary.cpp`), the three `tests/` cases, `ctest` 595/595.
Not run: a soak in the model, `zero bench`.

Findings left, and why:

- `fusion`: measured above.
- `edges`: the predicated load is the last stream's, which has no next one to ask for.
- `lines`: four threads store the token's four norms, one float each, once.
- `cache`: the store settings are above (2026-12-25), the load setting is the last row of the table.
- `stall`: once a thread, in straight code.
