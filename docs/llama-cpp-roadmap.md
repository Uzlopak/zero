# Features to adopt from llama.cpp

**Status on 2026-12-18** · Qwen4-35B-A3B on Intel Arc 140T. The original
comparison used revision `d0a627e`. The [RAM checkpoint follow-up](ram-ttft.md)
used `11c407f` as its baseline.

All **11 priorities** have implementations in the working tree. See the
[Arc 140T benchmarks](feature-benchmarks.md) for measured costs and the
[smaller features](#smaller-features-worth-adapting) for additional options.
The table measures coverage of Zero’s roadmap. Compatibility with individual
llama.cpp options and clients varies.

Zero already supported joint decode passes, prompt checkpoints, MTP, DFlash2,
n-gram drafting and GPU constraints for JSON Schema and function calls. The
changes below build on those capabilities. Existing inference defaults remain
in effect unless a caller selects a new option.

## Implementation status

| Priority | Feature | Status | How to use it |
| --- | --- | --- | --- |
| P0 | [Automatic memory fitting](memory-fitting.md) | Implemented | Preview placement with `--fit-dry-run`, then use `--fit-target MIB` |
| P0 | [Speculative decoding benchmarks](generation-benchmark.md) | Implemented | Run `zero bench --generate` with real prompts or synthetic acceptance |
| P0 | [Reasoning budgets](server.md#reasoning-budgets) | Implemented | Set `--reasoning-budget N` or send `reasoning_budget` on a chat request |
| P0 | [Exact chat token counts](server.md#inspecting-a-prompt) | Implemented | Send the chat payload to `/v1/chat/completions/count_tokens` |
| P0 | [Top-k and min-p](sampling.md) | Implemented | Set CLI defaults or per-request sampling fields |
| P1 | [Logit bias and logprobs](sampling.md) | Implemented | Send `logit_bias`, `logprobs` and up to 20 `top_logprobs` |
| P1 | [Tiered prompt caching](disk-cache.md) | Implemented | Slots share RAM checkpoints automatically. Add `--cache-disk DIR` for persistence |
| P1 | [Responses and Messages APIs](protocols.md) | Implemented for text and function tools | Use the generation and counting routes below. Responses also supports text logprobs |
| P1 | [Idle sleep and wake](idle.md) | Implemented | Set `--sleep-idle-seconds N` to unload between sessions |
| P2 | [Named presets](presets.md) | Implemented | Supply `--preset FILE NAME` and override individual settings on the command line |
| P2 | [General grammar files](cli-schema.md#grammar-files) | Implemented for the documented GBNF subset | `--grammar-file FILE` supports recursion and whole-token matches. Byte grammars can opt into `--grammar-depth N` |

## Smaller features worth adapting

These are in addition to the eleven priorities above.

| Feature | What works | Limits |
| --- | --- | --- |
| [Model inspection](presets.md) | `--inspect-model -m FILE` reads local model information | Requires a local model |
| [Public model downloads](download.md) | `zero download` fetches a named Hugging Face file | One file per command, public repositories only |
| [API keys from a file](server.md) | `--api-key-file FILE` accepts multiple keys | Every accepted key has the same access |
| [Structured output](cli-schema.md) | CLI `--json-schema-file` and server `response_format` with `json_object` | Schema support follows Zero’s GPU compiler |
| [Prompt inspection](server.md#inspecting-a-prompt) | `/apply-template`, `/tokenize` and `/detokenize` | Uses the loaded model’s tokenizer |
| [Manual slot controls](slot-control.md) | Save, restore or erase a slot through `POST /slots/ID?action=…` | Requires an API key and a private directory. Restore waits for a matching prompt |
| [Assistant continuation](continuations.md#continue-an-assistant-message) | `continue_final_message` appends to a supplied assistant prefix | Plain text only |
| [Code infill](continuations.md#fill-a-gap-in-code) | `POST /infill` accepts code on both sides of the cursor | Requires Qwen FIM markers. Extra files are unsupported |
| [DRY, typical sampling and XTC](advanced-sampling.md) | Optional GPU filters with CLI and API settings | Disabled by default |
| [Sampler order](advanced-sampling.md#choose-the-filter-order) | `--samplers` or a JSON array reorders five filters | Temperature and top-p still run last |

## Why these features came first

### Automatic memory fitting

The Arc 140T shares RAM with other applications. A larger expert cache can
save disk reads, but a long prompt, extra sequences and draft buffers also
need room to grow. These [earlier measurements](expert-streaming.md#direct-io-versus-buffered-reads-with-eight-workers)
used eight readers for the packed direct I/O runs. The current default is 16.

| Expert placement | Prompt processing, PP128 (tokens/s) | Generation, TG64 (tokens/s) |
| --- | ---: | ---: |
| 64 slots per layer | 141.75 | 15.31 |
| 128 slots per layer | 322.45 | 20.99 |
| Fully resident | 417.13 | 23.98 |

Zero adapts [llama.cpp's MoE cache fitting](https://github.com/ggml-org/llama.cpp/blob/master/docs/moe-cache.md#picking-the-arguments)
to shared memory and per-layer expert slots. The planner accounts for cgroup
limits, reports startup and estimated peak memory, and preserves explicit
choices. Disk-backed experts share one per-layer cache across sequences and
require driver support for command-list jumps. If the requested configuration
cannot fit, the report shows the shortfall.

After [setting the model paths](../README.md#run-qwen4), preview a long context
with 4 GiB reserved for other work.

```sh
./build/zero serve -m "$MODEL" --ple "$PLE" -c 262144 --fit-target 4096 --fit-dry-run
```

### Speculative decoding benchmarks

[Fixed-input benchmarks](inference-benchmark.md) measure prompt processing
and token generation under controlled inputs. Their `--draft` flag maintains
MTP state. To measure whether proposals actually pay for verification, use
[`--generate`](generation-benchmark.md) with a real workload.

| Mode | Separate passes (total tokens/s) | Joint passes (total tokens/s) |
| --- | ---: | ---: |
| Plain | 23.00 | 35.27 |
| MTP | 28.60 | 32.30 |
| DFlash2 | 20.94 | 22.89 |

In the [earlier two-stream test](../tests/structured/README.md), joint
passes helped all three modes. Plain decode was fastest. Each request reused
803 of 804 prompt tokens and generated 128 tokens. Cold prompts, longer
contexts and tool calls can change the ranking.

```sh
./build/zero bench --generate -m "$MODEL" --ple "$PLE" \
  --prompt-file prompts/bench-code.txt --modes plain,mtp,ngram \
  --parallel 1 -d 0,512 -n 128 -r 3 --seed 42 -o json
```

To explore break-even points, select a drafter and use the
[synthetic acceptance controls](https://github.com/ggml-org/llama.cpp/blob/master/docs/speculative.md).
`--spec-synth-len` includes the target token in the mean step length.
`--spec-synth-rates` specifies the probability of accepting each successive
prefix. Synthetic runs omit generated IDs and cannot establish answer quality.

### Reasoning budgets and exact counts

With [a reasoning budget](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md),
an agent can leave room for an answer or tool call. Count the following
payload first, then send it unchanged to Chat Completions.

```json
{
  "messages": [{"role": "user", "content": "Review the failing test and suggest a fix."}],
  "reasoning_effort": "high",
  "reasoning_budget": 2048,
  "max_tokens": 8192
}
```

The count includes chat formatting, tools, schema instructions and the
assistant prefix. The UI requests this count near its compaction threshold.
Reasoning and the closing marker consume part of the total output allowance.
A limit still applies if the model has yet to complete a tool call. Zero
withholds unfinished calls.

### Sampling and token probabilities

The GPU applies repetition penalties, grammar masks and logit bias before
[the configurable filters](advanced-sampling.md). Temperature and top-p run last. [Reported probabilities](sampling.md)
describe the filtered scores before temperature and top-p. This makes the
distribution inspectable during greedy decoding. Alternatives can include
the selected token. If text was transformed by a tool envelope and cannot
be aligned with the original token bytes, Zero omits that metadata.

### Long sessions and client compatibility

Slots can reuse [RAM checkpoints](ram-ttft.md) even when the owner is busy.
The [disk prompt cache](disk-cache.md) extends the RAM checkpoint store
across evictions, idle unloads and restarts. Qwen4 needs a checkpoint at a
matching prefix because its recurrent state cannot rewind arbitrarily.
The [identity check](cache-identity.md) covers the source files and runtime
layout. Saved prompts are private, unencrypted data. Use a dedicated directory.

[Idle sleep](idle.md) releases the loaded engine after active and queued
requests finish. Monitoring calls leave it asleep. Concurrent inference
requests share a reload. These controls follow the
[upstream server's caching and sleep features](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md).

The [protocol adapters](protocols.md) share generation, streaming, tool
validation, token counting and scheduling. Clients send conversation history
on every request.

| Protocol | Generation | Input token count |
| --- | --- | --- |
| Chat Completions | `POST /v1/chat/completions` | `POST /v1/chat/completions/count_tokens` |
| OpenAI Responses | `POST /v1/responses` | `POST /v1/responses/input_tokens` |
| Anthropic Messages | `POST /v1/messages` | `POST /v1/messages/count_tokens` |

## Verification on Arc 140T

These are functional checks of the working tree. The performance tables
above come from earlier, separately recorded tests.

- **Fitting.** A 4,033-token request filled 2,560 expert slots. The revised
  [memory estimate](memory-fitting.md#arc-140t-validation) was within 124 MiB
  of the observed system-wide peak change in one run.
- **Drafting.** At depths 0 and 32, plain, MTP and n-gram runs produced
  the same eight tokens on the code fixture. The MTP synthetic run with
  `1,0,0` accepted only first-position drafts. DFlash2 completed a synthetic
  run with mean length 2.5. These checks used one sequence and 16 expert
  slots per layer. The memory guard stopped the resident sweep.
- **Reasoning.** MTP with top-k, min-p, logprobs and JSON Schema produced
  `{"city":"Rome"}` with reasoning budgets of 0, 3 and 8. The usage counts
  were 0, 3 and 8. A separate raw completion with a strong bias for token
  32 and top-k of 1 returned `AAA`.
- **Caching.** A 433-token prompt reused 432 tokens from RAM, after eviction,
  after process restart and after waking. [The disk-cache guide](disk-cache.md#arc-140t-check)
  records the conditions and timings. A [streaming wake check](idle.md#arc-140t-wake-check)
  measured 1.84 seconds to first text when ready and 5.67 seconds after sleep.
  In the [RAM-only check with all experts resident](ram-ttft.md#resident-performance-after-the-parity-fix),
  median time to first token was 1,002 ms cold, 87 ms on the same slot
  and 77 ms across slots with two concurrent requests. With four requests,
  the medians were 1,823, 170 and 155 ms respectively. All warm requests
  reused 320 of 321 tokens and matched the cold output IDs.
- **Streaming and protocols.** Streaming and non-streaming Chat Completions
  returned the same answer, reasoning, token probabilities, completion count
  and finish reason on a constrained prompt. Messages and Responses each
  counted 27 input tokens on a short request, matching their generation usage.
- **CLI constraints.** A named preset with MTP and GPU filters generated
  `{"answer":"yes"}` under JSON Schema, `WEB-321` under a regular grammar and
  `[(x)]` under a recursive grammar both with and without a four-rule limit.
  Token rules produced `ABC` by ID and `<think>x</think>done` by name. The
  GPU mask test exercised 80 nested pairs and sampled draft verification.
- **Smaller features.** The [new measurements](feature-benchmarks.md) cover
  all five configurable filters, manual slot operations, assistant continuation,
  code infill, template inspection, protocol counts and token probabilities.

## Test coverage

The RAM checkpoint follow-up ran 346 native tests. Of these, 345 passed
and the driver skipped the Level Zero hardware-counter test.

The original native suite ran 346 tests. Of these, 345 passed and the Level Zero
hardware-counter test skipped because the driver could not create a metrics
query pool. All 47 Zero browser tests passed.
All 1,159 UI unit tests passed after tool progress switched to the shared
`text-body-sm` typography role. The Svelte checker reported no errors or warnings.

## What remains

**Extend concurrency coverage.** The [joint decoding checks](joint-decoding.md)
cover two resident sequences on a short prose prompt, real and synthetic MTP
acceptance, shared disk-backed experts and cross-slot prompt reuse.
The [RAM follow-up](ram-ttft.md) adds two- and four-request latency,
concurrent wake and short code and JSON checks at depths 0 and 32.
Extend the tests to longer histories and tool requests. Check outputs
and acceptance by position and repeat unprofiled PP and TG measurements
before changing inference defaults.

[Qwen4 image input](mmproj.md) is available through the optional mtmd build.
Additional model families, GPU backends, CPU inference, distributed execution,
audio and video input, LoRA management, multi-model routing, embeddings and reranking
remain deferred to keep the current focus on Qwen4 and Arc 140T.
