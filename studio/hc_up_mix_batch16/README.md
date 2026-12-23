# hc_up_mix_batch16 and hc_up_mix_pack16

Both kernels share the same loop: 32 tokens x 64 channels a group, 288 `mad`s per eight activations and stream. All findings hold for both.
The winner is in `shaders/` since 2026-12-23, so it runs as `shipped`. The kernels it replaced are the variants `shipped-sums-in-registers`;
"shipped" in the numbers below means those old kernels.

## Winner: `sums-in-acc`

The 32 partial sums lay in registers, so each `mad` read three different registers. Now eight tokens at a time are summed in `acc0`-`acc7`,
in the same order for each token. The weights moved to `r80`-`r87`, which the sums no longer need and which collide with no activation.
Same bits, grid and arguments.

Hidden 2,048, 260-float rows, ms:

| Tokens | batch16 shipped | `sums-in-acc` | pack16 shipped | `sums-in-acc` |
|---:|---:|---:|---:|---:|
| 1,024 | 1.485 | 1.363 (1.09x) | 1.520 | 1.413 (1.07x) |
| 256 | 0.439 | 0.412 (1.07x) | 0.455 | 0.427 (1.06x) |
| 64 | 0.148 | 0.141 (1.06x) | 0.150 | 0.142 (1.05x) |

In the model, together with the new `hc_down_prefill` (`zero bench`, 2,048 tokens, nvfp4, all experts resident, four runs of six a side, alternating):
631.7 to 637.1 tokens/s on average, +0.9 %. Every new run was ahead of every old one (635.0 the best old mean, 636.5 the worst new). A 1,963-token
prompt left the same saved state, byte for byte, and gave the same 96 tokens. f32 and MTP were not run on the model.

## Waits (2026-12-23)

About 140 instructions of each kernel, most of them in the weight unpack, waited for everything before them (`{A@1}`). Each now waits only for the
registers it uses. The old waits are the variant `full-waits`. Same bits: the test case and 64 tokens, 25 runs each, and 256 and 1,024 tokens.
Medians in ms; an unchanged copy timed beside them stayed within 0.3 % of the old kernel.

| Tokens | batch16 `full-waits` | shipped | pack16 `full-waits` | shipped |
|---:|---:|---:|---:|---:|
| 1,024 | 1.388 | 1.366 (1.025x) | 1.415 | 1.389 (1.028x) |
| 256 | 0.410 | 0.398 (1.035x) | 0.421 | 0.407 (1.032x) |
| 64 | 0.139 | 0.136 (1.025x) | 0.141 | 0.138 (1.020x) |

Not measured in the model. The same change was tried on 17 other kernels, see the `tune-kernel` skill.

## What lost

- `sums-in-acc-uncompacted`: the same without `{Compacted}` on the new instructions, 68 KB of `.bin` instead of 50. 0.88-0.99x.
- `uncompacted`: the shipped kernel without its tags. 0.87-0.91x. Code size alone costs that much here.
- `weights-xor5`: only the weights renamed (`j ^ 5`). 1.00-1.01x, within noise.

## Bits

All variants give the shipped bits in the test case (10 runs) and at 64, 256 and 1,024 tokens. `WRONG` stands beside every variant and the
shipped kernel alike: they differ from the CPU reference by the same amount. Where that comes from is not investigated.
