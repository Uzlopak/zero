# gdn_decode

One token. Ships `group-bases-kq-compacted` (2026-12-27) with `GdnPending::period` 9: `rows4-a64` with the state written
only every 9th token a layer (see "Lazy state writes"), group bases for the state, K and Q addresses, and compacted
instructions (see "Code size and instruction count"). `shipped-address-per-load` is the kernel before it. The softplus is log1p(e) = log(w) * e / (w - 1) with w = 1 + e, which keeps the digits `log(1 + e^x)` loses for very
negative x. At ssm_a -237 the decay error falls from 1.3e-5 to
3.1e-6 (`tests/gdn_decode_softplus.yaml`). Its bits must match `gdn`, `gdn_replay` and `gdn_prefill`.

| variant | speed against `log2` (`bench/1g`, the model's shape) | |
|---|---|---|
| log2 | 1.00 | shipped before |
| log1p | 1.00 | shipped until `rows4-a64` |
| grf256 | 0.93 | the bits of `log2` |
| tree-simd4 | not timed | wrong output, see its `BROKEN` |

## By hand (2026-12-23)

None of these is faster. All give its bits; speed against it in `bench/1g`, over three runs of 1500
rounds and one of 300 (the run-to-run spread is about 0.01):

| variant | speed | instructions (266) |
|---|---|---|
| log1p-a0: the first three surfaces in a0.0, a0.2, a0.4 | 1.00 | 266 |
| log1p-bank1: key and query one register up, the other parity from the state | 1.00 | 266 |
| log1p-bank2: two registers up | 0.99-1.00 | 266 |
| log1p-tree: the pair sums as vectors | 1.00 | 256 |
| log1p-wide: 16 float4 words a message, so half the loads and stores, all loads in flight at once | 0.99-1.00 | 253 |
| log1p-wide-tree: both | 0.99-1.01 | 243 |

## Where the time goes

Memory. A run reads 2.2 MB and writes 2.1 MB, the whole state, and takes 0.127 ms. Launching the threads without any work takes
0.012 ms. The compute units are active 1.6% of the time and stalled 56%, so fewer or better paired instructions do not show.

- Writing `a0.0` with `{A@1}` waits for the previous ALU instruction, not for the previous message to finish.
- A float instruction cannot read every second lane into packed lanes here; `log1p-tree` gathers them with integer moves first,
  so it takes 9 instructions for 14, not 6.
- The two gates and two deltas are in separate buffers, so one load cannot fetch them all. The deltas already share one.

## Rows a thread (2026-12-23)

`log1p` and the variants above take two rows a thread and address the buffers through surfaces. These use 64-bit pointers and
give the same bits. Speed against `log1p`, seven runs of 500 to 2000 rounds:

| variant | rows, grid | speed |
|---|---|---|
| rows2-a64 | 2, (4, 32) | 0.98-1.01 |
| **rows4-a64 (ships)** | 4, (2, 32) | 1.00-1.03, median 1.01 |

In `gdn` pointers saved 4 to 5 us a dispatch. Here the gain is 1 to 2 us of 127: the state still has to be read and written.

## Cache (2026-12-23)

The state never comes from the GPU's cache: a run right after another kernel that read the same state still reads 2.2 MB from
memory, with every cache hint, and is no faster than after one that read a different buffer. So prefetching it in the kernel before
cannot help. A run that follows another kernel takes 0.081 ms, not the 0.127 of `bench/1g`, whose kernel runs alone.

`store-uncached` writes the state past the caches (0x04023584): 1.03-1.04, same bits, also for a second kernel that reads the
state right after. Other hints on the loads or stores: 0.99-1.00. Ships since 2026-12-24
(measured again: 1.036-1.037, an unchanged copy 0.997-1.004); `store-cached` is the version before. About 4 us a layer.

## 30 layers back to back (2026-12-27)

`chain.cpp` times 30 dispatches in one list, each with its own 2 MB state, as a token's recurrent layers see memory. The
entry listed first reads 1.5-2 % slower than a byte-identical copy (cause not checked), so ratios below 2 % there are noise.
Shipped: 1.88 ms, about 62.6 us a layer. Copies of the shipped kernel with parts removed:

| removed | ms |
|---|---|
| nothing | 1.877 |
| state stores | 1.035 |
| state loads | 1.021 |
| both | 0.208 |

So reading and writing the state are half the time each (about 67 GB/s), and the arithmetic with everything else is 11 %,
hidden behind them. Cutting address instructions (about 230 a thread) was not tried: it can only shrink that 11 %.

`between.cpp` times the delta net of 30 layers as the engine records it (five kernels a layer, each layer its own weights
and state), then the same `gdn_decode` calls back to back. 60 rounds, 2026-12-27:

| `gdn_decode` | five-kernel chain | back to back |
|---|---|---|
| shipped | 13.36 ms | 1.859 ms |
| unchanged copy | 13.36 | 1.863 |
| lazy, N=4 | 12.79 (saves 0.57) | 1.273 (saves 0.59) |
| lazy, N=9 | 12.75 (saves 0.61) | 1.229 (saves 0.63) |
| scalars-late | 13.38 (0.999x) | 1.865 (0.997x) |

The lazy kernel is `lazy/two-ahead-log-uncached`. So the gain stays between the other kernels.

## Lazy state writes (2026-12-27, shipped)

`lazy/` (shipped: `two-ahead-log-uncached`): the state goes to memory every Nth token. In between, K (128 floats), the deltas and the decay of each token go to
a log, and the next token applies the logged records to the state in registers before its own, in the same FP32 operations
in the same order, so the bits are the same. The log is `gdn_replay`'s format, so `gdn_replay` settles the state (step of
0 tokens) and a verify pass takes over with records owed, without a settle first.

