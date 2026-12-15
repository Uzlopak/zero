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
| `test_pinned_request_on_busy_slot`, `test_completion_parallel_slots`, `test_completion_unified` | Unsupported parallel model slots. `concurrency_contract_test.cpp` tests 32 queued, isolated completions, unique IDs and queue drainage; it does not prove parallel GPU execution or unified KV capacity. |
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

Remaining real-model priorities:

1. Compare repeated requests at the same seed and nonzero temperature through the
   server, with warm cache and after unrelated dialogue, against independent cold
   sessions. Also check different seeds produce meaningfully different samples.
2. Compare actual GPU selections across supported prefill batch sizes for greedy
   and nonzero-temperature requests; exact fixture usage counts do not prove this.
3. Extend server plain/MTP comparisons to the cache/continuation sequences above.
   The existing structured live matrix and native corpus already provide scoped
   MTP evidence; they do not cover every server scenario listed here.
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
