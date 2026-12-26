# Disk-backed Qwen4 experts

Zero keeps every expert resident by default. Pass `--expert-cache-max-slots N` to `zero`,
`zero bench` or `zero serve` to load routed Qwen4 experts from disk as
needed. The alias `--experts-cache-max-slots` works too. N caps the number of
cached experts **per trunk layer**. Use 8 through 256
for Qwen4-35B-A3B, or 0 to restore the default. The lower bound is the number of
experts selected per token. With `--parallel 2` through `--parallel 8`, all
sequences share that limit, one set of expert weights and one reader pool.
The scheduler serializes submissions that use the cache. A joint pass plans
the routes of all its rows together. Active hits stay pinned through the pass
and misses that cannot fit use the existing overflow buffer. KV, recurrent
state and prompt workspaces remain private to each sequence.
Streaming requires Intel's experimental Level Zero command-list jump functions.
The resident mode has no such dependency.

Use `--expert-cache-idle-timeout SEC` to set the idle timeout in whole seconds for
any of the three commands. The default is 0, which disables idle eviction: cached
experts stay while idle, as memory pressure already releases them when something
else needs the room. Normal replacement and memory-pressure eviction stay active.
These cache settings have no effect on resident loading.

With an idle timeout, `--expert-cache-idle-core N` keeps the N most used experts
of each layer at the timeout, and `--expert-cache-core-idle-timeout SEC` (default
3600) releases them later. The default of 0 releases everything at the timeout.
Memory pressure releases slots too, the least used experts first.

While missed experts are read, a prompt computes the experts already in their slots
and the shared expert, then the ones that arrive.

`zero serve` keeps a list of the cached experts and loads them again when it next
starts. The list is `experts.bin.resident` beside the packed experts, or
`MODEL.gguf.resident` without them. It is written when the cache has rested for
5 seconds. At start the listed experts are read, the most used first, after the
server has allocated everything else and only as far as the memory reserve
allows. The list names experts and no weights, so an old or damaged one costs
reads and cannot change the output. Delete it for a cold start.

`--expert-cache-memory-reserve-mib N` sets the target for available system
memory. It defaults to 2048 MiB. A value of 0 disables pressure eviction.
The reserve is a target and does not allocate memory. The separate 1 GiB
safety check when mapping new pages remains in effect at every setting.

`--expert-cache-read-threads N` limits the number of workers for disk reads.
The default is 16. The supported range is 1 through 768, the maximum number
of projection reads in a layer with 256 experts. When reading GGUF, each
active worker uses a separate descriptor and a 2 MiB conversion buffer on
this model.

```sh
./build/zero -m MODEL.gguf --ple ENGRAM --expert-cache-max-slots 128 -p "Hello" -n 64
./build/zero serve -m MODEL.gguf --ple ENGRAM --parallel 1 \
  --expert-cache-max-slots 128 --expert-cache-idle-timeout 60 \
  --expert-cache-memory-reserve-mib 4096 --expert-cache-read-threads 4
./build/zero bench -m MODEL.gguf --ple ENGRAM --expert-cache-max-slots 128 -p 128 -n 64 -r 3 --seed 42 -o json
./build/expert_cache_check MODEL.gguf ENGRAM build/ze
./build/expert_cache_check MODEL.gguf ENGRAM build/ze --nvfp4
```

The NVFP4 check compares each FP32 logit and selected token against
resident execution at 64 slots and at the model's minimum slot count.
It covers the 321-token [RAM benchmark](ram-ttft.md) regression and a
short prompt with routing counters enabled.

## Optional packed experts

The default directory for `MODEL.gguf` is `MODEL.experts/` beside it.
Zero reads `MODEL.experts/experts.bin` if it matches the model. If the file
is missing, startup suggests the split command on stderr and continues with
GGUF reads. An invalid default file triggers a warning and the same fallback.
Resident loading skips discovery.

Packed expert format version 2 groups IQ4_XS weights in 32-row strips.
Version 1 files cannot be reused. To rebuild from the same GGUF, point
`--expert-cache-unpacked-path` at a new or empty directory. Zero leaves
the old file untouched.

Pass `--expert-cache-unpacked-path DIR` with a positive slot limit to pack
experts automatically on the first run. This works with `zero`, `zero serve`
and `zero bench`. For a sharded model, use the same first shard passed to
`-m`. The directory can be on a different SSD.

