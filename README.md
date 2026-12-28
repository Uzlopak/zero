# Zero

Zero runs **Qwen4-35B-A3B** locally on Linux using Intel Level Zero and
hand-written Xe GPU kernels. Use the same executable for terminal chat, an
OpenAI-compatible HTTP server, and inference benchmarks. The tested GPU is
the Intel Arc 140T.

The main memory trade-off is how to load the model's 10,240 routed experts.
Keep them all resident for maximum throughput, or load them from an SSD on
demand to leave more memory for context and other applications.

## Build

From the repository root, use C and C++23 compilers, CMake 3.20 or newer, Rust
with Cargo, and Intel's Level Zero headers, loader, GPU driver, and `ocloc`.
The first build downloads pinned dependencies. The default kernel target is
`arl-h` (Arc 140T).

`scripts/build.sh` includes the web UI and image input by default. Install
Node.js 22.18 or newer, npm, gzip and the zlib development files for the UI.
The CLI and server use Wuffs and native Xe kernels for images. CMake downloads
and verifies the pinned Wuffs source. For an offline build, point
`ZERO_WUFFS_DIR` at a directory containing the matching `wuffs-v0.4.c`.

```sh
CMAKE_BUILD_PARALLEL_LEVEL=4 ./scripts/build.sh
./build/zero --help
```

To skip the web UI and its dependencies, pass `-DZERO_BUILD_WEB_UI=OFF`.
Image input remains available. Only optional reference capture tools need
`-DZERO_LLAMA_CPP_DIR=/path/to/llama.cpp`.

The Release build produces `build/zero` and assembles the kernels into
`build/ze/`. If you move the executable, keep `ze/` beside it or set
`ZERO_KERNELS` to the kernel directory.

## Transcribe audio

The default build runs Qwen3-ASR-0.6B independently of Qwen4. Supply a
local checkpoint directory and a 16 kHz mono or stereo PCM16 WAV file.

```sh
./build/zero asr --model "$ASR_DIR" --audio speech.wav --output json
./build/zero asr --model "$ASR_DIR" --stream --audio - < microphone.pcm
```