Two more arguments (`.ze_info` args 8 and 9, at byte 64 and 72): `log`, 2 * 8 * 32 * 272 floats a layer (557,056 B), and
`pending` = {owed, half, store}. N is at most 9 (`GdnPending::max_tokens` = 8 records).

| variant | | N=2 | N=3 | N=4 | N=6 | N=9 |
|---|---|---|---|---|---|---|
| one-record | one record loaded a pass | 1.26 | 1.37 | 1.45 | 1.48 | 1.50 |
| two-ahead | two records loaded together | 1.27 | 1.38 | 1.46 | 1.49-1.50 | 1.52 |
| two-ahead-log-uncached | log stores past the caches | 1.27 | | 1.47 | | 1.53 |

Speed against the shipped kernel, 30 layers, the layers staggered (layer i owes i % N, so every token stores 1/N of them);
median of 60 rounds, p10-p90 within 3 % of it. At N=4: 1.28 ms against 1.88. The
last row is within the noise of `two-ahead`.

Unstaggered (all layers alike), `two-ahead`, against 1.88: nothing owed, no store 1.07 ms; 3 owed and a store 1.95 ms
(0.965x); 7 owed, no store 1.25 ms. So all layers storing on one token makes that token slightly slower than today: stagger.

**Fixed after review:** `two-ahead` and `two-ahead-log-uncached` wrote the record loads into r96..127, the addresses of
state loads $6..$15, after waiting only for $0..$5. All 1154 checks passed with that hole. `sync.allrd ($6,...,$15)` before
`Lreplay` closes it; it costs nothing measurable (N=4: 1.274 ms, before 1.275). N=2, 4, 9 of `two-ahead-log-uncached` were
timed again after the fix (1.27, 1.47, 1.53); N=3 and 6 in the table are from before. No other payload or result register of
a message or `math` is written or read without its `.src` / `.dst` wait in the lazy kernels, `kq-ahead` and `scalars-late`
(checked over all paths). `check_ze_waits` does not look at messages: repeat this after any change of the load order.

Bits, both directions, on the fixed kernels:
- `lazy/check.cpp` (the lazy kernel writes, `gdn_replay` reads): y of every token and the state against the shipped kernel
  for N = 1..9 and both log halves, settle and takeover, a step of 0 tokens, guards, state and log across a 4 GiB boundary.
  1154 checks. A copy that skips the second record fails at N=3; one that loses a log address carry fails only in the
  boundary part.
- `lazy/takeover.cpp` (from the review; `gdn_replay` writes, the lazy kernel reads): verify passes of 1-8 tokens and
  decode steps alternate for 40 rounds. 1545 checks, 663 decode steps with records owed, up to 8. The copy that skips a
  record fails.

