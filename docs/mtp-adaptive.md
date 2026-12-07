# Adaptive DSpark decoding on Vulkan

This implements the stochastic proposal and short-then-extend strategy from
[Basalt PR #1013](https://github.com/jesdga95/basalt/pull/1013), adapted to zero's
Vulkan runner. It is separate from the Q2 head screening work inspired by #825.
The original Q8_0 LM head and FP32 hidden correction remain in use.

## Production selection

`--mtp` selects the staged adaptive/stochastic MTP path for both `--prompt`
and `--conversation` by default. `ZERO_MTP_ADAPTIVE=0` retains the recorded greedy
drafter as an explicit control and also disables implicit Q2 screening.
The prompt/chat CLI defaults to two draft tokens and M4 verification, the best
measured Arc pilot configuration. Explicit counts one through three select M4;
four through seven select M8, unless `--mtp-verify-width` explicitly overrides
that choice. The runner API retains its explicit width/count contract.
Use `--mtp-drafts 7` and verification
width eight to allow extension through all seven proposals. Smaller requested
counts remain upper bounds; the eight backbone rows are always retained.
Short verification windows use the separately recorded M4 target graph;
windows with four through seven proposals use M8. An empty proposal uses M1.
`verification_width=8` denotes capacity, while the prompt footer's `m4_rounds`,
`m8_rounds`, `computed_drafts` and `tail_rounds` report actual production choices.

GPU Q2 screening and original Q8 selected-row rescoring are enabled by default
for eligible adaptive Q8_0 drafting. `ZERO_MTP_HEAD_PROXY=0` retains the full
draft head. An explicit `=1` still requires adaptive drafting and a supported
Q8_0 head. Both boolean flags accept only zero or one. Implicit screening keeps
the full head for unsupported geometry/subgroup support or an unsupported Q2
scale domain; explicit requests report their errors. The prompt footer reports
the actual choice as `head_proxy=1`. This approximate shortlist applies to
draft proposals; target verification retains the original full head.

`ZERO_MTP_SHORT_DRAFTS=2|3` controls the initial rollout (default two, following
the Arc measurements). Both settings may extend through seven, subject to
the requested draft/token budget. The footer records `short_drafts`.

Eligible M4/M8 target Q8 heads also use the existing guarded INT8 XMX path by
default when MTP is selected. `ZERO_Q8_HEAD_INT8=0` overrides that choice;
`=1` remains available outside MTP. M1 and unsupported formats/shapes retain
their reference implementation. The head's finite-weight and activation guards
remain in effect. Ordinary decoding without MTP retains its existing default.

These defaults were promoted by explicit user request. Historical measurements
below describe their original opt-in runs and do not become broader statistical
acceptance claims. Reset, seeded sampling, rollback and opt-out behavior are
covered by regression tests before the default change.

For full-head diagnostic captures or per-dispatch drafter profiling, explicitly
select the retained control with `ZERO_MTP_ADAPTIVE=0 ZERO_MTP_HEAD_PROXY=0`.
Also set `ZERO_Q8_HEAD_INT8=0` when the target-head reference arithmetic is
required. This applies to `mtp_head_capture` reference/recall campaigns as well
as command-line profiling; staged per-dispatch profiling remains unsupported.

### Default-selection verification

The default regression first failed with the old selection. Tests then cover
implicit versus explicit adaptive/Q2/two-prefix selection, greedy and sampled
rounds, reset, position/rollback agreement, the legacy opt-out, ordinary decoding
without MTP, and the unchanged original-Q8-head requirement. Chat parsing checks
two drafts/M4 by default, automatic M8 for seven explicit drafts and explicit
width overrides. Q8 head production tests exercise implicit and explicit INT8
selection plus explicit-zero precedence, active rows, nonfinite-input fallback
and deferred allocations. Final configure/build/CTest passes: 164 pass and one
runtime-validation skip out of 165 registered tests (62.45 seconds).

A same-binary real-model smoke comparison uses QA200, 64 generated tokens and
the original checkpoint/drafter. It compares bare `--mtp FILE` against explicit
`ZERO_MTP_ADAPTIVE=1 ZERO_MTP_HEAD_PROXY=1 ZERO_MTP_SHORT_DRAFTS=2
ZERO_Q8_HEAD_INT8=1`, `--mtp-drafts 2 --mtp-verify-width 4`. Greedy runs agree on
all 64 token IDs, reporting 12.966 tok/s implicit and 13.053 explicit. Chat at
temperature 0.7, top-p one and seed 42 agrees on rendered output in these two
runs, reporting 11.9 and 11.8 tok/s respectively. Timing-dependent policy choices
are still allowed to consume different draws in other independent processes.
The default greedy footer confirms `adaptive=1`, `head_proxy=1`,
`short_drafts=2` and verifier width four. This is selection/output verification,
not a new speedup or a full paired performance-acceptance campaign.

All four guarded processes and the frozen launcher exit zero. The immutable
launcher, executable/shaders, prompt, source-independent hashes, outputs, ID
traces and guard records are under ignored `build/mtp-defaults/production/`;
red/green and final gate logs are in its parent directory.

At temperature zero the target verifies greedy proposals. At positive chat
temperature, each draft is drawn from its temperature-scaled nucleus, and that
actual token is written back before the next recurrent Markov step. The runner
retains the normalized proposal distribution q. Verification accepts a draft
with probability min(1,p/q); rejection draws from normalized max(p-q,0).
After all accepted drafts, the bonus token is drawn from p.

The first two or three proposals are computed before deciding whether to execute
the remaining steps through seven. No backbone rerun is needed. The decision compares
expected emitted tokens per millisecond, including drafting already spent.
At positive temperature all computed proposals are verified: selecting a
prefix after observing its sampled token values would censor q and invalidate
the acceptance calculation. Tail eligibility is decided before drawing its
first token, after the compulsory prefix.

Two GPU reductions compute the temperature-one probability of the greedy
draft winner, over the full head or the selected support when screening is
enabled. This is a confidence proxy, not a measured acceptance
probability. Nine bins learn from accepted/rejected prefixes; untested suffixes
do not update calibration. The policy adds measured verification cost to the
entire spent drafting time, and forecasts remaining head cost from the first
completed prefix heads. Unmeasured verification sizes use a shape prior,
calibrated from any measured verifier size, including a two-draft window. This
replaces the first pilot's CPU confidence distributions and avoids pricing the
four future heads as work that has already been paid for.

The prompt adapter rewinds rejected target inputs before the next round. Chat
retains tentative rows until its existing stop/budget handling determines how
many to keep. Neither route restores the removed FP16 folded head.

## Scope and limitations

This is a Vulkan implementation of the algorithm, not Basalt's CUDA kernels.
The implementation uses pre-recorded per-head GPU batches and CPU distribution
construction, proposal draws and p/q verification. All submissions,
readback, CPU sampling and synchronization count toward E2E throughput. It does
not use a GPU residual sampler.

With the optional proxy, each head runs GPU Q2 scoring, an exact hierarchical
top-64 reduction, and Q8 rescoring of just those 64 original weight rows on the
combined FP32 hidden input. The shortlist is an approximation to the original
draft distribution. Unselected logits are explicitly minus infinity; CPU
sampling constructs and retains q on that actual support. The target still
uses the original complete head and can emit tokens outside the shortlist via
the positive residual. Greedy target verification remains authoritative. No
FP16 folded head or quantized target activation is introduced by this proxy.

The immutable proxy adds 144,737,280 bytes (138.03 MiB) for the checked head;
the original 492,106,752-byte Q8 head remains needed by the target. Screening
reduces repeated draft reads, not resident target weight storage. The separate
M4 verifier also requires its own graph allocations.

The seed fixes the RNG stream. Timing-based window decisions can change which
draws are consumed across independent runs; sampled output is not required to
match the old greedy-proposal path token for token. Reset restarts the RNG and
conversation-local policy. Fixed-window reset reproducibility is tested. Temperature
zero must match the ordinary target's token IDs.

Per-dispatch profiling of the staged path is currently rejected explicitly;
its backbone batch alone would omit the separately submitted head batches.
Performance runs use wall-clock decode timing without profiling.

## Regression coverage and reproduction

Tests were written before the missing API/implementation. Retained red build
logs are under `build/mtp-pr1013/`. Coverage includes window bounds and costs,
production selection, seeded reset, multi-round greedy target parity and
discarded-verifier-row rollback. A separate GPU test prescribes token 17 rather
than the greedy winner and compares subsequent Markov states against the
independent CPU reference, with both a three-step stop and seven-step extension.
The existing independent sampling tests cover p/q acceptance, positive-residual
draws, support mismatch and resulting target-distribution frequencies.
Production fixture tests cover proxy on/off at greedy and positive temperature.
The top-64 test covers ties, empty slots, a 1,025-element hierarchy boundary,
200,058 scores and output alias rejection. The GPU chain was also checked on all
42 saved real draft-head inputs: exact CPU top-64 agreement, all original full
head winners retained, and GPU selected-row score error at most 5.007e-6 against
the independent CPU Q8 dot. Maximum registers are 58 for selection and 29 for
rescoring, with logical subgroup 16 and zero spills/fills. This is six correlated
blocks on three prompts, not a general shortlist-recall guarantee. Evidence:
`build/mtp-pr1013/gpu-chain/screen.csv` and `screen.log`.

Run the repository configure/build/CTest gates, then:

```sh
bash scripts/benchmark_mtp_adaptive.sh BASELINE_DIRECTORY NEW_OUTPUT_DIRECTORY
# Select the fully integrated GPU shortlist/rescore candidate:
ZERO_MTP_BENCH_PROXY=1 bash scripts/benchmark_mtp_adaptive.sh BASELINE_DIRECTORY NEW_OUTPUT_DIRECTORY
# Arc-specific two-draft prefix, still allowing extension through seven:
ZERO_MTP_BENCH_PROXY=1 ZERO_MTP_BENCH_SHORT=2 bash scripts/benchmark_mtp_adaptive.sh BASELINE_DIRECTORY NEW_OUTPUT_DIRECTORY
# Direct comparison with the previous two-draft/M4 control (no wide extension):
ZERO_MTP_BENCH_PROXY=1 ZERO_MTP_BENCH_SHORT=2 ZERO_MTP_BENCH_DRAFTS=2 ZERO_MTP_BENCH_FOCUSED=1 \
  bash scripts/benchmark_mtp_adaptive.sh BASELINE_DIRECTORY NEW_OUTPUT_DIRECTORY
```

The baseline directory must contain the old `build/zero` and matching
`build/*.spv`. The script freezes the candidate, locks the GPU, records hashes,
and runs ordinary decoding, the previous fast MTP-2/M4 control, then
baseline-MTP-7/candidate/candidate/baseline-MTP-7
processes at temperatures zero and 0.7. QA200, 64 generated tokens, top-p one,
seed 42 and all kernel-selection flags are fixed. Every greedy result is checked
against all 64 ordinary target IDs. Guards retain exit status and memory data.
Two process observations per arm are a selection pilot, not statistical
acceptance of a close performance difference.
Reported rates cover complete wall-clock decode steps after prefill, including
drafting, verification, CPU sampling and synchronization. Loading, construction
of the immutable proxy and prefill are outside that timing boundary. They must
be considered separately for total request latency; this report does not claim
a faster complete request or time to first token.

The first E2E attempt exposed missing rollback in the new prompt adapter. Its
`e2e-initial/` output is failed correctness evidence and is excluded from timing
claims. A multi-round regression was added before correcting the adapter.

The corrected first pilot, before GPU confidence, calibrated tail costs and
adaptive M4 verification, measured 7.923/7.928 tokens/s versus MTP-7 controls
7.588/7.583 at temperature zero. All 64 target IDs match. Its sampled candidate
was only 7.1 tokens/s, below its first 7.5 control. The last sampled control
overlapped a short CPU red-build and is excluded. These pilot values establish
why the implementation was optimized; they are not results for the final
candidate. Raw records: `build/mtp-pr1013/e2e-corrected/`.

The next pilot (`e2e-optimized/`) uses GPU confidence, calibrated tail costs and
the adaptive M4/M8 verifier but still the full draft head. It reaches
10.976/11.267 tokens/s at temperature zero and about 9.3 at temperature 0.7.
That beats MTP-7 (about 7.6/7.4), but falls below the prior MTP-2/M4 control
(12.179/10.8) and ordinary decode (14.528/14.3). This motivated integrating the
GPU shortlist instead of treating a win over the slow MTP-7 control as success.

The final configure and full build completed successfully. CTest registers
165 tests: 164 pass, one runtime-validation test skips; no failures. Logs:
`build/mtp-pr1013/configure-short2.log`, `build-short2.log` and
`short2-ctest.log` (63.04 seconds). No commit was created.

An alternative bitonic selector was rejected. Its first unrolled version used
72 GRFs and failed the executable gate. Limiting unrolling reduced usage to
34 GRFs with 8,192 bytes SLM, but two balanced process observations took
0.923/0.995 ms GPU versus 0.697/0.697 ms for the retained 58-GRF selector
(136 bytes SLM). Both produced the exact CPU top-64 result. The harness is
`src/q2_head_select_bench.cpp`: 200,058 fixed scores, an independent ranking
check before timing, five warmups, eleven GPU/host timing samples per process.
Results are under `build/mtp-pr1013/selector-bench/`.
The [rejected shader](experiments/q2-head-select-bitonic.comp) is retained for
reproduction; build it into an isolated directory using the project's GLSLC
and Vulkan 1.3 include flags. The measured compiler was shaderc 2026.1-1,
glslang 16.1.0-1. Fewer registers alone did not predict lower latency.
The restored production selector SPIR-V matches the earlier tested snapshot:
SHA-256 `1637bf0290e06f72f56bc7d3d25694ea67511fd302aa679a3437bc7d4ef90b5b`.

## Completed direct comparison

The final fixed-two/M4 campaign uses an immutable copy of the launcher, the
same QA200/64-token fixture and baseline/candidate/candidate/baseline order.
All ten guarded processes exit zero without stops; the launcher exits zero.
All five greedy streams, including ordinary decode, have identical 64 token
IDs. Sampling uses temperature 0.7, top-p one and seed 42. The displayed sampled
rates have only one decimal place, so their means and gain are approximate.

| Decode mode | Previous MTP-2/M4, two processes | Proxy + adaptive prefix + M4, two processes | Mean throughput gain | Ordinary decode |
| --- | ---: | ---: | ---: | ---: |
| Greedy, temperature 0 | 12.216 / 12.242 tok/s | 12.803 / 13.084 tok/s | +5.84% | 14.477 tok/s |
| Sampling, temperature 0.7 | 10.8 / 10.7 tok/s | 11.8 / 11.7 tok/s | approximately +9.3% | 14.3 tok/s |

The useful configuration in this pilot caps drafting at two; it does not claim
that seven-token extension won. Greedy prefix selection proposes 49/51 tokens
and accepts 30 over 33 rounds, versus 59 proposed and 32 accepted over 31
control rounds. It computes 63 draft heads, uses M4 for 26/27 rounds and M1 for
the remaining rounds. Average drafting cost falls from 27.51/27.61 to
21.37/21.26 ms per round. All drafting already spent remains counted even when
the policy sends an empty or shorter prefix to verification. Sampled acceptance
rises from approximately 0.85 to 0.97 drafts per round; every sampled proposal
in the computed prefix is verified.

This establishes a promising decode gain against the earlier MTP control,
not an overall win against ordinary decoding. It is still a small process
pilot on one prompt, not the RFC's full paired/corpus acceptance gate. The new
path remains opt-in. The original complete-model performance goal is not met.

Production settings for the measured candidate:

```sh
ZERO_MTP_ADAPTIVE=1 ZERO_MTP_HEAD_PROXY=1 ZERO_MTP_SHORT_DRAFTS=2 \
ZERO_MOE_DECODE_XMX=0 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 ZERO_Q8_HEAD_INT8=1 \
./build/zero --conversation --model MODEL.gguf --mtp mtp.safetensors \
  --mtp-drafts 2 --mtp-verify-width 4 --temp 0.7 --top-p 1 --seed 42 \
  --predict 64 --no-prefill-fallback < prompts/qa200.txt
```

Evidence: `build/mtp-pr1013/e2e-fixed2/` contains the exact frozen `launcher.sh`,
`summary.csv`, token streams, process logs, guard JSON, binary/launcher/prompt
hashes and model stat. The baseline binary SHA-256 is
`515761d911ca14f7beaed6e5283724bf5a3bb7542fa41154853d82328812e494`;
the measured candidate is
`765128e9f2a78d0c3060b88a31e469aa4a6eb0c31e856167179bc5567696c0bf`.
Minimum available system memory across the ten processes was 5,628,731,392
bytes. Peak measured host RSS was 1,442,127,872 bytes; that is not a GPU
allocation measurement.

For completeness, the earlier short-two/extend-seven trial (`e2e-short2/`)
gave 11.628/11.632 tok/s greedy and about 7.5 sampled. It computed 147 heads in
29 greedy rounds and selected M8 in six/seven rounds: extending early wasted
more work than starting at three. Its twelve child processes completed, but an
edit to the still-running launcher caused a shell error afterward. Retain those
records as diagnosis; they are not a successful harness gate. The final direct
comparison above was rerun from an immutable launcher and completed normally.

## Top-p-one follow-up

The general GPU sampler previously executed six histogram/narrowing rounds
even at top-p one, where subsequent mass and draw passes already select the
entire distribution. A shared specialization flag now records only initialize,
mass, choose and pick: four sampler dispatches instead of sixteen. It applies
automatically to ordinary decode and verifier rows whose fixed sampler setting
is top-p one. The general nucleus path is unchanged. A replay supplying a
different top-p to the specialized path returns the existing invalid-token
sentinel instead of silently sampling the wrong support. Temperature scaling,
mass reduction order and RNG consumption are unchanged.

Colocated tests compare exact fast/control token selections across vocabulary
tails, masked logits, extreme temperatures and draws. Mixed-row tests preserve
independent row parameters and argmax banks. Production graph assertions cover
decode, prefill and verification, and warmup/RNG regressions remain enabled.
The final root gates register 165 tests: 164 pass, one runtime-validation test
skips. Logs: `build/sample-full/configure-final.log`, `build-final.log` and
`ctest.log` (62.27 seconds).

An isolated QA200/64-token, temperature-0.7/seed-42 pilot uses the same fixed
configuration in both arms and baseline/candidate/candidate/baseline order:

| Scenario | Baseline tok/s | Candidate tok/s | Interpretation |
| --- | ---: | ---: | --- |
| Ordinary, top-p one | 14.3 / 14.3 | 14.5 / 14.5 | Small approximately 1.4% point improvement; no statistical acceptance claim |
| MTP-2/M4 + proxy, top-p one | 11.8 / 11.8 | 11.8 / 11.9 | No material gain established at the footer's precision |
| Ordinary, top-p 0.9 | 14.3 / 14.3 | 14.3 / 14.3 | Unchanged negative control |

All twelve guarded processes and the immutable launcher exit zero without
stops. Rendered answers are byte-identical between arms in each scenario;
this comparison does not expose production chat token IDs. Sampling unit
tests separately compare token IDs directly. Minimum available system memory
was 5,642,047,488 bytes. Raw evidence and exact launcher are under
`build/sample-full/e2e/`. Reproduce after freezing a baseline with:

```sh
bash scripts/benchmark_sampling_full.sh BASELINE_DIRECTORY NEW_OUTPUT_DIRECTORY
```

This removes provably redundant work without claiming that sampling was the
main decode bottleneck or that MTP now beats ordinary decode. The isolated
sampler comparison must not be added arithmetically to the earlier MTP gain.
