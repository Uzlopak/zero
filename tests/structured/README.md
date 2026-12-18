# Structured-output regression fixtures

These fixtures adapt the useful schema and server scenarios from ggml-org/llama.cpp
at revision `9a576d6078994d9aa1af51e33daaa3bba677a5b2`. The upstream MIT license is
retained in `LICENSE.llama.cpp`. No upstream test code or Python runtime is needed.

| Upstream source | Adaptation |
| --- | --- |
| `tests/test-grammar-integration.cpp` | JSON Schema positive/negative instances; unrelated GBNF/token-rule tests are excluded. |
| `tests/test-json-schema-to-grammar.cpp` | Literal schema fixtures, with boundary/type instances replacing GBNF text snapshots. |
| `tests/test-json-schema.cpp` | Invalid schema, reference, type and resource-boundary cases; private C++ AST assertions do not apply to our compiler. |
| `tools/server/tests/unit/test_tool_call.py` | Required/none tool selection, continuation, streamed results and typed arguments; named selection is an additional Zero case. |
| `scripts/server-test-structured.py` | Book, sentiment, recipe, shopping and research scenarios, plus semantic checks after canned tool results. |

Further chat, request-validation and cache/usage adaptations are mapped by named
upstream scenario in [the server coverage inventory](llama-server-coverage.md),
including unsupported features and cases still requiring real-model checks.

`schema-cases.json` records schema validity separately from generation acceptance.
JSON Schema does not make object order significant or impose llama.cpp's former
integer digit limit. The adapted instances use Zero's canonical key order,
whitespace and escape spelling. A semantically valid instance can still be
outside the documented generation subset: undeclared names on fixed-field objects, deeply nested free-form maps, alternative
string encodings, or combinations of keys from separate top-level union branches.
Such examples retain `valid: true` and explicitly expect `generated: false`.
The separate CPU validator checks the semantic expectations; GPU masks are checked
against an independent byte-table interpreter, including all 256 byte tokens,
composite values, UTF-8 fragments, EOS, blocked tokens and speculative rows 1/4/8.

Legacy tuple/homogeneous-array spellings are rejected as invalid Draft 2020-12
schemas; valid homogeneous `items` adaptations are provided separately. Recursive
refs, untyped generators, regex lookarounds/shorthands/dot, general uniqueness,
formats and compiler resource limits receive explicit rejection expectations.
The upstream `json_object` product case needs an untyped object and a different
API format; it remains a negative API/profile test, not a claimed supported case.
The dynamically constructed 1000-character property name is covered directly;
the 128-level grammar recursion case is replaced by our bounded resource test.

The scripted API matrix is a transport/state regression test, not a model-quality
measurement and not GPU MTP proof. The native corpus checks GPU selection. Live
model scenarios verify actual function choice, argument validity, canned-result
use, schema-valid final answers and normalized transcript equality with MTP on/off.
Canned tools return fixture data only; the live suite never executes generated
shell commands or accesses external services.
The `none` scenario asserts absence of executable calls, as upstream does;
capitalization or punctuation of a greeting is not part of that oracle.

Run fast tests through the normal build/ctest gates. For the live model matrix:

```sh
bash scripts/check_structured.sh --model MODEL.gguf --ple ENGRAM.gguf_file \
  --out build/structured/candidate
```

This starts serial plain/MTP servers with NVFP4 KV and 262144 context capacity;
`--context N` changes capacity. Eight scenarios run with temperature 0/0.7,
streaming off/on and MTP off/on (64 cases), seed 123. Prompts are short; this is
not a filled-262k quality check. Artifacts retain every request, raw response,
normalized transcript, argument and final-value checks, metrics and binary hash.
No profiler or throughput acceptance is part of this correctness matrix.
`scripts/recheck_structured.sh OUT CASES CHECKER` evaluates archived raw responses
again without touching the model. It retains original outcomes, reconstructs SSE
and tool arguments, and checks transcript equality separately from semantic task
success. Its fast fixture test rejects stale transcripts after a failed replay.

