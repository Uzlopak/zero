# hc_down_verify_xmx: the MTP check's tokens on the matrix unit, with long's bits

The MTP check's kernel (`m` <= 8 tokens) with `hc_down_prefill_long`'s order of additions, so that with an NVFP4 cache a draft is checked with
the bits a prompt gives. Companion of `studio/hc_down_decode_xmx`, which has the background.

## State

`variants/token-block` gives every token the bits of long's token of eight and `hc_down_decode`'s norms: `check.cpp`, 768 runs on 24 inputs, `m` from
1 to 8, 260 rows and the head's 256, no rank row, gate row or norm differs and nothing is written past the end. No studio cases yet, and not run in
the model.

It takes `hc_down_verify`'s arguments. Grid `{17,1,1}` (`{16,1,1}` for 256 rows), groups of 128, weights and scales in the interleaved order of
`check.cpp`'s `interleave()`.

    check KERNELS_DIR NEW.bin [ROUNDS [WORDS SCALES]]     # pieces of a row in bytes, default 32 2; SCALES 0: not interleaved

## How it works

- `dpasw`: threads 2p and 2p + 1 share the activations of eight tokens. Thread 2p converts the tokens 0, 2, 4, 6 (result rows 0-3), thread
  2p + 1 the tokens 1, 3, 5, 7 (rows 4-7), so both loop `(m + 1) / 2` times. A token past `m` repeats the last one.
- Each thread has 8 weight rows and long's partial sum `p` of them (1,024 channels), 8 sum registers, one a token.
- A step's last round asks for the next step's first `x`, so every `x` load is one round ahead.
- The norms come first, token by token, in `hc_down_decode`'s order, then one barrier.
- At the end thread t adds the eight partial sums of token `min(t / 2, m - 1)` for its own rows.

## Found on the way

The first run was wrong in every row, with every norm right: the odd steps still loaded weights into `r100` and `r108`, the old kernel's staging
registers, which had become `dpas` sums. The wait, pointer and carry checks all passed it.

## Time (2026-12-26)

Faster than the shipped `hc_down_verify` at every `m`. us a dispatch, range of three runs' medians, 160 rounds, eight weight matrices in turn, alone
on a quiet machine (load 0.4-2). This kernel reads the weights in interleaved order and the shipped one in today's, so part of the gain may be the
order.

| m | `hc_down_verify` | this kernel |
|---:|---:|---:|
| 1 | 54.6-60.5 | 44.6-48.0 |
| 2 | 52.3-56.7 | 45.8-48.2 |
| 4 | 63.9-67.3 | 53.9-55.7 |
| 8 | 88.0-94.7 | 69.0-71.9 |

## Scales as before

`variants/token-block-scales-as-before` leaves the scales where they are and only needs the words repacked. Same bits (`check ... 0 32 0`, the same
768 runs). No difference seen in time: over three runs in turn with the interleaved scales it was 9 % slower to 20 % faster, with no direction, which
is the machine's own swing.

## Shipped (2026-12-26)

`variants/token-block-scales-as-before` is `hc_down_verify` in `shaders/`. `check.cpp` needs the kernels from before the change in `KERNELS_DIR`.
