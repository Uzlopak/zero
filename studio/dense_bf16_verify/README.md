# dense_bf16_verify

**2026-12-31, the `asm-check` findings, all level at the engine's shapes** (`--repeat 30`, control copy 0.997-1.007x; every variant exact on the
tests and across a 4 GiB boundary; both shipped, one after the other):

- `bank-free` (0.998-1.005x): `r12` with `r17` and `r28` with `r29` trade places, so that no first `mad` of a sum collides (9 findings to 0).
- `waits-cached` (0.997-1.015x): the loop's address lines reordered (21 clocks a turn), `.ca.ca` on the 21 loads, and ten waits after the loop
  for loads of a next step that were never sent (42 `tokens` warnings to 0; each passes at once).

Left: `edges` 10 (the predicates that stop the loads ahead), `shared` 8, one `stall` of 125 clocks once a thread in the start: not tried.

**Shipped 2026-12-27** (`x64-shared`); the old kernel is `variants/shipped-waited-loads`. zero bench with NVFP4: level (commit 4940b9c9); soaked in the model with the old hashes and tokens. Where the text below says
"not shipped" or compares with "shipped", it speaks of the old kernel.

The MTP verify projections: `y[t][row] = w[row] . x[t]`, BF16 rows, FP32 `x`, 1-8 tokens, `k` a multiple of 64.
Engine shapes (k = 2048): keys 128 rows, queries 512, value 2048, key 8192. Bench cases `bench/engine-<name>-<tokens>.yaml`
(a `read_bw` stage flushes the L2), `bench/1g.yaml`; tests in `tests/`.

## Winner: `variants/x64-shared` (not shipped yet)

Same arguments, grid, group, registers and `.ze_info` as the shipped kernel; only the `.asm` differs. Shipping is a copy
of `.text.dense_bf16_verify.asm` to `shaders/qwen4/dense/dense_bf16_verify/`, with no host change.

What it changes, on top of the shipped kernel:

- The next step's weights (two `d32x32t` loads) and the next step's `x` (one `d32x64t` load a token) are requested while
  the current step is summed. The shipped kernel waited for each load right after sending it.
- `x` comes by transposed loads and is split into even and odd values by eight `mov`s a token, instead of four gathers.
- Thread `sg` of the 16 in a group also loads 128 bytes of `x` (token `sg / 2`, half `sg & 1`) two steps ahead. All threads
  ask for the same new lines at once, and each missed them in L1. Token `$12`, registers `r124`-`r127`, pointer `r7`.

Times in ms against shipped, two passes of 30 repeats each (2026-12-27). All outputs `same`.

| rows | m = 1 | m = 3 | m = 8 |
|---|---|---|---|
| keys 128 | 0.027 -> 0.016 (1.66-1.69x) | 0.050 -> 0.016 (3.07-3.10x) | 0.111 -> 0.020 (5.57-5.62x) |
| queries 512 | 0.040 -> 0.033 (1.21-1.22x) | 0.068 -> 0.034 (2.01x) | 0.131 -> 0.036 (3.61-3.62x) |
| value 2048 | 0.119 -> 0.119 (1.00x) | 0.134-0.139 -> 0.123-0.125 (1.09-1.11x) | 0.191 -> 0.123 (1.55-1.56x) |
| key 8192 | 0.471 -> 0.472 (1.00x) | 0.515 -> 0.475 (1.08x) | 0.744 -> 0.479 (1.53-1.55x) |

`1g` (262,144 rows, 8 tokens, 5 repeats): 16.0 -> 15.5 ms (1.04x). `value` and `key` now move 69-71 GB/s, the memory limit.

Proof: `tests/` (also odd tokens, an odd row count, one row of one step) `same` in 5 of 5 runs, and again in 5 of 5 after
the day's GPU resets; `--boundary 1` clean on the
tests and on `engine-key-8`, `value-8`, `queries-3`, `keys-1`; `check_ze_waits`, `check_ze_pointer.sh`, `check_ze_carry.sh`
and `pair_jumps.py --jmpi` report nothing. Not run: a soak beside other kernels or in the model.

## What set the pace

Probe copies of `x64-ahead` (wrong results on purpose, scratch only), `keys-8`, `x` read back into the L2 before each run:

| copy | ms |
|---|---|
| `x64-ahead` | 0.030 |
| no next-step loads at all | 0.019-0.020 |
| no next-step `x` loads | 0.020 |
| no next-step weight loads | 0.033 |
| `x` loads that repeat the same lines | 0.019 |

