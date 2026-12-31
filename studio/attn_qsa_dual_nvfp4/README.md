# attn_qsa_dual_nvfp4

Sparse attention over two KV stores: a shared prefix and a private tail. The engine runs it only for split KV
(`layers/split_kv.cpp`, `runner/kv_prefix.cpp`), not for a sequence of its own, so `zero bench` does not show it.

**`first-early` is shipped (2026-12-28).** In the sections before "Shipping", "shipped" means the kernel before it, now the
variant `shipped-waited-loads`.

## Variants

| Variant | What changes | State |
|---|---|---|
| `rows-paired` | the key rows are unpacked two at a time, the second row's scratch in `r109`-`r111` | same bits, not shipped |
| `no-bank-conflicts` | `rows-paired`, and registers renamed until `asm-check` reports no bank finding | same bits, not shipped |
| `rows-early` | `no-bank-conflicts`, each lane fetches its row's lines before the chunk's barrier | no gain, kept |
| `values-ahead` | `no-bank-conflicts`, both eight-row loops load the next round's scales and rows 0-3 | 8 queries 1.06x, kept |
| `query-ahead` | `values-ahead`, the four query loads are all asked for before the first is waited for | 1 query +3 %, kept |
| `first-early` | `query-ahead`, the prefix loop's first round is asked for before the head weights are scaled | **shipped** |
| `shipped-waited-loads` | the kernel before `first-early` | kept for comparison |

## Tests

`tests/*.yaml`, run by ctest (`ze_studio_case_attn_qsa_dual_nvfp4_*`) with the studio on. Variants must give the shipped
kernel's bits; the shipped kernel is held to `reference/reference.cpp`, which joins prefix and tail and calls the reference
of `attn_qsa_nvfp4`. 8 tokens with chosen numbers of prefix and tail keys, 2 KV heads, 2 runs.

| Case | Queries, values | Against the CPU |
|---|---|---|
| `zero` | all 0, any | equal bits: every weight is 1 |
| `even` | small, codes without sign | within 1e-6 (shipped: 2.9e-7) |
| `peaks` | noise, any | within 1e-6 (shipped: 9.5e-7) |

