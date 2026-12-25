# Repetition penalties in Zero

Zero applies repetition penalties on the GPU before choosing a target token,
including at temperature zero. The same four controls work in interactive chat,
single-prompt generation, `zero serve` and `zero bench`. The neutral defaults
leave the original selection graphs and random draws unchanged.

## User interface

| CLI option | HTTP field | Default | Behavior |
| --- | --- | ---: | --- |
| `--repeat-penalty R` | `repeat_penalty` | `1.0` | Positive multiplier. Above 1 discourages a seen token, below 1 encourages it. Apply once per distinct ID. |
| `--repeat-last-n N` | `repeat_last_n` | `64` | Count the last N input tokens. Use `-1` for all retained context and `0` to disable all three penalties. |
| `--presence-penalty P` | `presence_penalty` | `0.0` | Subtract P once per seen ID. Range `[-2, 2]`. |
| `--frequency-penalty F` | `frequency_penalty` | `0.0` | Subtract F per occurrence. Range `[-2, 2]`. |

All three penalties share one window. Negative additive values encourage reuse.
The default window alone has no effect. Count token IDs, including prompt, chat
template, special and newline tokens, as they enter the model. This makes a token
in the prompt eligible for a penalty on the first generated token. Top-k, min-p
and phrase repetition filters are separate features.

### Example commands

