# head_choice

The greedy choice without a second read of the logits. Before, every head wrote 248,320 logits a row (1 MB) and `greedy` read them again. Now each thread of the head
raises one 64-bit value to `key << 32 | ~row` with an atomic maximum, and `head_choice` turns it into the token.

- The key sorts like the floats, both zeros alike. NaN and +inf give 0xFFFFFFFF, which means no choice (-1). `~row` lets the lowest id win a tie.
- `head_choice(best, result, mode)`: mode 0 clears `best`, beside the mixer in front of the head. Mode 1 writes the token.
- In all these heads a thread computes one vocabulary row, or 8 or 16 of them, never a whole tile. So a thread cannot write a tile's best alone.
- The logits are still stored: the sampler, penalties, grammar and the draft gate read them.
- Heads: `dense_q6k_head` (plain decoding), `dense_q6k_m8` (MTP check, 1-8 tokens in one message; also DFlash 2, which ignores the value), `screen`, `screen_pair` and
  `dense_q6k_screened` (MTP draft). A row that the screen skipped posts nothing.

## Time (Arc 140T, 2026-12-25)

| | before | now |
|---|---:|---:|
| `dense_q6k_head`: from the end of the head to the token | 24.2-25.4 us | 3.9-4.3 us |
| `dense_q6k_m8`, 1 token: saved in all | | 13-49 us |
| `dense_q6k_m8`, 4 tokens | | 52-82 us |
| `dense_q6k_m8`, 8 tokens | | 78-113 us |
| `screen` with rescore, a draft | | 30-61 us |
| `screen_pair` | | -4 to 32 us |

The heads themselves take the same time within the noise. Three runs with the first version of the blocks and three with the hand-written ones, which had a compiler
running beside them; one 384 us outlier at 8 tokens is left out. A token takes about 40 ms and an MTP round about 87 ms, so this is about 0.05 % and 0.2-0.3 %.

`zero bench` (2026-12-25, NVFP4, old and new in turn, four processes each with five repetitions) shows no gain. Tokens a second, mean and range of the four processes:

| | before | now | mean |
|---|---:|---:|---:|
| pp512 | 800.9 (779-818) | 796.1 (787-800) | -0.6 % |
| tg128 | 23.05 (22.62-23.43) | 22.91 (22.87-22.94) | -0.6 % |
| MTP, code | 29.35 (28.72-29.79) | 28.92 (28.76-29.03) | -1.5 % |
| MTP, prose | 25.32 (24.98-25.92) | 25.27 (25.02-25.81) | -0.2 % |

The old build jumped between two speeds, and the sign changes from pair to pair. So a gain is not shown, and a loss of about 1 % is not ruled out.

In the model (`soak.cpp`, 2026-12-25, 32 tokens a run): plain, sampled, penalised, speculative and two-sequence greedy decoding gave the same tokens, none wrong, in
80 rounds with an NVFP4 cache and 24 with FP32 (both with MTP), and 40 with DFlash 2. The hash of the tokens equals the old kernels'. Each plain greedy token was
also the highest logit. Not run: two sequences with sampling, more than two sequences.

## Bits

`check.cpp` (plain head) and `check_wide.cpp` (the others) compare logits, scores and tokens with the kernels in `before/` followed by `greedy`: equal scores, NaN, inf,
denormals, negated scores, 1 to 248,320 rows, 1 to 8 tokens, every gate. 60 and 8,827 comparisons, none wrong. The `.cl` files give the same bits.

## Lessons

- The atomic needs two registers of addresses and two of data, even with one lane. Two versions with less reset the GPU.
- Write `not` and `or` straight into every second word (`r46.0<2>`, `r46.1<2>`). The message data is then ready without moves.

## A review's claims (2026-12-25): no change

- `sync.allwr ($1)` before the end message, so that the clear is written before the head raises the best score: not needed. It waits for registers, and
  a store writes none. The clear is recorded without a barrier of its own, and a later barrier covers it in all three recorders.
- "About 12 us, the launch floor": measured 3.9-4.3 us, see above.
- The row shift overflows only from 67 million rows on: true, and no concern.
