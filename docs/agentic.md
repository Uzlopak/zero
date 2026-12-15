# OpenCode integration and acceptance

Zero exposes the model; OpenCode owns the tools and agent loop. The example in
[`examples/opencode.json`](examples/opencode.json) targets OpenCode 2.4.3's
`openai-compatible` chat provider. Copy it into the client project and match its
model ID, context and output limits to the server. The recommended Qwen4 setup
uses **262144 tokens of context, NVFP4 attention KV and MTP**. The input and output
share that context. NVFP4 applies to both keys and values; recurrent state stays
FP32. MTP is enabled on the server with `--draft`.
Thinking is off by default; `reasoning_content` is configured for clients that
enable it. No API key is needed for the loopback example.
The example uses a 4096-token compaction buffer, keeps 2048 recent tokens,
and disables background summaries to avoid unrelated benchmark requests.

## Use in a project

Start the server in one terminal:

```sh
build/zero serve -m MODEL.gguf --ple ENGRAM.gguf_file \
  --alias zero-agent -c 262144 -ctk nvfp4 -ctv nvfp4 --draft --temp 0
```

Copy `docs/examples/opencode.json` into the project where OpenCode should work,
then run `opencode --model zero/qwen4` there. Merge the `zero` provider into an
existing configuration rather than overwriting it. The example uses port 8080;
match `settings.baseURL` if the server uses another port. This setup uses normal
automatic tool selection and does not need `--ignore-unsupported`.

The provider settings follow OpenCode's
[custom provider configuration](https://opencode.ai/docs/providers).
The server currently generates one reply at a time: subagents share that queue.
Completed tool calls are checked against the offered functions and their JSON
Schemas; see [tool validation and its supported profile](tool-calls.md).
Forced tool selection and schema-constrained generation remain unsupported. Output
that reaches the token limit reports `finish_reason: "length"`, even when a
previous tool call completed; unfinished calls are not sent as executable tools.

## Reproducible coding tasks

```sh
bash scripts/check_agentic_fixture.sh
bash scripts/agentic_opencode.sh --model MODEL.gguf --ple ENGRAM.gguf_file \
  --context 32768 --repetitions 5 --out build/agentic/candidate
```

The second command starts a strict, unprofiled server on port 18881. It refuses
an already running server on that port. Use `--zero EXE` to select a baseline
executable and `--port N` to change the port. It does not install or update
OpenCode. Dependencies: OpenCode, a C++23 compiler, jq, curl, timeout, and the
normal shell utilities. Each OpenCode turn has a ten-minute time limit.
The harness uses FP32 KV with MTP off and overrides the example's context to
32768 by default, matching the initial checks below. Its `--context` option
changes capacity only; KV type and MTP are not configurable in this harness yet.

Each of the three tasks has three turns: diagnose and fix a bug, implement a
function with tests, and recover from a failing test followed by an additional
regression. Each repetition has a fresh project under `/tmp`, and turns resume
the same OpenCode session. Compilation and checks outside the agent's project
judge the resulting header independently of the tests the agent writes. This
is working-directory isolation, not an operating-system sandbox: OpenCode runs
with the invoking user's permissions and `--auto`. Use a separate account or
container if stronger isolation is needed.

The benchmark project uses OpenCode
[policies](https://opencode.ai/docs/policies) to select only the Zero provider and
disable subagents, web search, web fetch and MCP. This keeps those extra requests
out of the measured coding loop; it does not change the general client example.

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

## Initial model check (2026-12-15)

OpenCode 2.4.3 passed all three tasks in one repetition: nine turns and 30 tool
calls, with independent C++ checks passing and no client error events. The model
was Qwen4-35B-A3B UD-IQ4_XS with Q8_0 engram, a 32768-token context, FP32 KV,
thinking off and MTP off. This establishes that streaming, file edits, shell
commands, tool-result continuation and prefix reuse work together in this
configuration. It is an initial compatibility check, not the 15-task acceptance
or a long-context quality result.

The recommended 262144-token NVFP4/MTP setup above has not yet passed this
OpenCode agent-task check, nor a filled-context OpenCode session test. The
results in this section describe the 32k FP32 configuration only.

The local baseline artifacts are under
`build/agentic/opencode-model-20261215/` (commit `07bb6ac`); the run used a copy of
the harness with the benchmark policies above. After the token-limit fix, the
checked-in harness passed all three tasks again (nine turns, 31 completed tool
calls, no client error events); those artifacts are under
`build/agentic/opencode-candidate-20261215/`. Model weights and artifacts are not
checked into Git.

With completed tool-schema validation enabled, another run passed all three
tasks (nine turns, 29 completed tool calls and no client or server generation
errors), using the same 32k FP32 configuration. Its local artifacts are under
`build/agentic/opencode-schema-20261215/`.

## Implementation checkpoints

- Integration harness and configuration: implemented; initial model check passed.
- Completed tool-schema validation and explicit truncation/error reporting: implemented.
- GPU constraints for forced tools and broad JSON Schema: pending.
- Independent sequence state and continuous batching: pending.
- Repeated throughput, isolation and agent-quality acceptance: pending.

Constrained generation will cover a documented Draft 2020-12 profile, with local
references, combinators, conditions and regular patterns. Unsupported features
must be rejected before streaming. Constraints run on the GPU; CPU validation
of completed tool arguments does not replace constrained token selection.
Continuous batching will retain one shared weight allocation and independent
sequence state. Neither feature is currently advertised as available.
