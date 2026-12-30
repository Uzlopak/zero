# hc_up_mix_batch16 and hc_up_mix_gdn

Both kernels share the same loop: 32 tokens x 64 channels a group, 288 `mad`s per eight activations and stream. All findings hold for both.
`sums-in-acc` went to `shaders/` on 2026-12-23. The kernels it replaced are the variants `shipped-sums-in-registers`;
"shipped" in the numbers below means those old kernels.

## Next token loaded ahead (2026-12-24, both): `loads-in-step` replaced

After the products a thread mixes its 32 tokens one by one. Each token loaded its four residual rows and norms and waited for them in the same step. Now a token loads
the next one's as soon as it has read its own, into the same registers. The last token loads nothing. Same bits. Speed over five runs (batch16) and
two (gdn) of 20-40 rounds, 16 weight matrices, order swapped every round; an unchanged copy varies 0.990-1.004x (gdn 0.984-1.002x):

| Tokens | batch16 | gdn |
|---:|---:|---:|
| 1,024 | 1.006-1.014x | 1.006-1.015x |
| 512 | 1.015-1.025x | 1.032-1.043x |
| 256 | 1.019-1.032x | 1.027-1.032x |
| 64 and fewer | 1.001-1.006x | 1.001-1.003x |

Both also return at once for width 0 (not run). Not measured in the model. What else was tried on batch16:

- `wide-moves`: the 64 sums are cleared and copied two registers at a time. 0.999-1.002x, single outliers of 1.008x and 1.032x.
- Without the copy of `r128`-`r191` to `r192`-`r255` (wrong results): 0.996-1.003x. Avoiding it cannot gain anything.
- Without the weight unpack, 240 instructions (wrong results): 1.01-1.07x. That is the most any faster unpack could give.
- A throwaway copy without the token loads hung the GPU, cause not found.

## Output past the caches (2026-12-25, batch16): `stores-uncached` is faster, not shipped yet

A thread stores 32 bytes of `mixed` a token, half a cache line. With the store's descriptor `0x2200B704` changed to `0x2202B704` (not cached, in L1 nor
L3) the kernel is faster and the bits are the same. Speed against shipped, two runs each, alone on the GPU:

| Tokens | 64 | 256 | 1,024 |
|---|---:|---:|---:|
| `stores-uncached` | 1.037 | 1.048-1.051 | 1.014-1.022 |
| `stores-streamed` (`0x220CB704`) | | 0.999-1.000 | 1.002-1.004 |
| `stores-past-l1` (`0x2204B704`) | 1.000-1.003 | 0.999-1.001 | 1.002-1.003 |

The reader pays nothing for it: in `bench/chain-m256.yaml` and `chain-m1024.yaml`, which run `f16_pack_tiled` over all of `mixed` behind it, the reader
takes 63 us and 235-241 us either way (`--kernels` with each build, three runs each). Not measured with `zero bench`.

On `hc_up_mix_gdn`, whose stores are 16 bytes into `x16` and `x16lo`, the same change is slower (0.92-0.96x at 1,024 tokens, 1.00x at 256), and
`stores-streamed` gives nothing.

## Activations in tiles (2026-12-24, batch16)

`hc_up_mix_batch16` read the 256 activations of a token as rows, eight tokens per message from eight separate places. It now reads
tiles of eight tokens, value `i` of token `t` at float `(t / 8) * 8 * xstride + i * 8 + t % 8`, with one 256-byte block message. `hc_up_mix_gdn` has
done so since 2026-12-23. `hc_down_prefill` writes the tiles (`tiled = 1`) into `block`, which is idle at that point, so no memory is added.

A copy without any activation loads was only 6 % faster at 1,024 tokens, so that was the most this could give; the block message gets about 5 %.
Same bits as the old kernel on the old order: 8 to 1,024 tokens, 20 runs each. Loop of dispatches, ms, two runs:

| Tokens | old | tiles |
|---:|---:|---:|
| 1,024 | 1.362 / 1.331 | 1.292 / 1.275 (1.05x / 1.04x) |
| 512 | 0.718 / 0.716 | 0.689 / 0.687 (1.04x) |
| 256 | 0.386 / 0.386 | 0.369 / 0.368 (1.05x) |
| 64 | 0.100 / 0.104 | 0.098 / 0.101 (1.02x / 1.03x) |
| 8 to 24 | 0.052-0.060 | 0.053-0.060 (0.95-1.00x) |

