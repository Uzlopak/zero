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

### Against the CPU reference (2026-12-25): slightly less precise, which the KL does not show

Against the exact result this kernel is a little worse than `hc_down_prefill`: rank rows 1.47-1.61e-7 against 1.2-1.4e-7 rms, gate rows 1.1-1.7e-7
against 1.0-1.35e-7 (`studio/hc_down_prefill`, `compare/exact.cpp`; still this kernel's bits). Where the difference comes from is in the next
section but one. The KL below does not tell the two kernels apart: which is closer at a length depends on which side of a near tie each lands.

The matrix unit rounds the last digits differently. `.claude/skills/tune-kernel/reference_kl.cpp` gave prompts in one call of 128 to 256 tokens (17 lengths
of each of two texts), once with the engine as built and once with a copy whose `long_from` never applies and whose pack kernels always write the copy.
Mean KL from the FP32 CPU reference with the same cache:

| cache | text | this kernel | `hc_down_prefill` | this kernel closer at |
|---|---|---:|---:|---:|
| FP32 | `prompts/prefill570.txt` | 1.4e-7 | 9.1e-4 | 15 of 17 |
| FP32 | `docs/mmproj.md` | 3.9e-3 | 6.5e-3 | 12 of 17 |
| NVFP4 | `prompts/prefill570.txt` | 3.8e-3 | 2.9e-3 | 7 of 17 |
| NVFP4 | `docs/mmproj.md` | 1.8e-2 | 2.2e-2 | 9 of 17 |

A few lengths carry most of each mean (near ties between experts). For scale, the NVFP4 cache format alone costs 2.1e-2 and 3.9e-2 on these texts.

With an NVFP4 cache, prompts from 128 tokens no longer give generating's bits: 0 of 34 lengths here, 34 of 34 with `hc_down_prefill`. The top token
differed from generating's at 1 of the 34. Longer than 256 tokens was not compared.

## Precision: where the extra rounding comes from (2026-12-25)

`compare/precision.cpp` redoes the arithmetic on the CPU and changes one source of error at a time. That this arithmetic is the kernel's was checked
with `compare/bits.cpp` (64 tokens, 20 runs, no value differs) and by the studio's gate case. rms error of the row sums against the exact result,
512 tokens:

| order of the arithmetic | rank rows | gate rows |
|---|---:|---:|
| `hc_down_prefill` (short) | 1.19e-7 | 1.17e-7 |
| this kernel | 1.45e-7 | 1.28e-7 |
| partial sums every chunk | 1.39e-7 | 1.28e-7 |
| partial sums every 2 chunks | 1.30e-7 | 1.28e-7 |
| (b) the norm's mantissa applied where a partial sum is added | 1.42e-7 | 1.27e-7 |
| (b), every 2 chunks | 1.26e-7 | 1.27e-7 |
| (b), every 2 chunks, gate sums anew every 8 chunks | 1.26e-7 | 1.04e-7 |
| an input's FP16 rounding error kept exact (not possible for free) | 1.38e-7 | 1.15e-7 |
| a block's dot product rounded once (not possible for free) | 1.40e-7 | 1.24e-7 |

- Most of the rank rows' extra error is how many additions run in a row, not the FP16 split or the matrix unit.
- (b): an input takes only the power of two of `norm * 32`, so it is rounded once less.
- Not built: (b), and the gate sums starting anew (which needs 8 more registers).

`partials-every-2/`: the flush at every second chunk, three lines of the shipped kernel. Its bits are this arithmetic's (`bits.cpp`, 64 tokens,
20 runs). Outputs on the GPU against the exact result, 512 tokens: rank rows 1.62e-7 to 1.50e-7 rms, worst 2.3e-6 to 1.7e-6 (of the rms value); gate
rows unchanged. It flushes 16 times instead of 8 and costs nothing measurable: 0.99x (0.96-1.03) at 128, 256 and 1,024 tokens, 20 studio rounds alone
on the GPU. At 128 tokens it matches its CPU arithmetic bit for bit (20 runs, rank, gate and past the end). The studio cases showed it `WRONG` (2.5e-3
at 128, 4.9e-3 at 1,024) because `reference/` states the shipped order and the tolerance is relative on rows that nearly cancel. So it lies outside
`variants/`: no case runs it, and `bits.cpp` takes it from a copy assembled by hand (`ocloc asm -file hc_down_prefill_long.bin -dump COPY -device arl-h`).