`one-record`, `two-ahead` and `two-ahead-log-uncached` pass both.

### In the engine

`GdnPending` (`speculation/gdn_pending.hpp`) keeps one {owed, half, store} a layer. `before_decode` sets `store` when
`owed + 1 >= period` (4) or `(position + slot) % period == 0`, so that the layers take turns; `decoded` counts. Both
one-token recordings bind it: the trunk of `step()` (f32, the CLI default) and the one-token prefill graph (`-ctk nvfp4`,
images). Neither settles first; every other reader of the state still calls `settle()`, and what replaces the state calls
`discard()`. Head counts other than 16/32 run `gdn` and write every token.

Period 4 takes most of the gain (1.47x for 30 layers in `chain.cpp`; 9, the most the log holds, 1.53x). A verify pass that
left more than 3 tokens owed makes the next decode token store.

The old kernel is `variants/shipped-eager-state`. It and the other 8-argument variants have `BROKEN` files, as a case gives
every variant the same arguments. The cases pass an empty log and `pending = {0, 0, 1}`, and the CPU reference covers that
alone. The records are covered by `lazy/check.cpp`, `lazy/takeover.cpp` (both now against `gdn`: `check ZE ZE` with
`build/ze` twice) and the ctest `qwen4_ze_gdn_lazy` (`GdnPending` over three layers against `gdn`: decode, settle, a
verify pass at 1 to 5 tokens owed, discard).

### In the model (2026-12-27)

Old is the build of `b99de56f`. Bits, all the same: prompt logits (80 rounds at 57 and 1,144 tokens), logits of prompt and
40 greedy steps (40 rounds at both lengths, both KV types), saved states, generated tokens (plain and MTP, greedy and
sampled, both KV types, 2,048 a combination), DFlash 2, ngram, and prompt cache files after an answer, byte for byte.

`zero bench -n 128 -r 5`, unprofiled, tg128 in tokens/s:

| | old | new |
|---|---|---|
| NVFP4 KV, `-p 64`, four pairs, order swapped | 23.09, 23.17, 23.06, 23.12 | 23.36, 23.42, 23.46, 23.40 (+1.3 %) |
| NVFP4 KV, `-p 1024` | 23.25 | 22.99 (disturbed: pp, which did not change, fell too) |
| FP32 KV, `-p 64` | 22.17, 22.02 (spread 21.6-22.3), 22.27 | 22.29, 22.35, 22.29 |
| FP32 KV, `-p 1024` | 22.26 | 22.26 |
| MTP decode, code prompt | 45.8 (45.7-45.9) | 46.2 (46.0-46.3) |
| MTP decode, prose prompt | 26.34 | 26.30 |

With FP32 KV the clean pairs show at most 0.5 %, not explained: per-kernel times in the model were not taken.

## Code size and instruction count (2026-12-27)

One layer's dispatch in ms, three rounds of 200 alternating with the shipped kernel. {owed, store} are the `pending` words.

| {owed, store} | shipped | compacted | `group-bases` |
|---|---|---|---|
| 0, store | 0.121-0.124 | 0.122-0.123 | 0.122-0.124 |
| 0, log | 0.078-0.081 | 0.079 | 0.079-0.081 |
| 1, log | 0.085-0.086 | 0.083-0.084 | 0.085 |
| 2, log | 0.086-0.089 | 0.085-0.088 | 0.084-0.085 |
| 3, store | 0.131-0.137 | 0.130-0.135 | 0.128-0.130 |

- **Compacted** (`igacompact` of the shipped text, the binary spliced in, no variant folder): 23,872 to 19,488 bytes of
  binary, same bits, 0.98-1.02x. Not worth about 1,000 `{Compacted}` tags by hand.
- **`group-bases`**: the state addresses come from the 64-bit bases of its 16 groups of 128 bytes, made once for the
  loads and once for the stores; a lane's offset is added without carry (the state is at least 128-byte aligned).
  2 instructions an address for 6, 918 instructions for 1,030. Same bits, also with owed records and with the buffers
  across 4 GiB. About 1.4 % over one period (0, 1, 2 and 3 owed), nothing with nothing owed. Not shipped yet: not
  soaked in the model.
