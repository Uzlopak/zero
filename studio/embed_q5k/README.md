# embed_q5k

Decodes the Q5_K embedding row of each token into every residual stream. Runs once per prompt chunk (1,024 tokens, 4 streams), decode step
(1 token) and MTP verify pass (up to 8 tokens), and with one stream for MTP drafts. It takes about 0.6 ms of a 1,700 ms prompt chunk and
4 to 12 us elsewhere, so no version of it can change the engine's speed measurably.

## What ships (2026-12-23)

`lean8-g32`: 8 channels a thread, block loads, one address and one block store a stream, 4 threads a group, grid (hidden/32, tokens). In the
tables below "shipped" is the kernel before it, kept as `group128`. Real-model answers of old and new were identical on a 2,675-token prompt
with 160 generated tokens: greedy (saved state too), sampled, MTP and DFlash 2 with `nvfp4`; greedy and MTP with `f32`. No `zero bench` was
run: the gain is under a microsecond a token.

## Ten one-change trials on the shipped `lean8-g32` (2026-12-23): nothing faster

Ideas from the `xpu-kernels` skill that apply to assembly, plus EU fusion. Its Triton tools do not apply, and storing the table as BF16 would
change the numbers. Same bits in 55 check runs each. Speed against today's shipped kernel, two runs of 60 rounds:

| variant | 1,024 tokens | 8 tokens | 1 token | 8 tokens, 1 stream | 1 token, 1 stream |
|---|---|---|---|---|---|
| shipped | 0.58 ms | 8 us | 4 us | 6 us | 3 us |
| fusion-off (`require_disable_eufusion: true`) | 0.88-0.89 | 0.89 | 1.00 | 0.83 | 1.00 |
| grf256 (half the threads) | 0.94 | 0.90-0.91 | 1.00 | 0.85-0.86 | 1.00 |
| load-l3 (table loads skip L1) | 0.94 | 0.92-0.93 | 0.93-0.95 | 0.89 | 0.91 |
| load-cached (L1 and L3) | 1.00 | 1.00 | 1.00 | 1.00-1.02 | 1.00-1.03 |
| load-stream (L1 streaming) | 1.00 | 1.00-1.01 | 1.00 | 1.00 | 1.00 |
| load2 (scales and fifth bits in one load) | 1.00 | 1.01 | 1.00 | 1.02 | 1.00 |
| store-default | 1.00 | 1.01 | 1.00 | 1.00-1.02 | 1.00 |
| store-wt (L1 write-through) | 0.98 | 1.00 | 1.00 | 1.00-1.02 | 1.00 |
| store-stream (L1 streaming) | 0.99 | 0.96 | 0.97-1.00 | 0.98 | 1.00 |
| store-wb (L1 write-back) | 0.98 | 0.96-0.97 | 0.97-0.98 | 0.98 | 1.00 |

- Everything from 0.96 to 1.03 is within or close to the range of the rounds. Shipped stores skip L1 and are written back from L3.
- EU fusion off costs 11 to 17 % here from 8 tokens up, so do not switch it off to make a jump safe in a kernel like this one.
- The threads of a group need the same table bytes: skipping L1 for them costs time at every size.

## Starting from the shipped kernel (2026-12-23): `lean8` is faster at every size

One change at a time, same bits in 240 check runs each. Speed against the shipped kernel, two runs of 40 rounds:

| variant | 1,024 tokens | MB read | 8 tokens | 1 token | 8 tokens, 1 stream | 1 token, 1 stream |
|---|---|---:|---|---|---|---|
| bstore (one block store a stream, rest as shipped) | 1.00 | 1.5 | 1.00-1.01 | 0.98-1.00 | 0.99-1.00 | 1.00 |
| **lean8** (block loads too, one address a thread) | 1.05-1.06 | 1.5 | 1.11 | 1.05-1.07 | 1.13 | 1.06-1.09 |
| lean16 (16 channels a thread) | 0.81 | 13.8 | 0.94 | 1.05 | 1.33-1.34 | 1.03 |
| lean32 (32 channels a thread) | 0.97 | 5.2 | 1.05 | 0.98-1.00 | 1.24-1.26 | 1.00 |
| block128-line (block128, 64-byte stores) | 0.90-0.91 | 6.2 | 1.07-1.10 | 0.89-0.92 | 1.23-1.25 | 0.95 |

