# Inkling-2-Mini strategy after reviewing Basalt

For the later source-to-zero comparison and next experiments, see
[the follow-up audit](basalt-followup.md). Historical measurements below retain
their original scope; several proposed DSpark changes have since been implemented.

Inspected on 2026-12-04. Basalt is cloned, with full history and a clean
checkout, at `/home/aras/workspace/granit`. Origin is
`https://github.com/jesdga95/basalt.git`; inspected HEAD is
`368e620c09b328626211f55bedc9c1b0ab60d281`.

The recommended change of direction is to reduce repeated draft-head weight
reads and select speculation by measured cost. Continue using the Q8 target
head as the verifier. Evaluate DFlash 2 as a separate drafter architecture,
after screening the cheaper improvement to the existing DSpark path.
Another workgroup sweep is not the first experiment.

This is a source/history/merged-PR investigation, not a local Basalt benchmark
or a claim that the original complete-model XMX objective has been reached.
Basalt targets CUDA Blackwell; its throughput, power limits, arithmetic and
expert placement differ from our Arc 140T Vulkan workload.

## Changes found on GitHub

The table records the source audit and zero's starting state. The subsequent
production implementation of #1013's stochastic and adaptive rollout is
documented in [Adaptive DSpark decoding](mtp-adaptive.md), including TDD gates,
selection flags, limitations and E2E comparisons. It does not replace the
separate #825-style proxy screening experiment below.

