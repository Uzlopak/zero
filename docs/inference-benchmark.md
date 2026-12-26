# zero bench inference throughput

Both benchmark modes accept `--top-k`, `--min-p` and the [advanced sampling
options](advanced-sampling.md). The JSON report records the filter order,
parameters and DRY breakers. Synthetic acceptance requires filters to be off.
See [Arc 140T feature benchmarks](feature-benchmarks.md) for example results.

For real prompts, speculative acceptance and concurrency sweeps, see
[`zero bench --generate`](generation-benchmark.md). This guide covers fixed inputs.

Build `zero` (engine, `zero bench`, `zero serve`) and its Level Zero kernels with
`./scripts/build.sh`, then run `./build/zero bench --help`. The script defaults
to Release and accepts CMake definitions, such as `-DCMAKE_BUILD_TYPE=Debug`.
Set `CMAKE_BUILD_PARALLEL_LEVEL=4` to limit build jobs. It can be invoked from
any directory and reuses the repository's `build/`. The runners load the assembled
kernels from `ze` next to the executable (or `$ZERO_KERNELS`).

```sh
# pp512 only
./build/zero bench -m MODEL.gguf --ple ENGRAM -p 512 -n 0

# tg128 only, starting from an empty sequence
./build/zero bench -m MODEL.gguf --ple ENGRAM -p 0 -n 128

# One interval containing prompt and generation
./build/zero bench -m MODEL.gguf --ple ENGRAM -pg 512,128

# Generation after 256 untimed context tokens, reproducible JSON output
./build/zero bench -m MODEL.gguf --ple ENGRAM \
  -p 0 -n 128 -d 256 --seed 42 -o json > build/tg128-depth256.json

# Independent pp1024 and tg128 with GPU repetition penalties enabled
./build/zero bench -m MODEL.gguf --ple ENGRAM \
  -p 1024 -n 128 --repeat-penalty 1.1 --repeat-last-n 64
```

Qwen4 uses INT16 activations and two integer DPAS passes for batched Q8_0
projections in attention, DeltaNet output and the shared expert. In layer zero,
the routed IQ4_XS gate and up projections reuse the shared expert’s INT16
activations. Later routed layers keep their FP16 inputs. DeltaNet and
attention pack their outputs directly. Dense attention skips empty 64-key
segments. Rebuild saved prompt states after upgrading.
Single-token decoding is unchanged.

