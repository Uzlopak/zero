# Inkling model correctness corrections

## Selected-expert normalization

Inkling uses `p / (sum_selected_p + 1e-20) * route_scale`. Zero previously
used the smallest normal FP16 value as a floor on the selected sum. At eight
equal selected logits of -20 and scale 8, the correct weight is approximately
one; the floor produced approximately 0.00027016. Selection bias affects expert
IDs and does not enter the probability sum.

All routing paths now share the additive-epsilon denominator, including generic
selection, SIMD8 top-8, experimental route/pack, both fused routers and the
boundary router. The independent regression derives the expected value as
`8 / (8 + 1e-20 * (1 + exp(-logit)))` in double precision. It covers -20, -12,
-8, -40, -60, -80, negative infinity and bias selecting tiny probabilities over
larger unselected probabilities. Every shader failed before the fix and passed
after it. Existing CPU oracles and an obsolete clamp-specific assertion were
also corrected.

## Metadata scale and optional matrix scales

`expert_weights_scale = 0`, including negative zero, means no extra scaling.
Model configuration now converts that stored value to effective factor 1.
Tests check positive/negative zero, 1, 8 and -2, plus identical model logits
for metadata zero and one across two tokens.

Additional `.scale` tensors paired with 2D `.weight` matrices remain unsupported.
Both configuration validation and direct weight loading now reject such files
with the tensor name. Tests cover Q/K/V, attention output, loop-message and
output-head scales. Existing expert scales on 3D weights remain supported.

The inspected `Inkling-2-Mini-UD-Q4_K_XL.gguf` has stored/effective expert scale
8 and no additional 2D projection scales, so neither of these two edge cases
changes its current execution. Q/K/relative clipping is unchanged: Zero's
existing formula matches the inspected local llama.cpp path.

## Signed integer metadata

The dimension reader accepted GGUF INT8/INT16/INT32 but read their unsigned
storage slot. It now reads `signed_integer`, rejects negative values explicitly
and checks the uint32 range before conversion. UINT8/UINT16/UINT32 retain their
unsigned interpretation. The accepted type set is unchanged.

Signed INT32 layer arrays now decode into `int32_t` and reject negative elements
before conversion. Regressions use serialized GGUF files through the real
parser, including INT32(64), signed zero, negative scalars, unsigned maxima,
positive/zero arrays and negative INT32 array elements. Both scalar and array
regressions failed before the correction and passed afterward.

`model_metadata_test` checks signed scalar and layer-array regressions through
serialized GGUF input, while unsigned maxima retain their existing interpretation.

## Unsupported metadata and sampling warmup

All `.input_scale` tensors are now rejected explicitly, including orphaned
activation scales. Global and sliding-window `attention.value_length` metadata
are read and must match their respective key widths; different K/V widths are
unsupported. `attention.log_scale_alpha` must be finite and nonnegative.
Serialized GGUF regressions first reproduced all three validation gaps, then
passed with the checks. The inspected checkpoint has no input scales, K/V widths
128 and alpha 0.1, so these checks do not change its valid configuration.

Warmup saves and restores the current sampling RNG state even if the advance
fails. It does not reseed the generator. GPU regressions first demonstrated
different tokens with identical seeds after warmup, then verified repeated
warmup, reset and rewind behavior in both legacy and packed graphs. A rewind
to position zero with an already advanced RNG tests preservation of current
state separately from seed initialization.

## DSpark configuration and unfolded Markov head

Explicit configuration values must be `sample_from_anchor=false` and
`has_markov_context=true`, with boolean JSON types. Missing fields retain the
released defaults. Every local layer ID must identify an existing draft layer;
duplicate IDs are rejected. Regressions cover unsupported variants, wrong types
and out-of-range/duplicate IDs.

The production drafter no longer precomputes `LM_head * hidden_out`, rounds that
matrix to FP16 or clamps it to ±65504. It computes each requested draft as:

```text
correction = hidden_out.weight * latent                   (FP32)
head_input = correction + (draft_hidden + hidden_out.bias) (FP32)
logits = shared_target_LM_head(head_input), then softcap and greedy selection
```

Checkpoint BF16 projection weights are widened exactly to FP32. The shared
target head still uses the checkpoint's Q8_0 weights. No approximate folded-head
fallback remains. Three requested drafts record three output-head calls rather
than an eight-row base projection. The full eight-row backbone remains necessary
for bidirectional attention. The graph's declared read/write dependencies publish
each latent, combined input and selected token before its consumer through the
existing compute barriers. This follows the compute-write → compute-read pattern
checked with Vulkan Docs MCP and the
[Vulkan synchronization examples](https://docs.vulkan.org/guide/latest/synchronization_examples.html).

TDD evidence includes a failing direct-input test before implementation and a
failing production-graph test while the folded/eight-row path was still active.
Regressions now check values above FP16 range, buffer guards, partial-max ties,
short/full rollouts, rewind/reset and all seven draft IDs against the independent
CPU reference. The focused real-checkpoint parity test reports:

| Quantity | Maximum absolute error |
| --- | ---: |
| Head input using identical GPU hidden/latent inputs in independent CPU arithmetic | 9.53674e-7 |
| Head input including backbone and recurrence differences | 0.00127411 |
| Softcapped logits including preceding differences | 0.000414848 |

The isolated input check uses a fixed `2e-5` bound. Full-rollout checks retain
the preexisting `1e-2` bound; all seven greedy draft IDs agree. Maximum reported
register usage is 44 GRFs with zero spills/fills. These results validate this
GGUF-based implementation against its independent CPU reference, not numerical
identity with an upstream BF16 target checkpoint. Matching verified target IDs
alone would not establish drafter parity.

Final configure/build gates pass. CTest reports 145 passes and one
runtime-validation skip out of 146 tests, including the updated short-rollout
integration test. No commit was created. Numerical red/green logs, the final
gate logs and real-checkpoint parity output are retained locally under
`build/routing-correctness/`.

## Evidence and limits

The formula audit inspected local inferzero revision `9897063a`
(`zero/kernels/moe.cl`, `zero/engine_inkling.h`) and llama.cpp revision
`a4e5552db` (`src/llama-graph.cpp`, `src/models/inkling2.cpp`). Their inspected
paths had no uncommitted changes. Local source hashes and red/green test logs
are retained under the ignored `build/routing-correctness/` directory.

An initial before/after model check uses frozen executable/shader sets, greedy
vector decode, prefill batch 64 and 64 generated tokens on `qa200` and
`prefill570`. Both fixtures produce identical 64-token ID traces before and
after the routing correction. This does not measure logit drift, prove that
the old floor was never reached, or establish quality across a larger corpus.
Historical performance results describe their captured versions and require
confirmation on the corrected model semantics before promotion.
