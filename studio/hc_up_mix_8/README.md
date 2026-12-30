# hc_up_mix_8

Called `hc_up_mix_batch` until 2026-12-30. `variants/` and `probes/` are unchanged and keep that name inside, so
`studio_build.sh` no longer builds them. Times below are from before the rename.

The MTP check's up projection and mix for 2-8 rows (and prompt tails of 8 tokens or fewer). Q6_K weights, a matrix a layer and
connection (1.74 MB), so in the model every dispatch streams its weights from memory.

`check.cpp`: bits and time of a new kernel against an older one (usage at its top). `ONE=1` in the environment keeps one
weight matrix, which stays in the L2; `probe` as a fourth argument times a kernel whose values differ.

## 2026-12-30: loads at 2-8 tokens

Shipped kernel: 46-49 us a dispatch at width 2048, four streams, 64 groups, whatever the tokens, and the same with the weights
in the L2. 59 % of the time the threads are stalled.

| Variant (all bit-identical over 54 runs) | Gain at 2 / 5 / 8 tokens |
|---|---|
| `weights-ahead`: each lane's row prefetched into L1 before the loop | 1.02 / 1.02 / 1.01x |
| `weights-ahead-l3`: the same into L2 only | 1.02 / 1.02 / 1.02x |
| `grf256` | 1.03 / 1.05 / 1.04x |
| `grf256-weights-ahead` | 1.05 / 1.06 / 1.05x |
| `row-halves`: hand-written weight loop, a half row in three 32-byte gathers, one input gather a quarter | **1.12 / 1.09 / 1.08x** |
| `row-halves-l1-bypass`: its weight loads uncached in L1 | 1.10 / 1.08 / 1.07x |
| `row-halves-grf256` | 1.09 / 1.07 / 1.04x |
| `row-halves-grf256-banks`: and its bank collisions gone (zero in `r12`, tokens 4-7 in `acc4`-`acc7`) | 1.07 / 1.08 / 1.04x |

The new loop has 44 more `banks` findings than the shipped kernel. Clearing them gave nothing with 256 registers, and 256
registers lose what `row-halves` gains, so the findings stay.

`row-halves-trimmed` is `row-halves` with the old loop deleted: 1.12 / 1.09 / 1.08x, as before. `zero bench` prompts and
generation were level (prompts never run this kernel). Tested with `xstride` 256 and 260 only.

## 2026-12-30: every `asm-check --report` finding tried

Each row builds on the one above it, unless it says "not kept". Gains are against `row-halves-trimmed`, then against the row
above. All bit-identical over 54 runs.

| Variant | Finding | Gain at 2 / 5 / 8 tokens |
|---|---|---|
| `loop-banks`: weights, zero and two partial sums renamed | 44 `banks` in the loop | level |
| `tail-edits`: the compiler's tail by hand, with one block store a thread, the global loads sent before the barrier wait and skipped by threads past the rows, `jmpi` for `goto`, banks renamed | `lanes`, `barrier`, `diverge`, `tokens`, 6 `banks` | level |
| `scales-after-x`: the first inputs asked for before the wait for the scales | `latency` | **1.09 / 1.08 / 1.06x** |
| `x-a-turn-ahead`: each quarter asks for its next turn's inputs after its own multiply-adds | - | 1.00 / 1.00 / 1.01x |
| `conversions-apart`: all `mov :d` first, then all `mov :f` | loop `stall`, 260 clocks a turn | 1.00 / 1.00 / 1.01x |
| `zeros-in-address-math`: the sums zeroed between the setup's `mul` and `mach` | setup `stall`, 41 to 26 clocks | level |
| `loads-cached`: L1 and L3 cached set on the 12 loop loads | `cache` | level |
| `all-findings`: the last three together, **shipped** | | against the kernel before this day: **1.20 / 1.17 / 1.15x** |
| `pair-prefetch` (not kept): each thread of a pair prefetches the half of the inputs the other reads first | `shared` | 0.99 / 0.99 / 1.00x |

What is still reported, and why it stays:

- `shared`: `probes/half-x-loads-ahead` deletes half the input loads, the most any sharing could save: 1.02 / 1.02 / 1.05x.
  Sharing through local memory needs a barrier a turn, and `probes/barrier-a-turn` (the barriers alone) is 0.91-0.92x.
- `matrix`: the multiply-adds are FP32, which the matrix unit does not take.
- `edges`: the four predicated sends keep the last turn from reading past `x`.
- `latency`: the scales, once a row half; the weights asked for with them are needed next.
- `stall`: 26 clocks once a thread, in the setup.

The tail costs 4-7 % (`probes/no-tail`), but clearing its findings gave nothing measurable.

## Probes (wrong values, time only)

| Probe | Question | Gain |
|---|---|---|
| `one-row`: every lane reads row 0 | All weights in L1 | 1.9x |
| `thread-row`: a thread's lanes read one row | Eight cache lines a gather or one | 1.9x |
| `group-row`: all groups read the same 32 rows | Same gathers, 1/64 of the weight bytes | 1.85-1.9x |
| `row-halves-one-x`: eight tokens read one input row | Cost of the input gathers | 1.12-1.14x against 1.08-1.14x |

`group-row` keeps the per-thread load pattern of the kernel and still gets the whole gain, so the eight lines a gather are not
the cost, whatever `thread-row` suggested: what counts is how many weight bytes a dispatch reads. The likely reading is about
25 us of arithmetic and 25 us of streaming that hardly overlap, as all threads of a dispatch start at once. Not tried: the
kernel before this one (`hc_down_prefill`) prefetching this one's weights, which needs a host change.

The same `thread-row` probe in `hc_up_mix_batch16` and `hc_up_mix_gdn` (32 tokens and more) changed nothing in a prompt
profile.
