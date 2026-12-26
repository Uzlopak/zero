# hc_down_prefill_xmx: short prompts on the matrix unit, with long's bits

The prompt kernel below 128 tokens with `hc_down_prefill_long`'s order of additions, so that with an NVFP4 cache a prompt gives the bits of
generation at every length. Companions: `studio/hc_down_decode_xmx` (one token) and `studio/hc_down_verify_xmx` (MTP check), which this one is built
from.

## State

`variants/token-block` gives `hc_down_prefill_long`'s bits: `check.cpp`, 112 runs on 4 inputs at 1, 8, 16, 24, 40, 64 and 120 tokens, into `y` and in
tiles, no rank or gate row differs and nothing else is written. No studio cases yet, and not run in the model.

It takes long's arguments, so it reads the residual and no packed copy is needed for it. Grid `{17, (count + 7) / 8}`, groups of 128, weights and
scales in the interleaved order of `check.cpp`'s `interleave()`.

    check KERNELS_DIR NEW.bin [ROUNDS]

## How it works

The MTP check's kernel with a block of up to eight tokens a group, the norms read from the buffer that `hc_pack` or `moe_hc_pack` writes, and
`hc_down_prefill`'s two output layouts.

## Time (2026-12-26)

us a dispatch, range of three runs' medians, 160 rounds, eight weight matrices in turn, load average 3.6-4.5.

| tokens | `hc_down_prefill` | this kernel |
|---:|---:|---:|
| 8 | 57-63 | 55-61 |
| 16 | 70-76 | 76-84 |
| 32 | 107-131 | 119-144 |
| 64 | 189-195 | 222-228 |
| 120 | 207-235 | 263-300 |

`hc_down_prefill` also needs the packed copy of x*w, whose writing is not counted here. The engine runs 80 of these a piece of a prompt, so the gap
is about 2.6 ms a piece of 64 tokens and 4.4 ms at 120.

Not tried: more than eight tokens a group. Each block reads all the weights again (from the L2 cache); long reads them once for 32 tokens.

## Traps

- The token count is a multiple of 8 in the engine; one token goes to `hc_down_decode`. `hc_down_prefill` hangs the GPU with one token: a timing
  loop here did that three times before the count was taken out.

## Shipped (2026-12-26)

`variants/token-block-scales-as-before` is `hc_down_prefill` in `shaders/`: the same kernel with the scales read row by row, as the long kernel reads
them, so that one buffer serves all four `hc_down` kernels. Its bits are checked by `hc_tiled_test` against the one-token and the long kernel. The
times above are of `token-block`; the shipped one has not been timed. `check.cpp` needs the kernels from before the change in `KERNELS_DIR`
(`studio/_archive/hc_down_prefill_old`, `hc_down_prefill_long_old`).

With an FP32 cache a prompt never gave generation's bits, and this change moved short prompts further from them in the model: at 40 tokens by up to
0.76 in the logits (0.002 before), while one-token decoding moved by 0.000005. It is not this kernel's doing: an engine built to give every length to
`hc_down_prefill_long` gave logits bit-identical to the shipped one at 40 to 1,000 tokens. Short f32 prompts now do what prompts of 128+ tokens have
done since 73d3a6c0 (those were 0.44-1.12 off one-token decoding before and after). Not measured: which is closer to the CPU reference.
