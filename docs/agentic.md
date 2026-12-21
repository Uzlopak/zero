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
  --alias zero-agent -c 262144 -ctk nvfp4 -ctv nvfp4 --draft --temp 0 --constrain-tools \
  --start-prompt-cache --start-cache-dir ~/.zero-start
```

Agents send the same system prompt and tools with every request.
`--start-prompt-cache` keeps a checkpoint where the conversation starts, so a
new conversation or a compacted one reads only its own messages.
`--start-cache-dir` keeps those checkpoints on disk across restarts, up to
`--start-cache-max-size` MiB (default 2048); see [the start cache](disk-cache.md#start-cache).

`zero connect opencode` detects the running server's model, context and image
support and prints the ready-to-merge OpenCode config (masking any API key).
`--write` merges it into `~/.config/opencode/opencode.json` after asking, keeping
a backup; `--check` sends one prompt and one tool call the way the app does.
The same command also covers `codex`, `claude-code` (`claude`), `cline`, `omp`,
`pi`, `hermes` and `openclaw`; `zero connect` alone lists them.

Copy `docs/examples/opencode.json` into the project where OpenCode should work,
then run `opencode --model zero/qwen4` there. Merge the `zero` provider into an
existing configuration rather than overwriting it. The example uses port 8080;
match `settings.baseURL` if the server uses another port. This setup uses normal
automatic tool selection and does not need `--ignore-unsupported`.

The provider settings follow OpenCode's
[custom provider configuration](https://opencode.ai/docs/providers).
The server defaults to one active reply. Add `--parallel 2` for concurrent
subagents: each sequence retains its own KV/GDN/PLE, MTP, grammar and sampling
state while sharing the packed model weights. Ready decode and speculative
verification rows share target-model passes, with mandatory decode rows taking
priority over drafts. Both MTP and DFlash2 work with this scheduler; prefill
pieces alternate with decode passes. The configured context applies to each sequence;
cache pages grow with use, and additional workspaces still need memory. See
[the serving details](server.md).
Completed tool calls are checked against the offered functions and their JSON
Schemas; see [tool validation and its supported profile](tool-calls.md).
GPU constraints cover required/named tool choices, JSON Schema responses and
automatic tools with `--constrain-tools`. OpenCode 2.4.3 sends `strict: false`,
so this server flag enables its constrained path. Output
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
The harness defaults to FP32 KV, MTP off and 32768 context, matching the initial
checks below. To exercise the recommended constrained setup, add
`--context 262144 --kv-type nvfp4 --draft --constrain-tools`. The manifest records
these options. The fake backend does not support these GPU options.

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

## Restart and retry workflow

Run this scenario separately from the 15-task acceptance suite.

```sh
bash scripts/agentic_opencode.sh --workflow --repetitions 1 \
  --model MODEL.gguf --ple ENGRAM.gguf_file --context 32768 \
  --kv-type nvfp4 --draft --expert-cache-max-slots 80 --out build/agentic/workflow