For a Qwen4 35B-A3B run with either KV cache type, resident or with
`--expert-cache-max-slots`, `-p 2048 -b 2048` exercises
[adjacent expert prefill](prefill-investigation.md#routing-adjacent-chunks-in-the-runner)
when memory permits. The two causal chunks still use `-ub 1024`. Check
`runtime.adjacent_expert_prefill` in JSON to see whether the run used the
paired graph. Use `-b 1024` to force separate calls as a correctness control.

With only `-m FILE`, defaults are **independent pp512 and tg128** tests,
logical batch 2048, physical graph capacity 512, five measured repetitions,
depth zero and seed zero. Generation starts with fresh state. `-p 0` or `-n 0`
disables the respective independent test. `-pg P,G` disables implicit pp/tg
defaults; explicitly supplying `-p` or `-n` alongside `-pg` enables those
independent tests too. Both values in `-pg` must be positive.

| Option | Meaning | Default |
| --- | --- | --- |
| `-m`, `--model`, `--model` | local GGUF model file | required |
| `-p`, `--n-prompt` | independent prompt token count | 512 |
| `-n`, `--n-gen` | independent single-token forward count | 128 |
| `-pg P,G` | explicit combined prompt and generation test | none |
| `-d`, `--n-depth` | untimed context tokens before each test | 0 |
| `-b`, `--batch-size` | logical prompt batch limit | 2048 |
| `-ub`, `--ubatch-size` | maximum physical prefill graph capacity; Qwen4 takes only its widest chunk | 1024 (Qwen4) |
| `-r`, `--repetitions` | positive measured repetition count | 5 |
| `--seed` | unsigned 64-bit synthetic input seed | 0 |
| `--expert-cache-max-slots N` | [disk-backed experts](expert-streaming.md) with up to N slots per trunk layer | 0 (resident) |
| `--expert-cache-unpacked-path DIR` | Create packed experts in a new or empty directory before timing, or reuse a matching file. Requires a positive slot limit. | `MODEL.experts/` beside the GGUF |
| `--expert-cache-idle-timeout SEC` | Idle timeout for disk-backed experts in whole seconds. 0 keeps them while idle; memory pressure still releases them. | 0 |
| `--expert-cache-memory-reserve-mib N` | Target available system memory in MiB. Set to 0 to disable pressure eviction. | 2048 |
| `--expert-cache-read-threads N` | Number of workers for expert reads and packing, from 1 to 768. | 16 |
| `--draft` | maintain MTP caches during prefill and fixed-input decode; no speculative generation | off |
| `--temp` | GPU sampling temperature; zero selects greedy | 0 |
| `--top-p` | nucleus cutoff; one samples without truncation | 0.9 |
| `--repeat-penalty R` | positive factor applied once per seen token ID, above 1 discourages repeats | 1 |
| `--repeat-last-n N` | input token window for all penalties, `-1` uses all retained context and `0` disables penalties | 64 |
| `--presence-penalty P` | subtract P once per seen ID, range −2 to 2 | 0 |
| `--frequency-penalty F` | subtract F per occurrence, range −2 to 2 | 0 |
| `-o`, `--output` | `markdown` or `json`, written to stdout | markdown |

## Expert activity

Qwen4 serving and inference benchmarks collect routing statistics automatically.
JSON reports `runtime.expert_activity` as `"on"`. Both timed phases include
reading and aggregating the counters. HTTP polling is outside the benchmark.

The decoder and verifier expose the expert IDs produced by routing. Prompt
graphs retain per-layer histograms, including the combined counts for paired
prompts. The 2,048-token graph sums the two layer-zero histograms on the host.
Streamed prompts use the planner's saved slot map to recover logical expert
IDs from the cached and overflow lists. Collection adds no routing dispatch
or per-layer synchronization.

The model check compares logits and selected tokens bit for bit with collection
off and on. It covers FP32 and NVFP4 KV, prompt tails, MTP, visual verification,
adjacent chunks and a mixed two-slot pass. The paired benchmark also compares
each expert count with the totals from two separate prompts.

```sh
cmake --build build --parallel 4 --target qwen4_expert_activity_check paired_prefill_bench
build/qwen4_expert_activity_check MODEL.gguf ENGRAM build/ze
build/paired_prefill_bench MODEL.gguf ENGRAM build/ze --mtp --edges
build/zero bench -m MODEL.gguf --ple ENGRAM -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 -p 2048 -n 64 -r 3 --seed 42 -o json
```

## Default output

Markdown starts with a compact comparison table (one row per test, `backend` is Level Zero):

| model | size | params | backend | ngl | test | t/s |
| --- | ---: | ---: | --- | ---: | --- | ---: |
| Example Q8_0 | 2.00 GiB | 2.00 B | Level Zero | -1 | pp512 | 1500.00 ± 20.00 |

`t/s` is arithmetic mean throughput ± sample standard deviation. `size` is
the sum of stored GGUF tensor bytes in GiB, excluding file metadata, padding,
runtime repacks and state memory. `params` counts all stored tensor elements
in decimal billions, including all MoE experts; repeated execution of shared
The model cell
uses the actual tensor quantization types.

`ngl=-1` indicates all layers execute on the GPU. This engine has no selectable
partial layer offload setting. Nondefault logical batch, physical microbatch
and context depth settings add `b`, `ub` and `depth` columns respectively.
Zero currently accepts one configuration per run rather than parameter sweeps.
Seed, repetitions, batching, depth, state precision, device and build appear
in a short footer. The footer includes active penalties even for greedy runs.
JSON includes all four penalty values, including defaults. Only explicitly set
environment overrides are listed in the footer.
JSON retains detailed runtime metadata and raw samples, with exact integer
`model_size_bytes`, `model_params`, and `n_gpu_layers` fields.

## Inference and state

The benchmark calls each runner's `prefill()` and `forward()` on its normal prefill and decode graphs.
Logical batches are at most `-b`; the runner divides them into physical submissions at most `-ub`,
including partial final batches (capacities per architecture are listed with the options and below).
`-b` may be smaller than `-ub`: active rows respect both limits. Generation uses the decode graph.

State persists across all batches and steps within a test. Before warmup and
each measured repetition, `reset()` clears the retained KV and recurrent state, sequence positions and
related cursors. Sampling is disabled by default; `--temp T --top-p P` enables the production GPU sampler.
Its draw seed is reset outside timing before warmup and every repetition. Inputs still replay the same synthetic
token IDs, rather than following sampled tokens. The benchmark uses neither speculative decoding nor a chat template.
The GPU applies [repetition penalties](../README.md#control-repetition) before
greedy selection or sampling. Each window counts the actual synthetic inputs,
including any untimed depth prefix. Warmup and each repetition start with empty
history. Compare matched runs with and without penalties to measure their cost.
Use `zero -p` on a real prompt to check whether the generated text repeats less.

With `--expert-cache-max-slots N`, weights and mapped cache pages survive resets across
warmup and measured repetitions, subject to [idle and memory-pressure eviction](expert-streaming.md#when-memory-is-released).
JSON reports the settings in `runtime` as `max_expert_cache_slots_per_layer`,
`eviction_idle_seconds`, `expert_cache_memory_reserve_mib` and
`expert_cache_read_threads`. The `expert_cache_file` field gives the detected
packed file path or `null`. When the file is missing, a suggestion to run
`zero split-experts -m FILE` goes to stderr. Each streaming sample includes `expert_requests`
(layers that requested host service) and `experts_read` (total experts fetched).
Both exclude warmup and depth. For a generation-only sample, divide requests by
`n_gen` to get requests per token. A request that grows the cache also drains the
queue before mapping new pages. Repeated inputs can produce unusually high hit rates.

MTP cache maintenance is opt-in with `--draft`; it does not generate draft predictions in this benchmark.
Attention KV and recurrent state are FP32 unless Qwen4 selects an NVFP4 KV cache (`-ctk nvfp4`). Every successful repetition checks the final
position against `D + P`, `D + G`, or `D + P + G`.

Context allocation is the maximum required by any enabled test, including
depth. Independent pp and tg capacities are not added. The model's declared
context limit is checked before backend initialization. Unsupported model
architectures, physical capacities, invalid counts and device/buffer limits
produce errors; there is no truncation beyond capacity. This engine runs Qwen4 models on Level Zero.

## Synthetic inputs

Tokens come directly from the model's unpadded vocabulary, without creating
a tokenizer. An `mt19937_64` stream with explicit rejection mapping produces
uniform valid IDs. Each test restarts the stream from the reported seed and
prepares its whole input outside timing. Identical IDs are reused for warmup
and every repetition, independent of which other tests are enabled. Random
EOS and other special tokens never stop a run. Generation never reads
predictions to choose its next input. With `--draft`, MTP caches follow those same
inputs. Its prediction head and speculative verifier are not used; the option
measures prompt preparation and cache maintenance separately from speculation.

MTP cache updates compute keys, values and raw and pooled indexer keys. Each
update pairs a token with the previous trunk residual. A chunk of N prompt
tokens supplies N−1 such pairs in one submission, reusing Q5_K weights across
up to eight tokens. The final trunk residual stays available for checkpoints
and for the first token of the next chunk.

Single-token forwards, chunk boundaries and accepted speculative drafts use
the same cache path with one pair. This skips query projections, attention
and the feed-forward network during cache maintenance. Actual draft predictions
still run the full block. Only chained predictions reuse its output residual.
FP32 and NVFP4 retain the scalar dot-product order. Set
`Qwen4ZeOptions::draft_prefill=false` to run the full block for each update
as a correctness check.

MTP predictions and cache updates share one join kernel. Each workgroup
normalizes the embedding and one residual stream, preserving the row-major
input layout of the Q5_K projection. The scalar join remains a bitwise
reference in the kernel tests.

The opt-in model check compares every trunk and draft logit bit against
full-block MTP preparation across chunk boundaries, sparse attention,
speculative decoding and follow-up prompts with both FP32 and NVFP4 KV.

```sh
./build/qwen4_ze_mtp_prefill_check MODEL.gguf ENGRAM build/ze
./build/zero bench -m MODEL.gguf --ple ENGRAM --draft -p 2048 -n 128 -r 3 -o json
```

NVFP4 prefill chunks of at least 128 tokens score two QSA queries together. The
native SIMD8 kernel packs the already rounded E4M3 query bits losslessly into
BF16 register operands, retains FP32 accumulation order, and uses 128 GRFs
without scratch. One to eight active groups amortize query preparation over
the visible context. Smaller chunks, ordinary decode and FP32 caches use the
original scorer. The opt-in model check compares every trunk/draft logit bit
and selected ID, including chunk boundaries and follow-up prompts:

```sh
./build/qwen4_ze_qsa_pair_check MODEL.gguf ENGRAM build/ze
```

When GGUF `tokenizer.ggml.add_bos_token` is true, the first input of each
synthetic phase is replaced with the validated `bos_token_id`: the depth
prefix if present, the measured prompt if present, and the first generation
step if present. Replacement never adds a token or resets the context at a
phase boundary. The raw prompt path has no implicit BOS when this flag is absent.

## Warmup, logits and timing

Model loading, Level Zero initialization, kernel loading and graph recording
finish before any benchmark work. Each prompt test warms the complete prompt,
using the configured batching. Generation tests warm one single-token forward;
pg warms the complete prompt followed by one decode step. Warmups use the
requested depth and are discarded. The runner is reset afterward.

Each measured repetition resets state, prefills depth without logits, waits
for queue completion, then starts a high-resolution `steady_clock` timer.
Prompt processing ends with synchronization. Every generation step waits for
completion. Pg includes both phases in one interval. The timer stops after the
final synchronization. Production inference waits for the GPU on **every physical submission**, including prompt
microbatches, and again at measurement boundaries and after generation steps, so completion is part
of the benchmark contract. GPU errors invalidate the
run and no successful report is printed.

The last prompt token of each logical batch and every generation input run the output head and the
GPU selects the greedy token; the result is the selected token in host-visible memory, with no
logit transfer, CPU logit scan, sampling or token printing. Normal host inference validation, token dispatch setup,
queue submission, execution and synchronization overhead are timed. RNG,
state clearing, depth preparation, warmup and result formatting are excluded.
Normal graph boundary timestamps remain; per-dispatch profiling is disabled.
Qwen4 embedding and packed engram decode each use one token-grid dispatch per
physical prompt chunk. Decode and speculative paths reuse these kernels with
a single token in the grid's second dimension.
The remaining engram stages use one chunk-wide gate with its three norms, one
causal convolution and one history commit. The verifier also batches its embedding,
engram decode and gate dispatches across all candidate tokens.
Its selection head uses two token-grid greedy passes and, with sampling enabled,
16 token-grid sampling passes. The rows retain separate state and draws; barriers
between dependent passes preserve the scalar reduction order. This verifier path
is exercised by speculative decoding checks rather than `zero bench`.
Qwen4 prefill submits all prepared layer command lists together and waits once
per physical chunk. Per-dispatch profiling instead runs layers separately to
read back their expert counts; its submission overhead differs from the benchmark.

For repetition i, throughput is `N / seconds_i`, where N is P for pp, G for tg
or P+G for pg. The report averages those throughputs arithmetically and reports
sample standard deviation with divisor `r-1`. With one repetition the reported
standard deviation is zero by convention. JSON includes every raw elapsed
time in seconds and throughput, counts, seed, model path/name, actual tensor
format counts, stored model size and parameter count, device/driver/API
description, build revision/tree/compiler,
batch/depth/capacity, state precision and runtime settings. Loading progress
and errors use stderr so redirected JSON stays parseable.

## Continuous hardware sampling

For whole-run memory traffic, Qwen4 benchmarks can sample the device's
time-based `ComputeBasic` counters without per-dispatch timestamp events or
counter queries. Run this separately from performance acceptance:

```sh
ZET_ENABLE_METRICS=1 ZERO_ZE_METRIC_STREAM=build/decode-native \
  ZERO_ZE_METRIC_PERIOD_NS=250000 \
  ./build/zero bench -m MODEL.gguf --ple ENGRAM -p 0 -n 128 -d 512 -r 3 \
  -o json > build/decode-native.json
tail -n 2 build/decode-native-tg128-0.csv
```

Each measured repetition writes `PREFIX-TEST-REPETITION.csv`; depth preparation
and warmup are excluded. Setup, the final drain and CSV conversion are outside
the benchmark timer. The reader runs during measurement, so compare throughput
with an ordinary run to quantify its influence. JSON marks these runs with
`runtime.profiling=true` and records both environment settings. The default
period is 250,000 ns; the CSV records the period actually selected by the driver.
Collection requires working time-based metrics and permission to access them.

CSV metadata includes paired host/device clock boundaries. Its final comments
report clipped read/write bytes, sample coverage and average read+write GB/s
over the host window. Summary traffic applies the calibrated Arc 140T GTI factor
of four; raw metric columns retain the driver's values. OA timestamps wrap at
32 bits and 38.4 MHz, independently of the device timestamp clock; the summary
unwraps successive reports and clips partial reports at the window boundaries.
These are device-wide interface counters, not a direct DDR busy percentage.
Other GPU work also contributes.

Reports remain in a bounded 128 MiB memory buffer until the interval finishes.
Overflow, dropped reports, read failures and output failures invalidate the
benchmark. Use a longer sampling period for a longer capture. Check coverage
when interpreting the result; sampling and the hardware's power state can leave
uncovered boundary intervals. A streaming bandwidth reference gives an optimistic
bound, not a guarantee that mixed read/write decode can attain that rate.

## Differences from llama-bench

The workload names, independent default tests, depth and throughput statistics
follow [llama-bench](https://github.com/ggml-org/llama.cpp/tree/master/tools/llama-bench).
Zero uses its own inference engine and Level Zero kernels, and its own JSON schema.
It accepts one value per option and one pg pair, without Cartesian sweeps,
CSV/SQL output, CPU/offload switches, or selectable KV precision. Physical
capacities follow Zero's existing graph limits. `--seed`, precomputed inputs
replayed across repetitions, a monotonic timer, full physical state clearing,
and fresh depth preparation each repetition are deliberate choices here.
Depth is never restored from a cached state snapshot. The output logit policy,
FP32 state, synchronous prompt submissions and the BOS input policy must
be matched when comparing another engine's numbers.

## Validation

`ctest --test-dir build --output-on-failure` includes CPU scheduling tests with
a fake clock and deferred device work, and metadata/BOS, option parsing and JSON roundtrip tests.
Routine tests contain no performance timing loops. Real
model benchmark runs are performed separately.

## Qwen4

Qwen4 needs `--ple ENGRAM` and runs on Level Zero. The maximum physical
chunk is 1024 tokens (`-ub 1024`). Each logical batch ends with a multiple
of eight tokens using the batched projections. The leading remainder uses
decode arithmetic. Prompts shorter than eight tokens use ordinary decode.
Batched projections differ slightly from one-token processing
(`qwen4_ze_check --text` measures it).

Plain and DFlash 2 prefill share the same batched projections. DFlash 2
also saves intermediate activations (taps) for the drafter. With dense
attention, two to seven leading rows can share one exact verification
pass with the output head disabled. All rows commit. The remaining rows
can share a single graph when they fit the available scratch space.
A final eight-row tile keeps its original kernels while full sixteen-row
tiles use the wide kernels.

Without drafting, images or several sequences, only two prompt graphs are
recorded: one for eight tokens and one for up to 1024. The host sets the
group counts of the large one before each run, so it takes any multiple of
eight, and what follows the full chunks runs as one piece. Only a change
from dense to sparse attention within a piece still cuts it.

DFlash 2 defaults to an exact tail of zero. It reserves no final prompt
tokens for decode arithmetic. For diagnostics, `qwen4_ze_check --dflash2 DIR
--exact-tail N` runs the final N tokens through the existing verifier in
passes of up to eight, splitting at the dense-to-sparse attention boundary.
Single rows use decode. When selection is needed, only the last residual
goes through the output head. Saved DFlash 2 prompt caches must match the
tail setting.

Each sequence keeps the three most recently used exact prefix widths and
the three most recently used combined batch widths in separate caches.
A hit reuses the recorded commands with fresh token IDs, engram rows and
positions. Combined graphs borrow the widest batch's activation buffers.
Exact prefix graphs own their scratch. Since prompt rows are always accepted,
the tiled GDN kernel advances state directly and reuses scratch across layers.
Resetting the sequence retains the graphs. A new width still pays its
recording cost, which a fixed-width benchmark can hide during warmup.

To exercise reuse, run `zero bench -m MODEL.gguf --ple ENGRAM -p 160 -b 85 -n 0 -r 5`.
Each repetition alternates between 85 tokens (5 exact and 80 batched)
and 75 tokens (3 exact and 72 batched). Use the same model and seed for
the fixed-width controls and measure generation separately.

The HTTP server can save a checkpoint before the last prompt token without
running selection on the prefix. The final token still runs separately.
`zero bench -p 524 -b 523` reproduces the split and retains selection after
each logical batch, so it measures the scheduling changes alone.

Run the model check to compare serialized state, logit bits and selected
tokens against the original scalar prefix and descending power-of-two
chunks with both FP32 and NVFP4 KV.

```sh
./build/qwen4_ze_prefill_exact_check MODEL.gguf ENGRAM build/ze
```

Append the DFlash 2 directory to check both the default and a 32-token
exact tail, including saved taps and a forced dense-to-sparse transition.
Use `qwen4_ze_check MODEL.gguf ENGRAM build/ze --dflash2 DIR --text prompts/prefill570.txt`
to compare the default with one-token decoding at eight prompt lengths.
To measure this path, use
the CLI prompt timing with `-md` and compare the same prompt and draft
limit across builds. Plain `zero bench` runs without a drafter.
