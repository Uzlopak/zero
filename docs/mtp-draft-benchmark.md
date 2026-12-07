# MTP with one through seven additional draft tokens

The subsequent [adaptive DSpark/Q2 implementation](mtp-adaptive.md) now has
production selection and a completed QA200 decode pilot against the earlier
MTP-2/M4 control: +5.84% greedy and approximately +9.3% at temperature 0.7.
The useful measured configuration still caps drafting at two; extension through
seven remains available but did not win. Ordinary decode remains faster.
Those measurements exclude loading/prefill and do not replace the historical
results below or establish the full paired/corpus performance gate.

The later [llama.cpp Vulkan diagnostic](llama-mtp-vulkan.md) reproduces low
DSpark acceptance with the same QA200 prompt tokens and target checkpoint.
It is a separate implementation comparison, not a replacement for the
historical measurements below.

## Temperature in zero

The production chat CLI already exposes temperature through `--temp`, including
DSpark/MTP. Its default is 0.7; explicit `--temp 0` selects greedy decoding.
The older `--prompt` MTP benchmark path below is greedy and is not the path to
use for a temperature experiment. For example:

```sh
./build/zero --conversation --model MODEL.gguf --temp 0.7 --top-p 1 --seed 42 \
  --predict 64 --mtp DRAFT.safetensors --mtp-drafts 7
```

Temperature controls target-token sampling; the recurrent DSpark proposal
head continues to select greedy draft tokens. Sampling therefore need not
increase draft acceptance. Matching seeds across speculative and ordinary
runs does not require identical generated sequences: verification batches
can consume different numbers of RNG draws. Compare acceptance and actual
throughput without using token identity as a sampling acceptance rule.

A local QA200 chat diagnostic with explicit T=0.7, top-p=1, seed=42 and
64 output tokens observed the following footer values (rounded by the CLI):

| Mode | Decode tokens/s | Accepted drafts per round |
| --- | ---: | ---: |
| Ordinary | 14.1 | — |
| Three drafts | 10.0 | 1.25 |
| Seven drafts | 7.4 | 1.38 |

All three fresh processes exit successfully at the requested token limit,
with 200 prompt tokens and final context position 263. This is one observation
per mode, without a powered comparison or a temperature-zero chat control.
It does not establish a temperature effect. It does show that T=0.7 does not
make MTP faster than ordinary decode in these runs. Exact acceptance counts
are not exposed by this chat footer and are not inferred from its averages.

The diagnostic uses `ZERO_MOE_DECODE_XMX=0`, route/pack disabled and
`ZERO_Q8_HEAD_INT8=1`; serial M1 remains vector. Both GPU locks and the memory
guard are used, with no guard stops and at least 5,441,200,128 bytes available.
No source change was needed. Local logs, outputs, guard records and the exact
launcher are in `build/zero-temperature07/`; executable SHA256 is
`779fa6be9a6e445d178928c0e0dd1675f6022651051577d3e2091aabc999d387`.

A subsequent T=0 run uses the same executable, chat input, top-p=1, seed=42,
64-token limit, context 1024 and kernel flags. Rounded footer comparison:

| Mode | T=0.7 tokens/s | T=0 tokens/s | T=0 accepted drafts/round |
| --- | ---: | ---: | ---: |
| Ordinary | 14.1 | 14.3 | — |
| Three drafts | 10.0 | 10.2 | 1.21 |
| Seven drafts | 7.4 | 7.5 | 1.38 |

The acceptance average in the chat footer counts rounds with nonempty
proposals, excluding a final single-token step. It must not be equated to an
acceptance fraction or compared directly with an all-round average. All T=0
outputs are byte-identical across modes; the T=0.7 ordinary output differs
from T=0, confirming that the setting changes token selection. The T=0
processes exit successfully without guard stops. Evidence is retained in
`build/zero-temperature0/`. These sequential single observations do not
establish a performance difference between temperatures. MTP remains slower
than ordinary decode at both settings on this prompt.