So the cost was only the new `x` lines. Reading `x` back into the L2 (a third `read_bw` stage) changed nothing, so it was
not the memory. Prefetch lead: 1 or 2 steps 0.020 (`queries-8` 0.036), 3 steps 0.021 (0.038), 6 steps 0.022 (0.041).

## Tried and not taken

- `x64-ahead`: the first two changes only. keys-8 0.030, queries-8 0.043; equal to the winner elsewhere.
- `x64-ahead2`: weights two steps ahead in a second buffer (`r116`-`r123`), so all eight `x` loads share one address register
  with a `sync.allrd` each. keys-8 0.036, queries-8 0.057: slower. With `x` in L1, `keys-1` and `keys-3` lose only about
  1 us to weight latency (0.016 -> 0.015 with no weight loads at all).
- `x64-pairs`: two tokens at once on four `acc` chains. Slower (keys-8 0.034, queries-8 0.052), because the first token's
  `x` request had to move behind the pair's `mad`s.
- `x64-shared-pairs`: the same with the L1 split: keys-8 0.019, keys-3 0.017. No measurable gain for much more code.
- `rows4`, `rows4-grf256` (older): four rows a thread, 0.99x and 0.65x at `1g`.

## Two leftovers on top of the winner (after its review): neither beats it

- `x64-shared-step1`: the prefetch also asks for step 1 before step 0 (`r7` as it stands).
- `x64-shared-first`: it asks for steps 0 and 1 (256 bytes a thread, token `$13`, register `r28`).
- `x64-shared-deep`: for m <= 4, `x` two steps ahead (odd steps in `r68`-`r99`, tokens `$4`-`$7`), prefetch four ahead.
  Flawed: steps 2 and 3 are never prefetched.
- `x64-shared-deep-covered`: the same with the prefetch three ahead and its first step asked for before step 0.

Time in us, the mean of eight cold dispatches in one run (a 32 MiB read between them), two runs; cases made from the
engine ones, in scratch. All outputs `same`.

| shape | x64-shared | step1 | first | deep | deep-covered (second run) |
|---|---|---|---|---|---|
| keys, m = 1 | 16.0 / 16.0 | 16.0 / 16.1 | 16.0 / 16.0 | 17.0 / 17.0 | 17.0 |
| keys, m = 2 | 16.0 / 17.4 | 16.1 / 17.8 | 16.0 / 17.3 | 18.0 / 18.9 | 19.5 |
| keys, m = 3 | 16.0 / 16.5 | 16.6 / 16.9 | 16.3 / 16.8 | 18.0 / 18.0 | 19.0 |
| keys, m = 4 | 17.4 / 17.3 | 17.6 / 17.8 | 17.6 / 17.8 | 18.6 / 18.9 | 19.0 |
| keys, m = 8 | 20.3 / 20.0 | 20.0 / 20.0 | 20.0 / 20.0 | 23.3 / 23.0 | 23.0 |
| queries, m = 1 | 33.4 / 34.3 | 33.0 / 34.3 | 33.0 / 34.5 | 34.0 / 35.0 | 35.0 |
| queries, m = 3 | 34.0 / 35.1 | 33.8 / 35.1 | 34.0 / 35.3 | 35.1 / 36.6 | 36.9 |
| queries, m = 4 | 35.0 / 35.8 | 35.1 / 36.1 | 35.0 / 35.9 | 35.9 / 36.6 | 36.6 |

With `x` read back into the L2 first (first run) the order is the same. `value` (m = 1-4) and `key` (m = 2, 3) tie within
2 us of 120-475 us for all four.

The deep variants lose because of the branches they add, also at m = 8 where they change nothing else. A scratch copy of
`deep-covered` with the threshold at 0 (same branches, `x` one step ahead) took as long as `deep-covered` itself:
`keys-1` 17.00 against 17.00 (winner 16.00), `keys-2` 18.88 against 19.00 (winner 16.25). So the second step of lead gains
nothing there, and a copy of the loop without the branches would at best tie. That probe was run at these two shapes only.

## Not tried

- A grid that splits the tokens of `keys` over more threads (needs a host change).
- `x` through SLM, 256 registers.

## The `shared` findings (2026-12-31): no gain to take

`probes/x-once` (wrong output): the odd thread of a pair loads its weights but no `x`. At the engine's key (3 tokens), keys (8), queries (1 and 8)
and value (8) shapes: 0.999-1.002x. A first version that also dropped the odd thread's weight loads gave up to 1.31x, which was skipped work.
See `studio/dense_q6k/README.md` for what a real exchange costs.