Eleven copies with one wrong register each (the init, both key loops' eight-row and four-row paths, both one-row paths, a
score, a reduction, the maximum's two ends) all fail `even`, by 1e-2 or more, and `peaks` misses two of them (a head with
its neighbour's weight in the four-row paths). `zero` catches only those that do not mix up heads.

`even` with signed value codes was off by 2.9e-4 for the shipped kernel: with every key weighted the sums cancel, and a
1 ulp difference of `math.exp` grows.

## Timing

`bench/qsa-4096-1.yaml` and `-8.yaml` have the engine's shape at a prefix of 4,096 keys and 1 or 8 queries; variants are
held to the shipped bits. `qwen4_split_kv_bench` runs two kernel folders in turn on the same data and fails if a byte of
the output differs:

    cmake --build build --parallel 4 --target qwen4_split_kv_bench
    build/qwen4_split_kv_bench CANDIDATE_DIR qsa-PREFIX-QUERIES[-HISTORY] samples.csv build/ze

`CANDIDATE_DIR` is a copy of `build/ze` with the variant's `.bin` (`ocloc asm -file attn_qsa_dual_nvfp4.bin -dump . -device
arl-h` in a copy of the variant folder).

## rows-paired (2026-12-28)

Built from the `stall` report of `asm-check`, which put the waits of the unpacking at 715 clocks in one turn of each loop,
196 afterwards. The text of the unpacking occurs in both key loops and both single-row paths; all of them are reordered.

Speed of the shipped kernel over the variant's, mean of 12 runs each, and of the shipped kernel against itself:

| Prefix-queries-history | Variant | Control |
|---|---|---|
| 4096-1 | 1.014 (1.002-1.035) | 1.000 (0.986-1.010) |
| 4096-8 | 1.002 | 0.998 |
| 4096-64 | 1.003 | 0.997 |
| 4096-256 | 1.004 | 1.001 |
| 32768-64 | 1.004 | 0.998 |
| 4096-64-4096 | 1.006 | 1.001 |

- 1.4 % at one query (about 0.5 us of a 35 us append), nothing that stands out of the noise from 8 queries on.
- The clock figure of `stall` is for a thread alone: with the other threads of the EU at work they fill the waits.
- A copy that gave one row its neighbour's scale failed the output check at 4096-1, 4096-64 and 4096-64-4096.
- The full `ctest`, the soak and the shipping came later: see "Shipping".

## no-bank-conflicts (2026-12-28)

- The sums of the first key loop go straight into their final registers (32 copies gone), and values were renamed in both
  key loops, the merge loops, the scoring loop and the maximum. `asm-check`: 145 bank findings before, none now; no errors,
  and the three warnings of the shipped kernel. Its 10 `latency` findings are untouched.
- Same bytes as shipped from `qwen4_split_kv_bench` at 23 shapes. The first merge loop runs only where the prefix ends
  inside a four-row block (4097-1, 2049-1, ...); the other shapes never checked it.

Speed of the shipped kernel over the variant's, mean of 6 interleaved runs each:

| Prefix-queries-history | `no-bank-conflicts` | `rows-paired` | Control |
|---|---|---|---|
| 4096-1 | 1.012 (1.009-1.016) | 1.008 | 1.000 |
| 4096-8 | 0.997 | 1.001 | 0.999 |
| 4096-64 | 0.999 | 1.009 | 1.000 |
| 4096-256 | 1.009 | 1.014 | 1.004 |
| 4096-64-4096 | 1.013 | 1.008 | 0.998 |
| 4097-64 | 1.010 | 1.005 | 1.003 |
| 32768-64 | 1.009 | 1.004 | 1.001 |
| 131072-32 | 1.006 | 1.002 | 0.999 |

At most about 1 % over the shipped kernel, and not clearly more than `rows-paired`.

## Loading ahead (2026-12-28)

Built from the `latency` reports of `asm-check`. Speed over the shipped kernel, the studio bench cases, 3 rounds
(`rows-early` one round):

| Variant | 1 query | 8 queries |
|---|---|---|
| `no-bank-conflicts` | 1.014-1.018 | 0.984-0.986 |
| `rows-early` | 0.99 | 1.02 |
| `values-ahead` | 1.007-1.013 | 1.057-1.061 |
| `query-ahead` | 1.025-1.042 | 1.054-1.063 |
| `first-early` | 1.043-1.048 | 1.059-1.061 |

`first-early` with `qwen4_split_kv_bench`, against shipped, at 15 shapes, all the same bytes: 1.044-1.049x at one query
(4096-1, 4097-1, 2049-1), 1.024-1.029x where the bench calls it faster at 8 and 64 (4096-8, 4096-64, 4097-64,
32768-64, 131072-32), and no difference beyond its noise at the other seven, none of them slower.

- `values-ahead` sends the next round's loads into the same registers as soon as rows 0-3 are decoded, and only where a
  full block of eight follows, so no load is in flight behind a loop. Its `tokens` warnings are routes on which one
  would be: the rule does not know the condition. No free register was needed beyond `r88` and `r101`.
- Proof: the studio tests, also with `--boundary 1` in the shipped kernel's place. Broken copies that fail every case:
  a wrong row in either loop's first loads or in the loads ahead, a wrong list offset or a last round without loads in
  either loop, a wrong offset of a query load or of its store.
- `rows-early`: fetching the lines early did not help, so the gain above is latency hidden, not cache misses. A copy of
  it that also waited for those loads right after the barrier was 0.86x at one query and 1.05x at eight.
- Ceiling probes (wrong output): every key and value load at one row, 1.37x at one query and 1.16x at eight; only the
  scoring loop's key load, 1.10x and 1.02x. They also send one line a message where the kernel sends eight, so they
  overstate what loading ahead can give.

`latency` reports left in `first-early`, none measured on its own:

| Loads | How often | Why left |
|---|---|---|
| the scoring loop's keys | every round | tried as `keys-ahead`, below: slower |
| a lane's cell, two places | once a chunk | what it brings is the address of the next load |
| the tail loop's first round | once a chunk, tail rows | about 3 instructions of room where its cursor is known, not 16 |
| the one-row paths, the merge loops | at most 7 rows a chunk, or at the boundary | |

`keys-ahead` is `first-early` with the next round's keys and scales asked for at the end of each round. No register is
free over the whole scoring loop, but `r122`-`r126` are from the end of a round to the top of the next, so the loads land
there and are moved down. The first round of a chunk asks before the loop. Same bytes in the studio tests, a copy that
takes the wrong next cell fails them, but it is **slower** than `first-early` (3 runs, studio bench cases):

| Variant | 1 query | 8 queries |
|---|---|---|
| `first-early` | 1.035-1.061 | 1.056-1.061 |
| `keys-ahead` | 1.013-1.039 | 1.039-1.045 |

The `latency` report on those loads stays, now at the first round's.

**Why.** Two more variants: `cells-once` (`first-early` without the lookup of the key's cell in every round: a thread's
four cells are gathered once a chunk into `r0`, which nothing reads after the start) and `keys-cells` (`keys-ahead` with
the same). The lookup was not the cost: `cells-once` is no faster than `first-early`, and `keys-cells` is still slower at
8 queries. The counters show the same memory traffic and stalls; with the keys loaded ahead the GPU runs at about 1 %
lower clock, in any order of the run (2141-2147 against 2166-2167 MHz at 8 queries), which is about half the loss.

**Code position.** Copies shifted by 1-3 `nop`s before the scoring loop, against the shipped kernel as it is (3 runs):

| Code | 1 query | 8 queries |
|---|---|---|
| shipped, shifted | 0.981-1.000 | 0.992-0.998 |
| `first-early` | 1.041-1.057 | 1.049-1.055 |
| `first-early`, shifted | 1.012-1.043 | 1.046-1.052 |

At 8 queries the gain of `first-early` does not depend on where its code sits. At one query part of it does: take 1-5 %,
not the 4 % of the table above. The shipped kernel already sits well. `keys-cells` is level with `first-early` within
this spread at one query, and 2 % slower at 8 at all four positions.

The full `ctest`, the soak and the shipping came later: see "Shipping".

## Run count (2026-12-28)

The engine always sends 32 runs (`qwen4_attn_segments`), one 64-key chunk a group at a full list. Only sequences that
share a prefix call it (`zero-server --parallel` above 1 with an NVFP4 cache; drafting turns sharing off, so never the
MTP check): their prompts with up to 256 tokens a dispatch (`prefill_record.cpp`), their plain decode with one, and the
joint step of several sequences with one each (`verify_joint_attn.cpp`). The bench cases with grid `{2, tokens, runs}`,
shipped kernel before `first-early` was shipped, median µs of 3 runs (9 at 4 tokens), kernel alone:

| Tokens | 32 runs | 16 runs | 8 runs |
|---|---:|---:|---:|
| 1 | 72-73 (first run 87) | 83-90 | 110-111 |
| 2 | 101-102 | 102-106 | 124 |
| 4 | 151-155 in 6 runs, 174-191 in 3 | 169-170 | 154-158 |
| 8 | 305-321 | 277-297 | 262-264 |

`first-early` follows the same pattern. **No change:** 32 is best or level at 1-4 tokens. Fewer runs pay from 8 tokens
(1.16x), which prompts reach, but they would add the partial sums in another order, so the output's last bits would differ.
More than 8 tokens were not timed here, and `attn_merge` was not either; fewer runs also give it less to read.

## Shipping (2026-12-28)

`first-early` replaced the kernel. Only its `.asm` differs from the old folder.

- `ctest`: 593 of 593 with the studio off. The three studio cases pass, also with `--boundary 1`: within 1e-6 of the CPU
  reference, and the same bytes as `shipped-waited-loads`.
- Soak in the model (Qwen4, NVFP4 KV, all experts resident, 6,000 shared prefix tokens): two sequences forked from a
  checkpoint, with synthetic token ids. Each round appended prompts of 1 to 300 tokens to one of them, decoded 8 tokens, and ran 4 joint steps of
  both. 80 rounds with the old kernels and 80 with the new ones gave the same logit hashes in every round and in both
  builds, as did 2 rounds without sharing. A copy with one value scale doubled changed the prompt and decode hashes.
  A `unitrace` run of the joint steps alone shows the kernel called by them. No GPU reset.
- Not run: the server over HTTP, and a load beside other processes on the GPU.
- `asm-check`: no errors. Its `tokens` warnings (106 more than before) are routes on which a load ahead would be in
  flight. Read by hand: a load is sent only where the loop runs another full block, which takes it, and nothing reads
  or writes its registers in between. The two new `pairs` warnings are jumps on bounds that are the same for all threads.

`qwen4_split_kv_bench`, old against new, the median of 24 rounds (same bytes at every shape):

| Prefix-queries-history | Speed |
|---|---:|
| 4096-1 | 1.048 |
| 4096-64 | 1.024 |
| 4096-128 | 1.021 |
| 4096-256 | 1.020 |
| 32768-256 | 1.018 |
| 4096-256-300 | 1.015 |

A prompt's tokens go to the kernel in slices of up to 256, so its gain there is about 2 %, not the 4-5 % of one token.
The single rounds spread widely from 64 queries on, and there the bench mostly calls the two indistinguishable.

## `one-scale-multiply` (2026-12-31): shipped

As in `studio/attn_qsa_nvfp4`, the scales now carry 2^100, the query 2^26 and the value weights 2^26, so each FP32 product is
the same and one multiply a code is left out: all 32 of the key loop, all 48 of the four value loops and the four of the two
tails. The value loops load their weights straight from local memory, so there is no `mov` to turn into the multiply. It is
done where the weights are made instead: one `mul` after `math.exp`, after the weight sum has taken the unscaled value. The
query takes eight `(W) mul (16|M0)` for its four pieces. Waits were shortened by hand (`asm-check`: no errors, 111 warnings,
as many as the shipped kernel).

Same bits as the shipped kernel on all three `tests/` cases and both `bench/` cases. Time against it, two rounds: 1 query
1.000-1.001x, 8 queries 1.011-1.014x (an unchanged copy: 1.000x). Not run: `zero bench`, which does not reach this kernel,
and `qwen4_split_kv_bench`.