The sweep below records the historical FP16-folded Markov head. That path has
since been removed from production; see the unfolded-head follow-up below and
[correctness notes](inkling-model-correctness.md#dspark-configuration-and-unfolded-markov-head).
Historical measurements remain intact for comparison.

On Arc 140T, MTP is slower than ordinary decode for this QA200 workload.
The best tested draft length is two: **10.649 tokens/s**, versus **13.262
tokens/s** averaged over the ordinary-decode anchors. The independent best-point
confirmation reports 10.626 tokens/s, with ordinary anchors 13.403 and 13.254.

| Additional draft tokens | Decode tokens/s | Accepted proposals | Accepted draft tokens/round |
| --- | ---: | ---: | ---: |
| 0, ordinary decode | 13.262 | — | — |
| 1 | 9.169 | 59.0% | 0.575 |
| 2 | 10.649 | 54.2% | 1.032 |
| 3 | 10.285 | 41.5% | 1.172 |
| 4 | 9.730 | 33.3% | 1.250 |
| 5 | 9.277 | 28.8% | 1.333 |
| 6 | 8.597 | 24.2% | 1.333 |
| 7 | 8.072 | 20.8% | 1.333 |

Every process produces the same 64 greedy token IDs. These are measurements
of one fixed prompt, not confidence intervals or a general quality-corpus result.

## Workload and timing

- Target: `Inkling-2-Mini-UD-Q4_K_XL.gguf`, with its NVFP4/Q8_0 experts;
  DSpark: `inkling-2-mini-dspark/mtp.safetensors` (607 MiB). No adjacent
  config.json exists; the loader reports using the released MTP configuration.
- Prompt: the exact contents of `prompts/qa200.txt`, 200 tokens including chat
  formatting. Generation limit is 64 tokens, of which 63 are timed decode steps;
  the initial token comes from prefill logits.
- All modes use the production CLI, greedy decoding, no per-kernel profiling,
  `ZERO_MOE_DECODE_XMX=2`, `ZERO_MOE_DECODE_XMX_WG=64`, and full target Top-8
  routing. Ordinary decode explicitly selects `--no-speculative` rather than
  the CLI's default n-gram draft mode.
- MTP uses the existing eight-row verifier with one through seven active draft
  proposals. This is not a new specialized M2 verifier. Ordinary decode uses
  packed prefill; MTP uses its existing verifier-compatible prefill path. Load,
  prefill and the MTP setup warmup are outside decode timing.
- The CLI's decode timer includes drafting, target verification, selection and
  state reconciliation. It excludes token detokenization outside that timer;
  buffered output may be flushed by submission callbacks. Reported speed is
  actual emitted decode tokens divided by this interval, not a projection from
  median draft/verify times.
- Sweep order: 0,1,2,3,4,5,6,7,0 in separate processes. Best-point confirmation:
  0,2,0. A frozen executable and SPIR-V snapshot prevents shader variants from
  changing across modes. GPU work uses the cooperative locks, at least 4 GiB
  available memory and at most 180 seconds per model process. All twelve model
  processes finish successfully without guard stops.

With two drafts, mean draft/verify times are 29.046/161.788 ms per round,
delivering 2.032 tokens per round on average. With seven drafts, they rise to
38.308/250.756 ms, while average output reaches only 2.333 tokens per round.
Additional proposed positions therefore add verification cost faster than
accepted output for this prompt. The benchmark does not isolate a specific
kernel as the cause of the verifier's scaling.

## Vector control and bottleneck audit

An additional balanced 0,7,0 block uses `ZERO_MOE_DECODE_XMX=0` with the
same frozen executable and shaders. Ordinary vector decode reaches 14.387 and
14.380 tokens/s; seven-draft MTP reaches 8.035 tokens/s. Its 64 output IDs
match both controls. Mean drafting/verification costs are 38.340/252.056 ms,
with 36 accepted proposals across 27 rounds (1.333 additional tokens/round).
This switch selects the M1 operator; both MTP configurations retain the same
existing M8 verifier, including its XMX paths. It does not isolate an M8 XMX
versus M8 vector comparison.

The seven-draft round costs approximately 290.4 ms and delivers 2.333 tokens:
about 124.5 ms/token, versus 69.5 ms/token for ordinary vector decode. These
are approximate cost calculations from reported means, not a substitute for
the CLI's actual emitted-token throughput. Even eliminating the drafter
entirely leaves approximately 108 ms/token in verification. At unchanged
acceptance, the combined round must fall below approximately 162 ms to match
the vector control; optimizing only drafting cannot achieve that. Conversely,
at the present round cost, roughly 3.18 additional accepted tokens/round would
be needed, versus the observed 1.33.

Separate `--profile-e2e` captures use 32 generated tokens and seven drafts,
with M1 XMX disabled. They are instrumented diagnostic runs and must not be
compared as unprofiled throughput acceptance results. The seven-draft capture
has 14 verifier submissions and 13 drafter submissions. Aggregate GPU times:

| Work | Aggregate GPU ms | ms / corresponding submission |
| --- | ---: | ---: |
| Target Gate/Up stage | 1390.603 | 99.329 |
| Target Down stage | 832.031 | 59.431 |
| Target attention projections kernel | 610.064 | 43.576 |
| Target LM-head kernel | 161.504 | 11.536 |
| Draft Markov scoring kernel | 175.742 | 13.519 |
| Draft LM-head kernel | 150.321 | 11.563 |

Stages and kernels in this table overlap and must not be added together.
The target capture includes both vector `moe_gate_up` (699.669 ms) and
`xmx gate and up` (678.874 ms), plus vector `moe_down` (138.710 ms) and
`xmx down` (647.765 ms). Dispatch counts alone do not quantify useful tile
work, fallback rate or hardware utilization. The report's modeled bandwidth
also does not measure DRAM traffic or prove a memory bottleneck.

The historical audit identified avoidable draft-head work: `MtpDrafter::record_draft`
projects all eight rows through the large output head for every requested
draft count. Markov sampling consumes only rows 1 through the requested
count. All eight backbone rows participate in bidirectional attention, so
shrinking the backbone is not an equivalent optimization. Restricting the
output-head work was a candidate for a test-first change. The unfolded-head
follow-up implements it by applying the head only to requested draft rows.

Two suspected correctness issues have not been established. The released
configuration matches the loader defaults. The Inkling-specific vLLM
speculator explicitly asserts `not self.sample_from_anchor`, so consuming
mask rows starting at one agrees with that reference, despite the generic
DSpark class describing an anchor-first mode. Numerical parity with the
upstream BF16 drafter remains open: the historical folded head used FP16 and a
quantized target output head, and the recurrence/selection has different
rounding boundaries. Matching final target IDs validates verification, not
draft predictions or their acceptance quality.

Raw vector controls are archived under `vector-seven/`, and the instrumented
captures under `profile-audit/` in the evidence directory. Reproduce the
vector controls with:

```sh
ZERO_MOE_DECODE_XMX=0 ./scripts/benchmark_mtp_drafts.sh --seven
```

## Memory

The sweep guard observes peak process RSS of approximately 290–315 MiB for
ordinary decode and 920–955 MiB for MTP. This is roughly 0.6 GiB additional
host RSS, not a measurement of total GPU allocations or VRAM. System available
memory stays above 5.27 GiB throughout the sweep. The twelve-byte flag-buffer
extension and the M1 kernel's register count do not establish an overall model
memory reduction.

## Reproduction and evidence

After the standard configure/build gates, from the repository root:

```sh
./scripts/benchmark_mtp_drafts.sh
./scripts/benchmark_mtp_drafts.sh --confirm
```

The script defaults to the model locations above; `ZERO_GGUF` and
`ZERO_MTP_WEIGHTS` override the weights. It preserves raw text, IDs, timings,
memory-guard records and binary/shader fingerprints under `build/mtp-draft-*`.
`ZERO_MTP_RUN_DIR` selects a new output directory; an existing destination is
rejected to preserve previous evidence. `ZERO_MTP_BUILD_DIR` selects an already
built executable/shader set before the script freezes it.
The maintained [evidence archive](../evidence/mtp-draft-sweep/README.md) contains
the measured CSVs and raw logs. Script syntax checks pass; the existing full
configure/build/CTest run reports 131 passes and one skip out of 132 tests.

These observations complement the [M1 XMX RFC](rfc-arc140t-xmx-decode.md).
Enabling MTP does not prove that the M1 XMX operator has closed its remaining
gap to vector decode, and this result does not enable MTP by default.

## Unfolded-head follow-up

The production drafter now projects the latent into the FP32 hidden vector
before applying the shared Q8_0 LM head. The FP16 folded matrix, clamp and
eight-row base-head computation are removed. Numerical tests and their limits
are recorded in the [correctness notes](inkling-model-correctness.md).

A fresh comparison uses the same QA200/64-token greedy workload, M1 vector
decode (`ZERO_MOE_DECODE_XMX=0`, route/pack disabled), fixed model files and
the maintained harness. Each version runs 0,3,7,0 in separate processes.
The previous binary already contains the routing-denominator correction;
the new version additionally contains the documented metadata/configuration
and warmup fixes. Those validation edge cases are absent from this checkpoint,
and the workload is greedy. This is a version comparison, not a pure isolated
kernel A/B or a statistically powered performance acceptance experiment.

| Workload | Before tokens/s | After tokens/s | Observed change |
| --- | ---: | ---: | ---: |
| Ordinary decode, first anchor | 14.512 | 14.532 | +0.14% |
| Three drafts | 10.407 | 10.249 | -1.52% |
| Seven drafts | 8.154 | 7.511 | -7.89% |
| Ordinary decode, final anchor | 14.605 | 14.598 | -0.05% |

| Requested drafts | Before draft ms/round | After draft ms/round | Before/after verify ms/round | Accepted/proposed, both versions |
| --- | ---: | ---: | ---: | ---: |
| 3 | 30.654 | 34.528 | 178.084 / 177.426 | 34 / 82 |
| 7 | 38.191 | 62.344 | 247.975 / 248.317 | 36 / 173 |

Both versions have the same acceptance histograms on this prompt. All eight
processes complete normally, produce 64 identical target IDs within and across
versions, and stay above 5.41 GB available system memory. This does not prove
that every rejected draft token agrees. Removing the fold does not improve
observed acceptance here. The direct head's repeated large projections cost
more drafting time, particularly at seven drafts; verification time is nearly
unchanged. This is a correctness correction with an observed performance cost,
not an MTP speedup. More representative prompts and repeated balanced pairs
would be needed for quality or statistically supported performance claims.

Peak process RSS is 897.2 → 906.4 MiB at three drafts and 901.3 → 906.5 MiB at
seven drafts. Process RSS therefore does not decrease in this measurement;
it must not be conflated with the weight-buffer allocation reduction below.

Reproduce after building, selecting unused output directories:

```sh
ZERO_MOE_DECODE_XMX=0 ZERO_MOE_DECODE_XMX_ROUTE_PACK=0 \
  ZERO_MTP_RUN_DIR=build/mtp-head-after \
  ./scripts/benchmark_mtp_drafts.sh --head-check
```

The measured comparison retains the before/after frozen binaries, shaders,
fingerprints, raw logs, token IDs, guard records and CSVs in
`build/mtp-head-before/` and `build/mtp-head-after/`. The before executable hash
is `6d996a62d3e59ba467b67252ec6b75d9f73e1f33e5bd82c3f114389274a014b9`;
the after hash is
`03dd6c869ddbebd77e504da64e6c38795ff95eba96433195e6ec0813770cdf9b`.

For vocab 201024, rank 256 and hidden width 2304, the removed FP16 folded
matrix occupies 102924288 bytes. Its FP32 replacement occupies 2359296 bytes:
95.90625 MiB less weight-buffer storage. This allocation calculation is separate
from process RSS and total device-memory usage.

## Opt-in Q8 INT8 verification head

The later `ZERO_Q8_HEAD_INT8=1` experiment replaces eligible M4/M8 target
heads with INT8 XMX, including GPU activation preparation and a guarded
reference fallback. Serial M1 draft heads remain vector. On a fresh QA200
comparison with 64 identical target IDs, two balanced process pairs per
configuration observed 10.1525 -> 10.2180 tokens/s at three drafts (+0.65%)
and 7.3975 -> 7.5175 at seven (+1.62%). Acceptance remained 34/82 and 36/173.
Ordinary M1 remained about 14.3 tokens/s, so MTP still did not beat ordinary
decode. These few process pairs do not establish default-path acceptance.
See [the batched Q8 head report](q8-int8-batch.md) for scope, tests, complete
head-operator measurements and retained raw evidence. The flag defaults off.

## DSpark suitability and an approximate break-even calculation

The Q8 production-graph experiment above permits a useful diagnostic separate
from kernel tuning. Use the INT8-enabled ordinary anchor, 14.384 tokens/s
(69.522 ms/token), and the means of its two INT8-enabled process observations
at each draft length:

| Requested drafts | Draft ms/round | Verify ms/round | Actual accepted drafts/round | Approximate accepted drafts/round needed to break even |
| ---: | ---: | ---: | ---: | ---: |
| 3 | 34.869 | 177.728 | 34/29 = 1.172 | 2.058 |
| 7 | 62.851 | 247.536 | 36/27 = 1.333 | 3.465 |

The approximation is `(draft_ms + verify_ms) / ordinary_ms_per_token - 1`.
A verified round emits its accepted proposals plus one target-selected token.
It holds current round costs fixed and omits other overhead; changing
acceptance can also change context positions, rollback costs and cache behavior.
It is a diagnostic threshold, not a prediction or a statistical bound. These
all-round averages differ from the chat footer's nonempty-proposal denominator.

At the observed acceptance, even setting drafting cost to zero leaves about
81.81 ms/token at three drafts and 106.09 ms/token at seven, from verification
alone. Both exceed the 69.52 ms ordinary anchor. Optimizing the draft head
alone therefore cannot reverse this particular result under the fixed-cost
approximation; acceptance and/or verification cost must also improve.

Low acceptance is reproduced by llama.cpp (34/82 at three drafts and 35/180
at seven). Together with the temperature experiment, this makes DSpark a poor
observed performance choice for this QA200 single-stream workload on Arc 140T.
It does not establish that the released model is generally unsuitable or
that zero's drafter numerics match the original implementation. That requires
multiple fixed prompts and a direct intermediate/proposal comparison. Target
quantization, drafter arithmetic and task mismatch remain hypotheses rather
than measured causes of rejection.

## Additional DSpark task diagnostics

Two later short-explanation workloads test whether QA200 alone explains the
low acceptance. These are fresh production `--prompt` runs with greedy
decoding, the same checkpoint and safetensors drafter, `ZERO_Q8_HEAD_INT8=1`,
ordinary MoE vector mode and route/pack disabled. Each arm emits 64 tokens
(63 timed decode steps); profiling is off. The generation limit can truncate
the requested explanation, so this is not a scored quality test.

| Prompt | Actual prompt tokens | Ordinary tokens/s | Three-draft tokens/s | Three-draft accepted/proposed | Seven-draft tokens/s | Seven-draft accepted/proposed |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `prompts/german97.txt` | 38 | 14.003 | 6.068 | 14/141 (9.93%) | 4.408 | 16/301 (5.32%) |
| English explanation | 33 | 13.999 | 8.926 | 29/96 (30.21%) | not run | not run |

The exact English user text is: “Explain in three short sentences how a
Mixture-of-Experts language model works.” It has no trailing newline. The
German file's historical numeric name is not its current formatted token count.
Within each prompt, all tested modes emit identical arrays of target token
IDs. Acceptance improves for this English example relative to its German
counterpart, but remains below QA200's three-draft 34/82 (41.46%). Both tasks
remain slower with MTP. This supports workload-dependent acceptance and shows
that the QA200 result is not the only failure to obtain a speedup. Two tasks
and one process per configuration do not establish a general language effect,
represent a full evaluation corpus or prove original drafter parity.

A later [cross-task llama.cpp check](llama-mtp-vulkan.md#cross-task-target-path-differences)
also observes low acceptance, but detects different target continuations.
Those counters are therefore not identical-trajectory comparisons. A
common-prefix FP64 check validates zero's Q8 M1 head on the first differing
step; changing llama.cpp's MMVQ dispatch removes one early target-ranking
difference. Other arithmetic probes do not establish full parity. Do not
treat these cross-engine runs as proof that the original DSpark model is
at fault or that zero matches every original intermediate value.

All five processes exit successfully without memory-guard stops. Local raw
logs, outputs, token IDs, model/executable fingerprints and exact launchers
are retained under `build/mtp-suitability-german97/` and
`build/mtp-suitability-english/`. The executable remains SHA256
`779fa6be9a6e445d178928c0e0dd1675f6022651051577d3e2091aabc999d387`.
No kernel or dispatch defaults change as a result of these diagnostics.

## Opt-in four-row target verifier for short DSpark rollouts

The target verifier can now use four rows when only one to three draft tokens
are requested. This is independent of the DSpark backbone: its bidirectional
eight-row block remains intact. Both production CLIs expose
`--mtp-verify-width 4`; the default remains eight. Width must be four or eight
and exceed the requested draft count. Invalid combinations fail before GPU
initialization. For example:

```sh
./build/zero --conversation --model MODEL.gguf --temp 0 --top-p 1 --seed 42 \
  --mtp DRAFT.safetensors --mtp-drafts 3 --mtp-verify-width 4
```

Tests first reproduced the API rejection of a valid four-row/three-draft
request, then the missing CLI selection. The minimal implementation relaxes
the runner's eight-row restriction and forwards the explicit CLI width to
the existing verifier construction. Tests cover one/two/three draft prefixes,
serial target-token agreement, context rewinds, reproducible sampled chat and
RNG reset at width four, all sampled output rows, and invalid width/count
combinations. Root configure/build/CTest completes with 160 tests passed and
one runtime-validation test skipped (161 registered). Evidence is in
`build/mtp-m4-verifier/{configure,build-expanded,ctest}.log`, alongside the
initial red and focused green logs.

An unprofiled production-graph pilot runs QA200, 64 greedy target tokens,
three drafts, ordinary vector MoE and `ZERO_Q8_HEAD_INT8=1`, in balanced
eight/four/four/eight process order. Width is the only requested dispatch
setting that changes. The model logs confirm `verification_width=4` for both
candidate processes. An ordinary anchor precedes the comparison.

| Target verifier rows | Decode tokens/s, two processes | Mean tokens/s | Mean draft ms/round | Mean verify ms/round |
| ---: | --- | ---: | ---: | ---: |
| 8 | 10.176, 10.138 | 10.1570 | 34.959 | 178.924 |
| 4 | 11.198, 11.187 | 11.1925 | 34.972 | 159.124 |

Observed MTP throughput improves by 10.19%; paired candidate/control decode
latency ratios are 0.90873 and 0.90623. All four MTP processes retain exactly
34/82 accepted proposals, 29 rounds and the same acceptance histogram. Their
64 target IDs match the ordinary anchor, which runs at 14.361 tokens/s.
Thus this change reduces verification cost without improving draft agreement;
MTP still loses to ordinary decode. Two process pairs are a selection pilot,
not the RFC's larger acceptance and confirmation protocol. This does not
close the original complete-model XMX objective or justify a new default.

No shader source changes: all 268 frozen SPIR-V files compare byte-identical
between the two snapshots. Baseline executable SHA256 is
`779fa6be9a6e445d178928c0e0dd1675f6022651051577d3e2091aabc999d387`;
candidate is
`a3aa116de99c8c728ee69456844e81849182ea550664ecdf706c93939d34b283`.
Exact launchers, frozen snapshots, logs, token IDs and guard records are in
`build/mtp-m4-verifier/`. No commit was created.

Secondary four-row runs produce 6.633 tokens/s on the German explanation
(earlier eight-row run: 6.068) and 9.802 on the English explanation (earlier:
8.926). Their 64 target IDs and acceptance counts remain unchanged: 14/141
and 29/96. These secondary timings are not paired comparisons; they support
correctness on these trajectories and give exploratory performance evidence.
All seven production processes, including the ordinary anchor, finish normally
without guard stops. Both the focused and full test suites are separate from
these timing runs.

### One- and two-draft follow-up

The same frozen candidate executable then measures explicit verifier widths
eight and four at one/two requested drafts. The order is
`1:8, 1:4, 2:4, 2:8, 2:8, 2:4, 1:4, 1:8` (drafts:width), giving two
observations per setting in balanced order. This isolates graph width within
one executable; prompt, weights, Q8/MoE flags and timing boundary stay fixed.

| Requested drafts | Width 8 tokens/s, mean | Width 4 tokens/s, mean | Observed throughput change | Accepted/proposed, both widths |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 9.8710 | 11.1775 | +13.24% | 23/39 |
| 2 | 10.8195 | 12.0540 | +11.41% | 32/59 |

One-draft width-four observations are 11.190 and 11.165 tokens/s; two-draft
observations are 11.938 and 12.170. Every process produces the same 64 target
IDs as the earlier ordinary anchor. One-draft runs retain 40 rounds and
two-draft runs retain 31, with identical acceptance histograms across widths.
All eight processes complete normally without guard stops; minimum available
memory is 5,828,653,056 bytes. Per-process logs, IDs, guards, exact launcher
`run-short.sh` and extracted `short.csv` are in `build/mtp-m4-verifier/`.

Two drafts with width four are now the best observed short-rollout setting
on QA200, but remain about 16.06% below the earlier 14.361 tokens/s ordinary
anchor. These two observations per setting do not supply a confidence interval
or a default-selection acceptance result. No additional code changes follow
this diagnostic, and the original complete-model objective remains open.