- **`group-bases-compacted`** (variant folder, tags written by hand): 22,080 to 18,112 bytes (496 of about 930
  instructions), same bits. A second run, mean of three rounds, ms: shipped, `group-bases`, `group-bases-compacted`.
  {0, store} 0.122, 0.123, 0.123; {0, log} 0.080, 0.080, 0.079; {1, log} 0.085, 0.085, 0.083;
  {2, log} 0.089, 0.087, 0.085; {3, store} 0.132, 0.130, 0.128. Over one period both together give about 3 %, more
  than either alone. The times were measured on the same binary, built by splicing before the folder existed. Not
  shipped yet: not soaked in the model.
- **`group-bases-kq-compacted`**: the 8 K and Q loads from 8 group bases as well, 24 instructions for 43 (911 in
  all), 17,912 bytes. K and Q (`x`) must be at least 128-byte aligned; the engine passes an arena buffer of its own.
  Same bits, also with owed records and across 4 GiB. Twelve rounds, the two variants in either order, mean ms:
  shipped, `group-bases-compacted`, this one. {0, store} 0.1226, 0.1231, 0.1223; {0, log} 0.0796, 0.0798, 0.0784;
  {1, log} 0.0858, 0.0831, 0.0832; {2, log} 0.0881, 0.0852, 0.0851; {3, store} 0.1320, 0.1293, 0.1293. Over one
  period 2.5 % under shipped and 0.4 % under `group-bases-compacted`. Not shipped yet: not soaked in the model.

**Back to back these gains mostly disappear** (`chain.cpp`, 30 layers, two runs of 120 and 200 rounds): the kernel waits
for memory there. Speed against the shipped kernel at period 4, an unchanged copy 0.996-0.998x:

| kernel | period 4 | period 6 | period 9 |
|---|---|---|---|
| shipped | 1.000 (1.275-1.302 ms) | 1.017 | 1.033-1.040 |
| `group-bases-compacted` | 1.005-1.012 | | |
| `group-bases-kq-compacted` | 1.007-1.013 | 1.030 | 1.047-1.053 |

The percentages above are for a lone dispatch. A longer period is one constant in the engine (`GdnPending::period`); a
settle or a verify pass then has up to 8 records to apply, whose cost in MTP decoding was not measured. The kernels
take up to 8 records unchanged, so period 9 needs no kernel of its own.

**What an owed record costs** (chain, `group-bases-kq-compacted`, all layers owing the same, no store): 0, 1, 2, 3, 4,
6, 7 records take 1.037, 1.055, 1.078, 1.106, 1.131, 1.191, 1.224 ms, about 0.9 us a layer and record, with no step
between one and two records that share a load. The replay runs after the state is in, so nothing hides it.

**`group-bases-kq-replay16`**: the replay written in 16 lanes, 128 instructions for two records instead of 256. Same
bits (`lazy/check.cpp`, 1154 checks, N = 1..9), same size, and **no gain**: 1.037, 1.130, 1.222 ms at 0, 4, 7 records
against 1.036, 1.131, 1.223, and 1.050x against 1.049x at period 9. So the FPU's work sets the replay's pace, not the
number of instructions, and the operations are fixed by the bits.