```

The first turn asks OpenCode to run a failing test and read a 257-line settings
file. Its adjustment overrides the stale value in the prompt and source.
The harness restarts its own Zero server before resuming the same OpenCode
session for the fix and review. The event check requires one session, unique
tool-call IDs, the file boundaries and correct adjustment in tool output, and a
failed test before restart. The first reply must also mention the correct number
(`reported_adjustment`). Both later turns must run the tests successfully and
finish with a text reply. A tool event alone or a response cut off at the token
limit fails the check. Independent C++ checks verify both `calc.hpp` and `calc.cpp`.
Each repetition uses a different adjustment and must pass all checks. The harness
saves the restart log, binary hash and pre-restart metrics alongside the events.

The example uses [disk-backed experts](expert-streaming.md). Omit
`--expert-cache-max-slots 80` to keep all experts resident. Add
`--constrain-tools` to test the single-call JSON protocol separately.

### Resume after context compaction

Add `--no-restart` to keep the server running, so OpenCode's summary request
extends the live conversation, and `--start-cache` to serve with the
conversation-start checkpoint.

Replace `--workflow` with `--compact` and choose a fresh output directory to
exercise OpenCode's manual compaction. After diagnosis the harness restarts
Zero, moves the settings file out of the project and queues `session.compact`.
The next two prompts ask for the repair and review without repeating the
adjustment. The same test and code checks apply.

`compaction_pass` requires a completed manual summary containing the adjustment
between diagnosis and repair. The check matches the queued request in
`compact.json` against the session ID and message ID in `session.json`. The
export includes the conversation and tool output. This scenario deliberately
triggers compaction independently of OpenCode's automatic threshold.
The device-free server tests separately fill the context, check that overflow
fails before streaming, then retry with a summary and a retained call/result pair.

On 2026-12-16, one native Qwen4 run with the 32768-token configuration above
passed all three turns and independent checks with 14 distinct tool-call IDs.
OpenCode summarized 14316 input tokens in 486 output tokens. In a separate
run with `--constrain-tools`, the summary retained the correct adjustment
but the model claimed a repair and passing tests without issuing any tool
calls after compaction. Both the trace and code checks rejected that run.
Local results are in `build/agentic/compact-native/` and
`build/agentic/compact-verified/` respectively. These individual runs do
not establish a success rate.

After adding a reminder before follow-up requests in constrained mode, a
fresh run of the same scenario passed with 15 distinct tool-call IDs. The
model recovered from a failed edit by reading the header, edited both files
and ran the test successfully during repair and review. The independent code,
trace and compaction checks all passed. Local results are in
`build/agentic/compact-action/`.

### Restart and retry results without explicit compaction

On 2026-12-16, one native run with Qwen4-35B-A3B UD-IQ4_XS, Q8_0 engram and
OpenCode 2.4.3 passed all three turns with 12 distinct call IDs. The model
reported the correct adjustment, edited both files and reran the tests. In a
separate constrained run the code passed the independent checks, but the model
repeated the successful test command until the run was stopped during turn two.
The binary was rebuilt between turns in that constrained run.

After distinguishing `final_answer` from commentary in the constrained text
protocol and replaying prior answers in that format, a fresh constrained run
passed all three turns with 14 distinct calls. The same binary ran on both sides
of the restart. The repair and review turns each ran the test once and returned
a summary. The local events are under `build/agentic/followup/envelope/`.
These individual runs do not establish comparative success rates.

## Initial model check (2026-12-15)

OpenCode 2.4.3 passed all three tasks in one repetition: nine turns and 30 tool
calls, with independent C++ checks passing and no client error events. The model
was Qwen4-35B-A3B UD-IQ4_XS with Q8_0 engram, a 32768-token context, FP32 KV,
thinking off and MTP off. This establishes that streaming, file edits, shell
commands, tool-result continuation and prefix reuse work together in this
configuration. It is an initial compatibility check, not the 15-task acceptance
or a long-context quality result.

The results in this section describe the 32k FP32 configuration only. A server
configured for 262144 tokens does not establish filled-context OpenCode quality.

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

## Structured-generation model check (2026-12-15)

With NVFP4 KV and 262144 context capacity, JSON Schema responses, positive
temperature sampling, required/named tools, reasoning and SSE completed in
real-model tests. Fixed-seed messages were byte-identical with MTP on and off.
The prompts were short; this does not test a filled 262k context. Local artifacts
are under `build/agentic/structured-e2e/`.

The first constrained OpenCode run passed one of three independent coding
oracles. Tool arguments were valid, but the model sometimes returned a promise
to act as a final answer. The format instruction now requires actual calls for
pending actions. The initial failed run remains under
`build/agentic/opencode-constrained-20261215/`; correctness of a call's arguments
does not establish that the agent completes its task.

With the clarified instruction, all three tasks passed (nine turns, 17 calls)
using 262144 context capacity, NVFP4, MTP and `--constrain-tools`. That run is under
`build/agentic/opencode-constrained-prompt-20261215/`. This is a compatibility
check with short prompts, not the repeated 15-task acceptance or a filled-context
quality test.

A later optional commentary-and-call envelope regressed the independent checks
and was discarded. The retained format emits one call or one final answer per
turn; the stronger action instruction remains.

An unprofiled ABBA comparison of the normal, unconstrained path used `zero bench`
with pp512, tg64, seed 42, NVFP4 and MTP cache maintenance (`--draft` in this
harness does not generate speculative tokens). Each arm had six samples.
Baseline/new means were 396.56/425.50 prompt tokens/s and 21.33/21.72 decode
tokens/s. The observed comparison shows no default-path regression; these
differences are not attributed to the inactive constraints. Identical fixtures,
kernel directory and timing settings were used. Raw samples, build identities
and the executable snapshot are under `build/agentic/grammar-asm/` and
`build/agentic/zero-before-constraints`.

## Implementation checkpoints

- Integration harness and configuration: implemented; initial model check passed.
- Completed tool-schema validation and explicit truncation/error reporting: implemented.
- GPU constraints for forced tools and a documented JSON Schema profile: implemented.
- Independent sequence state and shared decode/verifier passes: implemented.
- Two-sequence isolation and repeated throughput: checked with scoped fixtures;
  broader concurrent agent-quality acceptance remains pending.

Constrained generation covers a documented Draft 2020-12 profile, with local
references, combinators, conditions and regular patterns. Unsupported features
must be rejected before streaming. Constraints run on the GPU; CPU validation
of completed tool arguments does not replace constrained token selection.
Target projections and expert work batch ready rows across sequences. Draft
proposal work remains separate for each sequence; prefill chunks yield between
calls rather than sharing a projection pass with decode rows.
