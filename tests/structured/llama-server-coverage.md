# llama.cpp server scenario coverage

Semantic adaptations from ggml-org/llama.cpp revision
`9a576d6078994d9aa1af51e33daaa3bba677a5b2`, specifically
[`test_chat_completion.py`](https://github.com/ggml-org/llama.cpp/blob/9a576d6078994d9aa1af51e33daaa3bba677a5b2/tools/server/tests/unit/test_chat_completion.py)
and
[`test_completion.py`](https://github.com/ggml-org/llama.cpp/blob/9a576d6078994d9aa1af51e33daaa3bba677a5b2/tools/server/tests/unit/test_completion.py).
The upstream MIT license is retained in [LICENSE.llama.cpp](LICENSE.llama.cpp).
These tests use native C++ fixtures; they do not execute upstream Python or
require its server, SDK, model weights, token counts, or generated prose.
The existing [structured fixture inventory](README.md) covers schema/tool suites.
This inventory does **not** claim all upstream server tests have been adapted.

All `src/serve/*_test.cpp` paths below are CPU transport/state tests. The fake
engine echoes bytes and ignores sampling when selecting its answer. Passing
nonzero temperature, a seed, or a simulated draft width is not proof of actual
GPU sampling, model quality, MTP equivalence, or recurrent-state numerics.
The request compatibility test additionally runs the production MiniJinja
renderer and tokenizer on a synthetic GGUF vocabulary before echo generation.
Its red tests exposed missing API content validation: numeric/malformed content
and unsupported image/audio parts could reach a permissive encoder and disappear.
Request parsing now applies the renderer's existing text-content contract before
encoding, retaining empty/null assistant history. A separate positive regression
exposed the fake encoder dropping supported string parts in mixed content arrays;
its fix preserves every supported part in the echoed answer. This second defect
belongs to the CPU client/testing fixture, not GPU tokenization or selection.

| Upstream named scenario | Zero coverage and limits |
| --- | --- |
| `test_chat_completion`, `test_chat_completion_stream` | `completion_contract_test.cpp::generation` covers normal raw/chat Unicode, NUL, EOS, length limits and stream parity; `request_contract_test.cpp::bodies` covers ordinary multi-turn text parts. New `chat_request_compat_test.cpp::rendered_history` checks exact production Jinja/tokenizer output for multi-turn roles, developer→system, text/input_text/string parts, empty assistant and normalized tool histories. No upstream model text/token-count oracle is claimed. |
| `test_chat_completion_cached_tokens` | New `chat_cache_compat_test.cpp::prefix_accounting`: independent literal prompt/cache/predicted counts for cold, repeat, two edited suffixes, unrelated dialogue, return, repeat, extension and repeated extension; raw/chat × stream off/on. |
| `test_invalid_chat_completion_req` | Existing `request_contract_test.cpp::bodies` plus new `chat_request_compat_test.cpp::invalid_shapes`: upstream missing/wrong message shapes, numeric content, missing role, and malformed/text/multimodal parts rejected before encoder/SSE, with a successful next request. Consecutive assistant rejection is **template-specific**: `renderer_rejections` uses an explicitly alternating template; the general happy fixture accepts consecutive empty assistants. |
| `test_chat_template` | New `rendered_history` checks exact rendered prompt including role labels and assistant generation opening with a purpose-built supported template. `serve_test.cpp::template_string_methods` and text tokenizer/Jinja fixtures cover native renderer behavior. No claim of llama3 prompt spelling or a `__verbose` endpoint. |
| `test_chat_template_assistant_prefill` | Empty/filled assistant history and subsequent user continuation are tested. Final-assistant prefill heuristics specific to the upstream Llama template are not adapted. |
| `test_chat_template_continue_final_message_vllm_compat`, `test_chat_template_continue_final_message_mutual_exclusion` | Unsupported API options; no equivalence or mutual-exclusion coverage is claimed. Zero supplies its normal generation prompt. |
| `test_apply_chat_template`, `test_chat_completions_token_count` | No `/apply-template` or `/v1/chat/completions/input_tokens` endpoint. Native rendering/tokenization and response usage are tested through generation; no endpoint parity claim. |
| `test_completion_with_response_format`, `test_completion_with_json_schema` | Existing `structured_api_test.cpp`, `request_contract_test.cpp`, `serve_test.cpp`, schema fixtures and the inventory in README cover the supported request-level `json_schema` profile and rejection paths. Upstream `json_object`, unrestricted schemas and all response-format aliases are not claimed. |
| `test_completion_with_server_json_schema` | A global server/CLI JSON Schema default is unsupported; request-level schema tests do not establish this behavior. |
| `test_completion_with_grammar`, `test_completion_with_invalid_grammar` | GBNF request syntax is unsupported; Zero's JSON Schema grammar compiler has separate native tests. No GBNF parity claim. |
| `test_context_size_exceeded`, `test_context_size_exceeded_stream` | `completion_contract_test.cpp::context`: exact capacity boundary, rejection before SSE and successful next request for raw/chat × stream off/on. |
| `test_chat_completion_with_timings_per_token` | Standard aggregate timing/usage sums and finite timing fields in `completion_contract_test.cpp::usage`; no per-token timing extension. |
| `test_logprobs`, `test_logprobs_stream`, `test_logit_bias` (chat) | Unsupported options explicitly rejected by the parser (`serve_test.cpp::requests`); no probability/bias feature proof. |
| `test_chat_input_special`, `test_chat_input_special_eos_at_end`, `test_chat_input_special_continue_final_message` | Production Jinja/tokenizer tests cover control-token escaping, but the upstream `chat_input_special` option, override and continuation combinations are not adapted. |
| `test_return_progress`, `test_chat_completions_multiple_choices`, `test_verbose_debug` | No upstream progress/debug extension; `n > 1` is explicitly rejected. |
| `test_completion`, `test_completion_stream`, `test_completion_stream_vs_non_stream` | `completion_contract_test.cpp::generation`: raw/chat streaming success, stops, length, UTF-8 boundaries and usage. New `chat_cache_compat_test.cpp` adds exact cache/usage history. llama.cpp `/completion`, `n_predict`, returned raw token arrays and truncation extensions are not supported equivalents. |
| `test_completion_connection_reuse` | Repeated API-object requests are covered, including after errors. Actual HTTP connection reuse is not established by these in-process responder tests. |
| `test_completion_empty_reverse_prompt`, `test_completion_stream_with_openai_library_stops` | Existing request tests reject empty stop strings; `completion_contract_test.cpp::generation` covers partial/overlapping/Unicode stops and unmatched prefixes. No OpenAI SDK client is executed. |
| `test_completion_with_openai_library`, `test_completion_stream_with_openai_library`, `test_chat_completion_with_openai_library` | Native API fixtures check supported wire fields and stream reconstruction; SDK interoperability remains a separate integration check. |
| `test_consistent_result_same_seed`, `test_different_result_different_seed`, `test_consistent_result_different_batch_size` | Sampling fields and seed boundaries are validated by `request_contract_test.cpp::sampling`. Actual sampling/batch determinism requires real model checks; the echo engine cannot establish it. |
| `test_cache_vs_nocache_prompt`, `test_nocache_long_input_prompt` | New cache tests compare warm continuation to an independent fresh API with exact output/counts. No request-level `cache_prompt` toggle parity is claimed. |
| `test_completion_prompt_cache` | New `prefix_accounting` covers deterministic API accounting across prompt switches. Existing `session_contract_test.cpp::cache` and `serve_test.cpp::cached_sessions` cover file state semantics. This is not a two-slot RAM-cache implementation. |
| `test_completion_checkpoint_after_unrelated_prompt` | New API sequence checks that returning to an earlier short prefix is cold on the echo engine and produces the expected answer/counts. New `retained_checkpoints` verifies long dialogue prefix restoration after unrelated traffic with exact API usage, using a CPU model that refuses nonzero rewind; `session_contract_test.cpp::cache` separately checks restore/failure recovery. Real model logits after state switching belong to the runner checker. |
| `test_completion_checkpoint_kept_after_restore` | New `retained_checkpoints` checks successive suffix branches reuse the same 296-token checkpoint, then selects the better 307-token tail checkpoint when returning to the original dialogue, with streaming off/on. Existing `serve_test.cpp::snapshot_sessions`, `message_checkpoints` and session contract tests cover state internals. These prove CPU API/session semantics, not upstream recurrent-model/n_batch numerics. |
| `test_completion_checkpoint_hybrid_swa` | Specific hybrid/SWA boundary numerics are not adapted. Existing runner state checks exercise the configured real model; fixture cache counts do not stand in for these numerics. |
| `test_prompt_cache_used_when_slot_pinned_by_id_is_empty`, `test_prompt_cache_used_when_slot_holds_a_shorter_prefix` | Unsupported multi-slot/pinning API. Zero's single-sequence session tests do check selecting a better checkpoint beyond a usable prefix, without claiming slot/RAM-cache equivalence. |
| `test_pinned_request_on_busy_slot`, `test_completion_parallel_slots`, `test_completion_unified` | `serve_sequences` now tests two simultaneously emitting independent sequences, 16 additional clients queued beyond capacity, slot-error recovery and advertised capacity; `serve_scheduler` checks bounded decode priority and prefill fairness. The opt-in model matrix compares two interleaved sequences to a serial executable. Slot-ID pinning and upstream unified-KV semantics are not implemented. |
| `test_cancel_request` | `serve_test.cpp::interrupted_sessions`, `api` and `concurrency_contract_test.cpp` cover disconnect/cancellation and next-request recovery. No upstream slot cancellation endpoint. |
| `test_json_prompt_no_mtmd`, `test_json_prompt_mtm_error_when_not_supported`, `test_completion_with_tokens_input` | Raw token-array/object prompts are rejected by `request_contract_test.cpp::bodies`; new chat tests reject unsupported multimodal parts rather than silently discarding them. |
| `test_completion_response_fields` | `completion_contract_test.cpp::usage` checks standard identity/model/timestamp fields and timing/usage invariants; upstream response-field allowlist selection is not supported. |
| `test_n_probs`, `test_n_probs_stream`, `test_n_probs_post_sampling`, `test_n_probs_post_backend_sampling`, `test_logit_bias` (raw) | Probability and bias extensions are not supported. No CPU fake or GPU selection assertion here establishes them. |

New request fixtures include native validation of tool-result IDs and a
successful next request after renderer failure. Existing `constrained_history_test.cpp`
checks the JSON history envelope and validated IDs for constrained calls;
`structured_api_test.cpp` checks happy tool calls/results and schema-valid replies.
The live suite described in README verifies real function choice, canned result
use and plain/MTP transcript comparisons for its documented scenarios.

The additional `serve_agentic` fixture adapts the Qwen4 cases from
[`tests/test-chat.cpp` at d6affb538](https://github.com/ggml-org/llama.cpp/blob/d6affb538d63b02a8d7166b8a0ff3a1add18d522/tests/test-chat.cpp#L2918-L3020).
It checks empty edit replacements, exact whitespace and string arguments,
compact reasoning and adjacent calls. Zero-specific extensions cover single-call
generation, truncation, long results, retries and ID reuse after a restart.
CTest uses a byte vocabulary and a small Jinja template. Run
`build/serve_agentic_test MODEL.gguf` to use the model's actual tokenizer and
template and check out-of-order tool results. Both modes script the output tokens.
The [OpenCode workflow](../../docs/agentic.md#restart-and-retry-workflow)
checks actual model decisions and code changes.

Remaining real-model priorities:

1. Extend the live same-seed/cache matrix to more prompts and model configurations.
   The documented 2026-12-15 Qwen4 run now covers cold, warm, unrelated-dialogue
   return and streaming at temperatures 0.7 and 0, with actual checkpoint reuse.
   Different-seed diversity remains diagnostic rather than a universal requirement.
2. Compare actual GPU selections across supported prefill batch sizes for greedy
   and nonzero-temperature requests; exact fixture usage counts do not prove this.
3. Extend server plain/MTP comparisons beyond the six requests at two temperatures
   in the now-passing consistency matrix, including generated multi-turn histories.
   The structured live matrix and native corpus provide additional scoped MTP
   evidence; they do not cover every server scenario listed here.
4. Extend server end-to-end file/checkpoint restoration checks to draft mode and
   successive restored branches. Real state/draft restoration is already tested
   by `src/runner/check.cpp::state`/`Continued` (including `--state` with draft/MTP)
   and draft-position persistence by `src/runner/checkpoints_test.cpp`. The gap is
   corresponding server-level traffic and response accounting, not an absence of
   all state save/restore tests.

Fast additions: `serve_chat_request_compat` (42 malformed-message cases plus
recovery, 12 rendered histories with output assertions, two empty-assistant
policies, four renderer rejection/recovery pairs) and `serve_chat_cache_compat`
(54 exact-count cache/continuation/checkpoint cases). Use the normal CPU
build/test harness, with no benchmark loops, GPU model server or throughput
claims in these tests.

Additional metric and consistency adaptations use the same pinned revision,
including
[`test_metrics.py`](https://github.com/ggml-org/llama.cpp/blob/9a576d6078994d9aa1af51e33daaa3bba677a5b2/tools/server/tests/unit/test_metrics.py)
and
[`test_speculative.py`](https://github.com/ggml-org/llama.cpp/blob/9a576d6078994d9aa1af51e33daaa3bba677a5b2/tools/server/tests/unit/test_speculative.py).
Their MIT provenance remains [LICENSE.llama.cpp](LICENSE.llama.cpp).

| Upstream named scenario | Additional Zero coverage and limits |
| --- | --- |
| `test_metrics_prometheus_format` | Existing `serve_test.cpp::metric_families`, metadata contracts and the Prometheus renderer cover Zero's HELP/TYPE families. New `metrics_compat_test.cpp` reads actual API metrics with checked finite/nonnegative numeric parsing; Zero's names differ and no upstream HTTP start-time header is claimed. |
| `test_metrics_prompt_processed_and_cached` | New `api_accounting` checks four identical 17-token requests: processed total 20, cached total 48, queried total 68, for raw/chat × stream off/on. Live archive replay additionally reconciles usage sums with before/after Prometheus counters. |
| `test_metrics_predicted_total_matches_requests` | New `api_accounting` checks cumulative totals for 1, 4, 16, 1 outputs, rejection without counter growth and successful recovery. Counters and `predicted_n` retain all emitted tokens. |
| `test_metrics_generation_rate_excludes_first_token` | Red-tested API and Prometheus corrections: first output comes from last-prompt logits; a one-output reply reports zero decode rate. Fixed fixture with ten outputs/500 ms expects nine decode steps, or 18/s. Latest rate resets after zero/one-output and zero-duration replies. Existing time-per-output histogram semantics are preserved. No new per-token-ms extension. |
| `test_metrics_timings_are_finite` | New API cases check finite nonnegative prompt/decode timing and rate fields for zero/one/many outputs; fixed durations give deterministic numeric oracles without sleeps or timing workloads. This is accounting proof, not GPU speed evidence. |
| `test_metrics_disabled` | Unsupported global toggle; metrics remain available behind normal authentication. |
| `test_metrics_timings_on_prompt_progress` | Progress endpoint/stream extensions remain unsupported. Aggregate reply timings are tested; no progress feature was added. |
| `test_metrics_slots_idle_after_completion` | API running/waiting gauges drain after replies and rejected requests, followed by recovery; existing concurrency contract covers queued clients. Zero has no `/slots` endpoint or idle-slot fields. |
| `test_metrics_embedding_prompt_is_counted` | Embeddings remain unsupported; no embedding accounting claim. |
| `test_consistent_result_same_seed` | New opt-in `check_server_consistency.sh`/replay compare exact normalized content/reasoning/finish/calls at seed 42, temperature 0.7 and 0: cold, warm, after unrelated traffic, streaming. Four fresh server launches keep each baseline cold; real long prompts and cache reuse are required. The documented 2026-12-15 Qwen4 run passes all 12 same-seed comparisons after fixing discarded prompt draws shifting the output sampler. Capacity was 262144, actual long prompt 2420 tokens. |
| `test_different_result_different_seed` | Seed 43 versus 42 is a diversity diagnostic, never a universal inequality requirement. The CPU fixture accepts both different-output and same-output different-seed archives. |
| `test_with_and_without_draft`, `test_mtp_draft_matches_target` | The opt-in matrix compares corresponding plain/MTP outputs for all six requests at both temperatures and requires draft proposals in each MTP group. The documented 2026-12-15 Qwen4 run passes all 12 plain/MTP comparisons. It compares normalized answers rather than a returned GPU token array; existing native model checker and structured corpus provide separate token/state evidence. No external draft-model download or synthetic acceptance override. |
| `test_consistent_result_different_batch_size`, `test_draft_n_ubatch_smaller_than_target` | No server `--ubatch-size` flag exists. Prefill batch-size parity is a separate gap, not simulated by the fixture or added as a new feature. |
| `test_different_draft_min_draft_max`, `test_synth_is_deterministic`, `test_synth_ignores_target_tokens`, `test_draft_token_probs` | Draft-width/synthetic-rate sweeps and probability endpoints are outside this matrix. Existing session draft-budget tests and GPU/model checker evidence retain their own scope; no blanket speculative equivalence claim. |
| `test_slot_ctx_not_exceeded`, `test_with_ctx_shift`, `test_multi_requests_parallel` | Existing capacity contracts apply per sequence; new multi-sequence CPU tests and the opt-in interleaved server matrix cover concurrent requests. GPU calls run one at a time at prefill/decode boundaries. Context shifting and a combined multi-sequence GEMM are outside this coverage. |

New CPU gates: `serve_metrics_compat` has four controlled-duration metric cases
and 26 completion/error/recovery cases; `server_consistency_fixture` replays two
valid 24-response matrices (24 comparisons each) and rejects altered same-seed
content/reasoning, MTP differences, malformed/empty/incomplete responses, stale
hashes/requests, usage/cache errors, failed transport, unused draft mode and
Prometheus counter mismatches. Replayed fixtures contain canned data and cannot
establish actual sampling, GPU MTP, model-state parity or performance. The opt-in
invocation and retained artifacts are documented in [README.md](README.md).
File/slot restoration and prefill batch-size parity remain separate from this
server matrix; existing runner draft save/restore tests still apply as described
above.
