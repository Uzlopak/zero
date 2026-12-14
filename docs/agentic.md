# OpenCode integration and acceptance

Zero exposes the model; OpenCode owns the tools and agent loop. The example in
[`examples/opencode.json`](examples/opencode.json) targets OpenCode 2.4.3's
`openai-compatible` chat provider. Copy it into the client project and match its
model ID, context and output limits to the server. With the example, start Zero
with `--alias zero-agent -c 32768`. The input and output share that context.
Thinking is off by default; `reasoning_content` is configured for clients that
enable it. No API key is needed for the loopback example.
OpenCode's default compaction buffer is at least 16k tokens. With the default
tools consuming about 24k tokens in our environment, that compacts immediately
in a 32k window. The example uses a 4096-token buffer, keeps 2048 recent tokens,
and disables background summaries to avoid unrelated benchmark requests.

## Reproducible coding tasks

```sh
bash scripts/check_agentic_fixture.sh
bash scripts/agentic_opencode.sh --model MODEL.gguf --ple ENGRAM.gguf_file \
  --repetitions 5 --out build/agentic/candidate
```

The second command starts a strict, unprofiled server on port 18881. It refuses
an already running server on that port. Use `--zero EXE` to select a baseline
executable and `--port N` to change the port. It does not install or update
OpenCode. Dependencies: OpenCode, a C++23 compiler, jq, curl, timeout, and the
normal shell utilities. Each OpenCode turn has a ten-minute time limit.

Each of the three tasks has three turns: diagnose and fix a bug, implement a
function with tests, and recover from a failing test followed by an additional
regression. Each repetition has a fresh project under `/tmp`, and turns resume
the same OpenCode session. Compilation and checks outside the agent's project
judge the resulting header independently of the tests the agent writes. This
is working-directory isolation, not an operating-system sandbox: OpenCode runs
with the invoking user's permissions and `--auto`. Use a separate account or
container if stronger isolation is needed.

The run directory keeps the executable hash and configuration, OpenCode version,
source commit and dirty status, raw client events and stderr, per-turn exit
codes and wall times, final sources, independent check results, and server
Prometheus snapshots before and after each task. Client events contain token
usage and tool outcomes; Prometheus contains cache, time-to-first-token,
request-duration and error counters. These artifacts may contain prompt and
generated source text. No credentials are included by the harness.

`results.json` reports task outcomes. Acceptance is at least 14 of 15 successful
tasks with no invalid tool execution. `--fake --repetitions 1` checks the harness
and client transport without a GPU; its echoed replies are expected to fail
the coding oracles and do not establish agent quality. GPU integration is not
part of routine ctest.

## Implementation checkpoints

- Integration harness and configuration: implemented; actual model acceptance pending.
- Validated tool calls and explicit truncation handling: pending.
- GPU constraints for forced tools and broad JSON Schema: pending.
- Independent sequence state and continuous batching: pending.
- Repeated throughput, isolation and agent-quality acceptance: pending.

Schema generation will cover a documented Draft 2020-12 profile, with local
references, combinators, conditions and regular patterns. Unsupported features
must be rejected before streaming. Constraints run on the GPU; CPU validation
of completed tool arguments does not replace constrained token selection.
Continuous batching will retain one shared weight allocation and independent
sequence state. Neither feature is currently advertised as available.
