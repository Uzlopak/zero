# hc_down_decode_xmx: one token on the matrix unit, with long's bits

`hc_down_prefill_long` (XMX, 128+ tokens) rounds differently from `hc_down_decode`, `hc_down_verify` and `hc_down_prefill`, so NVFP4 prompts and
generation do not give the same bits. The aim is one order of additions for all of them, long's, on the matrix unit. This is the one-token kernel.

## State

`variants/partial-per-thread` and every later variant give the bits of long's first token of eight and `hc_down_decode`'s norms (`check.cpp`: 96 runs
on 24 inputs, no rank row, gate row or norm differs, nothing written past the end). Their arguments are `hc_down_decode`'s; the shape is fixed
(width 2048, rank 256, n 260, scale 0.25). No studio cases yet, and not run in the model.

It is slower than the shipped kernel: **45-48 us against 38-41 us** a dispatch. The engine runs two of these a layer and token (80 for 40 layers),
so 7 us would be about 0.5 ms a token.

    check KERNELS_DIR NEW.bin [ROUNDS] [interleaved]

## Variants

Medians of 160 runs in the check program, eight weight matrices in turn, other sessions loading the machine (load average 7-8, single medians
scatter by up to 5 us). Each row's comparison was run in turn with it.

| variant | what it changes | us | against |
|---|---|---|---|
| `partial-per-thread` | weights asked for one step ahead | 47.0-50.9 | `hc_down_decode` 38.9-40.1 |
| `weights-two-ahead` | two steps ahead | 47.8-48.4 | one ahead 47.0-47.9 |
| `weights-before-norms` | first two steps' weights asked for before the norms | 48.6-55.2 | two ahead 48.9-50.3 |
| `weights-prefetched` | all of the thread's weights loaded into the cache before the loop (no destination) | 49.3-50.9 | two ahead 48.9-50.2 |
| `weights-interleaved` | rows of eight take turns every 32 bytes, so a message reads 256 adjacent bytes | 45.7-48.6 | two ahead 47.2-53.3 |
| `weights-interleaved-prefetched` | both | 45.4-48.1 | interleaved 45.7-48.6 |
| `weights-interleaved-prefetch-first` | the prefetch ahead of the norms | 46.9-50.4 | prefetched 46.6-48.1 |

`weights-interleaved*` need weights and scales in `check.cpp`'s `interleave()` order; a studio case would show them `WRONG`. Shipping that order
means repacking at load and changing every `hc_down` kernel.

Twelve processes each in alternating order (load average 3-6) settle what the order is worth: medians 45.6 us interleaved, 51.1 us in today's order
and 39.5 us for `hc_down_decode`; the interleaved kernel was faster in 11 of 12 pairs, by 5.1 us on average (sd 3.5). The three-run rows above
understated it. 6 us more than the shipped kernel, 80 times a token, is about 1 % of generation; the user accepts that (2026-12-26). In today's
order it would be about 2 %.

## Where the time goes

Copies in `build/` with parts cut out; their results are garbage, only the time counts.

| copy | us | with the part |
|---|---|---|
| weights read from cache (each step reads the same block) | 23.6-24.7 | 44.8-47.3 |
| no weight loads in the loop (first two steps only) | 23.5-29.0 | |
| weight loads only, no arithmetic: a row's 32 bytes per lane | 46.6-50.1 | |
| the same, each thread reading one row adjacently | 41.6-42.1 | |
| norm loop cut to one chunk | 44.3 | 47.8 |
| norm pass skipped (on `weights-interleaved-prefetched`) | 41.9-44.1 | 45.4-46.9 |
| no `x`/`w` loads in the loop | 48.4 | 47.8 |

- Memory sets the pace: with cached weights the kernel is twice as fast.
- The norm pass (3-4 us) does not overlap the weight loads. Long takes its norms from the kernel before it; this kernel could too, which would mean
  that kernel computes them at one token as well.
- Without the norm pass and with interleaved weights the estimate is about 42 us, still above the shipped kernel.
- Not tried: more threads (264 here, `hc_down_decode` launches 2,080), which needs rows split between threads with half of the lanes idle, as
  splitting a partial sum changes the bits.

## Shipped (2026-12-26)

`variants/weights-interleaved-scales-as-before` is `hc_down_decode` in `shaders/`: `weights-interleaved` with the scales read row by row, as the long
kernel reads them, so that one buffer serves all four `hc_down` kernels. It runs the head's 256 rows with 32 groups. Its bits are checked by
`hc_test` against the CPU reference and by `tokens_test` and `hc_tiled_test` against the other three. The times above are with the scales
interleaved; the shipped one has not been timed. `check.cpp` needs the kernels from before the change in `KERNELS_DIR`.
