# colibri ideas for zero

Source survey: 2026-12-26, colibri `3f367b9b` (2.4.0 and after). This covers
its documentation, changelog and selected source, not the whole tree. Nothing
was run or changed for the survey.

colibri is a C engine for large mixture-of-experts models on the CPU, CUDA,
Vulkan and Metal, and it also runs Qwen4-35B-A3B. Its kernels do not carry over
to Xe assembly, and its timings come from other hardware and often other
models. The three items below are about the server, drafting and the expert
cache. None of them changes what the model computes.

| Order | Item | Gain | First step |
| --- | --- | --- | --- |
| 1 | [Tolerate two malformed tool calls](#1-tolerate-two-malformed-tool-calls) | A tool request succeeds instead of failing | Built |
| 2 | [Acceptance guard for n-gram lookup](#2-acceptance-guard-for-n-gram-lookup) | Unknown, probably small | Count lookup acceptance |
| 3 | [Reload the cached experts](#3-reload-the-cached-experts) | Fewer demand reads after a restart or idle drop | Replay a warm start |

## 1. Tolerate two malformed tool calls

Built 2026-12-26.

**colibri.** It fixed its Qwen XML parser for Qwen4 twice (`ba864333`,
`a2ff2a69`):

```text
<parameter=path          the > after the name is missing
value
</parameter=             = in place of > in the closing tag
```

Neither commit says how often the model does this. It has not been reproduced
with zero, and no run with the model has checked the repair.

**zero.** [parse_tagged_call](../src/serve/reply_call.cpp) used to require `>`
and an exact `</parameter>`, so either form ended the request with "the model
generated a malformed tool call". This is the native XML path. Calls constrained
with `--constrain-tools` use a JSON envelope and are not affected.

**Rule.**

* A name ends at `>`. Without one it ends at the newline, if the name is not
  empty and holds no whitespace or `<`.
* A value ends at `</parameter>`, or at `</parameter=` when only whitespace
  stands between it and `<parameter=` or `</function>`.

colibri's pattern accepts `</parameter=` anywhere, which would cut short a
value that contains that text, for example source code of a parser. The
follower rule avoids this. Looking for the exact tag first is not enough: with
a bad first tag and a good second one, the first value would swallow the second
parameter.

[tool_validation_test.cpp](../src/serve/tool_validation_test.cpp) covers both
forms, the values and names that must stay as they are, and schema checks on a
repaired call.

A repaired call is rendered correctly in the next turn's history, so that turn
no longer matches the generated tokens there and resumes from an earlier
checkpoint. This is expected and has not been tested.

## 2. Acceptance guard for n-gram lookup

**colibri.** It tracks acceptance for each draft source.
[spec_draft.h](../../colibri/c/spec_draft.h) picks the draft depth that gives
the most expected tokens a second. Its
[corpus drafts](../../colibri/docs/corpus-draft.md) pause below 50% acceptance.
There, on GLM-5.2, 90% acceptance gained 22% and 19% lost 25%.

**zero.** With `--spec-type ngram-mod` or `--spec-ngram-size-n`, the lookup runs
before the model drafter. Any match of the last N tokens (6 by default) is
drafted, up to 7 tokens, and the model drafter does not run
([ngram.cpp](../src/speculation/ngram.cpp),
[propose.cpp](../src/speculation/propose.cpp)). The width rules for MTP and
DFlash2 use draft probabilities, which the lookup does not have.

**What is already known** ([measurements](rfc-dflash2-qwen4.md), 2026-12-11):

* On a repeat-the-code prompt the lookup alone ran at 73.1 tok/s against 23.5
  plain, and 68.6 stacked on MTP against 48.2.
* On ordinary prompts the stack was neutral: code 41.6 against 41.4 with MTP
  alone, chat 31.7 against 31.5, JSON 48.6 against 49.4.
* Short matches draft wrongly: at N=3, 92 of 142 drafts were accepted.
* A drafting guard was [built and removed](dflash2-others.md). It switched
  drafting off while its time per token lost to plain steps, misfired on code
  and gained nothing over the adaptive width.

So there is no measured loss at the default N. The untested case is text that
repeats and then diverges, such as similar tool calls, records with changing
values or repeated edits in an agent session.

**Step 1: count.** The draft counters mix both sources. Count lookup rounds,
offered tokens and accepted tokens on their own, then run agent-like workloads.
Stop here if lookup acceptance stays high.

**Step 2, only if step 1 shows rejected drafts.** Try in this order:

1. Draft less on a short match. The kernel already returns the match length, up
   to 64 tokens, and `speculate_ngram` does not use it.
2. Pause the lookup for a number of tokens when its acceptance over a window is
   low.

Use counts, not timings: the removed guard was timed, and the GPU clock swings.
The decision would be a host counter fed by the GPU's accepted count, as the
[MTP draft threshold](../src/speculation/draft_rule.hpp) is. Both the single
and the batched proposal paths need it.

Output stays equal to plain decoding. Check with `qwen4_ze_check --ngram`, then
compare `mtp` and `ngram+mtp` with `zero bench`.

## 3. Reload the cached experts

This applies only with `--expert-cache-max-slots`. With the default, every
expert is resident.

**colibri.** It counts the experts each user routes to, keeps the counts in a
[history file](../../colibri/docs/routing-telemetry.md) beside the model and
loads the hottest ones at startup. inferzero also saves its
[eviction order](expert-residency.md#other-engines) across runs.

**zero.** The cache starts empty and grows on demand. After the idle timeout it
is released, or cut to the idle core, which is 0 slots by default
([retention](expert-residency.md#retention)). No saved state was found.

zero's [score](expert-residency.md#score) halves in 16 planner calls, so it
ranks recent use, not long-term popularity. The thing to save is therefore the
cached set with its scores, not colibri's counts.

**Change.**

* **After an idle drop:** keep the list of cached experts on the host and read
  them again before the next request. No file is needed.
* **After a restart:** write each layer's expert numbers and scores to a file,
  tied to the model by the identity fields of
  [ExpertHeader](../src/runner/expert_file.hpp). Save expert numbers, not slot
  numbers, so the file works with per-layer slots and with pools.
* Load through the existing direct-I/O reader, within the slot limit and the
  memory reserve. With fewer slots than saved, keep the best scored.

**Step 1: replay.** Extend
[qwen4_expert_trace](../src/runner/expert_trace_tool.cpp) to start one trace
from the cache another ended with. Count the reads saved against a cold start,
for the same workload and a different one. Then measure time to the first token
and the first 64 tokens in the engine.

**Open.**

* A full cache is about 4.06 GiB at 64 slots. A reload reads all of it, used or
  not, and takes the memory at once instead of on demand.
* Whether to load before the server listens or behind it.
* The flag name. This should be opt-in until measured.

Outputs stay bit-identical. Check with
[expert_cache_check](../src/runner/expert_cache_check.cpp).

## Already covered

* Qwen4's tokenizer rule that whole vocabulary pieces win over merges.
* Keeping a conversation aside while a short request, such as a title, runs.
* Anthropic and Responses APIs, log probabilities, seeds and assistant
  continuation.
* Stopping a prompt partway when the client no longer wants it.

## Not adopted

* Cache-aware routing changes which experts run, so it changes the output.
* Multi-disk mirroring and the setup wizard are outside zero's scope.
* CUDA and CPU kernels do not carry over to Xe assembly.