The first full model matrix passed 56/64 semantic cases; the eight shopping
variants exposed a premature final answer before the second detail lookup.
All 32 normalized plain/MTP transcript pairs were identical. A test failure here
is retained as a quality signal rather than weakening the lookup requirement.
The initial over-strict greeting oracle was corrected and the same archived
responses re-evaluated. Artifacts and the correction note are under
`build/structured/llama-adapted-20261215/`.

The constrained-history follow-up passes 8/8 shopping variants and 4/4 plain/MTP
transcript comparisons, without changing the scenario or lookup requirement.
Historical calls now use the same JSON format as newly generated calls, while
call/result IDs remain validated. Focused artifacts are under
`build/structured/shopping-history-20261215/`. Use `--cases FILE` on
`check_structured.sh` to run a nonempty named subset with the same matrix.

The subsequent full matrix at the constrained-history checkpoint `8667d8b`
passes 64/64 scenarios and all 32 plain/MTP transcript comparisons. Artifacts are
under `build/structured/history-regression-20261215/`; the matching OpenCode run
passes all three independent task checks under
`build/agentic/opencode-history-20261215/`. These are archived model runs, not
additional model runs performed by the fast CPU compatibility tests.

The separate opt-in server consistency matrix checks repeated sampling and cache
state through real chat requests. It adapts the pinned upstream same-seed and
plain/draft scenarios; its [coverage inventory](llama-server-coverage.md) records
what is covered and what still needs model evidence. Build `zero` and
`structured_check` first, then run:

```sh
MODEL=/home/aras/models/Qwen4-35B-A3B-GGUF/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf
PLE=/home/aras/models/Qwen4-35B-A3B-GGUF/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file
bash scripts/check_server_consistency.sh --zero build/zero \
  --model "$MODEL" --ple "$PLE" \
  --out build/structured/server-consistency-RUN --context 262144 --port 18887
```

This launches four servers serially: plain at temperature 0.7 and 0, then MTP at
0.7 and 0. Each starts cold and receives six requests: the long fixed prompt,
immediate warm replay, a short unrelated dialogue, a return to the long prompt,
streamed replay, and seed 43. The primary comparisons use seed 42. A bounded JSON
reply keeps completion length manageable without prescribing its wording. Real
usage must show at least 256 prompt tokens for the long cases, cache reuse on
warm/return/stream cases, and actual draft use in each MTP group. The resulting
24 responses produce 12 same-seed comparisons and 12 plain/MTP comparisons of
exact normalized content, reasoning, finish and calls, excluding IDs and timing.
Different-seed diversity is recorded as a diagnostic; matching outputs for seeds
42 and 43 are accepted.

The matrix is unprofiled, defaults to NVFP4 KV and 262144 context, and has no
throughput acceptance threshold. It rejects an existing output directory or an
occupied TCP port, stops only its own server, and retains logs and an incomplete
result if model loading fails. It never frees memory by stopping other apps.
There is no server prefill batch-size flag or file/slot restore sweep in this
matrix. These checks are independent of the structured task-quality scenarios
above and do not establish that every request or model behaves identically.

Artifacts include the executable and response checker, shader hashes when
available, manifest/settings, exact requests and raw JSON/SSE, HTTP headers,
transport status, normalized answers, per-case accounting, server logs, metrics,
comparison results and input checksums. Re-evaluate the archive without a model:

```sh
bash scripts/recheck_server_consistency.sh build/structured/server-consistency-RUN \
  build/structured/server-consistency-RUN/binaries/structured_check
```

Replay verifies input hashes and usage/cache/Prometheus totals, reconstructs all
answers through the existing `structured_check fold`, and clears old normalized
success before validating. A mismatch remains a failure with both normalized
answers available for inspection. `server_consistency_fixture` tests two valid
canned matrices and corruption cases entirely on the CPU; it is not GPU/model
sampling evidence.

