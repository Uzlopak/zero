# attn_full_prefill_nvfp4

Full attention of a prompt slice, from query to gated Q16 tiles. It replaces `attn_g8_nvfp4` + `attn_merge_q16_compact`, which pass
1,032 bytes a token, head and 64 keys through memory (`studio/attn_g8_nvfp4/README.md`: 134 MB for the last 256 of 2,048 tokens).

`rows-ahead-tight` is in `shaders/`: `two-pass` with the two changes of the last section. The prompt path takes it with NVFP4 keys and values, in chunks of 32 tokens or more, while dense attention sees at
most 2,048 keys. In the model: see the end.

Variant `two-pass`, written by hand, SIMD8, 256 registers, 32 KB SLM, eight tokens a group:

1. All keys: a group unpacks 64 rows once into SLM, each thread scores four heads of a token and stores their softmax weights (32 KB a thread).
2. The highest peak is known now, so every chunk's factor and the total mass are too.
3. All values: sixteen channels of four heads at a time in `acc0`-`acc7`, then times the chunk's factor into the result in registers.
4. Gate, scale and Q16 tiles.

Every sum adds in the order of the old pair, so the bits are the same.

Limits: at most 2,048 visible keys (one chunk a run) and a multiple of eight tokens. The old pair stays for other shapes, split caches, two
prompts in one chunk and vision; sparse attention and MTP have their own kernels. `weights` needs 33 KB for four heads of a token; the engine's `partials` buffer is large enough.

## Measured (2026-12-24, `check.cpp`, GPU ms, median of 30-40)

| Positions (256 tokens) | Old pair | two-pass | |
|---|---:|---:|---:|
| 0-255 | 0.79 | 0.44 | 1.81x |
| 256-511 | 1.92 | 0.91 | 2.11x |
| 768-1,023 | 4.15 | 1.83 | 2.27x |
| 1,024-1,279 | 5.25 | 2.27 | 2.32x |
| 1,280-1,535 | 6.52 | 2.71 | 2.40x |
| 1,792-2,047 | 8.83 | 3.66 | 2.42x |

Small slices, median of 200, new against old at first positions 0 / 256 / 1,000 / 1,900:

| Tokens | 0 | 256 | 1,000 | 1,900 |
|---|---:|---:|---:|---:|
| 8 | 1.00x | 0.61x | 0.52x | 0.49x |
| 16 | 1.16x | 0.88x | 0.96x | 0.96x |
| 32 | 1.40x | 1.70x | 1.69x | 1.72x |
| 64 | 1.44x | 1.94x | 2.08x | 2.56x |
| 128 | 1.70x | 2.09x | 2.34x | 2.41x |

So the engine keeps the old pair below 32 tokens.
Bits: all output words equal in ten shapes, five of them repeated twelve times in fresh processes.

A value row past a token's own keys still enters with weight 0. That changes nothing unless the row holds NaN.

## In the model (2026-12-24, `zero bench`, NVFP4, experts resident, old new new old, 5 runs each, tokens/s)

| Prompt | Old pair | two-pass | |
|---|---:|---:|---:|
| 256 | 651.6 | 659.2 | +1.2 %, close to the noise |
| 512 | 737.6 | 750.9 | +1.8 % |
| 1,024 | 760.1 | 793.5 | +4.4 % |
| 2,048 | 719.1 | 806.0 | +12.1 % |

Generation (23.0 / 23.1) and MTP did not change. Text and saved state (`--prompt-cache`) were byte-identical for prompts of 60, 226, 752, 1,491,
2,140 and 3,702 tokens.

## After a review (2026-12-24)

GPU ms, 256 tokens, median of three processes with 40-60 rounds each:

| First position | two-pass | rows-ahead | rows-ahead-tight |
|---|---:|---:|---:|
| 256 | 0.91 | 0.90 | 0.89 |
| 768 | 1.82 | 1.79 | 1.78 |
| 1,792 | 3.70 | 3.59 | 3.57 |
| 1,000 (32 tokens) | 0.72 | 0.69 | 0.68 |

- `rows-ahead`: the next cache row is asked for as soon as the current one has been read, not after it has been unpacked and stored.
- `tight-waits`, `-tight`: `tighten_waits.py`. Alone 0-0.5 %, on top of `rows-ahead` 0.5-1 %.
  - The script first dropped one wait too many: the step of the score pointer `a0.4` ran before the float write through it, and a score landed in the
    wrong slot. In the model 12 of 80 prompts of 2,048 tokens came out wrong; alone the kernel was right in 13,600 rounds. With the wait back, 630
    prompts of 40 to 2,048 tokens were right. The times above are from before that fix. `scripts/check_ze_pointer.sh` finds the mistake.