For [long recordings](src/qwen-asr/README.md#long-recordings), add
`--chunk-seconds 30` to reduce decoder memory and time to the first token.
Each cut resets the decoder and can change the wording. The default target is 1,200 seconds.

[Streaming](src/qwen-asr/README.md#streaming-transcription) accepts a WAV
file or raw 16 kHz mono PCM16LE on stdin. It updates the transcript every
two seconds and starts a fresh recognition window at a quiet pause near
30 seconds, with a 35-second cutoff. Each JSON line replaces the previous
transcript until `final` is true.

Add `--asr-model "$ASR_DIR"` to `zero serve` to enable
[WAV uploads and audio in chat](src/qwen-asr/README.md#http-transcription).
See [offline transcription](src/qwen-asr/README.md) for language selection,
context and benchmarks. CMake verifies the pinned utf8proc 2.10.0 sources
for tokenizer normalization. Set `ZERO_UTF8PROC_DIR` to a matching source
directory for an offline build.

## Run Qwen4
Download the tested weights, BF16 engram, and vision projector, and Qwen3-ASR-0.6B with `./scripts/download-models.sh`
(after building). They are stored in the git-ignored `models/` directory.
Pass a Hugging Face revision as the first argument to pin the Qwen4 download;
the ASR checkpoint uses its main revision.
Existing files are skipped; verify their checksums against a trusted source.


Zero supports the `qwen4exp` architecture and expects a specific tensor
layout. The tested `UD-IQ4_XS` release uses two files. Set these paths to
match your local copy.

```sh
MODEL_DIR="$HOME/models/Qwen4-35B-A3B-GGUF"
MODEL="$MODEL_DIR/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"
PLE="$MODEL_DIR/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file"
```

Pass the first GGUF shard to `-m` and a matching [engram table](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/engram)
to `--ple`. Zero reads the selected embedding rows on demand, even with fully
resident experts. This layout does not use shard 2.

Zero detects **Q8_0** (20.27 GiB) or **BF16** (38.15 GiB) from the table's
GGUF tensor type. To use BF16, change just the table path before running any
of the commands below.

```sh
PLE="$MODEL_DIR/engram/Qwen4-35B-A3B-engram-BF16.gguf_file"
```

Run a single prompt with your chosen table.

```sh
./build/zero -m "$MODEL" --ple "$PLE" -p "Why is the sky blue?" -n 128
```

Omit `-p` for interactive chat. Use `/context` to see what fills the context,
`/reset` to clear the conversation and
`/exit` to quit. If the full model does not fit, add
`--expert-cache-max-slots 64` to either command.

For still-image input, see [Qwen4 vision and mmproj](docs/mmproj.md).
Use `--mmproj FILE --image FILE` in terminal chat or start the server with
`--mmproj FILE` for image input in the API and browser. Add `--draft`
to use the built-in MTP block for text generation with either kind of input.
Add `-ctk nvfp4 -ctv nvfp4` to use packed attention KV for both image and
text prompts. Leave speculative decoding off when loading a projector.

### Control repetition

To discourage reuse of tokens from the last 64 inputs, including the prompt, run

```sh
./build/zero -m "$MODEL" --ple "$PLE" --repeat-penalty 1.1 --repeat-last-n 64
```

The same options work with a single prompt, `zero serve` and `zero bench`.
They affect greedy selection and sampling. All three penalties are neutral by default.

| Option | Default | Effect |
| --- | ---: | --- |
| `--repeat-penalty R` | 1 | Apply a positive factor once per distinct ID. Values above 1 discourage reuse and values below 1 encourage it. |
| `--repeat-last-n N` | 64 | Share a window of N input tokens across penalties. Use `-1` for all retained context or `0` to disable penalties. |
| `--presence-penalty P` | 0 | Subtract P once per seen ID, from −2 to 2. |
| `--frequency-penalty F` | 0 | Subtract F per occurrence, from −2 to 2. |

For each seen ID the GPU divides a positive logit by R or multiplies a
nonpositive logit by R, then subtracts the presence and frequency terms.
The [server guide](docs/server.md) describes per-request overrides.

## Choose how experts load

Qwen4 routes each token to 8 of 256 experts in each of 40 layers. A cache
slot holds one expert in one layer. The same flags work with `zero`,
`zero serve`, and `zero bench`.

| Mode | How it works | Server sequences |
| --- | --- | --- |
| Resident (default) | Load all routed weights at startup with up to two readers per batch. | 1–8 |
| Disk-backed | Set `--expert-cache-max-slots` to 8–256 per layer. The cache grows on demand. | 1 |

With 64 slots per layer the cache can hold 2,560 experts, about 4.06 GiB of
expert weights when full. From 64 slots up, the even layers share these slots
in one pool and the odd layers in another, so that a layer that needs more
experts gets them. Other weights, GPU workspaces, and context state use
additional memory. Disk-backed loading requires the driver's experimental
Level Zero command-list jumps. On a cache hit the GPU skips the host request.

```sh
./build/zero -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 64
```

Zero can read experts directly from the GGUF. To reduce work on each miss,
pack the weights once into GPU-ready records. This optional step uses another
16.25 GiB of disk space and leaves the GGUF intact.

```sh
./build/zero split-experts -m "$MODEL"
./build/zero split-experts -m "$MODEL" --verify
```

Disk-backed runs automatically detect `MODEL.experts/experts.bin` beside
`MODEL.gguf`. The defaults are 16 disk readers, no idle timeout,
and a 2,048 MiB available-memory target. See the [expert loading guide](docs/expert-streaming.md)
for custom paths, eviction controls, and measurements.

## Serve a model

```sh
./build/zero serve -m "$MODEL" --ple "$PLE" --alias qwen4 --port 8080
```

In another terminal, send a chat request to the loopback server.

```sh
curl -sS http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen4","messages":[{"role":"user","content":"Say hello in Italian."}],"max_tokens":32}'
```

Use `./build/zero serve --fake` to test a client without loading weights or
using the GPU. For remote access, configure `--api-key` or `--api-key-file` and put the HTTP
listener behind a TLS reverse proxy.

| Endpoint | Purpose |
| --- | --- |
| `GET /health` | Check server readiness |
| `GET /v1/models` | Discover the served model ID |
| `POST /v1/chat/completions` | Send messages, stream replies, or request tool calls |
| `POST /v1/chat/completions/count_tokens` | Count the full formatted chat prompt before generation |
| `POST /v1/responses` and `POST /v1/messages` | Use the [Responses and Messages APIs](docs/protocols.md) |
| `POST /v1/completions` | Complete a text prompt |
| `POST /infill` | [Fill a gap in code](docs/continuations.md#fill-a-gap-in-code) |
| `POST /slots/ID?action=save`, `restore` or `erase` | [Manage saved conversation state](docs/slot-control.md) with an API key |
| `GET /metrics` | Scrape Prometheus metrics, including `zero_experts_loaded` and `zero_expert_cache_loads_total` |
| `GET /experts` | Inspect per-layer Qwen4 routing counts across requests and slots |

### Optional browser UI

The build script embeds the browser UI. When configuring a fresh build
directly with CMake, pass `-DZERO_BUILD_WEB_UI=ON` to include it.

Open [Chat](http://127.0.0.1:8080/) or the [Statistics console](http://127.0.0.1:8080/console).
The [server guide](docs/server.md) covers authentication, parallel requests,
prompt caching, speculative decoding, and structured output.

## Benchmark and test

```sh
./build/zero bench -m "$MODEL" --ple "$PLE" -p 128 -n 64 -r 3 --seed 42 -o json
```

This runs independent tests for prompt processing (PP128) and token
generation (TG64), with three measured repetitions each. To compare loading
modes, repeat with `--expert-cache-max-slots 64`. Throughput excludes model
startup. Use `--trace startup` on a separate chat or server run to time loading.

See the [Arc 140T feature measurements](docs/feature-benchmarks.md) for
sampling costs, draft acceptance, prompt reuse and server latency.
For speculative decoding, use [real generation benchmarks](docs/generation-benchmark.md).
The [llama.cpp comparison](docs/llama-cpp-roadmap.md) summarizes current features
and remaining work, including [memory fitting](docs/memory-fitting.md),
[sampling](docs/sampling.md) and [disk prompt caching](docs/disk-cache.md).

Build the test targets and run the suite on a machine with a supported GPU.

```sh
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
```

See the [benchmark guide](docs/inference-benchmark.md), [OpenCode setup](docs/agentic.md),
[tool calling guide](docs/tool-calls.md), and [documentation index](docs/README.md).