Studio cases since this day: `reference/` states the arithmetic; `tests/` has 40, 36 and 1 tokens and the gate rows alone (exact), `bench/` 128, 256
and 1,024. The variants that read the residual run in them; `packed-input` and `residual-input-no-weights` stay `BROKEN`.

### At few tokens (2026-12-25): not a replacement for the short and decode kernels

`hc_pack` + down kernel at the engine's shapes, us, medians of 160 runs, two processes, alone on the GPU, eight weight matrices in turn. "Now" is
`hc_down_prefill` with the copy, and `hc_down_decode` alone at one token.

| tokens | now | this kernel |
|---:|---:|---:|
| 1 | 38 | 174-193 |
| 8 | 68-72 | 178-195 |
| 16 | 90-92 | 198-205 |
| 32 | 130 | 293-294 |
| 64 | 204-217 | 284-285 |
| 128 | 283 | 315-316 |

Off a multiple of 8 it also skips its partial sums, so one token would get other bits than a long prompt, and less precise ones (3.3e-7). Using one
rounding everywhere needs a version of this arithmetic made for few tokens.

## Weights in interleaved order (2026-12-26): same bits, about level

`weights-interleaved/` (its own folder, as it needs the words repacked): rows 8t..8t+7 take turns every 32 bytes, so a message reads 256 adjacent
bytes. It is for the other `hc_down` kernels, which are to be moved onto the matrix unit and use that order (`studio/hc_down_verify_xmx`,
`studio/hc_down_decode_xmx`): one order in memory has to serve them all. `check.cpp`: 1.5 million values at 8, 40, 128, 256 and 1,024 tokens, tiled
and not, none differ, nothing past the end.

Medians in us, range of three runs, alone on the GPU, eight weight matrices in turn:

| tokens | shipped | interleaved |
|---:|---:|---:|
| 8 | 176-216 | 146-184 |
| 40 | 180-184 | 178-183 |
| 128 | 253-258 | 255-257 |
| 256 | 276-277 | 287-288 |
| 1,024 | 709-712 | 701-705 |

Level at 40 and 128, 4 % slower at 256 in all three runs, about 1 % faster at 1,024. The loss at 256 is open.

`weights-interleaved-64/`: pieces of 64 bytes a row instead of 32, to see whether the loss at 256 goes. Same bits
(`check ... 0 64`, 1.5 million values). Slower than 32-byte pieces in all nine comparisons (128, 256 and 1,024 tokens, three runs run in turn), by
2-14 %. The loss at 256 stays, and 32 bytes is the order to use.

`weights-interleaved/` is `hc_down_prefill_long` in `shaders/` since 2026-12-26 (words interleaved, scales as before), and the kernels below 128
tokens, decode and the MTP check now add in its order. The variants of before read the words row by row and are in
`studio/_archive/hc_down_prefill_long_old`; the check programs here need the kernels from there too.

## `dpas-macro` (2026-12-26): no difference

`{Atomic}` on the four pairs of `dpas.8x4` for the gate rows, which read the same operand. Same bits. 20 rounds: 1.00x at 128 tokens, 1.01x
(1.00-1.01) at 256. Not shipped. The `dpasw` chains of the main loop read different operands and were left alone.

## `scale-copies` (2026-12-29): not shipped, a `banks` finding of `asm-check --report`

In the four tiles of a step the sum, the term and the row scale of half the `mad`s were all odd or all even. The two scales of a step are
copied into `r195` and `r196`, the other parity, and every second `mad` reads the copy: three of one parity 24 to 4, clocks lost 36 to 23 a pass.
`--renamed`: the same values reach every message. Same bits. The studio's timed list said 1.00x, but on the plain list (`ze_studio --plain`),
as the engine records it, the variant is 0.4-0.6 % slower at 128 and 256 tokens (101 rounds, twice) and level at 1,024.

Left: sum and term registers 128 or 160 apart (`dpas` fixes where its results lie) and the scale `mul`s of the converted quarter.