```sh
./build/zero -m MODEL.gguf --ple ENGRAM --expert-cache-max-slots 128 \
  --expert-cache-unpacked-path "$HOME/.cache/zero/qwen4" -p "Hello"
```

Zero creates the directory if needed. If it is empty, Zero writes one
`experts.bin` file with **all** routed experts before loading the model.
The GPU still loads only the experts it needs. For Qwen4-35B-A3B this takes
16.25 GiB of extra disk space regardless of the slot limit. Later runs reuse
the file. If an explicit directory is nonempty and has no matching valid file,
startup fails without changing its contents. Use a separate directory per model.

To create the default directory and verify the resulting file, run

```sh
./build/zero split-experts -m MODEL.gguf
./build/zero split-experts -m MODEL.gguf --verify
```

The first command packs routed weights once, leaving the original GGUF intact.
It needs no GPU or engram file. The splitter publishes a completed temporary
file without overwriting an existing destination. The second command compares
every record byte for byte with the interleaved GGUF weights. Both commands
accept `--expert-cache-read-threads N` and `--expert-cache-unpacked-path DIR`.

On subsequent starts, Zero checks the file size, layout version, model dimensions
and the source file's device, inode, size and modification time. Startup does
not scan the payload.
Use `--verify` to check for corruption. Move the packed file aside to use the
original reader or to rebuild after replacing the model.

A 4 KiB header precedes the records in layer and expert order. Each record
contains the three GPU-ready projections with their original quantization.
On Arc 140T, the [placement code](../src/runner/expert_place.cpp) maps the
device allocations for CPU writes through DMA-BUF. The reader scatters the
three projections into their final GPU slots, even across physical page
boundaries. Overflow goes to the logical workspace. The original GGUF
reader still needs staging for interleaving. Zero can also use staging when
the driver reports that DMA-BUF export is unsupported.

The integrated GPU and CPU share physical RAM. The driver rejects
`O_DIRECT` reads into the GPU mappings, so the [reader](../src/runner/expert_reader.cpp)
uses one reusable, page-aligned RAM buffer for the whole worker pool.
With a matching packed file this is automatic. On Qwen4-35B-A3B the buffer
is **1.625 MiB total**, independent of the slot limit and prompt size.
Each of the 16 default workers gets a 104 KiB slice. As each `O_DIRECT` read finishes,
its worker copies the bytes to the mapped slots and can immediately reuse
the slice. With one worker the caller reads and copies the whole record.
Direct I/O bypasses the Linux file cache for the payload.

If direct I/O or the aligned buffer is unavailable, the reader uses
buffered scatter reads into the mapped slots. It splits small requests
among spare workers and requests `POSIX_FADV_RANDOM` for those reads.
The fallback requests `RWF_DONTCACHE` or advises `POSIX_FADV_DONTNEED`
and releases speculative read-ahead after about 64 records. The splitter
advises eviction after flushing the completed file. These are hints.
Neither the GPU slot limit nor these hints guarantee a process-wide memory cap.

### Packed expert throughput with direct I/O

The default is 16 workers. A separate comparison using six measurements
per setting on Arc 140T found the largest generation improvement at 64 slots.
Use `--expert-cache-read-threads 8` to select the earlier setting.

| Slots per layer | Workers | PP128 tokens/s | TG64 tokens/s |
| ---: | ---: | ---: | ---: |
| 64 | 8 | 141.61 | 15.30 |
| 64 | 16 | 139.44 | 16.55 |
| 128 | 8 | 309.91 | 20.99 |
| 128 | 16 | 315.04 | 20.80 |

### Direct I/O versus buffered reads with eight workers

On Arc 140T with Qwen4-35B-A3B UD-IQ4_XS, I compared the previous buffered
reader with the aligned `O_DIRECT` implementation on the same packed file.
Both used eight workers. Each reader went first once at each cache size.
I advised eviction of the packed file before each invocation and ran
unprofiled `zero bench -p 128 -n 64 -r 3 --seed 42`. The table shows mean
tokens per second and sample standard deviation over six measurements per
streaming configuration and three for the separate resident run.

| Loading | Slots per layer | PP128 | TG64 |
| --- | ---: | ---: | ---: |
| Resident | All | 417.13 ± 4.52 | 23.98 ± 0.10 |
| Buffered | 64 | 107.56 ± 1.12 | 12.89 ± 0.27 |
| Direct I/O | 64 | 141.75 ± 0.77 | 15.31 ± 0.21 |
| Buffered | 128 | 301.40 ± 4.91 | 20.42 ± 1.69 |
| Direct I/O | 128 | 322.45 ± 8.85 | 20.99 ± 1.23 |