Timed again with memory as in the engine (one large allocation, 16 different weight matrices), three runs: 1.04x at 1,024 tokens, 1.02-1.04x at 512,
1.04-1.05x at 256, 1.03x at 64.

- A piece of exactly 8 tokens still goes to `hc_up_mix_batch` (0.026 ms against 0.052).
- Pieces that end in 8 extra tokens (40, 72, ...) no longer take a second dispatch for them. That costs 6 % at 40 tokens, 4 % at 72 and nothing at 136.
- The compiled `.cl` (16 tokens x 32 channels a group, 128 threads) is up to 1.8x faster at 8 and 16 tokens and 1.2-1.4x at 24 and 40, but slower at 1,024. Not followed up.
- It runs 50 times per 1,024 tokens. In the model it was measured only together with the Q8_0 tiles: `studio/q8_xmx_a16/README.md`.

The variants below read rows and are in `studio/_archive/hc_up_mix_batch16/variants/`; the kernel replaced here is `scattered-activations`.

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

## Shipped (2026-12-25)

`stores-uncached` is now the kernel in `shaders/`; the one it replaced is `variants/shipped-stores-l1`. In the model the logits
equal the old kernel's at prompts of 200, 1,000, 1,048 and 2,040 tokens with NVFP4 (200 and 1,048 with f32 too).

## Short prompt pieces (2026-12-25): the `.cl` build ships as `hc_up_mix_short`

This kernel does 32 tokens a group, so a short piece computes up to twice its rows. The `.cl` baseline does 16 tokens and
32 channels. `check.cpp`, 40 layers with their own weights, us a layer, same bits:

| tokens | 16 | 24 | 32 | 40 | 48 | 56 | 64 | 128 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| this kernel | 82 | 83 | 83 | 132 | 132 | 130 | 136 | 213 |
| `.cl` build | 60 | 84 | 78 | 116 | 118 | 137 | 148 | 244 |
| speed | 1.38 | 0.99 | 1.07 | 1.13 | 1.12 | 0.95 | 0.92 | 0.88 |

So the prompt path records `hc_up_mix_short` below 49 tokens and this kernel from 49 on.

## `banks` (2026-12-29): shipped, `banks` findings of `asm-check --report`

The token tail's eight `mad`s on odd registers read three odd ones. `r50`/`r51` and `r52`/`r53` (the rounded exponents) swap, so
every such `mad` reads both parities. 18 lines, same bits (`tests/`), level on the plain list (0.997-1.003, `bench/`).

16 collisions stay. Each decoded weight row (`r30`) feeds 32 sums, `r128`-`r159` or `r160`-`r191`, which cover every bank, and the tail
reads the sums through `a0`, so they cannot leave their block. A second copy of `r30` would cost a `mov` a decode for two `mad`s.
`asm-check --renamed` does not follow `a0`: a variant that moved four sums passed it and was wrong.

## `byte-offset-convert` (2026-12-29): wrong results

The decode copies bytes 1-3 of each dword into place before it converts them, 6 `mov`s a section. This variant converts straight from
`r2.1<4;1,0>:b` to `:f`. It is wrong by 9.5 (shipped: 1.4e-6): the subregister offset of a packed byte source is ignored with an `:f`
destination too, as the probes showed for `:hf`. So the copies stay.

## Can `hc_up_mix_short` go? (2026-12-30): no

The shipped `hc_up_mix_short` against the shipped hand-written kernel, 40 layers with their own weights, two runs, same bits. Time of
this kernel over time of the short one (above 1: the short one is faster):

| tokens | 16 | 24 | 32 | 40 | 48 | 56 | 64 | 128 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2026-12-25 | 1.38 | 0.99 | 1.07 | 1.13 | 1.12 | 0.95 | 0.92 | 0.88 |
| 2026-12-30 | 1.30-1.32 | 1.01 | 1.04-1.05 | 1.11 | 1.09-1.10 | 0.89-0.90 | 0.88-0.90 | 0.85-0.86 |

The switch at 49 tokens still holds. Its 196 `banks` findings of `asm-check --report` need a hand-written kernel of 16 tokens a group.