| Change and primary evidence | What actually changed | Relevance to zero |
| --- | --- | --- |
| [DSpark memory/head correction, #825](https://github.com/jesdga95/basalt/pull/825), merged `e3ffb496` | Removes persistent Q8 folded tables; exact candidate evaluation uses the combined hidden vector. Compacts draft weights, releases staging, reuses prompt scratch and reads only the winning token's recurrent embedding. PR reports about 316 MiB reclaimed, including loaned scratch. | Retain our unfolded head correction. The useful missing component is screening before selected-row evaluation, not restoring an FP16 folded head. Its memory saving cannot be assumed for zero's different allocations. |
| [Stochastic DSpark and dynamic head, #1013](https://github.com/jesdga95/basalt/pull/1013), merge `a4b8e06e`, own commit `cbb46a1f` | Device-side sampling metadata, proposal IDs/probabilities, and a short first rollout that can extend when the policy predicts useful drafts. | Our drafter still picks greedily even when the target samples. Proposal-aware sampling is a separate algorithmic option, not a temperature flag fix. |
| [DFlash 2, #763](https://github.com/jesdga95/basalt/pull/763), merged `0f578db2` | Adds `incoai/Inkling-2-Mini-DFlash2`: parallel block head evaluation with candidate selection, replacing DSpark when the pack contains it. | A different checkpoint and five-layer architecture, not a drop-in DSpark weight change. It attacks acceptance and serial-head cost together. |
| [DFlash draft vocabulary, #1072](https://github.com/jesdga95/basalt/pull/1072), merged `88d22ccd` | Scores a shipped 32,768-token list instead of the full vocabulary; keeps listed selector rows on the GPU. | Potential later improvement for DFlash. The coding-oriented list needs independent German/multilingual coverage checks; current DSpark does not automatically inherit this optimization. |
| [DFlash attention/rescore, #974](https://github.com/jesdga95/basalt/pull/974), merged `ff3eb3cf` | Sorts selected rows for Q8 rescoring, changes window-attention splits and handles empty candidate slots. | Selected-row locality and empty-list correctness are portable ideas; the CUDA kernel itself is not. |
| [Small verify windows, #972](https://github.com/jesdga95/basalt/pull/972), merged `a7c04048` | Per-row finish and different expert pipelines for 1–2 versus 3+ token windows; counts expert/token pairs rather than picking one global shape. | Reinforces measuring actual active rows and critical-path finish costs. We already measured benefits from a four-row target verifier. |
| [Small-L2 prefetch removal, #818](https://github.com/jesdga95/basalt/pull/818), merged `9ff772c3` | Disables guessed-expert prefetch below a 64 MiB L2 size screen, after it hurt a 48 MiB card. | Do not copy speculative expert prefetch onto our much smaller L2 without evidence. The threshold is Basalt's heuristic, not a universal hardware limit or cache reservation. |
| [Prefill fusion, #555](https://github.com/jesdga95/basalt/pull/555), merged `8d49d278` | Batches draft-context updates and fuses controller/mix, convolution, QKV and quantization work. | Some corresponding fusions already exist in zero. Prefill improvements do not establish decode wins. |

Basalt's [0.6.1 release notes](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/docs/changelog/0.6.1.md)
also group these changes. Not every listed change contributes independently
to the release-level speedup.

## What the current code proves

The following links pin the inspected source rather than relying on old
comments or a PR title:

- [DSpark setup and rollout](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/src/models/inkling2/dspark.cpp):
  persistent `fold` and `fold_b` are null. Temporary folds build only the
  approximate screen and are freed. Each recurrent step forms a combined
  hidden vector before candidate rescoring. A short rollout starts with three
  drafts and extends toward seven only when requested by the policy.
- [DSpark head kernels](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/src/models/inkling2/kernels/dspark.cu)
  and [shared head proxy](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/include/basalt/kernels/head_proxy.cuh):
  a 2-bit proxy with group scales screens vocabulary rows. Four candidates
  survive each 32-row tile; up to 64 are rescored, with an approximate-score
  window. Token rows are interleaved to avoid losing frequent-token candidates
  concentrated in one tile. This is a heuristic candidate set, not a proof
  that every full-vocabulary argmax is retained.
- [Cost policy](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/include/basalt/spec/draft_policy.hpp):
  estimates expected committed tokens divided by measured round cost, updates
  acceptance/confidence history and compares block drafts with prompt lookup.
- [Sampling contract](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/include/basalt/kernels/sampler.hpp):
  optional proposal sampling uses `min(1,p/q)` acceptance and a normalized
  positive `p-q` residual. Its documented fixed-seed reproducibility mode
  disables drawn-draft coupling. Therefore this feature does not imply a
  free improvement to our fixed-seed temperature experiments.
- [DFlash architecture](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/src/models/inkling2/dflash2.hpp):
  shares the target tap locations but adds five sliding-window layers,
  dynamic convolutions and a bilinear candidate selector. Head rows are
  screened in parallel, then selected candidates use the Q8 target head.
- [Weight setup](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/src/models/inkling2/model.cpp):
  repacks the Q8 head into aligned planes in place. zero already separates
  Q8 payload/scales and avoids a second full packed head in production; the
  remaining layout differences require measurement rather than an assumed gain.

Basalt's word “exact” means its selected-row Q8 arithmetic, which uses Q8_1
activations. It does not mean original BF16 model parity or identity to zero's
FP32 vector head. Its [precision description](https://github.com/jesdga95/basalt/blob/368e620c09b328626211f55bedc9c1b0ab60d281/docs/precision/inkling2.md)
documents that distinction. Our earlier llama.cpp probes already demonstrate
why an activation-precision change must not be hidden inside a layout port.

## Reported measurements and their limits

PR #763 reports a solo-prose DSpark-to-DFlash improvement from 248.94 to
309.64 tokens/s (+24.38%), with per-draft acceptance 50.2% to 69.4%.
Its stated hardware is RTX PRO 5000 Blackwell, 72 GB, 300 W. This compares
two drafters inside Basalt, not either one against zero or ordinary Arc decode.

PR #1072 separates effects on RTX 5080, 360 W: with expert placement fixed,
the draft-vocabulary change reports about 3% throughput improvement; allowing
freed memory to change placement reports about 6% across its fixtures. The
larger figure must not be attributed entirely to head arithmetic.

PR #818 reports plain decode improving from roughly 101–104 to 118–122
tokens/s on an RTX PRO 4000 with 48 MiB L2 at 145 W after disabling prefetch.
This is evidence that prefetch can hurt, not an Arc throughput prediction.
No Basalt kernel or benchmark has been run locally for this review.

## Concrete change from zero's current approach

In `src/mtp_gpu_record.cpp`, each requested DSpark step calls the complete
Q8 LM head after combining its hidden vector. For our K2304/N201024 head,
that means about 492.1 MB of original Q8 blocks per projection. The M1
vector path is already close to the observed reader bandwidth. XMX
instruction tuning alone cannot remove those repeated reads.

A simple first screen need not reproduce Basalt's folded proxy decomposition.
It can score the existing combined vector against a compact head proxy, then
evaluate selected original Q8 rows with our current FP32-input math. For the
same padded dimensions, the inspected proxy layout's byte formula gives
144,737,280 bytes, versus 492,106,752 Q8 bytes: about 3.4 times fewer proxy
weight bytes. Rescoring 64 complete Q8 rows adds 156,672 bytes. These are
storage/traffic calculations, not a predicted speedup; proxy construction,
metadata, selection, dispatch and cache effects still cost time.

The target head and target-verification arithmetic stay unchanged. A missing
draft candidate can lower acceptance; the target must still reject it and
select its own token. The draft screen is therefore evaluated by candidate
recall, acceptance and final verified output, not by requiring all approximate
draft logits to satisfy the target's 2e-5 bound. Selected-row rescoring still
needs its independent numerical check. Any change to that scope must be
explicit in the implementation proposal; it does not relax the existing
NVFP4 handoff or target-head numerical gates.

## Proposed experiment order, with tests first

1. **Screen plus Q8 rescore on existing DSpark.** First write independent CPU
   proxy/selection/rescore tests, including ties, negative scales, padding,
   empty/nonfinite inputs, row bounds and state replay. Capture actual draft
   combined vectors and full-Q8 winners on a fixed multilingual corpus.
   Compare top-16/32/64 recall and acceptance, then freeze the candidate
   budget before timing. Implement the minimal GPU path only after these
   tests exist. Keep a full-head diagnostic/reference path. Validate selected
   Q8 scores against independent FP64 dots and the current FP32 implementation.
   Require identical verified greedy target IDs on the fixed corpus, correct
   rollback, and complete draft-plus-verify timing. Reject a proxy whose
   acceptance loss consumes its saved time. This is the first proposed port.
2. **Measured-cost policy and prompt lookup.** Test policy choices against
   synthetic timings and controlled acceptance sequences before integration.
   Reuse zero's existing n-gram module; add confidence/cost accounting instead
   of a second lookup implementation. Include preparation, all drafts already
   computed, verification and rollback in the cost. An ordinary-decode choice
   must avoid running an unprofitable drafter first. Our current best QA200
   MTP result remains 12.054 versus the 14.361 ordinary anchor; a faster draft
   head alone is not proof that speculation becomes worthwhile.
3. **Separate DFlash 2 evaluation.** Audit checkpoint geometry, tokenizer,
   target taps, dynamic-convolution state and selector against the source.
   Start with independent reference/rollback/round-trip tests. Its five-layer
   cost on Xe-LPG+ is unknown. Benchmark against both improved DSpark and
   ordinary decode on the same target checkpoint and corpus before choosing
   it. Assess a draft vocabulary only on held-out multilingual coverage.

Native FP4/MXFP8 tensor cores, 2-CTA TMA pipelines, CUDA graphs and CUDA PDL
are Blackwell implementation mechanisms, not Vulkan features we can copy
directly. CPU/PCIe expert tiers primarily address discrete-card spill; on our
UMA device they are not automatically a useful first step. We retain our
existing fusion and graph work and focus first on reducing bytes and wasted
speculation. No new kernel, model download, engine default or commit is made
as part of this investigation.

## First implementation step: CPU proxy screen

The subsequent implementation starts with `src/q2_head_proxy_test.cpp` and
the expected missing-API build failure, then a minimal CPU implementation in
`src/q2_head_proxy.{hpp,cpp}`. This is not a GPU kernel or a production
drafter selection. `q2_head_proxy_screen` checks existing captures before
committing to that work.

The first proxy uses symmetric levels {-3,-1,1,3}, one nonnegative FP16 scale
per K32 group, and two packed uint words per group. Scale pairs may cross row
boundaries. It starts with a maximum-magnitude scale, not Basalt's more
elaborate scale fitting. Unsupported nonfinite/overflow/underflow scale
domains fail explicitly so a future selector can retain the original head.
Tests cover exact levels, negative source scales, zero/subnormal blocks,
multiple groups/rows, odd scale-word padding, ties, visible-vocabulary limits,
truncated buffers, invalid budgets and nonfinite inputs. CPU screen scores
use FP64 accumulation with the captured FP32 input, without Q8_1 activation
quantization. A future GPU scorer still needs its own parity and recall check.

On the real K2304/N201024 checkpoint the proxy is 144,737,280 bytes against
492,106,752 source Q8 bytes. The screen selects up to 64 candidates, then the
standalone tool recomputes their original Q8 dots in FP64 with softcap and
compares them with the captured GPU logits:

| Existing M1 target capture | Full Q8 winner | Proxy rank of that winner | Selected-row rescore winner |
| --- | ---: | ---: | ---: |
| QA context 200 | 150579 | 1 | 150579 |
| QA context 201 | 154841 | 1 | 154841 |
| QA context 202 | 4118 | 1 | 4118 |
| German explanation context 51 | 159271 | 3 | 159271 |
| German explanation context 83 | 150292 | 2 | 150292 |

All five full-head winners survive top-16/32/64 screening. Maximum checked
selected-row rescore error is 4.292e-6. These are five previously captured
target-head inputs, not DSpark combined-vector captures or an independent
quality corpus. They do not establish draft recall, acceptance, GPU speed,
startup cost or complete-model improvement. Production head dispatch is not
changed. Real draft capture and recall remain the next gate.

Local evidence is in `build/q2-head-proxy/`: red build, green test, root build,
screen log and `screen.csv`. The standalone screen binary SHA256 is
`de844ae835570f090c99eaf90ea01ec1f8b20f5a65ff022580a065bcb78583b4`.
Root configure/build/CTest passes: 161 tests passed and one runtime-validation
test skipped, 162 registered. Logs are `configure.log`, `final-build.log` and
`ctest.log` in that evidence directory. No commit was created.

## Actual DSpark head capture and first recall check

`ModelRunner::captured_mtp_head(step)` now returns an owning copy of the
combined FP32 head input and full Q8 output for a one-based step of the most
recent successful draft. Its `context_begin` is the pending anchor's position;
`token` is the anchor for step one or the previous proposal for later steps.
The capture launcher separately records round and step in its manifest and
filenames. The caller supplies the original head's weight identity before
serialization. No new inference kernel or proxy dispatch is selected.

Tests were written before the API (missing-member red build), then cover
unexecuted heads, invalid steps, non-MTP runners, reset and failed-attempt
invalidation, owning snapshots, geometry, finite inputs and agreement with
the proposed token for one/two/three-step rollouts. The maintained
`mtp_head_capture` executable exports actual seven-step rollouts and uses the
existing production verifier and rewind path between blocks.

Two successive real draft blocks per prompt produce 42 captures. The same
checkpoint, original full-Q8 draft head and greedy proposals are used. Target
verification uses width eight, vector MoE and the opt-in batched INT8 Q8 head.

| Prompt | Captures | Winner retained in top 16 | Top 32 | Top 64 | Worst proxy rank |
| --- | ---: | ---: | ---: | ---: | ---: |
| QA200 | 14 | 11 | 14 | 14 | 28 |
| German MoE explanation | 14 | 13 | 14 | 14 | 21 |
| English MoE explanation | 14 | 14 | 14 | 14 | 4 |

FP64 selected-row Q8 rescoring retains the original full-head winner on all
42 records, with maximum checked score error 5.007e-6 against the captured
GPU logits. Keep the candidate budget at 64 for the first GPU experiment;
these observations do not justify reducing it to 16. The CPU prototype uses
global top-K of all proxy scores, not Basalt's more restrictive per-tile
candidate reduction. A GPU reduction must be checked against this reference.

These are six correlated draft blocks on three prompts, not a held-out
quality corpus or proof of general recall. A GPU scorer and feedback rollout
can introduce additional differences. The GPU scorer has now been checked on
the same 42 records: top-64 recall 42/42, maximum coarse score error
9.537e-6 against the independent CPU proxy, 29 GRFs, zero spills/fills,
10,240 bytes SLM and logical subgroup 16. Selection and Q8 rescoring in that
original screen remain on the CPU. Subsequent work now provides GPU top-64
selection and Q8 rescoring, with maximum checked rescore error 5.007e-6, and an
opt-in production path. See [the integrated implementation and E2E evidence](mtp-adaptive.md).
The original GPU scorer evidence is retained in
`build/q2-head-gpu/screen.csv` and `screen.log`. Earlier capture evidence is in
`build/mtp-head-proxy-capture/`: exact launcher, provenance, all captures,
per-prompt GPU guard logs, `screen.csv` and its case-to-file `screen.log`.
All three capture processes complete normally without guard stops, with at
least 6,148,505,600 bytes available system memory. No commit was created.
The final root gates after capture-bound checks pass: 161 tests passed and
one runtime-validation test skipped (162 registered). Final build and test
logs are `bounds-build.log` and `final-ctest.log` in that evidence directory;
the configure log is `final-configure.log`.