Both readers saw identical request and expert counts in every repetition.
At 64 slots, prompt throughput improved by 31.8% and generation by 18.7%.
At 128 slots the gains were 7.0% and 2.8%. Generation varied with cache
reuse. The first 128-slot repetition read 373 experts and improved from
18.24 to 19.41 tokens/s. The next two read 76 and 75 experts and improved
from 21.51 to 21.79 tokens/s on average. After each direct I/O run,
`fincore` reported 16 KiB of the 16.25 GiB packed file in the page cache.

In the separate one-layer test with pre-backed slots, a single cold miss
averaged **1.011 ms buffered and 0.568 ms with direct I/O**. Eight misses
in one submission averaged 4.830 and 3.042 ms, respectively. Each reader
ran five trials of 240 expert loads per case. The real-model checker
matched resident logit bits and selected tokens at 8 and 128 slots.

## What the local model needs

I checked all 120 routed tensors in shard 1 of Qwen4-35B-A3B UD-IQ4_XS.
Each of the 40 trunk layers has 256 experts and selects eight per token.
The shared expert and the MTP block are outside these numbers.

| Routed weights | Payload |
| --- | ---: |
| Gate and up, IQ4_XS, each | 544 KiB |
| Down, Q4_K | 576 KiB |
| One expert, all three projections | 1.625 MiB |
| One complete layer | 416 MiB |
| All 10,240 experts | 16.25 GiB |
| One token with every lookup missing | 520 MiB |

The expert axis is outermost in [the tensor shapes](../src/model/tensors.cpp).
For each projection, read at `tensor.byte_offset + id * (tensor.byte_size / experts)`.
The [interleavers](../src/layers/dense.cpp) operate on eight-row groups. Both 512 and
2,048 rows divide evenly into those groups. For layer 0 I packed all 256 experts
separately and compared the concatenation with each whole packed tensor. All three
matched byte for byte. The real-model checker also compares every logit bit and
selected token at 8 and 128 slots against the resident run. It uses a 131-token
prompt, including a three-token exact prefix and a packed 128-token chunk, then
eight decode steps. It repeats after reset with profiling enabled.

The [cache](../src/runner/expert_cache.cpp) reserves virtual addresses for N
slots per layer so recorded GPU commands can keep using the same pointers.
At startup it maps one page per projection per layer, or per pool from 64 slots
up, and loads no routed experts. On this Arc 140T that takes 40 × 3 × 2 MiB =
**240 MiB**, or 12 MiB pooled. A miss grows only the
affected layer or pool, rounding each projection up to a page. At capacity, new experts
replace existing ones. Sequence resets alone retain the weights and mapped pages.
The startup memory check covers initial allocations. Growth can fail later if
there is too little available memory.

With `--expert-cache-max-slots 128` the real-model check measured **5.77 GiB** of
mapped slot storage after the first 131-token prompt, against an **8.125 GiB**
limit across all layers. Streaming needs a 416 MiB device workspace for
overflow and verification. With direct placement, slot storage and workspace
start at **656 MiB** and can reach **8.53 GiB** at 128 slots. Staged loading
adds a 416 MiB host buffer, bringing these totals to 1,072 MiB and 8.94 GiB.
These figures exclude metadata, reader buffers, Linux file cache, allocation
overhead, the rest of the model, activations and sequence state. At 256 slots a
full cache plus workspace exceeds the resident expert payload.

## When memory is released

The [cache monitor](../src/runner/expert_reclaim.cpp) checks for idle time and
memory pressure about once a second. It changes mappings only between completed
cache batches. A batch stays protected through disk reads and GPU continuations.

* **Idle eviction** uses a timer that starts when the last GPU batch using the
  cache finishes. Hits count as activity. The timer applies to the whole cache.
  At the configured timeout, the monitor evicts all cached experts and returns their
  pages except the initial bindings. No new request is needed. The next batch
  reloads only the experts it needs. Staging and workspace stay allocated.
  A batch that arrives during this stops it at the next copy or released
  mapping and keeps what is still mapped. Only the monitor evicts for idleness,
  so a batch that arrives after the timeout but before the monitor acted keeps
  the cache.
