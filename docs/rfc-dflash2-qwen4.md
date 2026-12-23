# RFC: DFlash 2 block drafter for Qwen4-35B-A3B on Level Zero

Status: Steps 1 (CPU reference) and 2 (tap capture on Level Zero) done and validated; steps 3-5 open
Date: 2026-12-11
Scope: Qwen4 decode on Arc 140T (Level Zero).

## Summary

Add the incoai DFlash 2 drafter as a second speculation source for Qwen4, beside the
existing MTP block (`src/speculation/draft.cpp`). The drafter proposes a block of 7 tokens
in one pass; the Q-head target verifies them in one pass and keeps the accepted prefix.
Output stays identical to one-token decoding, so every drafter error costs speed, never
correctness. Whether it pays for itself on Arc 140T is unknown and is the first question
the work must answer.

## Motivation

- The MTP block drafts serially. Chained drafts are accepted only ~40% after an accepted
  one. Measured with `--draft` on Arc 140T: roughly 29-33 tokens/s against ~22 plain.
- A parallel block drafter trained on the target's hidden states reports much higher mean
  acceptance in the vendor's post (Qwen3.5-4B: 5.97 against 4.54 for MTP; Qwen3.8-27B:
  4.80 against 4.28). A user reports 101.7 to 245.7 tokens/s for code on an M5 Max with
  the incoai head for Qwen4. None of this is measured on Arc 140T, which is memory-bound
  at ~69.5 GB/s, so the numbers motivate the experiment but do not predict its result.

## Non-goals

- No lower-precision KV, no quantised attention, and no numerics change in the target.
- No draft-vocabulary trimming. It was rejected for MTP and stays rejected.
- No CPU shortcut for per-token work. Drafting, selection, sampling and acceptance run
  on the GPU. The CPU reference exists only for tests.
- No ports to other backends or model families.

## Checkpoint

`/home/aras/models/Qwen4-35B-A3B-DFlash2/` (incoai, Apache-2.0, fine-tune of
`RadixArk/Qwen4-35B-A3B-Dflash2` on long-context data). `model.safetensors` is 790,326,328
bytes, 81 BF16 tensors; the header parses, the data has not been read.

| Item | Value |
| --- | --- |
| Backbone | 5 layers, hidden 2048, MLP 6144 (SiLU), 16 heads, 2 KV heads, head dim 128 |
| Attention | all five layers sliding-window, window 2048, RoPE theta 1e7, neox, full rotary |
| Block | 8 rows: row 0 the anchor, rows 1-7 the mask token (id 248077) |
| Taps | target layers 19, 23, 27, 31, 35 (`fc.weight` is [2048, 10240] = 5 x 2048) |
| Convolution | kernel 2, group 16 (`base_kernel` [2,2,2048], `kernel_projection` [512,2048]) |
| Selector | rank 256, top-k 16; `predecessor_codebook` and `successor_codebook` [248320,256]; `hidden_projection` [256,2048] |
| Shared with target | embeddings and LM head (the checkpoint has neither) |
| Vocabulary | 248,320, same as the target |

## Design

### Context path (per target position)