`lean8` keeps the shipped grid and arguments. Stores of more than 32 bytes cost extra reads at 1,024 tokens, with 64-byte lines as well;
the cause is not known.

### Threads a group, and leaving early

Suggested by a review of `lean8`. Same bits in 100 check runs each (`lean8-g8` and `lean8-exit`: 200). Two runs of 40 rounds after all were built:

| variant | threads a group | 1,024 tokens | 8 tokens | 1 token | 8 tokens, 1 stream | 1 token, 1 stream |
|---|---:|---|---|---|---|---|
| lean8 | 16 | 1.06 | 1.11 | 1.05-1.07 | 1.13-1.14 | 1.06 |
| lean8-g32 | 4 | 1.05-1.06 | 1.13 | 1.13-1.14 | 1.18 | 1.16 |
| lean8-g16 | 2 | 1.06 | 1.13-1.14 | 1.11-1.14 | 1.17-1.18 | 1.16 |
| lean8-g8 | 1 | 1.05-1.06 | 1.11-1.13 | 1.14-1.16 | 1.16-1.17 | 1.16 |
| lean8-exit (jump to the end for an id outside the vocabulary) | 16 | 1.01-1.05 | 1.10-1.11 | 1.05 | 1.13 | 1.06 |

- Smaller groups help short runs and change nothing for prompts. 1, 2 and 4 threads are within each other's range.
- The second 1,024-token run was disturbed (shipped 0.71 ms, ranges 0.9 to 1.36); the first and two earlier runs of `lean8` agree on 1.05-1.07.
- The early exit gains nothing: the engine passes valid ids and has no idle threads. Its jump is safe only while the threads of a group share
  the token and `hidden` is a multiple of 256.
- Groups other than 128 need a new grid in every caller: `runner/prefill.cpp`, `speculation/verify.cpp`, `speculation/mtp_cache.cpp`,
  `dflash2/ze_draft.cpp` and the head.

## One thread per block (2026-12-23): slower for prompts

The shipped kernel decodes 8 channels a thread: 32 threads read the same 176-byte block and each store fills half a cache line. The variants
decode 64 to 2,048 channels a thread and store 256 bytes at a time. All give the shipped bits. Speed against the shipped kernel, two runs of 40 rounds:

| variant | threads a group | 1,024 tokens | 8 tokens | 1 token | 8 tokens, 1 stream | 1 token, 1 stream |
|---|---:|---|---|---|---|---|
| shipped | 16 | 0.60 ms | 12 us | 4 us | 7 us | 4 us |
| block128 (half a block a thread) | 1 | 0.93 | 1.11 | 0.96 | 1.26 | 0.97 |
| block128-g128 | 16 | 0.92-0.93 | 1.09-1.10 | 0.84 | 1.28-1.29 | 0.92-0.93 |
| block256 (a block a thread) | 1 | 0.86 | 0.99 | 0.74 | 1.05-1.08 | 0.72-0.74 |
| block256-g64 | 8 | 0.86 | 0.98-0.99 | 0.68-0.69 | 1.05 | 0.71-0.72 |
| block256-w16 (16-bit steps 16 lanes wide) | 1 | 0.86 | 1.06 | 0.80-0.81 | 1.12-1.13 | 0.77 |
| block64 (a quarter block a thread) | 1 | 0.80 | 0.98 | 0.98 | 1.18-1.23 | 1.00 |
| block64-g128 | 16 | 0.80 | 1.07-1.09 | 0.92-0.94 | 1.26 | 0.97 |
| row (a row a thread) | 1 | 0.88 | 0.61 | 0.32-0.33 | 0.55-0.56 | 0.34 |
| simd16 (older) | | 0.97 | 0.86 | 0.88-0.90 | 0.93-0.94 | 0.88 |

- At 1,024 tokens writing 33.6 MB sets the time. The new variants also read 5 to 10 MB instead of 1.5; why is not known.
- Larger work-groups, suggested by a review, do not help at 1,024 tokens and cost time at one token.
- `block128` would save 1 to 2 us in an MTP verify or draft pass and cost about 45 us a prompt chunk. Not worth a second kernel.
- `block64` and `block64-g128` had a missing wait until the last build: result lines before it marked as differing are from that.