The 2026-12-15 Qwen4-35B-A3B UD-IQ4_XS run with Q8_0 PLE and NVFP4 KV
passes all 24 responses, all 24 exact comparisons and all four metric groups in
`build/structured/server-consistency-review-fixed-20261215/`. Context capacity
was 262144; the long request actually contained 2420 prompt tokens, with 2419
reused on warm and returned requests. This was not a filled-262k test or a
throughput benchmark. The preceding archive,
`build/structured/server-consistency-review-20261215/`, retains six same-seed
cold/cache mismatches at temperature 0.7. Prompt-only prefill consumed discarded
sampling draws; the server adapter now resets the request's sampler once before
its first output, then lets output draws advance normally. Native CLI/benchmark
sampling and GPU selection kernels are unchanged.

`scripts/check_parallel_server.sh` checks two concurrent agent requests against
serial responses, with NVFP4 KV, plain and MTP generation, temperatures 0 and 0.7,
seeds 42/43 and warm-cache replay. Pass `--model`, `--ple`, a new `--out` directory
and optionally `--baseline EXE`; context defaults to 262144. It verifies that the
short request finishes before a cold long request emits its first content,
normalizes JSON/SSE with `structured_check`, requires actual shared target passes
in the parallel groups, and compares serial/joint and plain/MTP answers exactly.
Add `--dflash2 DIR` to check the DFlash2 drafter with a ceiling of seven drafts,
alongside the plain and MTP modes (48 responses and 40 exact comparisons).
The DFlash2 serial control also reserves two paged slots, sending its requests
one at a time, so its full-context tap ring does not allocate eager backing.
DFlash2 is compared with serial DFlash2: its existing 32-token scalar prompt
tail can already change a reply relative to Plain/MTP batched prefill. Those
cross-mode answers are not an identity oracle. Run
`scripts/recheck_parallel_server.sh OUT` to replay the raw checks without a GPU;
its results go in `OUT/recheck/`, preserving the original archive.
Actual prompt lengths are in the archived accounting;
this does not fill the context or benchmark aggregate throughput.

The opt-in native `qwen4_sequences_check MODEL PLE build/ze [--nvfp4] [--draft]`
compares eager serial execution against two interleaved runners sharing weights,
including an 8194-token prompt that grows device backing after graph recording.
It checks exact token IDs, available FP32 logits, positions and MTP counters at
temperatures 0 and 0.7. Routine tests use small GPU allocations or CPU model
fixtures; they do not load model weights or add timing benchmark loops.

The 2026-12-15 run in `build/structured/parallel-sequences-priority-20261215/`
passes 32 responses and 32 exact serial/interleaved and plain/MTP comparisons
against the saved pre-scheduler executable. In both plain and MTP groups the
short request finishes before the cold long request emits its first content.
Each slot has 262144 context capacity; the long request contains 7772 prompt
tokens. Native growing-cache checks also pass with an 8194-token prompt for
NVFP4/MTP and FP32/plain, at temperatures 0 and 0.7. These are scoped correctness
and progress results, not full-context or aggregate-throughput measurements.

`qwen4_joint_check MODEL PLE build/ze [--nvfp4] [--grammar] [--penalties] [--mtp|--dflash2 DIR]`
compares shared target passes against scalar decoding at different sequence
positions. It checks every generated token and every bit of continuation logits
for greedy, sampled and mixed-temperature peers. Individual calls alternate
with joint calls, and `--grammar` uses two different schemas. Invalid batch
inputs must fail without advancing either sequence. This opt-in real-model
check supplements the scheduler and adapter CPU tests. Add `--short` to
exercise sparse attention at a reduced cutoff, `--stream` for an eight-slot
expert cache or `--profile-joint` to require a shared projection in the
profile. See the [packed NVFP4 results](../../docs/joint-decoding.md).