For each tapped layer, take the next layer's block input: the hyper-connection read's
mixed rows, before attention (granit's definition, confirmed in its code; see Open questions). Concatenate
the five taps, project with `fc`, normalise with `hidden_norm`, then per drafter layer
compute `k_proj`, `k_norm` and RoPE keys and `v_proj` values into that layer's ring of
2048 positions. This runs for every prompt token and every accepted token.

### Draft block

Block rows are positions `pos .. pos+7`: the target's embedding of the anchor token
(row 0), then the mask token's embedding (rows 1-7). Each of the five layers wraps its
attention and its SwiGLU MLP in a two-tap grouped dynamic convolution along the block rows:
`out_t = (base0 + proj0(x)) * x_t + (base1 + proj1(x)) * x_(t-1)`, with zeros for the tap
before row 0 (llama.cpp's graph). Attention reads the ring context plus the block's own keys.

### Candidates and selector

Rows 1-7, after the final norm, go through the target's own LM head. Per row, take the
top 16 logits. For adjacent rows, score every (predecessor a, candidate b) pair:

    S(a,b) = logit(b) + < pred[a] * gate(h), next[b] >

with `gate = hidden_projection(h)`. At row 1 the predecessor is the anchor token. A walk
over the precomputed scores picks one path (greedy), or samples from them, each draft with
its chance. Rejection sampling with the exact proposal distribution keeps the target's
sampling distribution (granit writes the top-k proposal ids and probabilities for this).

### Verification

Verify the 7 drafted tokens plus the anchor, width 8. `Qwen4ZeVerify::max_width` is 4
today (`src/speculation/verify.hpp:26`), and each extra row costs ~6.8 ms, mostly new experts'
bandwidth. Widening to 8, or a policy that verifies fewer rows than the drafter proposes,
is the largest risk. The existing draft-length rule (granit's, `qwen4_draft_rule`) can
cut the block by the selector's probabilities.

## Plan

Each step starts with its test, per `AGENTS.md`.

1. **CPU reference** `src/dflash2_reference.{hpp,cpp}` with `dflash2_reference_test.cpp`:
   safetensors loader, convolution, one drafter layer, selector walk. Checks shapes and
   hand-computed small cases; compares with llama.cpp's graph on the same inputs if its
   build can dump intermediates. Needs no GPU.
2. **Tap capture** in the Level Zero trunk: write the five mixed-row taps per position to
   device buffers during prefill and verify. Test: taps equal the reference trunk's
   (`Qwen4Reference`) block inputs.
3. **Drafter kernels** (Xe assembly under `shaders/dflash2/<name>/`, SIMD8): `fc` and
   projections as bf16 or Q8 planes, convolution, sliding-window GQA with ring KV, selector
   pairwise scores, top-16 over the target head, selector walk. Parity against the CPU
   reference per kernel.
   The selector follows granit's parallel walk (its commit 354868317): pair scores for every
   (row, previous-candidate) state, every state's pick in parallel, one thread chases the
   walk through the picks, then the walked states' picks run again for the outputs. Same bits
   as the serial walk; `dflash2_path_chase` is the CPU form of it and is tested equal to the
   serial `dflash2_path`. On our 16 candidates and 7 rows that is 8 states per row.
4. **Wide verify** to the block width, or a shorter verify with the draft rule choosing.
5. **Integration**: `--draft dflash2`-style selection in the CLI (llama.cpp flag names),
   ring commit and rollback on rejection, sampled-speculation rows with `pending_draw_`
   semantics, prompt-cache interplay.

Benchmarks run only with the user's go-ahead, with comparable harness settings against
MTP and plain decode on the same checkpoint and prompts.

## Costs and risks

- **Weights per draft pass:** 790 MB bf16 is ~11 ms at 69.5 GB/s if streamed fully. Only
  16 x 16 codebook pairs per row are touched, so the 254 MB of codebooks cost little, but
  the ~536 MB backbone does. Q8 or NVFP4 rounding of the projections is a draft-only change
  (granit does it); it needs its own acceptance measurement.
- **Verify width 8:** see above. This can erase the gain.
- **Ring KV and rollback:** granit commits a window's rows before knowing how many are
  kept; rejected rows land at positions the next block overwrites. We must reproduce that.
- **Hyper-connection taps:** any mismatch with the training-time tap is silent. Acceptance
  length is the only symptom.
- **Memory:** 790 MB of weights plus rings must fit beside the target and the MTP block.

## Open questions, investigated

Checked 2026-12-11 against granit's source, llama.cpp's graph, our trunk and the local GGUFs.

1. **Tap definition and layer indexing: resolved, with one test to write.**
   - Granit's code (`verify/record_layer.cpp`, `prefill/layer.cpp`): for a target id `t`
     (zero-based), the tap is the fp32 mixed row (hidden floats per position) that the
     attention-half hyper-connection read of layer `t+1` produces, before attention.
     The check is `df_layers_[k] + 1 == l`. A comment in `verify.hpp` says "the mean of
     each window row's streams"; the code copies the read's `mixed` buffer, not a mean,
     so the code is the authority. A tap whose next layer would be past the trunk takes
     the mix entering the final norm; not needed here.
   - Our trunk: 40 layers (`block_count` 41 minus `nextn_predict_layers` 1), hidden 2048,
     4 hyper-connection streams. Taps 19, 23, 27, 31, 35 read the mixed rows of layers 20,
     24, 28, 32, 36, all inside the trunk. Our `hc_mix` writes `state.mixed` for the
     attention read in decode, `buffer("mixed")` in verify, and the prefill path has its
     own; each needs a copy of the rows at those five layers.
   - Test to write: our tapped rows equal `Qwen4Reference`'s block inputs, and the
     CPU-reference acceptance on a short prompt is sane. A wrong tap shows only as low
     acceptance, so this test is the only guard.
2. **Target GGUF: resolved.** Use `UD-IQ4_XS` (`models/Qwen4-35B-A3B-GGUF/UD-IQ4_XS/`):
   both shards present (20.5 GB and 11.5 GB), no `.aria2` file, and `gguf_inspect`
   parses shard 1. The `Q8_0` shard 1 is 28.7 GB with an `.aria2` control file and no
   shard 2, so it is an unfinished download; `gguf_inspect` rejects it for a duplicate
   metadata key, which I did not trace further. The BF16 set is three shards with
   `.aria2` files, so treat it as unchecked. Drafter acceptance depends on the target's
   quantisation only through the hidden states, so the IQ4_XS taps may differ slightly
   from the BF16 taps the drafter was trained on; measure acceptance, do not assume it.
3. **Block width: partly resolved.** The checkpoint is trained and configured for block
   8 (7 drafts); granit defaults to `--spec 8`. The drafter is causal
   (`is_causal: true`) and the convolution reads only the previous row, so rows 1..k
   should not depend on rows past k. If that holds, a run-time block of k+1 rows gives
   the same first k drafts as the full block, which lets our draft-length rule shrink the
   block and the verify width (4 today). This is an inference from the config and the
   graphs, not yet tested; step 1's reference should test it directly. Granit's own
   numbers (RTX 5090, not our hardware): DFlash 2 against MTP 445 vs 392 tok/s on
   conversation, 1,080 vs 529 on structured output, 369 vs 346 on prose.
4. **Projection precision: decided.** Start with BF16 as released, to keep the reference
   independent. Granit rounds q, k, v, o and the MLP to NVFP4 planes and the other
   projections to Q8_0; that changes drafts only, since every draft is verified exactly,
   so it does not break the no-numerics-change rule. Adopt Q8 planes (our `q8` kernels)
   later, as a separately measured change with its own acceptance run.
5. **Anchor and mask embeddings: resolved.** Granit gathers both rows from the target's
   own embedding table (`native_embed()->gather_dev`, mask id 248077 from the checkpoint
   config, the anchor set per draft). Ours is `token_embd.weight`, Q5_K, already read by
   the embedding kernels in `record.cpp` and `verify.cpp`. The PLE
   (engram) feeds one trunk layer only, so the drafter needs the plain embedding. The
   draft block's final rows go through the target's `output.weight` (Q6_K).

## New findings

- Granit scores only a draft vocabulary of listed tokens plus 1,024 context rows in the
  head, and keeps codebook rows for them on the device. We reject vocabulary trimming, so
  the head scores all 248,320 rows per draft row; the cost is 7 rows of the Q6_K head
  per draft. Granit's top-16 skips the logits, which suits a GPU top-k we would write.
- Granit's pack stores the drafter inside its own format; there is no portable GGUF of it
  except the Q4_K_M and Q8_0 GGUFs for llama.cpp (not checked for tensor layout).

## References

- Vendor post: https://inco.ai/blog/dflash2/ (self-reported numbers)
- Checkpoint: https://huggingface.co/incoai/Qwen4-35B-A3B-DFlash2
- granit: `include/basalt/models/qwen4exp/decode/dflash2*.hpp` (Qwen4, GPU)
- llama.cpp: `src/models/dflash2.cpp` (convolution and selector graph)
- vllm: `vllm/models/beam/amd/dflash2.py`

## Status, 2026-12-11

Done (uncommitted): `src/dflash2_{conv,selector,model,config,reference,reference_forward}.cpp`
with colocated tests (`ctest -R dflash2`, all pass; the full gate is 315 of 315), accessors on
`Qwen4Reference` (`keep_attention_inputs`, `attention_input`, `token_embedding`, `head`) and the
manual `dflash2_check` tool.

Tap definition validated on the CPU target (UD-IQ4_XS, a 26-token Python prompt, greedy):
the drafter accepted 6, 5 and 4 of 7 proposed tokens in three rounds (15 of 21); the
selector's path and the top-1 candidates alone agreed on this prompt. A wrong tap would give
near zero. This is three rounds on one prompt, an existence check and not an acceptance
measurement; the numbers say nothing about speed.

Causality: this checkpoint is causal (`is_causal: true`), as granit's pack records. vllm's beam
class asserts a non-causal drafter, and llama.cpp's graph comment says non-causal, so those
paths do not run this checkpoint as released. The reference follows the config, and
`dflash2_reference_test` checks the prefix property (a shorter block gives the first rows of
the full one, bit for bit) on a tiny model and on the released weights.

Step 2, tap capture on the Level Zero trunk (2026-12-11, uncommitted): `tap_copy` (Xe asm from an OpenCL baseline,
`ze_asm_tap_copy` and `qwen4_ze_tap` pass) copies the attention-half mixed rows of layer t + 1 into a per-position
ring (`Qwen4ZeTaps`, `Qwen4ZeOptions::taps`) from the decode, verify and prefill batches; the position comes from the
run's step buffer, so recorded batches follow the sequence. `qwen4_ze_taps_check` (manual, needs the model) compares
them with the CPU reference on the 26-token prompt: decode 1.1e-5, speculate (verify rows) 3.9e-5, chunked prefill up
to 0.34 relative. Prefill is the documented approximate path: its own logits differ from decode's by 0.09 on this
prompt, so the taps read as the same approximation and not a copy error; the check only fails it past 1.0. Whether
the drafter tolerates approximate prefill taps (a long prompt is mostly prefill) is an acceptance question for
step 3; the fallback is exact one-token taps for the last window of the prompt. The ring has `positions` rows
(about 40 KB a position), so it costs 335 MB at the default 8192.

Not done: the Xe kernels (step 3), wide verify, CLI integration. These need measured verify costs; each is its own
milestone.

## Step 3 decomposition (drafter kernels)

Every kernel starts as an OpenCL baseline in `shaders/<group>/<name>.cl`, is bootstrapped to Xe assembly with
`scripts/ze_bootstrap.sh`, and gets a parity test against the CPU reference in `src/dflash2_*` before it is wired.
Weights stay BF16 in `ZeMemory::device` buffers at first (Q8 planes later, as a measured change).

Reusable as they are: `ple_bf16_batch` (BF16 matrix times m = 8 rows, which is the block width, for every projection
of the block pass), `norm`, `swiglu`, `add`. New:

1. `dflash2_conv`: the two-sided convolution over the 8 block rows (one dynamic row set per sublayer).
2. `dflash2_heads`: per-head q/k RMS norm and neox RoPE at absolute positions (full rotary, theta 1e7).
3. `dflash2_attn`: sliding-window GQA (16 heads over 2 KV heads, head dim 128) over the context ring plus the block's
   own keys, causal inside the block; the ring is written by the ingest pass.
4. Ingest pass per accepted position: `fc` over the five taps (a 2048 x 10240 BF16 product), `hidden_norm`, then per
   layer `k_proj`, k norm, RoPE, `v_proj` into the ring. Rows come from `Qwen4ZeTaps`. Open: ingest runs once per
   accepted position, so it competes with decode for bandwidth; `fc` alone is 42 MB per position-row at BF16.
5. `dflash2_topk`: the target's Q6_K head over the 7 normed rows without materialising the logits, top 16 per row
   (granit's int8 head top-k does the same on the GPU).
6. `dflash2_pairs` and `dflash2_walk`: the selector in granit's parallel form (pair scores per state, every state's
   pick, one thread chases, walked states re-picked), plus the sampled variant with the proposal distribution for
   rejection sampling. The CPU forms are `dflash2_path` (serial oracle) and `dflash2_path_chase`.

Done when the GPU block pass equals `Dflash2Reference::forward` to a stated tolerance on the released weights and
the GPU drafts equal `dflash2_check`'s on the same prompt. Acceptance and speed on the GPU follow after step 4.

## Step 3 progress, 2026-12-11 (uncommitted)

Kernels, each an OpenCL baseline bootstrapped to Xe assembly (`ze_asm_*` pass) with a parity test (`ctest -R dflash2_ze`):
`dflash2_conv_ze` and `dflash2_heads_ze` against the CPU reference (1e-4), `dflash2_attn_ze` against a plain
mask-based oracle (ring wrap, window, causal and open), `dflash2_select_ze` (the parallel walk) bit-exact against
`dflash2_path_chase` and `dflash2_path` on grid-valued inputs with forced ties, `dflash2_topk_ze` bit-exact against
`dflash2_top_k` on the released vocabulary including all-equal rows. `Dflash2Ze` (`src/dflash2_ze*.cpp`) chains them with
the existing `ple_bf16_batch`, `hc_norm`, `add`, `swiglu` and `tap_copy`: its ingest pass and block pass match
`Dflash2Reference` to 1e-4 on the released weights across two consecutive blocks (`dflash2_ze`).

The kernels are straightforward baselines and not tuned: attention scores one key per item and reads the ring
uncoalesced, the selector forms pairs with one 256-term dot per item, and nothing has been checked for register use
or spills yet (AGENTS.md requires that before a performance claim). `ple_bf16_batch` is a SIMD16 kernel; the
SIMD8-by-default preference applies to new kernels only after a measurement.

Still to write for the drafter: the head logits for the 7 normed rows (the existing `dense_q6k_m` takes at most 4 rows,
so two dispatches), the selector-gate projection (`ple_bf16_batch` with the 256 x 2048 gate), embedding gather for the
anchor and mask rows (`embed_q5k`), and the draft pipeline that strings ingest, block pass, head, top-k, gate and
select together on the GPU with the drafted ids left in a device buffer.

Verify width: the m-token kernels stop at 4 rows. A first integration verifies the anchor and up to 3 drafts per
step, which needs no kernel change; drafts 4 to 7 would be dropped (or verified in a second pass only when the first
is fully accepted). Widening the m-token kernels is the larger change and is justified only by a measured acceptance
that makes the extra rows pay.

## Steps 3-5 outcome, 2026-12-11 (uncommitted)

- **GPU draft pipeline** (`Dflash2ZeDraft`, `src/dflash2_ze_draft.*`): ingests the taps the trunk left in its ring since the
  last step (at most the last 2048 positions, 64 rows per submission), embeds the anchor and the mask from the target's
  Q5_K table, runs the block pass, the target's Q6_K head on rows 1-7 (two `dense_q6k_m` dispatches, logits stay on the
  device), `dflash2_topk_ze`, the gate projection (`ple_bf16_batch`) and `dflash2_select_ze` (granit's parallel form).
  The host reads the 7 drafted ids and their confidences.
- **Integration** (`Qwen4ZeOptions::dflash2`, `src/speculation/dflash.cpp`): the options name the drafter directory and its tap
  layers come from its config; `speculate()` uses the DFlash 2 path when it is loaded and shares `verify_drafts` with the MTP
  path (verify trunk, acceptance, sampled draws, commit). Draws of rejected rows still go to the next tokens.
- **Width**: the first integration verifies the anchor plus 1 to 3 drafts (`--spec-draft-n-max`), the verify kernels' limit;
  the path is a chain, so its prefix is a valid path. Drafts 4 to 7 are drafted and not used.
- **CLI**: `-md / --model-draft DIR` (llama.cpp's name), exclusive with `--draft`.
- **Checks**: `qwen4_ze_check MODEL ENGRAM build/ze --speculate N --dflash2 DIR [--drafts D] [--temp T] TOKEN...` compares
  speculative output with one-token decoding. On the 26-token Python prompt the tokens are identical for drafts 1, 2 and 3,
  greedy and at temperature 0.8 (accepted 7/9, 10/14, 8/12 greedy). `zero -m ... -md DIR --temp 0 -n 40` reproduces the
  non-speculative text (accepted 28/39). Full `ctest`: 328 passed, 1 skipped (`vk_validation_runtime`).

Open, none blocking the RFC's functional scope:
1. Performance is unmeasured: ingest rebuilds a command list per call, the draft is three submissions (embed, block, head),
   the baseline kernels are untuned (spills unchecked), `ple_bf16_batch` is SIMD16, and the head materialises 7 rows of
   logits. Needs a measured profile (ask first) before tuning.
2. Acceptance on real workloads, with approximate chunked-prefill taps against exact one-token taps.
3. Verify beyond 4 rows, if acceptance shows the drafts 4-7 would pay.
4. Adaptive draft length from the
   confidences.

## Closing the gaps, 2026-12-11 (uncommitted)

- **Step 3 "done when"**: `build/qwen4_ze_dflash_check MODEL ENGRAM build/ze DRAFTER ROUNDS TOKEN...` runs the trunk on the GPU, feeds
  the very taps it kept into `Dflash2Reference`, takes the target head from `Qwen4Reference`, and walks with `dflash2_path`.
  On the 26-token prompt over 4 rounds the GPU path (7 ids) equals the reference path in 28 of 28 tokens.
- **Sampled walk variant: not built, on purpose.** Our verification is the repository's own scheme: every verify row takes the
  draw one-token decoding would take, and a draft is kept when it equals that row's sample. That is exact for any draft
  proposal, so the output distribution is unchanged, and a draft's chance to be kept is P(target samples it). A sampled path
  would keep a draft with probability sum p^2, never more than the argmax path's max p. granit's sampled walk exists for
  its rejection-sampling verifier, which we do not use. `confidence` (the proposal's per-row share) is already returned by
  `dflash2_select_ze` if that verifier is ever added.
- **Prompt cache**: the taps ring is now a state buffer (`"taps"`, a [position] prefix like the KV rows), so `--prompt-cache`
  saves and restores it and `-md` works with it. Second run on a 67-token prompt processed 1 token, with the same text and the
  same accepted drafts (36/42) as the run that wrote the cache. The MTP block still does not support the cache.

## Plan items against the implementation, 2026-12-11

- Step 4 offers "widen verify beyond 4 rows, or a policy verifying fewer rows". The second is implemented: the anchor plus the
  first 1 to 3 drafts of the path (`--spec-draft-n-max`), valid because a path is a chain. Widening is a separate, measured
  decision (it needs the m-token kernels past 4 rows) and is not part of this implementation.
- The sampled walk is replaced by a recorded design decision (see "Closing the gaps"): it cannot raise acceptance under this
  repository's verify scheme.
- Not done because they need timing runs, which are not run without the owner's yes: performance, acceptance with approximate
  prefill taps, and whether the draft count (36/42 against 35/45 on one prompt) varies between identical runs.

## Sampled walk, built (supersedes "not built" above), 2026-12-11

`dflash2_path` / `dflash2_path_chase` take optional per-row draws; `dflash2_select_ze` takes a draws buffer (negative: greedy
row). A row samples the first candidate whose running softmax share (temperature 1, pair-adjusted scores) passes its draw and
reports that pick's own share as confidence; the same draw serves every state of the parallel walk. Tests: CPU chase equals
serial with draws (200 trials), and the GPU kernel equals the CPU form on sampled and greedy trials (`dflash2_ze_select`).
`Qwen4ZeOptions::dflash2_sampled` (off by default, `qwen4_ze_check --dflash2-sample`) draws from a separate generator seeded
from the sampling seed, so the verified output stays identical to one-token decoding (checked at temperature 0.8, drafts 3).
It stays off by default because, with exact-match verification, a sampled path cannot be kept more often than the argmax path;
it exists for rejection-sampling verification and for experiments.

## Measured: acceptance with approximate prefill taps, 2026-12-11

Repeat check first: four identical greedy `zero -m ... -md` runs gave the same 35/45 accepted drafts, so the 36/42 seen earlier
came from the runs that passed `--prompt-cache` (a different prompt split in prefill), not from nondeterminism.

On a 330-token code prompt, 96 generated tokens, 3 drafts per step (`qwen4_ze_check --speculate 96 --dflash2 DIR --prompt FILE`;
output tokens identical in every mode):

| prefill taps                         | drafts accepted | steps |
|--------------------------------------|-----------------|-------|
| batched (approximate), exact tail 0  | 51 of 135 (38%) | 45    |
| exact tail 32                        | 63 of 105 (60%) | 35    |
| exact tail 128                       | 65 of 93        | 31    |
| exact tail 256                       | 65 of 99        | 33    |
| every token one at a time            | 63 of 99 (64%)  | 33    |

In this early run, using decode arithmetic for the last 32 positions recovered
most of the lost acceptance. Repeating the comparison at `f31361d` with Qwen4
35B UD-IQ4_XS and `prompts/prefill570.txt` gave identical matching draft
prefix lengths at all 128 positions of a fixed continuation for tails 0, 8,
16 and 32. Mean KL against one-token decoding across eight prompt lengths
was 4.00e-7 nats at tail 0 and 9.00e-6 at tail 32. The
[current prefill path](inference-benchmark.md) defaults to zero.
The checker still accepts `--exact-tail N` for
passes of up to eight rows and `--exact-prefill` for one-token steps.
Wall times from the original runs are not a controlled benchmark.

## Measured: speed and where the draft step goes, 2026-12-11

`zero -m MODEL --ple ENGRAM -p <366-token code prompt> -n 128 --temp 0`, three interleaved rounds, stable to under 1%:

| mode                        | tok/s | drafts accepted |
|-----------------------------|-------|-----------------|
| plain decoding              | 23.3  |                 |
| `--draft` (MTP, 3 drafts)   | 40.8  | 88 / 110        |
| `-md DIR` (DFlash 2, 3)     | 31.5  | 86 / 123        |

DFlash 2 is about 35% above plain decoding and about 23% below the MTP block on this prompt: similar acceptance, higher cost per step.

GPU time per speculative step (`qwen4_ze_check --speculate 96 --dflash2 DIR --profile`, 35 steps, 110 ms total GPU per step),
drafter dispatches only:

| dispatch                                   | ms/step |
|--------------------------------------------|---------|
| block projections (`ple_bf16_batch`, 5 layers) | 12.4 |
| head (`dense_q6k_m`, two passes of 4 + 3 rows) | 12.3 |
| ingest projections                          | 3.3 |
| block attention (`dflash2_attn_ze`)         | 2.0 |
| top-16                                      | 1.1 |
| conv, heads, norm, add, swiglu, gates, walk, embed | about 0.9 |

About 32 ms of the 110. The block projections read 790 MB of BF16, about 11 ms at the measured 69.5 GB/s ceiling, so they are
already bandwidth-bound. The head reads the 417 MB Q6_K matrix twice because `dense_q6k_m` takes at most 4 rows; one pass over 7
rows would be about 6 ms, saving about 6 ms per step. Attention and top-16 are untuned baselines worth about 3 ms together.
Quantising the drafter's projections would halve the 12.4 ms but changes numerics (not done).

## One-pass head, 2026-12-11

`dense_q6k_m8` (a fork of `dense_q6k_m` for 8 rows, same expressions and order, 128 GRF, no scratch sends) reads the Q6_K head once for
the drafter's 7 rows instead of twice. `dflash2_ze_head` checks it bit for bit against the 4-row + 3-row passes it replaces.
Profile: head 12.3 ms to 6.7 ms per step, GPU 110.2 to 105.6 ms per step, identical drafts (63 of 105, 35 steps). `zero ... -md`
on the 366-token prompt: 32.2 / 33.0 / 32.7 tok/s (was 31.5); MTP stays at 40.8. Remaining drafter time per step: block
projections 12-13 ms (bandwidth-bound), head 6.7, ingest 3.3, attention 2.0, top-16 1.1.

## Review of `dense_q6k_m8`, 2026-12-11

Three pasted reviews of the kernel were checked against it. Only one claim concerned the kernel itself (clamp the token pointers
to drop the `if (t < m)` branches): tried, bit-identical, 128 GRF and no scratch, but not faster (head 6.8-6.9 ms against 6.7 ms
with the branches; assembly 111 KB against 108 KB), so not adopted. The scale-load and activation-hoisting suggestions concern
load scheduling the compiler already does, and the head is at about 6.7 ms against a 6.0 ms bandwidth floor (417 MB at 69.5 GB/s),
so there is at most 0.7 ms left. The reviews' plan for a hand-written `moe_q4k_f16` is moot: that kernel is already hand-written
(commit f3a30a4).

## Attention kernel review, 2026-12-11

A pasted review of `dflash2_attn_ze` found three real costs, each checked against the assembly's behaviour: a runtime `% ring`
(software division, about 30 instructions per key, in both key loops), 14 workgroup barriers from two 7-step SLM tree reductions,
and a single FMA chain in the value loop. Its rewrite was not used as written: its query staging with
`intel_sub_group_block_read4` returns strided, not contiguous, elements, so the vstore4 would scramble the query. The kernel now
holds the query in local memory, keeps one division per item and advances the ring row with a wrapped add, reduces inside each
subgroup and then across the 16 partials (4 barriers), and sums values in two chains. Parity (`dflash2_ze_attn`, wrapped ring,
window, causal and open) and the block pass (`dflash2_ze`) still match; 128 GRF, no scratch sends. Profile: attention 2.0 ms to
1.0-1.1 ms per step on the 366-token prompt (more at longer context, not measured); GPU 105.6 to 103.5 ms per step; identical
drafts (63 of 105, 35 steps).

## Ingest batches cached, 2026-12-11

`Dflash2Ze::ingest` records one batch per row count and reuses it (the batch follows `ingest_step_`; the taps are copied into
one device staging buffer first), so the per-call command-list build and buffer views are gone; `dflash2_ze` covers a repeated
row count at new positions and new data. The profile did not move: ingest stays at 3.3 ms per step, all of it in the `fc`
and K/V projections (`ple_bf16_batch`), so it was GPU work, not overhead as assumed earlier. `zero ... -md`: 32.9 / 33.4 / 33.0 tok/s
(32.2-33.0 before), within run-to-run noise. `dflash2_heads_ze` is 0.1 ms per step across all layers; not tuned.

## Top-16 split over groups, 2026-12-11

`dflash2_topk_ze` now takes (groups, rows) workgroups: each row's logits are split in 32 ranges, each group keeps its range's 16 best, and
`dflash2_topk_merge_ze` takes the 16 best of the 32 lists. Both pick winners with subgroup reductions and one barrier per round
(alternating partial arrays) instead of a 7-step SLM tree; both 128 GRF, no scratch sends. `dflash2_ze_topk` compares against
`dflash2_top_k` bit for bit over vocabularies 248320, 100003 and 700, 32 and 5 groups, and ties through all-equal rows.
A first version that only split the rows (keeping the 7-step tournament) was slower, 2.3 ms against 1.1 ms: each of the 224 groups paid
the tournament's fixed cost. With the cheaper tournament: top-16 0.7 ms plus 0.0 ms merge (was 1.1 ms); identical drafts (63 of 105, 35 steps).

## Acceptance study and the value of a wider verify, 2026-12-11

`qwen4_ze_dflash_accept MODEL ENGRAM build/ze DRAFTER 160 PROMPT...` decodes 160 tokens greedily (exact taps), replays the
sequence and compares the drafter's 7-token path with what followed at every position. Tokens per speculative step at verify
width W (anchor plus W - 1 drafts) = mean(min(accepted prefix, W - 1)) + 1:

| prompt (tokens)        | W2   | W3   | W4   | W5   | W6   | W8   |
|------------------------|------|------|------|------|------|------|
| code, inventory (344)  | 1.90 | 2.74 | 3.52 | 4.26 | 4.97 | 6.33 |
| code, LRU cache (48)   | 1.98 | 2.94 | 3.88 | 4.79 | 5.65 | 7.24 |
| JSON from a table (99) | 1.98 | 2.95 | 3.91 | 4.86 | 5.79 | 7.62 |
| prose essay (42)       | 1.81 | 2.43 | 2.94 | 3.35 | 3.67 | 4.11 |
| child explanation (32) | 1.68 | 2.06 | 2.24 | 2.34 | 2.38 | 2.38 |
| all five               | 1.87 | 2.63 | 3.30 | 3.92 | 4.49 | 5.54 |

GPU time per speculative step measured with 1, 2 and 3 drafts (W = 2, 3, 4): 82.1, 93.3, 101.8 ms, about 10 ms per extra verified
row. Extrapolating that slope (not measured beyond W = 4) gives about 142 ms at W = 8, so tok/s is about tokens per step / step time:

| prompt        | W4 (now) | W8 (estimate) |
|---------------|----------|---------------|
| code, inventory | 35 | 45 |
| code, LRU     | 38 | 51 |
| JSON          | 38 | 54 |
| prose         | 29 | 29 |
| child explanation | 22 | 17 |
| all five      | 32 | 39 |

A fixed 8-row verify would help structured text by about a third, break even on prose and lose on short conversational answers,
where acceptance stops at about 2.4 tokens. The 7 drafts' per-row confidences are available to choose the width per step, which
would keep the gain and avoid the loss; both need the m-token verify kernels widened from 4 to 8 rows first. Estimates only.

## Verify widened to 8 rows, 2026-12-11

`Qwen4ZeVerify::max_width` is 8. Above four tokens the trunk loads eight-token forks of its m-token kernels (`dense_q5k_m8`,
`dense_q6k_m8`, `dense_proj_q8_m8`, `hc_down_verify`, `hc_up_q6k_m8`, `moe_router_m8`, `moe_iq4xs_m8`, `moe_q4k_m8`); width 2 to 4 keeps
the original hand-cut kernels, so the MTP path and the existing widths are untouched. The forks keep each token's expressions in their
order. Changes beyond `TOKENS 8`: `hc_down_verify` runs its chunks for all 8 tokens; `hc_up_q6k_m8` mixes tokens in rounds of four
(128 items take four tokens); `dense_proj_q8_m8` walks one row at a time (two rows of eight tokens' sums spilled). All have no scratch
sends. The gate sizes of the sampler and sparse attention scale with the width. `qwen4_ze_tokens8` (the existing token test with the
forks, 1 to 8 tokens, routes for 8 tokens including every token sharing experts) compares each against its one-token kernel bit for
bit. End to end, `qwen4_ze_check --speculate 96 --dflash2 DIR --drafts 5|7 [--temp 0.8]` reproduces one-token decoding exactly.
`--spec-draft-n-max` takes 1 to 7 with `--model-draft` (the MTP block still chains 1 to 3).

`zero -m ... -md DIR --temp 0 -n 128`, tok/s and drafts accepted (two rounds, stable):

| prompt                    | 3 drafts          | 5 drafts          | 7 drafts          |
|---------------------------|-------------------|-------------------|-------------------|
| code, inventory (366)     | 32.2-34.0, 86/123 | 36.3-36.7, 99/160 | 35.3-35.5, 98/203 |
| JSON from a table         | 42.4-42.9, 97/99  | 53.8-54.1, 110/110| 61.0-61.6, 117/119|
| child explanation (chat)  | 24.7, 72/165      | 23.6, 75/260      | 20.9, 75/364      |

A fixed width trades gains on structured text (7 drafts: about 44% over 3 on the JSON prompt) against losses on short conversational
answers (7 drafts: about 16% under 3, and under plain decoding at about 23 tok/s). The code prompt peaks near 5. The per-row confidences
from the walk are the signal to pick the width per step; not done yet.

## Adaptive verify width, 2026-12-11

`Dflash2Width` (`src/dflash2_width.{hpp,cpp}`, host policy over the confidences the drafter already reads back) picks how many of the
drafts to verify: k maximising (1 + sum of the first k survival probabilities) / (43 ms + 10 ms * k), with each draft's probability
calibrated online per confidence bin (prior = the confidence, four observations' weight, counts fade at 0.995). `-md` defaults to
7 drafts and the policy trims them; `options.adaptive=false` (`--all-drafts` in the check tool) verifies all. Output is unchanged
(`qwen4_ze_check --dflash2 --drafts 7`, greedy and `--temp 0.8`, identical to one-token decoding). It exposed a bug in
`verify_drafts`: rejected rows' draws went to the back of `pending_draws_`, behind leftovers of a wider step; they now go in front.

tok/s, `-md`, greedy, 128 tokens (one run each; the clock swings, so +-2):

| prompt | fixed 7 | adaptive | plain |
|---|---|---|---|
| code | 30.8-35.4 | 34.4 | 23.2 |
| JSON | 61.3 | 60.6 | |
| chat | 20.9-21.3 | 26.2 | 23.2 |

A drafting guard (skip drafting while ms/token loses to plain steps, inferzero's) was built and removed: it tripped on bad stretches
of the code prompt (28.5 tok/s) and gained nothing on chat (24.9 vs 26.2) or JSON, since the width policy alone already floors at a
one-token step.

## Verify profile at width 8 and the `hc_down_verify` fix, 2026-12-11

`qwen4_ze_check --speculate 64 --dflash2 DIR --drafts 7 --all-drafts --profile` on the JSON prompt (9 steps, 58/63 accepted): 143.5 ms GPU per
step. Verify kernels, ms per step: moe_iq4xs 24.9, moe_q4k 15.9, dense_q5k 10.7, hc_down_decode 9.6, output 6.6, dense_bf16_decode 6.4, gdn_proj 6.3,
hc_up_q6k 4.6, attn_qg 4.0, moe_router 3.4; drafter: block ple_bf16_batch 13.1, head output 6.8, ingest 3.6, everything else under 2 ms in total.
Scaling with the verify width (4 / 6 / 8 rows): moe_iq4xs 16.5 / 21.4 / 24.9, moe_q4k 9.9 / 13.3 / 15.9, dense_q5k 8.3 / 9.4 / 10.7.
One token in plain decode: moe_iq4xs 5.98, moe_q4k 3.43, dense_q5k 7.55 (GPU 47.8 ms per token).

`hc_down_verify` ran its chunk loop for eight tokens at any m above four (8.0 / 8.4 ms at widths 5 / 6, 9.6 at 8). It costs about 0.8-1.3 ms
per token computed (compute-bound), so the loop now has one instance per m (4, 5, 6, 7, 8): 5.8 / 6.6 / 7.4 / 7.9 ms at widths 5-8. Bit-exact
(`qwen4_ze_tokens8`), 128 GRF, no scratch sends; speculation equals one-token decoding, greedy and --temp 0.8.

## Expert kernels against the bandwidth ceiling, 2026-12-11

`ZERO_ZE_ROUTES=1` (with `qwen4_ze_check --speculate ... --profile`) makes the verify trunk keep each layer's routes (`route_log`), and the tool counts
the distinct experts per layer and divides the bytes by the kernel's time (40 layers, 8 experts used, 557 056 B gate+up and 589 824 B down per expert).
`--all-drafts`, 64 tokens; ceiling 69.5 GB/s:

| prompt | width | distinct experts per layer | moe_iq4xs (gate+up) | moe_q4k (down) |
|---|---|---|---|---|
| JSON | 4 | 21.9 | 16.2 ms, 60.1 GB/s | 9.6 ms, 54.0 GB/s |
| JSON | 8 | 33.5 | 24.3 ms, 61.5 GB/s | 15.7 ms, 50.3 GB/s |
| chat | 4 | 19.0 | 14.3 ms, 59.5 GB/s | 8.8 ms, 51.0 GB/s |
| chat | 8 | 29.8 | 21.8 ms, 60.9 GB/s | 14.8 ms, 47.4 GB/s |

The gate+up kernel is at 86-88% of the ceiling at every width; the down kernel at 68-78%, lowest at width 8. Expert reads, not the decode, set the time;
`moe_q4k_m8` is the one with room (about 3-5 ms of 15 at width 8).

Tried on `moe_q4k_m8` (width-8 JSON verify, 15.6-15.8 ms before; each variant bit-exact, 128 GRF, no scratch): stateful addressing (`// ze-options:`) 15.6-15.8 ms; `#pragma unroll 2` on the pair loop
15.9-16.0; load cache controls (descriptor bits 19:17 = 1, 2, 3) 16.3, 16.4, 17.3; prefetching block 0's header and first words before the route comparison 16.5-16.7 (the
ternary issues the load again). None helped; the kernel is back to its baseline. A group of 8 rows reads two 1152-byte blocks (k = 512), so its prologue and the dispatch of groups
that leave early weigh more than for the gate+up kernel (k = 2048, 86%); the one-token form reaches 55 GB/s (79%) as well.

## `dense_bf16_verify`, 2026-12-11

Found by comparing the width-8 verify profile with plain decode: `dense_bf16_decode` took 6.4 ms against 0.6 ms for one token, because the verify trunk called it once per
token and re-read the BF16 matrices (the engram key and value, and every attention layer's indexer q and k projections) eight times. `dense_bf16_verify` (new kernel,
used at every verify width) reads each weight row once and sums each token in `dense_bf16_decode`'s own order, so each result is bit-identical to `dense_bf16_decode` on that token
(`qwen4_ze_tokens`, 1-8 tokens, odd row counts; 128 GRF, no scratch sends). `ple_bf16_batch` (the prompt path) agrees with `dense_bf16_decode` only to rounding, so it could
not be used. Verify `dense_bf16_decode` 6.4 ms to 2.1 ms at width 8; the step 143.5 to 131.4 ms (together with the `hc_down_verify` fix). Speculation still equals one-token
decoding, greedy and --temp 0.8, at 3 and 7 drafts.

### `dense_proj_q8_m8` at one row per subgroup

The shared-expert projections and `attn_out` ran 32 groups of 8 subgroups at two rows each, a quarter of the core's
thread slots. `dense_proj_q8_m8` now takes one row per subgroup (eight rows per group of 128; the trunk's grid is
`(n+7)/8` above 4 rows). Each row's chain is unchanged, so results stay bit-identical. Width-8 verify:
`shared_gate` 2.2 to 1.9 ms, `shared_up` 2.1 to 1.8 ms, `attn_out` unchanged within noise (about 2.1 to 2.3). About
0.5 ms of a 131 ms step; the remaining time is not bandwidth (a 512-row Q8 matrix is about 16 us at the ceiling against about 45 us measured).

### Idle-gap audit, 2026-12-11

Width-8 JSON profile: 1194 ms for 9 speculative steps (132.7 ms each) against 129.4 ms of GPU time per step, so the host
and submission gaps total about 3.3 ms per step (2.5%). Not worth restructuring the submissions; the GPU kernels are the cost.

## Decision: stacking, not switching

A per-prompt MTP/DFlash 2 switch (inferzero's rule) was considered and dropped; the user chose llama.cpp's stacking instead: `--spec-type`
takes a list, the draftless lookup (`ngram-mod`) goes first, and one model drafter (`draft-dflash2` or `draft-mtp`) takes the steps it
leaves. See the next section.

## Draftless n-gram lookup, 2026-12-11 (uncommitted)

`--spec-ngram-size-n N` (with `-md`; `Qwen4ZeOptions::ngram`). Before the drafter runs, `ngram_draft` (one group of 128, Xe asm
from `ngram_draft.cl`, test `ngram_ze_test` against a plain reference) looks for the latest earlier position whose N
tokens equal the sequence's last N (the pending token included); the tokens that followed are the draft (at most the
drafts limit) and the drafter does not run that step (it catches up on the taps it missed at its next pass, since
`Dflash2ZeDraft::catch_up` ingests lazily). The host writes the tokens into shared USM and reads back at most 7 ids; verification is
exact for any draft, so output equals one-token decoding (checked at `--ngram 4`, 7 drafts, greedy and `--temp 0.8`, code and JSON prompts).
Measured, greedy, `-md`, 128 tokens (clock noise about 2 tok/s, more on JSON): off / N=3 / 5 / 8: code 37.7 / 36.4 / 37.3 / 37.5,
JSON 49.8 / 49.7 / 63.5 / 66.4, chat 24.5 / 27.3 / 26.8 / 25.7. On a repeat-the-code prompt (256 tokens): off 63.6, N=4 66.3, N=6 75.4.
Short matches (N=3) draft wrongly and cost rows (92 of 142 accepted); N of 5 to 8 is neutral on ordinary text and helps repeated text.
It stays opt-in (default 0): the gain needs repetition in the output.

### Stacking, 2026-12-11

`--spec-type LIST` (llama.cpp's name): `ngram-mod` first, then at most one model drafter, `draft-dflash2` (needs `-md`) or `draft-mtp`
(`--draft`); `ngram-mod` alone also works (no model drafter). `--spec-ngram-size-n N` sets the match length (default 6 when `ngram-mod` is
listed; `-md` or `--draft` without `--spec-type` behave as before, no lookup). Each step: the lookup runs first; a match is verified at once
(up to 7 drafts; with the MTP block loaded the block still takes the pending token's position, so it stays level) and the model drafter
does not run; without a match the model drafter (or a plain step) takes the step. Extra verify trunks up to 8 rows are built for it.
Output equals plain decoding at greedy (compared on a repeat prompt for all four stacks) and speculation equals one-token decoding
(`qwen4_ze_check ... --ngram 4`, greedy and `--temp 0.8`, MTP, DFlash 2 and `--no-draft`).
Repeat-the-code prompt, 200 tokens, greedy: plain 23.5, `ngram-mod` alone 73.1, `draft-mtp` 48.2, `ngram-mod,draft-mtp` 68.6,
`ngram-mod,draft-dflash2` 74.4. On ordinary prompts the stack is neutral (code 41.6 vs 41.4 MTP alone, chat 31.7 vs 31.5, JSON 48.6 vs 49.4);
`ngram-mod` alone costs about 2-5 % there (22.0-22.7 against 23.2, its dispatch and token copy per step) and gains only on repeated text.

## DFlash2 BF16 projection on Arc 140T, 2026-12-16

The drafter uses `dflash2_bf16` for context ingest, the block and the selector gates. The released
geometry has K divisible by 64 and N divisible by 16. Each logical subgroup of 16 projects eight
tokens onto two output channels. The Xe loop loads 64 input floats per token in one message,
advances byte addresses in registers and runs the two SIMD8 halves in the original FMA order.
The reduction folds distances 8, 4, 2 and 1 before storing adjacent channels together.
The kernel uses 128 GRFs with no scratch. The shared prompt projection and MTP are unchanged.

On the prose prompt, a separate profile measured the block projections at 13.6 → 8.4 ms per
round and ingest projections at 2.2 → 1.3 ms. Both runs accepted 49 of 79 drafts in 30 steps.
The following rates come from unprofiled generation with Qwen4-35B-A3B UD-IQ4_XS, resident
experts, FP32 KV, greedy selection and up to seven adaptive drafts. Each process warmed up on
eight prose tokens and ran three rotations of the four raw prompts. Each sample covers 80
generated tokens after prefill and initial selection. The order was new, original, original, new.

| Prompt | Original tok/s | New tok/s | Gain |
| --- | ---: | ---: | ---: |
| Learning a programming language | 30.57 | 32.93 | 7.8% |
| Python binary search | 63.32 | 66.63 | 5.2% |
| CSV to JSON | 68.70 | 73.29 | 6.7% |
| Counting | 76.63 | 81.92 | 6.9% |

Across 1,920 timed tokens per build, throughput rose from 52.53 to 56.13 tok/s. Generated IDs,
counts by draft position and verification width histograms matched across builds. These gains
cover the entire projection change. The additional benefit of hand scheduling over the vectorized
OpenCL baseline was measurable in projection tests and too small to isolate in full generation.
The fixed input stream in `zero bench` bypasses speculative decoding.

`dflash2_ze_projection` compares FP32 bits against `ple_bf16_batch` at all three K sizes,
including incomplete tiles, the selector input offset and untouched tail rows.
`qwen4_ze_dflash_check` compares draft paths with the independent CPU reference on actual taps.