**`group-bases-kq-replay-rows`**: the replay while the state rows still load. All owed records are loaded at once into
r128..255, and each row takes them as soon as it is in; 256 registers. This chip has 16 scoreboard tokens in either
register mode (IGC's `GRFMode` table for ARL), so rows 2 and 3 are asked for late, on tokens of loads that are done.
Same bits (`lazy/check.cpp`, 1154 checks, N = 1..9; owed cases and tests `same`), and **slower everywhere**.
`group-bases-kq-grf256` is the control: `group-bases-kq-compacted` with 256 registers and nothing else.

| chain, 200 rounds, ms | kq-compacted | control, 256 GRF | replay-rows |
|---|---:|---:|---:|
| 0 records owed | 1.040 | 1.076 | 1.081 |
| 4 owed | 1.133 | 1.162 | 1.206 |
| 7 owed | 1.227 | 1.268 | 1.238 |
| period 9, staggered | 1.217 | 1.248 | 1.275 |
| period 4, staggered | 1.268 | 1.297 | 1.333 |

- 256 registers alone cost 3 % (512 threads resident instead of 1024), before any change to the replay.
- The overlap shows only at 7 owed, 0.030 ms below the control, which does not pay for the registers. At 4 owed it is
  0.044 ms above the control; why it does worse there than at 7 was not examined.
- Not tried: compacting the new replay code (25.7 KB against 17.9 KB), another order of the loads, and 2 rows a thread
  with 128 registers, so that a second wave of threads loads meanwhile.

## Period 4 and 9 in the model (2026-12-27)

`GdnPending::period` 4 and 9, each with the shipped kernel and with `group-bases-kq-compacted` (chosen through
`ZERO_KERNELS`). Tokens/s, mean of two rounds in mirrored order, NVFP4 cache, all experts resident; `zero bench -p 1024
-n 128 -r 5` and `zero bench --generate --modes plain,mtp -n 128 -r 3` on `prompts/bench-code.txt` and `bench-prose.txt`
(decode tokens/s).

| | 4, shipped | 4, kq | 9, shipped | 9, kq |
|---|---:|---:|---:|---:|
| pp1024 | 927 | 943 | 946 | 943 |
| tg128 | 23.31 | 23.30 | 23.35 | 23.43 |
| decode, code | 23.30 | 23.32 | 23.33 | 23.33 |
| decode, prose | 23.31 | 23.47 | 23.43 | 23.43 |
| MTP, code | 46.49 | 46.68 | 46.67 | 46.80 |
| MTP, prose | 26.30 | 26.39 | 26.41 | 26.46 |

- **No difference that can be told from noise, and no loss.** The same configuration moves by up to 1.5 % between the
  two rounds. `gdn_decode` is about 3 % of a token, so the chain's 4 % for period 9 is about 0.1 % of a token.
- All 8 runs gave the same output token ids, plain and MTP.
- `gdn_lazy_test` passes for both periods with both kernels.
- Not measured: the cost of `settle()` with up to 8 records instead of 3.
- **To be reviewed:** both shipped without a soak in the model. `ctest` was stopped after 394 of 545 tests, all passed.

## Loads, cache settings (2026-12-27)

Same arguments, same bits (`same` in all three tests, three runs). "chain" is `chain.cpp`, "one" is `bench/1g` (30 runs).

| variant | chain | one |
|---|---|---|
| unchanged copy | 1.015 | 0.99-1.00 |
| scalars-late: step count, dt, a no longer waited for before the state loads | 1.01 | 1.02-1.03 |
| kq-ahead: K and Q loaded while state rows are still under way | 1.015 | 0.99-1.00 |
| loads-l1uc-l3uc, -l1uc-l3c, -l1s-l3uc, -l1c-l3c (state loads) | 1.006-1.016 | 0.99-1.00 |
| stores-l1uc-l3wb, -l1s-l3uc (state stores; shipped: l1uc-l3uc) | 0.98 | 0.96-0.97 |
| stores-l1wb, -l1s-l3wb | 0.94 | 0.93 |

**None ships.** `scalars-late` was above the noise only for a lone dispatch (1.017, 1.031, 1.021 in three runs of 100
against the shipped kernel, an unchanged copy 0.99-1.00 in the same runs). It gains nothing back to back, nor in the
five-kernel chain above (0.999x), which is how the engine runs the kernel. Dropped from shipping after review; the folder
stays. It passes the boundary run in the shipped kernel's place.

Not tried: fusion with `gdn_out_sigmoid` (one group a head, 8 rows a thread, 256 registers, new arguments).

`rows2-a64`, `rows4-a64`, `store-cached` and `store-uncached` had the lost address carry at their state address (fixed in
`shaders/` on 2026-12-24); fixed here too on 2026-12-27.

## A math result in its own register (2026-12-31)

`variants/math-result-apart` moves three results to `r15`, `r16` and `r17`, so that no other dword of a result's register is read while the
`math` runs: Intel's compiler waits for the whole register there (`asm-check`, `tokens`). Nothing was seen to go wrong before. No wait
added. `asm-check --renamed`: 0 differ. Same bytes on every `bench/` and `tests/` case. Shipped. Timed old against new (`ze_studio --repeat 30`): old/new 1.006 (p10-p90 0.963-1.029), level. In the model (Qwen4-35B-A3B, NVFP4 KV, order new, old, old, new): tg128 23.82 and 24.03 t/s new, 23.82 and 24.02 old.