- `{F@7}` on the sums in `acc0`-`acc7` costs nothing: a copy without them took the same time. Sixteen sums instead of eight would also change
  the order of additions, or read three registers an instruction.
- No `sync.allwr` before the end message: stores return nothing to wait for, `sync.allrd` covers their registers, and the barrier between kernels
  makes them visible.
- `zero bench` above was run with `two-pass`.

## Four tokens a group (2026-12-24)

`four-tokens` gives a thread two heads of a token instead of four, so 64 tokens fill the GPU and not 128. Same bits (48 runs in fresh processes, 0 bad);
`check` takes the group size as its last argument. GPU ms, median of three processes, eight tokens a group / four / `attn_qsa_prefill_nvfp4`:

| Tokens | at 256 | at 1,000 | at 1,700 |
|---:|---:|---:|---:|
| 8 | 0.20 / 0.14 / 0.10 | 0.66 / 0.45 / 0.14 | 1.09 / 0.74 / 0.24 |
| 16 | 0.21 / 0.14 / 0.13 | 0.68 / 0.44 / 0.19 | 1.12 / 0.73 / 0.34 |
| 24 | 0.21 / 0.15 / 0.19 | 0.66 / 0.46 / 0.29 | 1.10 / 0.75 / 0.50 |
| 32 | 0.21 / 0.16 / 0.23 | 0.68 / 0.48 / 0.37 | 1.19 / 0.79 / 0.63 |
| 48 | 0.23 / 0.19 / 0.34 | 0.72 / 0.56 / 0.53 | 1.18 / 0.93 / 0.91 |
| 64 | 0.26 / 0.24 / 0.45 | 0.75 / 0.70 / 0.72 | 1.21 / 1.11 / 1.18 |
| 128 | 0.45 / 0.49 / 0.88 | 1.14 / 1.31 / 1.47 | 1.80 / 2.18 / 2.22 |
| 256 | 0.89 / 1.02 / 1.74 | 2.28 / 2.63 / 3.27 | 3.40 / 4.03 / 4.33 |

It is best from 24 to 64 tokens near the start and at 56-64 tokens further on, by at most 0.1 ms a layer over the better of the other two: about 1 ms a piece. Not in the
engine. With a full GPU half the tokens share an unpacked row, which costs 15-19 %.

Two tokens a group: not built. From the 256-token times at 1,700 (3.40 with eight, 4.03 with four) it would need about 5.3 ms there, or 0.66 for 32 tokens, where the
sparse kernel takes 0.63.

## `asm-check --report` findings (2026-12-30): `findings` shipped

The six `banks` collisions are gone, with the same bits and the same time (four alternating runs of 60 rounds at 64, 128,
256 and 1,024 tokens: equal to 0.01 ms). They sat in code that runs once a chunk or once a quarter of the gates, so no
gain was expected.

- The head loop's 64 scores moved from `r228`-`r235` to `r229`-`r236`: from an odd register the two halves of a 16-lane
  one lie in different bank pairs. The maximum pairs (1st, 3rd) and (2nd, 4th), which keeps its first and last operand.
- The chunk factor moved from `r14` to `r48`, off the bank pair of the running mass.
- The block's largest value gathers in `r193`-`r194`.

`asm-check --renamed` reports six differences. They come from the path "key pass, then `LValues`", which no thread takes:
the key pass jumps past the loads (`LUnpacked`) and also does not jump to `LValues`, on two different compares of one value.

Left: three `latency` notes. The peaks and factors are read by the next instruction, the value rows behind a barrier are
waited for only after it, and the first row of a chunk is asked for when its address is first known. `indirect` (the
scores and sums are addressed through `a0`) and `tokens` (waits that hold on every route a thread can take) stay.

## `one-scale-multiply` (2026-12-31): level, shipped for the arithmetic

The unpacking's two FP16 multiplies (2^14, then the scale) made one, with the query and the weights times 2^8, as shipped in
`attn_qsa_prefill_nvfp4` (1.02x there). Same words as the old pair (`check.cpp`: 0-255, 1,000-1,063, 1,900-2,027, 0-7, 512-1,535,
300-347). Three rounds in turns with the shipped kernel and an unchanged copy, 30 times each: level from 8 to 1,024 tokens.
Shipped: it runs 112 fewer instructions for every chunk of 64 keys a thread handles (about 0.4 %), too few to show in time. ctest 599/599.
