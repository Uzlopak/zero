# Benchmark real generation

Both benchmark modes accept `--top-k`, `--min-p` and the [advanced sampling
options](advanced-sampling.md). The JSON report records the filter order,
parameters and DRY breakers. Synthetic acceptance requires filters to be off.
See [Arc 140T feature benchmarks](feature-benchmarks.md) for example results.

`zero bench --generate` asks the model to continue a **real chat prompt**.
Use this mode to compare plain and speculative decoding on the same fixtures.
The [fixed-input PP and TG benchmarks](inference-benchmark.md) remain the
performance checks for changes to the engine. Their `--draft` flag maintains
MTP state while replaying fixed inputs. Here `--draft` actually proposes and
verifies MTP tokens.

Set `MODEL` and `PLE` as in the [run guide](../README.md#run-qwen4). From
the repository root, compare three modes at two concurrency levels.

```sh
./build/zero bench --generate -m "$MODEL" --ple "$PLE" \
  --prompt-file prompts/bench-code.txt --prompt-file prompts/bench-prose.txt \
  --modes plain,mtp,ngram --parallel 1,2 -n 128 --warmups 1 -r 3 --seed 42 \
  -o json > build/generation.json
```

With a compatible DFlash2 checkpoint directory in `DRAFT`, compare widths
for free-form JSON and a constrained tool request. The tool fixture is a
chat request containing a function definition and a forced tool choice.
No function executes during the benchmark.

```sh
./build/zero bench --generate -m "$MODEL" --ple "$PLE" -md "$DRAFT" \
  --prompt-file prompts/bench-json.txt --request-file prompts/bench-tool.txt \
  --modes plain,dflash2,ngram+dflash2 --spec-draft-n-max 1,3,7 \
  -c 8192 -d 0,2048 -n 128 --warmups 1 -r 3 --seed 42 -o json \
  > build/generation-dflash2.json
```

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `--prompt-file FILE` | Read a UTF-8 text file as a single user message. Repeat for more fixtures. | At least one prompt or request file |
| `--request-file FILE` | Read a JSON Chat Completions request. Repeat for more fixtures. | Same |
| `--modes LIST` | Comma-separated `plain`, `mtp`, `dflash2`, `ngram`, `ngram+mtp`, `ngram+dflash2` | Plain unless a drafter was selected |
| `-md DIR`, `--model-draft DIR` | DFlash2 checkpoint directory | Required for DFlash2 modes |
| `--spec-draft-n-max LIST` | Draft widths to test. MTP supports 1–3, other drafters 1–7. Plain runs once per concurrency level. | Maximum for each drafter |
| `--spec-ngram-size-n N` | Length of the matching n-gram, 1–64 | 6 |
| `-np LIST`, `--parallel LIST` | Simultaneous sequences, 1–8. Disk-backed sequences share the per-layer expert limit. | 1 |
| `-c N`, `--ctx-size N` | Capacity per sequence. Must hold the depth prefix, prompt and full generation budget. | 8192 |
| `-d LIST`, `--n-depth LIST` | Additional context lengths in tokens, prepared before timing | 0 |
| `--depth-file FILE` | Raw text providing at least the largest requested depth in tokens | Deterministic numbered records |
| `-n N`, `--n-gen N` | Maximum output tokens per sequence. EOS may end generation earlier. | 128 |
| `--warmups N` | Full discarded waves per fixture, mode, width, depth and concurrency | 0 |
| `-r N`, `--repetitions N` | Measured waves per configuration | 3 |
| `--seed N`, `--temp T`, `--top-p P` | Initial seed, sampling temperature and nucleus cutoff | 0, 0, 0.9 |
| `--top-k K`, `--min-p P` | [Sampling filters](sampling.md) for real generation, with K ≥ 0 and P between 0 and 1 | Both disabled (0) |
| `-o FORMAT`, `--output FORMAT` | `markdown` or `json` | Markdown |

For a single mode, the server spellings `--draft` and
`--spec-type ngram-mod,draft-mtp` also work. Choose widths supported by every
selected drafter. Use the existing KV, expert-cache and [repetition penalty
options](repeat-penalty.md) to reproduce an engine configuration.

A JSON fixture accepts `messages`, `tools`, `tool_choice`, `response_format`,
`enable_thinking`, `reasoning_effort` and `reasoning_budget`. Keep output limits,
sampling and seeding on the command line so a fixture cannot silently override
a comparison. Use `--request-file` for realistic multi-turn history. A depth
prefix is raw text that precedes the rendered prompt and changes model context.

## Timing and checks

Each mode, width and concurrency combination loads one engine. Every wave
rewinds the model, disables prompt checkpoints, prepares the depth prefix and
starts one fresh server session per sequence. All sequences receive the same
rendered prompt with seed `base + sequence index`. A barrier starts the
sessions together. The server scheduler can merge ready target passes and
reduce each sequence's draft allowance. The configured width is a ceiling.

The wall interval includes the new prompt and actual generation through the
last sequence's return. It excludes model loading, chat rendering, grammar
compilation, worker startup, depth preparation, HTTP transport and output
validation. The GPU selects tokens and verifies drafts. After timing, the
benchmark parses each answer, validates completed tool calls and rejects
unexpected prefix reuse. A length-limited response may be incomplete.
Model graphs, expert weights and OS file caches can stay warm across waves.

## Read the results

- **Output tokens/s** divides all emitted tokens by the sum of measured wall
  intervals. This includes prefill. Per-request `decode_tokens_per_second`
  excludes the first token selected by the prompt.
- **TTFT** is the interval from entering the session until selection of the
  first output, including scheduler waits. A request without an emitted token
  has a null TTFT and is excluded from the mean.
- **Accepted/pass** divides verified and accepted drafts by per-sequence
  decode passes, including those with no proposals. A joint pass contributes
  once for each participating sequence. The last pass may verify tokens past
  the output limit. Only emitted tokens contribute to throughput.
- **Position counts** in JSON give `proposed_at`, `accepted_at` and their
  ratio `acceptance_at` for seven draft positions, starting with the first
  proposal. A position with no offers has a null ratio.
- **Raw samples** include joint batch counts, prompt and output lengths,
  finish reasons, validated call counts and exact output token IDs. Keep the
  JSON private when using sensitive prompts. Token IDs can reveal answers.
  Each `joint_batches` entry counts completed target passes shared by two
  or more sequences, including any shared final prompt rows. Requests that
  the scheduler groups but the runner executes separately contribute zero.
  `paired_prefill_batches` counts shared multi-token prompt passes separately.
  On Qwen4, check `runtime.max_expert_cache_slots_per_layer` is zero,
  `runtime.expert_cache_file` is null and `runtime.profiling` is false
  before comparing resident throughput.

For a performance decision, repeat baseline and candidate runs with the
same prompts and timing settings, alternate their order and use the
[GPU guard](../scripts/benchmark_gpu_guard.sh). Check both fixed-input PP
and TG and compare output IDs against the relevant per-mode controls.
Capture [kernel traces](README.md#tracing) separately for proposal and
verification costs.

## Synthetic acceptance diagnostics

Use synthetic acceptance to measure how much accepted work a drafter needs
to offset proposal and verification costs. **The tokens are invalid as model
answers.** Only `zero bench --generate` accepts these flags. Synthetic results
are labeled in Markdown and JSON, omit token IDs and skip answer validation.
They cannot establish correctness, quality or a production throughput gain.

For example, measure a three-draft MTP pass with an expected total length of
2.5 tokens. Compare the measured cost with the same model, prompt, context,
concurrency and timing options under `--modes plain` without synthetic flags.

```sh
./build/zero bench --generate -m "$MODEL" --ple "$PLE" \
  --prompt-file prompts/bench-code.txt --modes mtp --spec-draft-n-max 3 \
  --spec-synth-len 2.5 -n 128 --warmups 1 -r 3 --seed 42 -o json
```

Choose one parameterization, following [llama.cpp's synthetic acceptance
conventions](https://github.com/ggml-org/llama.cpp/blob/master/docs/speculative.md).

- `--spec-synth-len L` includes the one target token in the mean. For a
  maximum of K drafts, L must be between 1 and K + 1. Zero solves
  `1 + p + p² + ... + pᴷ = L` and uses `p, p², ..., pᴷ` as survival rates.
- `--spec-synth-rates P0,P1,...` directly sets the unconditional probability
  that the first one, two, and subsequent drafts survive. Supply K finite,
  non-increasing values between 0 and 1. For example, `1,1,0` keeps exactly
  two drafts whenever at least two are offered.

Before timing, the GPU generates a deterministic table of accepted prefix
lengths for each absolute token position and possible offer count. The seed
is the benchmark seed plus the sequence index. Each lookup uses a common
24-bit draw across the seven positions so a later prefix can only survive
when all shorter ones do. The benchmark still runs the actual drafter,
target model, verification, recurrent-state commit and follow-up work. It
forces a fixed draft ceiling by disabling adaptive thresholds and uses
the requested output length even if a generated ID normally signals EOS.

The realized mean can be lower than requested when the joint scheduler
limits a sequence's share, n-gram lookup finds no match, or the remaining
context forces a plain step. Check `proposed_at` and `accepted_per_pass`.
Use plain text without reasoning, function tools or generation constraints.
Leave top-k and min-p disabled for synthetic diagnostics.
Run a separate real-generation comparison before choosing a drafting mode.