For unprofiled aggregate throughput, run `scripts/bench_parallel_server.sh`
with `--zero`, `--baseline`, `--model`, `--ple`, a new `--out`, and optionally
`--dflash2 DIR`. Both binaries use two slots, NVFP4, 262144 capacity and the same
two seeded prompts. An untimed concurrent warmup precedes three measured waves
of up to 128 outputs per stream. The report divides completed output tokens by
wall time until both streams finish, including scheduling and HTTP overhead.
It also requires exact output/finish/token-count matches and nonzero joint
counters for the candidate. This complements ordinary `zero bench` pp/tg
regression checks, which replay fixed token IDs and do not exercise speculation
or simultaneous HTTP requests.

The parallel MTP group's counters record 160 proposed and 66 accepted draft
tokens across its eight completed requests. The ordinary single-sequence
`zero bench` comparison in `build/agentic/sequences-throughput/` uses NVFP4 KV,
MTP cache maintenance, seed 42, pp512 and tg64 without profiling or speculative
generation. Three fresh runs per executable, three repetitions each, give:

| Test | Saved executable (tok/s) | Candidate (tok/s) | Change |
| --- | ---: | ---: | ---: |
| pp512 | 465.80 | 464.19 | -0.35% |
| tg64 | 22.4568 | 22.4054 | -0.23% |

Raw samples and settings are retained. The small negative differences and run
variation do not establish an aggregate batching speedup or a clear regression;
the scheduler acceptance here is exact output and progress during long prefill.

`serve_metrics_compat` adapts API metrics scenarios with fixed-duration numeric
oracles and byte-token CPU replies. Usage, `predicted_n` and generated-token
counters include every emitted token. Decode rates exclude the first output,
which is selected from the last prompt logits before decode timing starts:
`max(predicted_n - 1, 0) * 1000 / predicted_ms` (zero if duration is zero).
Latest prompt/decode rate gauges reset to zero for a zero-duration/zero-step
reply. The separately documented time-per-output-token histogram retains its
existing convention: post-first-token duration divided by all emitted tokens.
Timing assertions describe accounting and finiteness; they are not performance
acceptance or GPU decode measurements.

The shared-pass follow-up is archived under
`build/structured/joint-sequences-validated-20261215/`. All 48 responses complete,
and `recheck/results.json` confirms 40 exact comparisons: serial/joint in Plain,
MTP and DFlash2, plus Plain/MTP parity. All three parallel groups make progress
during the long prefill and report nonzero joint-pass counters. The original
result retains an overly broad Plain/DFlash2 comparison failure; the replay
preserves that archive and applies the documented per-mode oracle.

Unprofiled two-stream throughput is in
`build/agentic/joint-server-throughput-20261215/`. Both arms use two slots,
NVFP4, 262144 capacity per slot, and identical 804-token prompts with 803 cached
tokens on measured replays. Three waves each produce 128 outputs per stream;
all 18 baseline/candidate response pairs match exactly. These prompts share
garden context; this is not a filled-262k or general agent-workload benchmark.

| Mode | Separate passes (total tok/s) | Joint passes (total tok/s) | Change |
| --- | ---: | ---: | ---: |
| Plain | 23.00 | 35.27 | +53.34% |
| MTP | 28.60 | 32.30 | +12.93% |
| DFlash2 | 20.94 | 22.89 | +9.29% |

Draft ceilings are three for MTP and seven for DFlash2; the joint scheduler
shares its eight target rows dynamically. Draft proposals still run separately,
so Plain is fastest for these two-stream fixtures. Ordinary NVFP4/MTP-cache
`zero bench` checks in `build/agentic/joint-single-throughput-20261215/` use two
fresh runs per arm, three repetitions each, in ABBA order. pp512 changes from
470.96 to 468.63 tok/s (-0.49%) and tg64 from 22.7990 to 22.8261 (+0.12%);
the small differences do not establish a regression. The native joint oracle
also passes FP32/MTP with two grammars, mixed temperatures, alternating single
and shared steps, and bit-identical continuation logits.
