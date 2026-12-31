# ngram_draft

The draftless lookup (`src/speculation/ngram.cpp`): once a speculative step, one group of 128 over the sequence
(`positions_` at most), limit at most 8, n from `--spec-ngram-size-n` (0..64). A step takes tens of ms, this kernel
0.15 ms at 32,768 tokens as shipped, so tuning it does not show in tok/s.

## What the lookup is worth

`zero bench --generate` on 2026-12-31 (Qwen4 UD-IQ4_XS, NVFP4 KV, greedy, thinking off, shipped kernel, one warm-up and
three runs, one sequence), output tokens/s with the prompt included. Every setup gave the same token IDs.

| Prompt | plain | MTP (3) | lookup (7) | lookup + MTP |
|---|---|---|---|---|
| repeat `propose.cpp` | 23.2 | 48.3 | 78.2 | 75.3 |
| rename a variable in it | 23.3 | 49.5 | 59.1 | 68.0 |
| new code (`prompts/bench-code.txt`) | 23.3 | 45.4 | 26.7 | 45.4 |

With MTP on, the lookup still offers 7 drafts. `propose()` caps it at `--spec-draft-n-max` (3 with MTP) on the path for
parallel sequences (read in the code, not measured).

## 2026-12-31: asm-check findings

The compiler-made kernel had 30 findings (latency, ahead, waits, pairs, diverge, atomics, shared, cache) and no errors.
Hand-written variants, each from the one before, all with the same output:

| Variant | What it changes | Result |
|---|---|---|
| `load-ahead` | no local ids, loads a round ahead, fixed round count, group-wide matched length and copy | 1.35-6.3x from 16 tokens; 0.92x with nothing to search |
| `explicit-cache` | `ca.ca` loads, `uc.wb` store | level with `load-ahead`; clears `cache` |
| `early-end` | nothing to search: thread 0 stores {0, 0} and all end | 1.2x there |
| `short-exits` | no match ends the same way; only threads with a first lane below count copy | one case of 585 at 0.94x: length 2, n = 1 |
| `short-match` | best <= 7: thread 0's own max, no second barrier | not enough: that case 0.96x, another 1.00 -> 0.99x |
| `lone-match` | also no matched atomic and no fence for best <= 7 | that case 0.98x |
| `one-round-copy` | 128 tokens or fewer: store and stop, no next round's addresses and load | **shipped**: that case 1.02x, matches 2-4 % faster |

Left: two `shared` reports. Both threads of a pair load the same key token. `dpasw` shares matrix operands, and this
kernel only compares. Keys in registers would clear them, but then n above 64 (rejected by `zero`, not by the kernel)
needs a second path.

`one-round-copy` against the compiler-made kernel it replaced (x old; `bench/words16-32768` is too large to keep, it is
`words16-4096` with 32,768 words):

- `bench/` cases, 3 to 32,768 tokens: 1.22-6.2x.
- Every length 0..64 by every n 0..64, three histories (`short-grid/check.cpp`, 12,675 cases): 1.84x on average,
  none below 1.019x, no wrong output. Three rounds a case are noisy (the identical copy read 0.91x at worst), so a case
  below 0.99 is re-timed with 21 rounds or more.
- n = 1, 2 at every length and n up to 8 up to 12 tokens, 21 rounds: 585 cases, none below 1.021x.
- `boundary/check.cpp`, history and output across 4 GiB, limits 8 and 300: 2,850 cases right; copies with one carry
  removed (verify loads, copy loads) give 472 and 1,191 wrong.

The compiler-made kernel read out of its buffers for n = 0xFFFFFFFF (`length < n + 1` overflows; an engine reset in
the test). `zero` cannot pass that. This one tests `length > n`. Its binary is kept in no variant: take it from Git
(`git show 63de18b2:shaders/ngram/ngram_draft/...`) to compare again.
