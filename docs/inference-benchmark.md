# zero bench inference throughput

Build `zero` (engine, `zero bench`, `zero serve`) and shaders with
`./scripts/build.sh`, then run `./build/zero bench --help`. The script defaults
to Release and accepts CMake definitions, such as `-DCMAKE_BUILD_TYPE=Debug`.
Set `CMAKE_BUILD_PARALLEL_LEVEL=4` to limit build jobs. It can be invoked from
any directory and reuses the repository's `build/` and cached toolchain paths;
on first configure it also checks `$ZERO_VULKAN_DEPS` (default:
`~/opt/vulkan-build-deps`) for local Vulkan tools and headers. Run the resulting
executables from the repository root: the production runner loads shaders
from `build/`.

```sh
# pp512 only
./build/zero bench -m /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf -p 512 -n 0

# tg128 only, starting from an empty sequence
./build/zero bench -m /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf -p 0 -n 128

# One interval containing prompt and generation
./build/zero bench -m /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf -pg 512,128

# Generation after 256 untimed context tokens, reproducible JSON output
./build/zero bench -m /home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf \
  -p 0 -n 128 -d 256 --seed 42 -o json > build/tg128-depth256.json
```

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
| `-ub`, `--ubatch-size` | maximum physical prefill graph capacity | 512 (Qwen3.5: 256) |
| `--backend` | `auto`, `level-zero` (Qwen3.5 only) or `vulkan` | auto |
| `-r`, `--repetitions` | positive measured repetition count | 5 |
| `--seed` | unsigned 64-bit synthetic input seed | 0 |
| `-o`, `--output` | `markdown` or `json`, written to stdout | markdown |

## Qwen3.5

A GGUF whose architecture starts with `qwen35` runs the same tests on the
Qwen3.5 runner. `--backend auto` (default) uses Level Zero when its kernels are
next to the executable and Vulkan otherwise; `level-zero` and `vulkan` force one.
`-ub` is 1 or a multiple of 16 up to 256 (default 256). Unlike Inkling, the GPU
also selects a greedy token after the last prompt token of each logical batch and
every generation step, and depth batches run the output head (untimed).

```sh
./build/zero bench -m /home/aras/models/Qwen3.5-2B-Heretic/Qwen3.5-2B-Heretic-Q8_0.gguf
```

## Default output

Markdown starts with a compact comparison table. These are measured results
from the target Inkling checkpoint with seed 42 and five repetitions:

| model | size | params | backend | ngl | test | t/s |
| --- | ---: | ---: | --- | ---: | --- | ---: |
| Inkling-2-Mini NVFP4/Q8_0 | 16.41 GiB | 26.07 B | Vulkan | -1 | pp512 | 100.91 ± 2.06 |
| Inkling-2-Mini NVFP4/Q8_0 | 16.41 GiB | 26.07 B | Vulkan | -1 | tg128 | 12.13 ± 0.24 |
| Inkling-2-Mini NVFP4/Q8_0 | 16.41 GiB | 26.07 B | Vulkan | -1 | pg512,128 | 39.15 ± 0.58 |

`t/s` is arithmetic mean throughput ± sample standard deviation. `size` is
the sum of stored GGUF tensor bytes in GiB, excluding file metadata, padding,
runtime repacks and state memory. `params` counts all stored tensor elements
in decimal billions, including all MoE experts; repeated execution of shared
loop blocks does not multiply the stored parameter count. The model cell
uses the actual tensor quantization types. The checkpoint's filename contains
Q4_K_XL, while its expert tensors use NVFP4 and Q8_0.

`ngl=-1` indicates all layers execute on the GPU. This engine has no selectable
partial layer offload setting. Nondefault logical batch, physical microbatch
and context depth settings add `b`, `ub` and `depth` columns respectively.
Zero currently accepts one configuration per run rather than parameter sweeps.
Seed, repetitions, batching, depth, state precision, device and build appear
in a short footer. Only explicitly set environment overrides are listed there.
JSON retains detailed runtime metadata and raw samples, with exact integer
`model_size_bytes`, `model_params`, and `n_gpu_layers` fields.

## Inference and state

The benchmark uses `ModelRunner::prefill()` and `ModelRunner::forward()` on the
normal packed prefill and decode graphs. Logical batches are at most `-b`;
the runner divides them into physical submissions at most `-ub`, including
partial final batches. Supported physical capacities are multiples of 64 from
64 through 1024. Small tails use the normal M8 or M1 graphs. `-b` may be smaller
than `-ub`: active rows respect both limits. Generation uses the decode graph.