* **Memory pressure** can lower the active limit during inference. Zero budgets
  for a filled cache that leaves the configured reserve available, including the
  driver's reclaimable GPU pool. Below the reserve, it aims to restore the
  reserve plus 1 GiB by reducing the limit, down to eight slots per layer on
  this model. The same 1 GiB margin applies before the limit rises again.
  At the default reserve, these thresholds are 2 GiB and 3 GiB. The cache
  still grows only on demand, up to `--expert-cache-max-slots`.

Normal replacement uses LRU within each layer. To return physical memory, the
monitor drops slots from the end of each layer and releases whole mappings.
This can evict recently used experts too. Page alignment, the minimum cache size
and other applications' allocations mean the headroom targets are best effort.

In a separate run of the real-model check, I capped the memory reading at
1.5 GiB between passes to simulate sustained pressure. At 128 slots the first
prompt mapped 5.77 GiB. The monitor brought that down to 3.33 GiB before the
second prompt, which finished at the same size. All logits and token selections
matched resident loading. The idle test uses an injected clock and checks that
the background worker returns to the initial binding size without a new batch.

## Live cache

1. [Startup](../src/runner/ze.cpp) validates all tensors and omits the routed
   gate, up and down matrices from the initial uploads and read-ahead. Attention,
   routers, shared experts, the output head and any MTP block stay resident.
