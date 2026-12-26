# Expert residency manager

With `--expert-cache-max-slots N`, Zero keeps at most N routed experts of each
layer in unified memory and reads the rest from the SSD. The **expert residency
manager** decides which experts stay. Stages 1 to 6 are built, with the checks in
[stages](#stages) partly open.

The goal is less time lost to SSD reads, by reading fewer experts and by
waiting less for the ones read, and keeping the experts a user works with through
idle time and memory pressure. It changes only where and when an expert is
loaded and computed, never which experts a token uses, so outputs stay
bit-identical.
With the default of 0 slots every expert is resident and none of this applies.

## Today

| Event | Behaviour |
| --- | --- |
| A miss with no free slot ([planner](../studio/expert_plan/expert_plan.cl)) | The expert with the lowest [score](#score) goes, one cache per layer. Experts of the current call are pinned. Misses picked by more rows get slots first; the rest run from scratch. |
| `--expert-cache-idle-timeout` without use, off by default ([monitor](../src/runner/expert_reclaim.cpp)) | The whole cache is dropped, or all but a [core](#retention) of each layer. |
| Memory pressure | The highest-numbered slots of every layer are released, after the best-scored experts are copied below them. |
| A decoded layer with a miss | With NVFP4, the GPU computes the cached experts while the host reads ([stage 1](#compute-during-the-read)). With f32, and in layer 0, it waits first. |
| `zero serve` starts again | The experts the last run held are loaded, the best-scored first, as far as slots and memory allow ([list](expert-streaming.md)). |

See [expert streaming](expert-streaming.md) for loading and mapping.

## Cutting the cost of loading

In the `zero bench` runs of [expert streaming](expert-streaming.md), a decoded
token takes about 60 ms at 64 slots, 48 ms at 128 and 42 ms with every expert
resident. All of the following keep the output bits.

| Way | Effect | Plan |
| --- | --- | --- |
| Compute cached experts while the missing ones are read | Less waiting, same reads | Built, stage 1 |
| Read each expert once per prompt | Fewer prompt reads | Built, stage 2; not timed |
| Better choice of what stays | Fewer reads, a small gain | Stages 3 to 6 |
| Guess the next layer's experts and read early | Less waiting, more reads | Closed, not built |
| More slots | Fewest reads, about 4 GiB per 64 slots | A setting, nothing to build |

The reader already uses direct I/O, 16 workers and one packed record per expert.
Compressing the records would not help: zstd shrinks three samples of the file
by 1 to 2%.

### Compute during the read

Built for one-token steps on the prompt graphs, which is how NVFP4 decodes, in
layers 1 and up:

1. `expert_plan` picks a slot for each of the eight routes. It writes two route
   lists, the cached experts and the missed ones, with ~0 in the other places.
2. On a miss, the GPU asks the host and does not wait.
3. `moe_iq4xs_row` and `moe_q4k_row` run the cached routes, and the shared
   expert runs. A work-group returns at once on ~0.
4. On a miss, the GPU waits and runs the two kernels again on the missed routes.
   Without one it jumps over the wait and these dispatches.

A cache that has to grow drains the queue before the host maps pages, so such a
step overlaps nothing. f32 decoding, layer 0, prompt pieces and speculation
checks still wait first.

Measured 2026-12-25 against `7b8538f6` on UD-IQ4_XS with
`zero bench -ctk nvfp4 -ctv nvfp4 -p 512 -n 128 -r 5`, in tokens/s, mean of
three alternating runs of each build:

| Slots | Decode before | Decode after | Prompt before | Prompt after |
| --- | ---: | ---: | ---: | ---: |
| All resident | 23.09 | 23.38 | 823 | 845 |
| 64 | 13.42 | 14.09 | 265 | 267 |
| 128 | 19.09 | 19.27 | 484 | 484 |

Decode is 5% faster at 64 slots, near the 6% estimated beforehand. At 128 the
difference is within run-to-run noise. Both builds read the same experts while
decoding. The most this can save is the GPU time of the experts already cached.

### Read once per prompt

A long prompt runs in pieces, and each piece goes through all layers before the
next starts, so a layer reads experts again for every piece. Taking a group of
pieces through one layer before the next layer reads each expert once per group.
Pieces stay in order, since a token's attention and recurrent state use the ones
before it. In the trace's long prompts, the pieces use 3.0 times as many experts
between them as the whole prompt does with 512-token pieces, and 2.0 times with
1,024. These are counts from the trace and not engine reads.

The group has a fixed size, because the state passed between layers is 32 KiB a
token: 128 MiB for 4,096 tokens, 1 GiB for 32,768. Reads grow with the number of
groups. Groups of 1,024 tokens remove 58% of the trace's repeated reads and
groups of 2,048 remove 92%, but its longest prompt has 2,444 tokens, so this
says little about long ones.

Built with groups of 2,048, on the graph that resident prompts of that length
already use: two 1,024-token chunks go through a layer in turn, then one expert
pass covers both. A prompt under 2,048 tokens gains nothing. Layer 0 still loads
per chunk, and several `zero serve` slots, drafting and images do not pair.
Larger groups are not built. `zero serve` with one slot now takes 2,048 tokens
between scheduler turns here too, so a cancel can wait about twice as long.

Checked 2026-12-25: logits, selections and expert activity match all-resident at
8 and 64 slots with both KV types ([check](../src/runner/expert_cache_check.cpp)).
A synthetic 3,109-token prompt read 8,901 experts at 64 slots, against 10,833
without grouping. Prompt speed was measured [with the later stages](#measured-with-stages-2-to-5).

### Guess the next layer's experts

This is not the "knows the future" row below, which needs every later choice and
cannot be built. It is a guess one layer ahead from data already there: apply the
next layer's router to this layer's input and start reading its top experts. A
wrong guess is a wasted read.

sglang and janas do this. inferzero built it and keeps it off for Qwen4, where
guesses caught 47 to 49% of misses at 2.1 to 2.7 wasted reads for each one
caught. A guess made later, after this layer's experts are summed, should be
better and leaves less time. It is not measured.

Closed 2026-12-26, not built. At 128 slots, 32 decoded tokens of the benchmark
read 0 to 33 experts, so there is nothing to hide. Only near 64 slots does
decoding wait for the disk (611 to 1,191 experts). inferzero's gains from the
guess, 9% with 4 GB of experts and 5% with 8 GB, are for Qwen3.5-35B, not this
model.

If reopened: a missing expert is read before any guess, guesses go to staging and
evict nothing, and only experts the guessed router scores high are read. The
threshold is unmeasured, since the trace does not record router scores.

## Which experts stay: measurements

The trace holds 17 mixed requests (code review, German, a docs summary, a story,
maths, French, a tool call and agent turns with follow-ups): 4,352 greedy decode
tokens, NVFP4 KV, UD-IQ4_XS on the Arc 140T, the cache kept across requests.
Routes were recorded once with every expert resident and replayed offline. On
four of the requests, replayed LRU read about 50,200 experts while decoding at 64
slots and the engine itself read 49,781. Prompt reads replay about 10% low and
are not used below.

Experts read from the SSD per decode token, by slots per layer:

| Rule | 32 | 64 | 128 | 192 |
| --- | ---: | ---: | ---: | ---: |
| LRU (today) | 92.2 | 45.5 | 13.5 | 3.50 |
| Uses decayed with a 16-token half-life | 85.1 | 42.5 | 13.1 | 3.10 |
| LRU-2 | 87.6 | 44.2 | 14.0 | 3.69 |
| Segmented LRU, 0.7 protected | 88.4 | 44.5 | 13.5 | 3.43 |
| All-time use count (LFU) | 112.2 | 60.2 | 17.5 | 3.87 |
| Strata/granit swap rounds, every 4 tokens | 125.1 | 72.4 | 28.1 | 8.90 |
| No slot for a miss much colder than the victim | 98.5 | 49.0 | 14.1 | 3.57 |
| Belady (knows the future) | 54.2 | 23.7 | 6.35 | 1.45 |

- **A long memory hurts.** Favourites depend on the text: two requests share 47%
  of their 64 most used experts of a layer (25% would be chance).
- **A short memory helps a little:** 3 to 11% fewer reads. Layer requests to the
  host fall less, 2.6% at 64 slots.
- **Rules built around a CPU fallback do not carry over.** In Strata, granit and
  llm.asm the CPU computes a miss, so it need not displace anything. Here a miss
  is a read, and refusing it a slot only means reading it again.
- **Shielding the cache from prompts changes nothing** (inferzero's rule: 45.4
  against 45.5 at 64 slots).
- **Most of the gap to Belady needs prediction,** which no score of past use
  gives.

The swap rounds were adapted to a cache per layer, so they show how the idea
behaves here and say nothing about those engines' speed.

### Layout and llama.cpp's rule

A second replay compares where the slots go. It breaks ties differently, so its
LRU row differs slightly from the one above. Reads per decode token:

| Layout and rule | 32 | 64 | 128 | 192 |
| --- | ---: | ---: | ---: | ---: |
| Per layer, LRU (today) | 92.2 | 45.5 | 13.5 | 3.40 |
| Per layer, 16-token half-life | 85.1 | 42.5 | 13.1 | 3.09 |
| Per layer, llama.cpp's rule | 85.3 | 42.2 | 13.4 | 3.41 |
| Uneven layer sizes, LRU | 94.2 | 45.6 | 12.7 | 3.17 |
| One pool, LRU | 93.8 | 43.0 | 12.5 | 2.89 |
| One pool, 16-token half-life | 92.9 | 41.9 | 12.1 | 2.56 |
| One pool, llama.cpp's rule | 84.8 | 41.6 | 13.5 | 3.16 |
| One pool, Belady | 46.7 | 19.3 | 5.07 | 1.06 |

- **One pool for all layers helps from 64 slots up.** With the score it reads 8%
  less than today at 64 slots, 10% less at 128 and 25% less at 192, where there
  is little left to read. At 32 slots it gains nothing. Over the per-layer
  score, the pool itself saves 1%, 8% and 17% at those sizes, and at 32 slots it
  reads 9% more.
- **The half-life is not delicate.** Per layer, 8 to 32 calls are within 3% of
  each other at every size.
- **llama.cpp's rule matches the score at 32 and 64 slots** and does not help at
  128 or 192.
- **Fixed uneven layer sizes give little.** Sizes were taken from the first half
  of the trace.

## Which experts stay: design

| Part | Runs on | Job |
| --- | --- | --- |
| Score and victim choice | GPU, `expert_plan` or, for pooled slots, `expert_pool_plan` | Update scores and pick victims on every call. |
| Retention | Host, the cache monitor | Choose what survives idle time and memory pressure. |
| Trace and replay | Host tools | Record routes once and compare rules offline. |

`ExpertCache` stays the owner of storage and mappings.

### Score

Each of a layer's 256 experts has a score, kept while it is not resident.

* Every planner call (one per decoded token and one per prompt piece) multiplies
  all scores by `2^(−1/16)`, so a score halves in `H` = 16 calls, and adds `w`
  to each expert it uses. `w` is 1 while decoding and, for a prompt piece, the
  share of its rows that picked the expert.
* The victim is an empty slot, else the unpinned slot with the lowest score.
  Ties go to the lower slot.

Decaying every score on every call needs one multiplication per expert and no
clock, `exp2` or rebasing. Scores are never negative, so their bits compare as
unsigned integers in the search. They follow the owners in the layer's state,
which is 2 KB. Weighting every use 1 would be simpler, but read 0.6% more at 64
slots and 2 to 5% more at 128 and 192.

A call with a miss reads the 256 keys eight at a time. In the
[kernel studio](../studio/expert_plan/README.md) a decoded step with one miss
takes 22 µs, against 57 µs with the first, one value a load, and a step with
every route cached takes 17 µs with both.

The ranking of misses within one call is unchanged, including the
[image ranking](mmproj.md#expert-residency-after-image-prefill). There a prompt
piece's counts are priorities, so `w` is in proportion to priority.

### One pool

All Qwen4 experts have the same size, so any layer can use any slot. This is a
larger change than the score: one set of expert planes replaces one per layer,
and a victim search covers 40 times as many slots (2,560 at 64 per layer),
where the planner of a layer's own slots ranks 256 keys. llama.cpp avoids the
search with eight recency lists, one per score class, but its rule is not the
one that gains at 128 slots.

The built search takes one reduction over the slots for each missed expert.
Evicting the lowest score among a random sample would bound it, at these reads
per decode token:

| Slots sampled for each victim | 64 | 128 | 192 |
| --- | ---: | ---: | ---: |
| All | 41.9 | 12.1 | 2.56 |
| 64 | 42.0 | 12.1 | 2.58 |
| 32 | 42.1 | 12.2 | 2.63 |
| 16 | 42.3 | 12.4 | 2.76 |
| 8 | 43.3 | 12.9 | 3.06 |

* **The pool needs the score.** With plain LRU, a prompt piece that uses more
  experts than the pool holds pushes the first layers out, and a decoded layer
  misses all its experts in 0.18% of calls at 64 slots. With the score it is
  0.045%, against 0.088% today.
* **No floor of slots per layer is needed** on this trace: at 64 slots no layer
  fell below 22, and a floor of 8 or 16 changed nothing.
* **4 GB limit.** The decode down kernel and the prompt expert kernels address a
  weight buffer with 32-bit offsets, so a buffer ends at 4 GiB and the engine
  refuses a larger one. One pool's down weights pass that above 182 slots per
  layer, short of the 192 where the pool gains most. `moe_iq4xs_row` already
  uses 64-bit pointers at the same speed, so the others could follow.

**Two pools, not one.** Each holds 20 layers and stays under 4 GiB even with
all 256 experts of a layer (2.8 GiB). Reads per decode token:

| Layout, with the score | 64 | 128 | 192 |
| --- | ---: | ---: | ---: |
| Per layer | 42.5 | 13.1 | 3.10 |
| One pool | 41.9 | 12.1 | 2.56 |
| Two pools, odd and even layers | 42.0 | 12.1 | 2.55 |
| Two pools, first and second half | 42.3 | 12.1 | 2.56 |
| Four pools of ten layers | 42.4 | 12.2 | 2.62 |
| Two pools, by layer type (10 and 30) | 42.1 | 12.1 | 2.56 |

Splitting attention from recurrent layers gains nothing. Its 30-layer pool
would pass 4 GiB only above 242 of the 256 slots.

**A prompt must leave each layer its share.** The tables above count decode
reads only. A plain shared pool lets a prompt piece, which uses far more experts
than a decoded token, take other layers' slots, which are then read again. So a
prompt piece may take another layer's slot only while its own layer holds fewer
than N experts and that layer more than N. Decoding takes any slot.

The rule was chosen on the trace above. Both workloads were then recorded again
with prompts read in groups, and replayed. Experts read, decode and prompt
together:

| Slots | Mixed: LRU | score | two pools, shares | Agent: LRU | score | two pools, shares |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 32 | 503,362 | 472,903 | 491,137 | 637,311 | 598,535 | 616,503 |
| 64 | 281,959 | 270,875 | 259,778 | 386,425 | 366,873 | 361,253 |
| 128 | 110,850 | 110,399 | 104,996 | 160,658 | 154,339 | 150,991 |
| 192 | 39,080 | 37,705 | 35,942 | 53,626 | 48,775 | 48,194 |

The score beats LRU on both at every size, by up to 9%. Against a cache per layer
with the score, two pools with the rule read 4 to 5% fewer experts from 64 slots
up on the mixed trace and 1 to 2% fewer on the agent one, and 3 to 4% more at 32.

**Built** for 64 slots per layer and up; below that each layer keeps its own
slots. The even layers share one pool and the odd layers the other, so a layer
is member `layer / 2` of pool `layer % 2`, and an owner is stored as
`member * 256 + expert + 1`.

* [`expert_pool_plan`](../studio/expert_pool_plan/expert_pool_plan.cl) plans
  over a pool's slots, one victim at a time, in the order the replayed rule takes
  them. [`expert_pool_test`](../src/runner/expert_pool_test.cpp) compares the two
  step by step.
* Decoding names slots, so its expert kernels need no change. The prompt expert
  kernels walked each layer's slots and chose the weights by slot number. A
  pool's slots are too many to walk, so a cached list now stays at its expert's
  number, and the upper half of its length says how far the slot is from that
  number.
* The idle core keeps the N best experts of each layer. Under memory pressure a
  pool keeps its best experts, whichever layers they belong to.

In both recordings the engine read what the replay of its rule predicts at 64
slots, within 0.2% for prompts and to 3 experts or fewer while decoding.

### Retention

Scores give the monitor an order. It **compacts, then trims**: copies the
best-scored experts above the new limit into free or worse slots below it,
rewrites the owner table, then releases the tail pages
([rule](../src/runner/expert_compaction.hpp)).

* **Memory pressure:** compact then trim instead of cutting off the tail.
* **Idle:** with `--expert-cache-idle-core N`, the timeout keeps the N best
  experts of each layer, and `--expert-cache-core-idle-timeout` (3600 s) drops
  them. N is 0 by default, which releases everything as before.

The copies run on the context's second copy list, which the monitor's thread may
use. The monitor holds the cache's lock while it works. A request that arrives
during an idle drop stops it at the next copy or released mapping, and finds what
was not released still cached. One that arrives during a pressure trim waits for
it.

The trace cannot value the core. To choose N, measure the time to first token
and the reads of the first 64 tokens after an idle trim.

## Stages

Build, check and measure one stage before starting the next.

| Stage | Build | Pass when |
| --- | --- | --- |
| 1 | **Compute during the read**, NVFP4 decode (built) | Logits bit-identical to resident at 8 and 64 slots ([check](../src/runner/expert_cache_check.cpp)); resident speed unchanged; over repeated runs, decode tokens/s up at 64 slots and not down at 128 |
| 2 | Read once per prompt (built; speed open) | Logits bit-identical; fewer prompt reads and faster prompts at 64 slots |
| 3 | A trace recorder, a tested replay tool, and two workloads: this one and real agent transcripts | Replayed LRU matches the engine's decode reads within 1%; an `H` chosen on one workload still beats LRU on the other |
| 4 | The score in `expert_plan` | `expert_cache_test` updated first; logits bit-identical; planner time not up; over repeated runs, decode tokens/s up at 64 slots and not down at 128 |
| 5 | Compact then trim for pressure, then the idle hot core ([passed](#checked-with-stage-5)) | Cache test passes; time to first token after idle not worse; memory targets still met |
| 6 | Two pools of 20 layers with [shares](#one-pool), for 64 slots per layer and up (built; [no speed gain](#checked-with-stage-6) at 64 slots) | Replay shows the gain on both workloads; then the checks of stage 4 |
| 7 | Guessing the next layer's experts | Research only |

`qwen4_expert_trace record` writes every planner call's choices for a
[workload](../prompts/expert-trace), with what the engine read, and
`qwen4_expert_trace replay` runs the rules over the trace
([tool](../src/runner/expert_trace_tool.cpp)). `mixed.workload` is the requests
measured above. `agent.workload` is a stand-in for agent sessions, made from this
repository's files, not from recorded transcripts.

### Measured with stages 2 to 5

2026-12-25, against `5fe86e09` (stage 1), the mixed workload in one process with
64 decoded tokens a request and NVFP4 KV, two runs of each build in reverse
order, mean tokens/s. The two runs of a build differ by 1.4% or less.

| Slots | | Before | After | Experts read |
| --- | --- | ---: | ---: | ---: |
| 64 | Prompt | 136.8 | 144.8 | 6% fewer |
| 64 | Decode | 12.66 | 13.17 | 4% fewer |
| 128 | Prompt | 188.6 | 194.5 | 5% fewer |
| 128 | Decode | 16.18 | 16.37 | 6% fewer |

All eight runs made the same tokens. The stages were not timed one by one.

With every expert resident, `zero bench -ctk nvfp4 -ctv nvfp4 -r 5` against
`000bbaef`, in tokens/s on 2026-12-26, shows no difference:

| `-p` | Runs each | Prompt before | Prompt after | Decode before | Decode after |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 512 | 3 | 848 | 877 | 23.1 | 22.8 |
| 2,048 | 7 | 956 | 962 | 23.4 | 23.4 |

Checked in the model the same day: trimming the cache in the middle of a
conversation, also to 16 or 4 experts a layer, gives the logits of an untrimmed
run with the same slots, and `--draft` and `-md` with DFlash 2 write the text of
all-resident at 8 and 64 slots.

### Checked with stage 5

On 2026-12-26 on `6dd01d6c`, at 128 slots with NVFP4 KV, one process a run. All
runs of a series made the same tokens.

**Idle drop.** A 2,444-token prompt fills the cache. After each drop, with a 5 s
timeout, comes a follow-up of 26 tokens in the same conversation, then a new
request of 51 tokens, then one of 1,750. Seconds to the first token, mean of
three runs, and how long the drop held the cache's lock:

| Core per layer | Follow-up | Short | Long | Lock held |
| --- | ---: | ---: | ---: | ---: |
| no drop | 0.92 | 1.50 | 7.21 | |
| 0 (default) | 2.84 | 3.66 | 10.93 | 3.0 s |
| 8 | 2.66 | 3.60 | 10.84 | 2.5 s |
| 16 | 2.64 | 3.50 | 10.26 | 2.4 s |
| 32 | 2.35 | 3.29 | 9.91 | 2.2 s |
| 64 | 1.88 | 2.82 | 9.13 | 1.4 s |

The default releases everything, as before stage 5, so the time after a drop is
not worse; it was not timed against a build without the stage. A core of 64 takes
about 1 s off and keeps about 4 GiB while idle, so the default stays 0.

**A request during the drop** used to wait for the drop to end. The monitor now
[gives way](#retention) to it. Seconds to the first token of a request that comes
1.2 s after the timeout, two runs each, against `6dd01d6c`:

| Core per layer | Build | Follow-up | Short | Long |
| --- | --- | ---: | ---: | ---: |
| 0 | before | 4.1–5.1 | 4.8–5.2 | 13.0–18.3 |
| 0 | gives way | 1.5–1.7 | 1.9–2.4 | 7.6–7.8 |
| 64 | before | 2.1–2.5 | 3.5–3.6 | 9.8–10.6 |
| 64 | gives way | 1.7–1.8 | 2.2–2.4 | 8.5–8.7 |

Besides not waiting, the request reads fewer experts, as what was not released
yet is still cached: 2,000 to 2,400 for the follow-up without a core, against
4,421.

**Memory pressure.** The reserve was 1 GiB less than what the filled cache left
available (10,358 MiB), and another allocation then took 1.7 to 2.1 GiB.

* Taken while decoding, the next step trimmed the cache from 8,320 to about
  6,400 MiB, and available memory went back to 11.4 GiB, the reserve plus
  1 GiB. That request decoded 64 tokens in 7.0 s instead of 4.2 s, with the trim
  and the extra reads.
* Taken while idle, the monitor trimmed to 6,524 MiB and left 11.1 GiB
  available, above the reserve. It likely acted while the allocation was still
  filling.
* Once it was freed, the cache regrew on demand and stayed above the reserve. The
  output was that of a run without pressure.
* Run again with the drop that gives way, the trims left available memory above
  the reserve, and all runs made the same tokens.

### Checked with stage 6

On 2026-12-26, `expert_cache_check` gave bit-identical logits, selections and
expert activity against all-resident: with f32 at 8 and 128 slots, with NVFP4 at
8 and 64, and for prompts of 3,000 and 3,109 tokens at 8 and 64 slots.

Pooling does not make decoding faster at 64 slots, which the stage asked for.
It was committed all the same. Measured on 2026-12-26 against `19702d00`, both
workloads with 64 decoded tokens a request and NVFP4 KV, two runs of each build
in alternating order, mean tokens/s. Every run made the same tokens.

| Workload | Slots | Prompt before | Prompt pooled | Decode before | Decode pooled | Experts read decoding |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Mixed | 64 | 146.1 | 144.4 | 13.05 | 13.04 | 2.4% fewer |
| Mixed | 128 | 200.6 | 201.7 | 16.39 | 16.60 | 5.5% fewer |
| Agent | 64 | 131.9 | 131.1 | 11.96 | 11.97 | 1.4% fewer |
| Agent | 128 | 190.2 | 188.2 | 15.43 | 15.45 | 4.8% fewer |

Prompts read 0.5 to 1.8% more experts with pooled slots.

With every expert resident, `zero bench -ctk nvfp4 -ctv nvfp4 -r 5` against
`19702d00` shows no difference beyond noise. Medians in tokens/s:

| `-p` | Runs each | Prompt before | Prompt after | Decode before | Decode after |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 512 | 3 | 902 | 900 | 23.29 | 23.25 |
| 2,048 | 7 | 976 | 961 | 23.13 | 23.06 |

At 2,048 the runs of one build spread over 6%. The three prompt kernels that
changed, `moe_iq4xs_joint`, `moe_iq4xs_a16` and `moe_q4k_f16`, take the same time
as before in the studio (ratio 0.99 to 1.00).

The planner's time was up at first: the compiled pooled kernel took 34-61 µs a
layer on a decoded step with new experts, against 9-12 µs for `expert_plan`. It
is hand-written now and takes 12-17 µs ([times](../studio/expert_pool_plan/README.md#times)).
With every route cached the two planners take the same time. A step with misses
still costs about 0.1-0.2 ms more a decoded token at 64 slots, over 40 layers,
so "planner time not up" is not met.

### Fixed: slots and all-resident differed on some prompts

Until `a85d1dc3`, `hc_down_prefill_long`, which takes prompt pieces of 128
tokens or more, added in another order than the other `hc_down` kernels. The two
modes cut a prompt into different pieces, so after 3,000 tokens of real text
the logits differed by up to 1.9. The expert cache itself computed correctly.
Every `hc_down` kernel now adds in the same order, and `expert_cache_check` runs
a 3,000-token prompt. That check passed with f32. Its NVFP4 run and the two
prompts that first showed the difference were not rerun.

## Before building

- **The benchmark rule.** `AGENTS.md` requires every expert resident for
  inference benchmarks. This work can only be measured with slots, so it needs
  an exception. `zero bench` routes fixed synthetic inputs, which say little
  about real text; time the decode of the trace workload as well.
- **The score's gain is small.** A cache per layer with the score reads 3 to 11%
  less. Decode speed cannot rise by more than reads fall.
- **The slot count that matters.** The score helps at every size. A pool adds
  most at 128 slots and above and costs reads at 32. Stage 1 gains less the more
  slots there are.
- **One workload so far.** The half-life comes from a single trace.

## Other engines

As read in the local checkouts.

| Engine | Which experts stay in device memory |
| --- | --- |
| llama.cpp (`--moe-cache-mib`) | Uses decayed with a 128-token half-life, kept after eviction. Evicts the largest age ÷ 2^class, class = floor(log2(score)). One pool for layers of the same shape. |
| granit | Seeded from a shipped popularity profile. Every one or few decode windows, swaps the most routed absent experts for the least routed resident ones, then decays the counts. Misses run on the CPU. |
| Strata | The same rounds: decay 0.7, a swap needs a lead of 1.5 uses, up to 96 a round. Can save what it learned. Misses run on the CPU. |
| llm.asm | Counts decayed by 0.98 a token; a miss replaces the coldest slot only when 1.25 times hotter, one upload per layer and token. Gives busier layers more slots. Misses run on the CPU. |
| inferzero | LRU in one pool; a prompt's loads go to the eviction end; the order is saved across runs. Tried segmented LRU and fewest-uses and took neither (Qwen4 generation +0.1%). |
| janas | LRU in one pool per expert size; when a pass needs more than fits, evicts what it will want again last. Reads ahead. |
| sglang (paged experts) | LRU per layer; copies predicted next-layer experts into the oldest slots. |
| vllm, vllm-xpu-kernels, stable-diffusion.cpp | No expert paging found. |
