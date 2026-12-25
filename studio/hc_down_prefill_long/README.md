# hc_down_prefill_long

The down projection of prompts from 128 tokens (`dpasw`). It reads the residual and the norm weights, and `hc_pack` and `moe_hc_pack` write no
packed copy from 128 tokens (since 2026-12-25). Its earlier variants (`dpasw*`) are in `studio/hc_down_prefill/`, from before it had its own name.

## Without the packed copy (2026-12-25): the gathers, not shipped

Both pack kernels sit at the memory limit (`studio/hc_pack`, `studio/moe_hc_pack`), and from 128 tokens only this kernel read their packed copy.
`residual-input` here reads the residual and the norm weights itself, so that both can leave the copy out. `hc_down_verify` and `hc_down_decode`
already read the residual. `packed-input` is the kernel that read the copy, shipped until then.

| variant | what | 1,024 tokens, this kernel |
|---|---|---:|
| `packed-input` | | 0.84-0.92 ms |
| `residual-input` | 24 gathers for the 24 block loads; each quarter of the norm weights loaded just before its multiplications | 1.03-1.23 ms |
| `residual-input-x-cached` | the residual's gathers L1 cached | 1.04-1.07 ms |
| `residual-input-x-default` | the same with the default cache setting | 1.09 ms |
| `residual-input-no-weights` | timing only: no weights, no multiplications | not measured, other programs used the GPU |

`hc_pack` + this kernel, 30-run medians, three runs each. `hc_pack` here is `no-packed-store`, which never writes the copy:

| tokens | pair with the copy | `residual-input` pair | pack / down with the copy | pack / down without |
|---:|---|---|---|---|
| 1,024 | 2.45-2.55 ms | 2.11-2.38 ms | 1.59-1.61 / 0.84-0.92 | 1.08-1.14 / 1.03-1.23 |
| 256 | 0.80-0.90 ms | 0.79-0.93 ms | | |
| 128 | 0.63-0.78 ms | 0.65-0.68 ms | | |

The timings are rough: other sessions' programs used the GPU that day. The pack kernel gained about 0.5 ms per 1,024 tokens and `residual-input`
lost 0.2 to 0.4 ms of it again. Untried there: loading the next quarter's norm weights ahead.

## Without the gathers (2026-12-25): `block-input-unpack-first`, shipped

| variant | what |
|---|---|
| `residual-input-unpack-first` | `residual-input`, with a step's matrix weights unpacked between asking for the norm weights and converting |
| `block-input` | the block loads of `packed-input` pointed at the residual, the norm weights in one block load; the rows are assembled in registers and stored with four SIMD16 messages a quarter |
| `block-input-unpack-first` | `block-input` with the same reorder; this is the shipped kernel |

`block-input` can use those loads because a quarter may be any 64 channels as long as each row of shared memory holds the same ones as before.
It takes adjacent channels (two blocks) instead of every second group of eight out of four blocks.

`hc_pack` + this kernel, us, median of 6 alternating processes of 40 runs, alone on the GPU. `hc_pack` is `no-packed-store` except in the first pair,
which writes the copy and reads it with `packed-input`.

| tokens | with the copy | `residual-input` | `block-input` | `block-input-unpack-first` |
|---:|---:|---:|---:|---:|
| 128 | 698 | 700 | 678 | 678 |
| 256 | 828 | 825 | 729 | 759 |
| 512 | 1,367 | 1,250 | 1,179 | 1,113 |
| 1,024 | 2,473 | 2,198 | 2,051 | 1,995 |

This kernel's own time:

| tokens | `packed-input` | `residual-input` | `block-input` | `block-input-unpack-first` |
|---:|---:|---:|---:|---:|
| 128 | 422 | 478 | 463 | 463 |
| 256 | 409 | 527 | 437 | 461 |
| 512 | 556 | 685 | 620 | 549 |
| 1,024 | 866 | 1,113 | 964 | 900 |

At 128 tokens the ranges overlap, so the pair is level there. `hc_pack` saves about 60, 120, 250 and 510 us at these token counts.

Bits: `check.cpp bits` for all three and `residual-input`, equal at 15 token counts from 1 to 1,024 with and without combine and tiled output, and in 6
more passes of the three new ones. `residual-input-no-weights` in their place differs in all 60 combinations. The wait, carry and pointer checks pass.

### In the model (2026-12-25)

The engine passes this kernel the residual and the norm weights from 128 tokens. Old build against new, both from 5fe86e09.

`zero bench -ctk nvfp4 -ctv nvfp4`, all experts resident, tokens/s, median of 4 alternating processes of 5 runs:

| test | old | new | range of process medians, old / new |
|---|---:|---:|---|
| pp128 | 527 | 525 | 525-533 / 522-534 |
| pp512 | 837 | 854 | 822-847 / 850-864 |
| pp1024 | 895 | 941 | 884-910 / 933-949 |
| pp2048 | 897 | 926 | 861-905 / 903-941 |
| tg128 | 22.8 | 23.0 | 22.4-23.2 / 22.8-23.3 |

The logits' bits and the saved state are the old build's in 60-80 rounds each of 8, 120, 127, 128, 129, 200, 512, 1,000, 1,144, 1,152 and 2,040
tokens. The answers are the same with f32 greedy and sampled, `--draft`, DFlash 2 and with a picture. Not run: `zero serve` and its checkpoints.
`moe_hc_pack` was not timed on its own without the copy.