Use the model and BF16 engram paths from the [run guide](../README.md#run-qwen4).

```sh
# Interactive chat
build/zero -m "$MODEL" --ple "$PLE" --repeat-penalty 1.1 --repeat-last-n 64

# One prompt, greedy selection with all three penalties
build/zero -m "$MODEL" --ple "$PLE" -p "List five colors." -n 64 --temp 0 \
  --repeat-penalty 1.1 --repeat-last-n 128 --presence-penalty 0.2 --frequency-penalty 0.1

# Server defaults for new requests
build/zero serve -m "$MODEL" --ple "$PLE" --alias qwen4 \
  --repeat-penalty 1.1 --repeat-last-n 64
```

Both `/v1/chat/completions` and `/v1/completions` accept the four fields.
An omitted or null field inherits its server default. An explicit value overrides
only that field for this request. For example, this request disables the server's
multiplicative penalty and uses a frequency penalty over the full context.

```json
{
  "model": "qwen4",
  "messages": [{"role": "user", "content": "List five colors."}],
  "repeat_penalty": 1.0,
  "repeat_last_n": -1,
  "frequency_penalty": 0.1,
  "temperature": 0,
  "max_tokens": 64
}
```

Accept finite coefficients representable in FP32. Reject a repeat multiplier
that becomes zero or nonfinite after conversion. Validate N as a signed integer
in `[-1, INT32_MAX]` before computing any unsigned offsets. A window larger than
the current history uses all available tokens without allocating N entries.
Reject missing CLI values, duplicate penalty flags, malformed numbers, fractional
windows and out-of-range values even when disabled. Name the offending field in
the error. HTTP returns 400 for invalid values even with `--ignore-unsupported`.

## Selection contract

Let H be the model inputs through the current row. A newly selected token joins
H only when consumed as input. For each vocabulary ID, let c be its count in the
chosen suffix of H. Apply the following to the target logit x.

```text
if c == 0 or the penalties are disabled:
    return x
if x is nonfinite:
    return x
y = x / R if x > 0 else x * R
y = y - P
y = y - F * float(c)
return y
```

Use FP32 with the operation order shown and separate rounding for the product
and subtraction. Keep the existing rules for masked `-inf`, invalid rows and
ties. Treat overflow of a finite score as an invalid row. Apply the grammar
mask to adjusted scores before final selection. A forbidden ID must stay
impossible even with negative penalties. Both greedy reduction and the
temperature/top-p sampler must use the same adjusted, masked row. Preserve
the current draw order and the server's threshold for greedy selection.

**Worked test.** With H = `[A, B, A, C]`, N = 3, R = 2, P = 0.5 and F = 0.25,
A occurs once. Its logit 4 becomes 1.25. With N = 4 it occurs twice and becomes
1.0. A seen B with logit −2 becomes −4.75. An unseen D with logit 1.5 stays
at 1.5 and beats A in both windows. This catches repeated multiplication,
incorrect handling of negative logits and use of the original greedy winner.

## How the GPU applies penalties

[PenaltyParams](../src/core/penalties.hpp) holds the shared defaults and
validation rules. [Qwen4Ze::set_sampling](../src/runner/ze.cpp) allocates
[per-sequence buffers](../src/runner/penalties.cpp) on first use. Opening a
new request changes coefficients and reseeds draws while keeping any matching
prompt prefix. A neutral request skips history updates and penalty dispatches.

The host writes only the new suffix of `tokens_` into shared memory before
each selection. This avoids a blocking Level Zero copy for each token.
Reset and [checkpoint restore](../src/runner/state.cpp) invalidate the mirrored
length, so the next selection copies the restored history with the current
request's settings. Prompt caches store no derived counts or penalty settings.

When the CLI saves a prompt prefix to disk or checkpoints it for speculative
decoding, DFlash 2 counts any requested exact tail from the end of that prefix in both
modes. The final prompt token runs separately. With penalties enabled, the
saved prefix consumes no sampling draw.

The [penalties kernel](../studio/penalties/penalties.cl) runs three ordered passes
using the [native Xe source](../shaders/common/penalties/.text.penalties.asm).

1. Clear a 32-bit count per vocabulary ID per target row.
2. Count the input window with integer atomics. Each row has its own end position.
3. Save the original FP32 projection and adjust each seen ID once in place.
   Each logit has one writer. At 248,320 IDs, counts and original scores together
   take about 1.9 MiB per row. Full-context counting scales with history length.

The [head](../src/layers/head.cpp) already computes an unadjusted winner.
The enabled path reruns both greedy passes on adjusted scores before
[categorical or nucleus sampling](../src/runner/sampling.cpp). The
[grammar path](../src/runner/grammar.cpp) masks adjusted logits and performs
its own final selection. The host reads the chosen token as before.
The single-token diagnostic `logits()` returns the original projection when
penalties are active.

### Speculative and parallel decoding

MTP, DFlash 2 and n-gram lookup continue to propose drafts independently.
The [verifier](../src/speculation/verify.cpp) delays sampling until the
target scores have been adjusted. [Commit](../src/speculation/speculate.cpp)
trims the history cursor to the accepted prefix and preserves unused
draws. [Joint batches](../src/speculation/verify_joint.cpp) apply each
sequence's settings to its own rows, including when a peer has penalties off.

For verification row i, use the committed prefix plus `row_tokens[0..i]`
inclusive, then take the suffix of length N. The first row sees the pending
token. For example, with prefix `[A, B]`, pending C, drafts D and E, and N = 3,
the three windows are `[A, B, C]`, `[B, C, D]` and `[C, D, E]`. If D is rejected,
commit only C. The replacement token enters on the next input. Future drafts,
rejected rows and other sequences must never affect a choice.

## Verification

Run the [standard gates](README.md#verification). The
[GPU test](../src/runner/penalties_test.cpp) checks raw and adjusted scores,
greedy winners, repeated IDs, negative scores, masks, invalid rows, long
windows and rollback against an independent CPU calculation. The Web UI
tests cover [request mapping](../web-ui/apps/chat/tests/unit/zero-request.test.ts)
and [server defaults and overrides](../web-ui/apps/chat/tests/zero/chat.spec.ts).

The optional model checks compare fixed-seed scalar and speculative tokens
after restoring a checkpoint. Pass `--slots 16` to the first three commands
for disk-backed experts on a memory-constrained machine. The joint check
requires resident experts and compares independent sequences with mixed
settings in the same verification pass.

```sh
build/qwen4_penalties_check "$MODEL" "$PLE" build/ze
build/qwen4_penalties_check "$MODEL" "$PLE" build/ze --mtp
build/qwen4_penalties_check "$MODEL" "$PLE" build/ze --dflash2 "$DRAFTER_DIR"
build/qwen4_joint_check "$MODEL" "$PLE" build/ze --penalties --grammar --mtp
```

### Throughput and output quality

Measure the enabled cost with repeated unprofiled runs. Alternate run order
and keep the model, engram, KV types, seed and repetitions fixed. In Bash, run

```bash
bench=(build/zero bench -m "$MODEL" --ple "$PLE" -r 5 --seed 42 -ctk nvfp4 -ctv nvfp4)
"${bench[@]}" -p 1024 -n 128
"${bench[@]}" -p 1024 -n 128 --repeat-penalty 1.1 --repeat-last-n 64
"${bench[@]}" -p 0 -n 32 -d 1024
"${bench[@]}" -p 0 -n 32 -d 1024 --repeat-penalty 1.1 --repeat-last-n 64
```

Repeat with `--temp 0.7 --top-p 0.9`
and a long prompt with `--repeat-last-n -1`. Report pp and tg means, variation
and enabled overhead separately. Investigate any reproducible disabled-path
regression. Profile separately from throughput runs.

Use actual `zero -p` generation to assess repeated text, code identifiers and
structured output. Compare the same prompts and seeds with penalties off and on.
`zero bench` replays fixed input IDs, so it cannot show whether a reply loops less.