2. [The planner](../studio/expert_plan/expert_plan.cl) looks up the current
   choices on the GPU. It protects hits, ranks remaining slots by least recent
   use and normally gives more frequent prompt misses first choice.
   [Image prompts](mmproj.md#expert-residency-after-image-prefill) rank misses
   by the last row that selected them, then by frequency. This leaves experts
   from the question available for generation. One slot holds all three
   projections. Decode uses physical indices for weight access and keeps the
   original route order and weights for the sum.
3. [A conditional jump](../src/ze/conditional.cpp) skips the request and response
   on an all-hit layer. A miss publishes the layer, missing IDs and destination
   slots together. If those slots need more pages, the GPU skips the rest of
   the submission. [The host](../src/ze/batch_run.cpp) drains the queue before
   mapping pages and resumes only the skipped commands. Replacements in backed
   slots stay in the same submission. [The reader](../src/runner/expert_reader.cpp)
   interleaves GGUF bytes into staging or scatters packed records into
   mapped slots. The CPU brackets each touched allocation with DMA-BUF write
   synchronization and drains the worker pool before replying. The GPU publishes
   slot owners only after success. A failure skips consumers and drains the
   queue. A partially overwritten victim cannot be reused because the next
   submission invalidates the slot owners before running the planner.
4. [Packed prefill](../src/runner/prefill_record.cpp) groups logical routes and
   tiles activations once. [A list remap](../studio/expert_lists/expert_lists.cl)
   lets the regular projections read cached weights in place. A second set of
   lists covers overflow in scratch. The two sets write disjoint token slots.
   Verification uses the same lookup with a logical workspace for all active IDs.
5. The host still waits for submission completion and supplies engram rows. The
   expert cache survives sequence resets. Only missing layers require additional
   host service, at most one request per layer in each graph invocation.

## End-to-end benchmark

Intel Arc 140T, local NVMe, Qwen4-35B-A3B UD-IQ4_XS, Q8_0 engram,
FP32 state, Release build, no draft or profile. Run the benchmark command above
with the same seed and slots set to 0, 128 and 64. Each result is the mean
and sample standard deviation of three repetitions. PP is packed prompt
processing and TG is single-token generation with fixed synthetic inputs.

| Slot limit per layer | Maximum expert buffers¹ | PP128 tokens/s | TG64 tokens/s | Host requests per TG token | Experts read per TG token |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0 (resident) | 16.25 GiB | 404.77 ± 5.73 | 23.56 ± 0.11 | 0 | 0 |
| 128 | 8.94 GiB | 265.86 ± 1.83 | 20.15 ± 1.74 | 2.20 | 2.73 |
| 64 | 4.88 GiB | 79.44 ± 2.59 | 12.37 ± 0.20 | 18.70 | 35.97 |

¹ Calculated weight, staging and workspace payload using the sizes above.
At 64 and 128 slots all three projections end on page boundaries. Other limits
can require padding. Total process memory also depends on context size and other allocations.

Under the same conditions, the previous 128-slot build without automatic
reclamation measured 262.59 ± 3.39 PP and 18.89 ± 1.45 TG tokens/s. The two
builds issued the same number of requests. The timing ranges overlap.

The benchmark warms up a full prompt and one generation step. The same model
and cache survive the reset between PP and TG and across measured repetitions.
With 128 slots, each measured prompt needed 159 experts across seven layers.
The first TG repetition issued 299 requests over 64 tokens, then each repeat
issued 62. These rates depend on how much the next input reuses earlier routes.
Use the JSON sample fields `expert_requests` and `experts_read` to distinguish
host handshakes from individual expert reads.

In an earlier generation-only run before automatic reclamation (`-p 0 -n 64`), 128 slots started with
only the single untimed warmup token. Its first repetition measured 6.29
tokens/s with 1,369 requests (21.39 per token). The next two measured 21.39
and 21.32 tokens/s with 62 requests each. A new workload can be much slower
than the warm benchmark average.

The list remap and the hand-edited predicate in
[`expert_fill`](../shaders/qwen4/moe/expert_fill/.text.expert_fill.asm)
let prefill skip copying cached slots into scratch. The three streaming
kernels use SIMD8 and 128 GRFs with zero reported spill bytes.

## Route trace and storage replay

I captured the eight IDs after each GPU layer on the Arc 140T with a temporary
instrumented `qwen4_ze_check`, the Q8_0 engram, 1,024 positions and no drafting.
I fed [qa200.txt](../prompts/qa200.txt) as 177 raw prompt tokens through the scalar
path, then fed back 192 greedy selections. The cache simulation began empty at
generation. Each layer used independent LRU replacement, protecting all eight current
choices before eviction. The table covers the **last 128 steps**, or 40,960 lookups.

| Slots per layer | Cache GiB | Hit rate | Layers with misses per token | Miss payload per token | Read + pack ms per token |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 64 | 4.063 | 88.32% | 22.13 | 60.72 MiB | 33.76 |
| 96 | 6.094 | 95.27% | 11.46 | 24.62 MiB | 14.41 |
| 128 | 8.125 | 96.60% | 8.85 | 17.66 MiB | 10.57 |

The last column is the median of three **offline** replays on the local Samsung
NVMe. For each layer in order, eight worker threads served the missing projections
with 4 KiB-aligned `O_DIRECT` reads and Zero's existing interleavers. The payload
column excludes alignment padding. Replay excludes GPU work, route synchronization,
uploads and any overlap with inference. These are storage costs for one repetitive
prompt, insufficient to predict end-to-end tokens per second.

### Blocking reads and the on-disk layout

The normal reader already uses blocking `pread` calls. Workers read the three
GGUF projections concurrently and interleave each one. An offline replay of
the 128-slot trace above took 10.54, 9.99 and 11.19 ms per token with 3, 8 and
16 workers respectively (medians of three trials). With eight workers, omitting
packing took 9.55 ms per token. Splitting each projection across two or four
reads took 10.93 and 12.43 ms per token including packing.

I also replayed the first 64 tokens of that trace against a temporary sparse
file. For each requested layer and expert, I stored the three interleaved
projections together at a 4 KiB-aligned offset. I verified all 1,499,463,680
payload bytes against the GGUF reader. Of 707 layer requests, 568 needed only
one expert. These medians cover the same 880 expert reads over three trials
per path, using direct I/O on the same local SSD.

| Layout | Eight workers, ms/token | Blocking on the requesting thread, ms/token |
| --- | ---: | ---: |
| Original GGUF, three reads and packing per expert | 11.69 | 16.58 |
| Temporary packed sample, one read per expert | 6.34 | 5.43 |

The packed path read straight into aligned host staging. File preparation,
GPU transfers and inference were outside timing. The sample was freshly written.
File placement and drive caching can affect results. With the original GGUF,
setting `--expert-cache-read-threads 1` still uses a worker for three reads
and conversion. The full packed file adds 16.25 GiB plus its header.

### Earlier packed reader with Linux file caching

I compared the GGUF reader and the packed file with the same unprofiled
`zero bench` settings as above (`-p 128 -n 64 -r 3 --seed 42`). The table
shows mean tokens per second. It excludes packing and model startup.

| Source | Slots per layer | PP128 | TG64 |
| --- | ---: | ---: | ---: |
| Resident | 0 | 399.09 | 23.58 |
| GGUF | 128 | 263.21 | 20.18 |
| Packed with staging and Linux caching | 128 | 316.10 | 21.24 |
| GGUF | 64 | 67.07 | 11.28 |
| Packed with staging and Linux caching | 64 | 202.67 | 16.93 |

The 64-slot prompt read 1,514 experts per repetition, versus 159 with 128
slots. Both readers saw the same misses. The 128-slot TG measurements overlap
in their run-to-run variation. File and OS cache state can affect these results.

### Direct placement with reduced Linux file caching

The same unprofiled benchmark compared the staged and direct paths with the
same page-cache advice and packed file. Each run began after advising eviction
of that file. Rates are means and sample standard deviations across three
repetitions. Windows of reuse and SSD load affect the absolute numbers.

| Packed reader | Slots per layer | PP128 tokens/s | TG64 tokens/s |
| --- | ---: | ---: | ---: |
| Staged | 128 | 265.81 ± 17.19 | 20.12 ± 2.18 |
| Direct | 128 | 273.27 ± 8.05 | 20.30 ± 2.03 |
| Staged | 64 | 80.48 ± 0.40 | 9.33 ± 0.12 |
| Direct | 64 | 83.75 ± 1.55 | 10.83 ± 0.24 |

At 128 slots the timing ranges overlap. At 64 slots, direct placement and
parallel reads helped most during generation. `fincore` reported 2.3 MiB and
8.3 MiB of the 16.25 GiB file still resident after the two direct runs.
Letting Linux keep the file hot was faster for repeated prompts in the
earlier benchmark, at the cost of a potentially large second copy in RAM.

A separate one-layer test used the production planner, request, disk reader
and GPU owner update with eight already backed slots. Each of five trials
replaced 240 experts in random order, either one or eight per submission.
The median trial means include submission and completion and exclude model
computation, initial mapping and profiling.

| Packed reader with the same file-cache advice | One miss | Eight misses |
| --- | ---: | ---: |
| Staged, serial decode reads | 2.10 ms | 16.13 ms |
| Direct, parallel reads for multiple misses | 2.04 ms | 7.33 ms |

The earlier staged reader without the page-cache advice measured 1.41 ms
cold and 0.36 ms warm for a single miss in a separate three-trial run.
The faster multi-miss measurement also reflects the change in concurrency.
The full-model checker compared every logit bit and sampled token against
resident loading with 8 and 128 slots.

### Splitting small requests across workers

I reran the one-layer comparison with a freshly packed file and five trials
per reader. Eight reads with read-ahead disabled reduced the median trial
mean for a single cold miss from **1.82 to 1.25 ms**. Linux reported 390 MiB
of storage reads for 240 experts, down from about 445 MiB. Eight simultaneous
misses took 7.03 and 7.05 ms respectively. Both paths used whole records
for that case. In a separate two-miss test, two workers reading whole records
took 3.11 ms per pair. Eight workers reading four pieces per expert
took 2.02 ms per pair.

The first full-model comparison at 64 slots showed an 8.7% gain in generation
and a 5.1% drop in prompt throughput. To check for run-order effects, I
repeated the comparison with each reader going first once at each cache size.
Each invocation used the same file, eight workers and unprofiled
`zero bench -p 128 -n 64 -r 3 --seed 42`. The table shows the mean and
sample standard deviation across six measurements per reader and cache
size. Both readers requested the same number of experts in each repetition.

| Slots per layer | Direct reader | PP128 tokens/s | TG64 tokens/s |
| ---: | --- | ---: | ---: |
| 64 | Whole records | 105.37 ± 1.50 | 12.58 ± 0.21 |
| 64 | Split small requests | 105.22 ± 0.78 | 12.82 ± 0.29 |
| 128 | Whole records | 293.69 ± 7.53 | 20.56 ± 1.50 |
| 128 | Split small requests | 288.64 ± 9.87 | 20.46 ± 1.60 |

At 64 slots, generation improved by 1.9% and prompt throughput fell by
0.15%. At 128 slots both differences were within run-to-run variation.
For comparison, a separate three-repetition run with all experts resident
averaged 421.54 tokens/s for PP128 and 24.08 tokens/s for TG64.

A separate trace of the measured prompt at 64 slots showed that just one
of 33 requests used split reads, covering two of 1,514 experts. At 128 slots
all seven requests read whole records. The initial prompt slowdown did
not reproduce in the order-balanced comparison at 64 slots.
With the split reader enabled, the real-model check matched every resident
logit bit and token selection at both 8 and 128 slots.

### Profiling a cold miss before switching to direct I/O

The earlier 1.249 ms result was an elapsed time for one complete GPU batch.
Dividing 1,703,936 bytes by an assumed 2.2 GB/s gives 775 µs. The difference
of 474 µs depends on both the drive rate and the scheduling of that run.

I measured ten trials of 240 single misses with eight workers, one pre-backed
layer of eight slots and packed source records spread across all 40 layers.
Each trial read exactly 390 MiB according to `/proc/self/io`. The table shows
mean elapsed microseconds. The first trial was close to the earlier 1.249 ms
result. The last column includes all ten trials.

| Interval | First 240 | All 2,400 |
| --- | ---: | ---: |
| Submit, plan and reach host callback | 85.8 | 72.5 |
| Notify workers to first read | 12.0 | 6.4 |
| First read entry through last return | 932.5 | 855.1 |
| Last read return to host thread resuming | 197.6 | 37.1 |
| DMA-BUF synchronization, start and end | 5.0 | 2.1 |
| Other host work, including file-cache advice | 4.6 | 1.6 |
| Reply, publish owners and complete batch | 15.8 | 11.6 |
| **Total** | **1,253.3** | **986.4** |

The read interval counts the eight overlapping calls once. It includes
Linux file handling, scheduling and copying into the mapped slots. Kernel
block-event tracing was unavailable. The median delay from the workers'
completion notification to the caller resuming was 4.6 µs, with a 271 µs
95th percentile. In a separate warm-file control, the read interval averaged
71 µs with zero storage reads.

A diagnostic variant used `O_DIRECT` to read eight 208 KiB ranges into
one reusable 1.625 MiB aligned RAM buffer. Each worker copied its range
into the mapped GPU slots as soon as its read finished. The read interval
averaged 438 µs and the last copy finished 20 µs after the last read.
With only the outer timer enabled and the order reversed on alternate
trials, the original and diagnostic paths averaged **1,024 and 621 µs**
per miss across 2,400 requests each. A separate byte comparison checked
one record per layer. This measures isolated misses.

### Prompt seeding

Cold behavior matters. With 128 slots, the first 64 generated tokens needed
84.65 MiB/token. Seeding the cache with each layer's most frequent prompt experts
reduced the simulated first 64 to 21.68 MiB/token and the last 128 to 11.01 MiB/token.
The prompt itself touched 5,117 distinct layer/expert pairs (8.12 GiB), ranging
from 78 to 180 per layer. These scalar routes illustrate why prefill needs overflow
space. Batched prefill uses different arithmetic and needs its own measurements.

## What the other checkouts do

| Local checkout | Implementation and useful precedent |
| --- | --- |
| `granit` / Basalt `354868317` | Qwen4 defaults to a resident host arena. `--mmap-experts` uses file-backed blobs. A profile can populate GPU slots, and a RAM budget can keep a subset of the remainder resident. Decode can run misses on the CPU with background read-ahead. Prefill has a ring of staging buffers and threaded `pread`. See `src/models/qwen4exp/{load/sources.cpp,load/resident_load.cpp,decode/expert_dispatch.cpp,prefill/staging.hpp}`. |
| `Strata` `68d642db5` | The main generator supports a resident arena, a GPU cache and a budgeted file tier. Linux paths include GGUF slices in place, buffered worker reads and batched aligned direct reads. Demand misses are deduplicated. See `engine/src/{program/generate.cpp,core/expert_source.cpp}`. The two-priority scheduler in `engine/include/strata/core/ssd_stream_scheduler.hpp` is used by Inkling and HY4 paths. Its demand priority and late slot allocation are useful later for speculative reads. |
| `inferzero` `e029e511` | Builds a reusable, fingerprinted `.experts` file with one aligned, GPU-ready record per expert. After routing, the host resolves IDs into cache addresses, protects hits and stages misses. Decode uses LRU, large prompt fills go to the eviction end, and staging alternates between two buffers. It skips a second RAM tier on integrated GPUs. See `zero/{expert_store.h,xcache.h,engine_stream.h,engine_moe.h}`. |
| `llama.cpp` `d6affb538` | [The MoE cache](https://github.com/ggml-org/llama.cpp/blob/d6affb538d63b02a8d7166b8a0ff3a1add18d522/docs/moe-cache.md) supports `--cpu-moe --moe-cache-mib N` and direct disk reads. The [host path](https://github.com/ggml-org/llama.cpp/blob/d6affb538d63b02a8d7166b8a0ff3a1add18d522/src/llama-moe-cache.cpp#L1853-L1857) synchronizes before lookup. Small CUDA batches can do lookups and fills on the GPU when the source experts reside in pinned memory. |

## Avoiding 40 host waits per token

The 40 routing decisions are sequential. The next layer's input depends on the
current layer's expert sum. Only a layer that lacks a required expert needs a host
response. All its misses can share one request. A disk read that prefetch has
already completed can still require a handoff if the GPU cannot use the bytes yet.

### What the other engines actually wait for

The paths below are from the same revisions as the table above. A single graph
submission can still contain dozens of waits for host data.

* **inferzero** reads the route tiles or IDs with a blocking read on its standard
  partially cached decode path. `ARC_XSPLIT` can start cached expert work while
  misses load **after** that read. `ARC_XALL` skips the reads when the entire
  cache is populated, and pinned layers also bypass them. Its next-layer prediction
  is disabled for Qwen4 because it fetched too many unused experts in their tests.
  See `zero/engine_moe.h:211–265`, `zero/engine_stream.h:590–621,802–828` and
  `zero/xcache.h:296–315`.
* **granit** has a Qwen4 CUDA path that looks up the tiers on the GPU, publishes
  per-layer work through mapped memory, runs local experts immediately and waits
  at combine only for tiers used by that layer. The host still services layer
  notifications. Full residency removes the expert notifications. This path
  depends on format support. Zero's IQ4_XS / Q4_K pair is absent from the
  `DM_PAIRS` list in `src/models/qwen4exp/kernels/dec_moe.cuh`. The older
  `device_plan_` switch is set to false in this checkout. See
  `include/basalt/models/qwen4exp/kernels/dec_moe.hpp` and
  `src/models/qwen4exp/decode/verify/{execution.cpp,record_moe.cpp,lifecycle.cpp}`.
* **Strata** can mark a fully covered group on the GPU and bypass host waits
  (`STRATA_VERIFY_DEVICE_PLAN`). The normal partial graph can still publish every
  layer. Its separate `DEVICE_HITS` path can start local work before the host
  finishes. In the Intel SYCL path, `STRATA_VERIFY_NO_HOST` requires every expert
  to be GPU-accessible, either resident or mirrored in pinned RAM. It refuses
  uncovered disk-only experts. A full RAM mirror would consume the memory we
  want to save on the 140T. See `engine/src/core/verify.cpp:3558–3591,3808–3895`,
  `engine/sycl/src/core/verify.cpp:1709–1729,2905–2927` and
  `engine/sycl/src/program/generate.cpp:5904–5934`.

### Arc 140T experiment

On Intel compute-runtime `26.40.40196.8`, I resolved the experimental
[command-list control flow functions](https://github.com/intel/compute-runtime/blob/26.40.40196.8/level_zero/include/level_zero/driver_experimental/mcl_ext/zex_mutable_cmdlist_control_flow_ext.h)
through `zeDriverGetExtensionFunctionAddress`. A single mutable command list held
40 forward jumps. Each GPU-written hit flag skipped the entire request, wait and
copy sequence. One host-visible request event carried either a layer request or
the end marker. The host reset it before signaling that layer's response event.
The GPU reset the response event after consuming it.

**A plain barrier failed the alternating-mask test.** A barrier signaling a
host-scope event followed by an on-list event reset, as in
[Zero’s device flush](../src/ze/batch.cpp), made the predicate
visible to the command streamer. This flush runs on the GPU. The host never
waits on the flush event. The branch still has a fixed cost on every layer.

| Input to the recorded list | Expert requests |
| --- | ---: |
| 40 hits / 40 misses / alternating layers | 0 / 40 / 20 |
| 128 traced tokens, 128 slots per layer, no prompt seeding | 1,133 of 5,120 layers (8.85 per token) |
| Same trace, seeded by prompt frequency, simulation only | 747 of 5,120 layers (5.84 per token) |

Across three repeated runs, the unseeded replay requested 1,391 real experts
per run. The host read the three GGUF ranges via `O_DIRECT`, interleaved them
and released the wait. An indirect dispatch in the same list copied the payload
from reusable host staging into device memory. A second dispatch copied it back
for byte comparison. All 2,370,174,976 bytes per run matched. Only one of the
128 traced tokens needed no host request. The first 64 generated tokens averaged
25.13 miss layers without seeding and 10.61 with seeding.

This probe used the existing `route_log` kernel to write **precomputed** decisions
and copy data. It proves conditional execution, event reuse and payload visibility
on this driver. It does not measure throughput or test a live cache or model logits.
The local probe sources, masks and logs are in the ignored
`build/analysis/expert-streaming/` directory.
