# Expert residency manager

With `--expert-cache-max-slots N`, Zero keeps at most N routed experts of each
layer in unified memory and reads the rest from the SSD. The **expert residency
manager** decides which experts stay. This is a plan; only stage 1 is built.

The goal is less time lost to SSD reads, by reading fewer experts and by
waiting less for the ones read, and keeping the experts a user works with through
idle time and memory pressure. It changes only where and when an expert is
loaded and computed, never which experts a token uses, so outputs stay
bit-identical.
With the default of 0 slots every expert is resident and none of this applies.

## Today

| Event | Behaviour |
| --- | --- |
| A miss with no free slot ([planner](../studio/expert_plan/expert_plan.cl)) | Least recently used, one cache per layer. Experts of the current call are pinned. Misses picked by more rows get slots first; the rest run from scratch. |
| 300 s without use ([monitor](../src/runner/expert_reclaim.cpp)) | The whole cache is dropped. |
| Memory pressure | The highest-numbered slots of every layer are released, whatever they hold. |
| A decoded layer with a miss | With NVFP4, the GPU computes the cached experts while the host reads ([stage 1](#compute-during-the-read)). With f32, and in layer 0, it waits first. |

How often an expert was used before the current call plays no part. See
[expert streaming](expert-streaming.md) for loading and mapping.

## Cutting the cost of loading

In the `zero bench` runs of [expert streaming](expert-streaming.md), a decoded
token takes about 60 ms at 64 slots, 48 ms at 128 and 42 ms with every expert
resident. All of the following keep the output bits.

| Way | Effect | Plan |
| --- | --- | --- |
| Compute cached experts while the missing ones are read | Less waiting, same reads | Built, stage 1 |
| Read each expert once per prompt | Fewer prompt reads | Stage 2 |
| Better choice of what stays | Fewer reads, a small gain | Stages 3 to 6 |
| Guess the next layer's experts and read early | Less waiting, more reads | Research |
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
says little about long ones. It also needs a new prompt recording.

### Guess the next layer's experts

This is not the "knows the future" row below, which needs every later choice and
cannot be built. It is a guess one layer ahead from data already there: apply the
next layer's router to this layer's input and start reading its top experts. A
wrong guess is a wasted read.

sglang and janas do this. inferzero built it and keeps it off for Qwen4, where
guesses caught 47 to 49% of misses at 2.1 to 2.7 wasted reads for each one
caught. A guess made later, after this layer's experts are summed, should be
better and leaves less time. It is not measured. Stage 1 hides part of the same
wait, so judge this after it.

If built: a missing expert is read before any guess, guesses go to staging and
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
| Score and victim choice | GPU, `expert_plan` | Update scores and pick victims on every call. |
| Retention | Host, the cache monitor | Choose what survives idle time and memory pressure. |
| Trace and replay | Host tools | Record routes once and compare rules offline. |

`ExpertCache` stays the owner of storage and mappings.

### Score

Each layer has a clock that counts planner calls: one per decoded token and one
per prompt piece. Each of its 256 experts has a score, kept while it is not
resident.

* On use, `score = score · 2^(−age / H) + w`, with `age` in calls since the last
  use. `w` is 1 while decoding and, for a prompt piece, the share of its rows
  that picked the expert.
* The victim is an empty slot, else the unpinned slot with the lowest decayed
  score. Ties go to the lower slot.
* `H` starts at 16 calls.

Storing `log2(score) + last / H` orders slots without an `exp2` per comparison
and changes only when the expert is used. The clock needs rebasing before f32
loses precision. One number per expert is enough, so the state grows by 1 KB a
layer. The planner already ranks 256 keys, so its time should stay about the
same.

The ranking of misses within one call stays, including the
[image ranking](mmproj.md#expert-residency-after-image-prefill). Both the `.cl`
baseline and the hand-kept `.asm` change.

### One pool

All Qwen4 experts have the same size, so any layer can use any slot. This is a
larger change than the score: one set of expert planes replaces one per layer,
and a victim search covers 40 times as many slots (2,560 at 64 per layer),
where the planner ranks 256 keys today. llama.cpp avoids the search with eight
recency lists, one per score class, but its rule is not the one that gains at
128 slots.

Searching all slots needs a new search: today's planner compares every key with
every other, which at 2,560 keys is 100 times the work. One reduction for each
missed expert is the simplest, and its time is unmeasured. If it shows, evict
the lowest score among a random sample. Reads per decode token:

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

**Build two pools, not one.** Each holds 20 layers, stays under 4 GiB even with
all 256 experts of a layer (2.8 GiB) and leaves the expert kernels unchanged.
Reads per decode token:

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

### Retention

Scores give the monitor an order it lacks today. It needs one operation,
**compact then trim**: copy the best experts above the new limit into the worst
slots below it, update the owner table, then release the tail pages.

* **Memory pressure:** compact then trim instead of cutting off the tail.
* **Idle:** at the timeout keep a hot core of each layer; drop the core after a
  second, longer timeout. The core's size and that timeout are still to choose.

Only the submitting thread may use the copy list, but the monitor trims from its
own thread while idle, when no batch is coming to do the copies. So the monitor
needs a copy list of its own. It holds the cache's lock while it works, so a
request that arrives meanwhile waits.

The trace cannot value this. Measure the time to first token and the reads of
the first 64 tokens after an idle trim.

## Stages

Build, check and measure one stage before starting the next.

| Stage | Build | Pass when |
| --- | --- | --- |
| 1 | **Compute during the read**, NVFP4 decode (built) | Logits bit-identical to resident at 8 and 64 slots ([check](../src/runner/expert_cache_check.cpp)); resident speed unchanged; over repeated runs, decode tokens/s up at 64 slots and not down at 128 |
| 2 | Read once per prompt | Logits bit-identical; fewer prompt reads and faster prompts at 64 slots |
| 3 | A trace recorder, a tested replay tool, and two workloads: this one and real agent transcripts | Replayed LRU matches the engine's decode reads within 1%; an `H` chosen on one workload still beats LRU on the other |
| 4 | The score in `expert_plan` | `expert_cache_test` updated first; logits bit-identical; planner time not up; over repeated runs, decode tokens/s up at 64 slots and not down at 128 |
| 5 | Compact then trim for pressure, then the idle hot core | Cache test passes; time to first token after idle not worse; memory targets still met |
| 6 | Two pools of 20 layers, for 128 slots per layer and up | Replay shows the gain on both workloads; then the checks of stage 4 |
| 7 | Guessing the next layer's experts | Research only |

Stage 3 needs no engine change: `Qwen4ZeOptions::expert_activity` already
exposes each call's choices.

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