State persists across all batches and steps within a test. Before warmup and
each measured repetition, `reset()` zeros every retained KV and ShortConv
ring and clears sequence positions and related cursors. No speculative
verifier, drafter, sampling or chat template is used. KV and recurrent
ShortConv storage are FP32. Every successful repetition checks the final
position against `D + P`, `D + G`, or `D + P + G`.

Context allocation is the maximum required by any enabled test, including
depth. Independent pp and tg capacities are not added. The model's declared
context limit is checked before backend initialization. Unsupported model
architectures, physical capacities, invalid counts and device/buffer limits
produce errors; there is no truncation beyond capacity. This engine currently
supports `inkling2_loop` models and its Vulkan backend.

## Synthetic inputs

Tokens come directly from the model's unpadded vocabulary, without creating
a tokenizer. An `mt19937_64` stream with explicit rejection mapping produces
uniform valid IDs. Each test restarts the stream from the reported seed and
prepares its whole input outside timing. Identical IDs are reused for warmup
and every repetition, independent of which other tests are enabled. Random
EOS and other special tokens never stop a run. Generation never reads
predictions to choose its next input.

When GGUF `tokenizer.ggml.add_bos_token` is true, the first input of each
synthetic phase is replaced with the validated `bos_token_id`: the depth
prefix if present, the measured prompt if present, and the first generation
step if present. Replacement never adds a token or resets the context at a
phase boundary. Inkling's raw prompt path has no implicit BOS when this flag
is absent; the shipped checkpoint has no BOS.

## Warmup, logits and timing

Model loading, Vulkan initialization, pipeline creation and graph recording
finish before any benchmark work. Each prompt test warms the complete prompt,
using the configured batching. Generation tests warm one single-token forward;
pg warms the complete prompt followed by one decode step. Warmups use the
requested depth and are discarded. The runner is reset afterward.

Each measured repetition resets state, prefills depth without logits, waits
for queue completion, then starts a high-resolution `steady_clock` timer.
Prompt processing ends with synchronization. Every generation step waits for
completion. Pg includes both phases in one interval. The timer stops after the
final synchronization. Production inference currently waits for a Vulkan fence
on **every physical submission**, including prompt microbatches. Explicit
`vkQueueWaitIdle` calls at measurement boundaries and after generation steps
make completion part of the benchmark contract. GPU errors invalidate the
run and no successful report is printed.

The last prompt token computes the normal full padded FP32 Q8 LM-head output
with the configured softcap. Earlier prompt batches and depth preparation
skip the head. Every generation input computes the same full head. Outputs
live in host-visible coherent mapped memory, with the normal compute-to-host
barrier and fence wait. There is no staging copy, explicit bulk logit transfer,
CPU logit scan, argmax, sampling or token printing. The benchmark discards the
borrowed logit span. Normal host inference validation, token dispatch setup,
queue submission, execution and synchronization overhead are timed. RNG,
state clearing, depth preparation, warmup and result formatting are excluded.
Normal graph boundary timestamps remain; per-dispatch profiling is disabled.

For repetition i, throughput is `N / seconds_i`, where N is P for pp, G for tg
or P+G for pg. The report averages those throughputs arithmetically and reports
sample standard deviation with divisor `r-1`. With one repetition the reported
standard deviation is zero by convention. JSON includes every raw elapsed
time in seconds and throughput, counts, seed, model path/name, actual tensor
format counts, stored model size and parameter count, device/driver/API
description, build revision/tree/compiler,
batch/depth/capacity, state precision and runtime settings. Loading progress
and errors use stderr so redirected JSON stays parseable.

## Differences from llama-bench

The workload names, independent default tests, depth and throughput statistics
follow [llama-bench](https://github.com/ggml-org/llama.cpp/tree/master/tools/llama-bench).
Zero uses its own inference engine and Vulkan kernels, and its own JSON schema.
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
a fake clock and deferred device work, metadata/BOS and JSON roundtrip tests,
and a small GPU model test. The GPU test checks physical batches 64/6/5,
continued decode, complete KV/ShortConv/position reset, and bit-identical replay
on the same batches. Routine tests contain no performance timing loops. Real
model benchmark runs are performed separately.

## Qwen4

Qwen4 also needs `--ple ENGRAM`. It runs on Level Zero only, with at most 2048
positions. Prompts run in chunks of 128, 64, 32, 16 or 8 tokens (`-ub` is fixed
at 128), the last chunk ending at the prompt's last token, whose logits come from it;
only the first (length mod 8) tokens run one at a time. Chunked results
differ slightly from one-token processing (`qwen4_ze_check --text` measures it).
A prompt shorter than 8 tokens is never chunked.
