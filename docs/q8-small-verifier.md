# Small-window Q8_0 MoE XMX

Eligible M8 target verifiers now automatically use the existing packed Q8_0
MoE XMX shaders with token-indexed activation storage. M4 production verifiers
retain vector Gate/Up and Down: their end-to-end trials did not establish a win.
M1 retains its previous selection. No additional production opt-in is required.
This change improves the seven-draft pilot; ordinary decode remains faster.

## Arithmetic and resource contracts

The coefficients remain signed INT8 in Q8_0 storage and convert exactly to FP16.
The MoE calculation uses FP16 × FP16 DPAS with FP32 accumulation, three FP16
activation planes, original K32 scales and inline FP32 repair. It is distinct
from the INT8-activation LM-head path. Resource probes retain the reference
layout when subgroup 8, the accumulator mapping or the required zero-spill
specializations are unavailable. The register acceptance budget is 64 GRFs;
this is not a hardware occupancy measurement.

Token input stores each activation once, rather than once per padded expert
job: `3*M*H` binary16 values. At H2304 this is 55,296 bytes for M4 and 110,592
for M8, versus 3,538,944 and 7,077,888 bytes in the first canonical packed
candidate. This 64-fold reduction concerns that activation allocation, not
total engine memory relative to the original vector baseline. Q8 layers share
one workspace per graph; weights are not expanded into a second model copy.
The low-level packed M4 scratch API remains tested for other callers.

## Tests before implementation

The small packed Q8 test first failed on the previous scalar-only selection.
The token-input API test first failed to compile before that API existed.
The independent raw-Q8 CPU oracle covers active/inactive rows, tiny-value
repair, replay and shared ownership. Token-layout tests compare canonical and
token packing, including guards and all supported active tails. A cancellation
oracle isolates the low activation plane and distinct K32 scales. Production
verifier tests assert the selected Q8 shaders: eight scalar Gate/Down jobs in
the final four blocks at M4, versus 24 packed jobs at M8, with subgroup 8,
register-budget checks and zero spills/fills.

The retained implementation passed the repository configure/build/CTest gates:
171 registered tests, 170 passed and the unavailable runtime-validation test
skipped. Final CTest time was 68.62 seconds.

## End-to-end evidence

The frozen control was captured before these changes at the 60f1ced checkpoint.
Both arms use the same target, drafter, QA200 prompt and 64-token limit, fixed
seven drafts/M8 verification, greedy sampling, adaptive control and head proxy
disabled, and the same INT8 head setting. Runs hold both repository GPU locks,
use the same 180-second/4-GiB guard, and run without profiler collection.
The balanced process order is control/candidate/candidate/control.

| Retained confirmation | First process | Second process | Mean |
| --- | ---: | ---: | ---: |
| Control decode tok/s | 7.193 | 7.039 | 7.116 |
| Candidate decode tok/s | 7.482 | 7.301 | 7.392 |
| Control matched verification ms | 265.503 | 271.710 | 268.607 |
| Candidate matched verification ms | 253.242 | 259.163 | 256.203 |

Mean emitted-token throughput improves **3.87%**, and matched verification
latency falls 4.62%. All four processes emitted identical 64-token ID sequences,
with 173 proposed and 36 accepted drafts over 27 rounds. The confirmation had
no device loss. This is a one-prompt pilot with two processes per arm, not a
corpus result, statistical acceptance interval or improvement over MTP-2/M4.

Earlier experiments are retained rather than pooled into this result:

| Variant | Control tok/s | Candidate tok/s | Interpretation |
| --- | --- | --- | --- |
| Canonical M4, two drafts | 12.625 / 12.461 | 12.385 / 12.672 | No established win |
| Token-input M4, two drafts | 12.649 / 12.048 | 12.090 / 12.158 | Retain vector M4 |
| Canonical M8, seven drafts | 7.619 / 6.808 | 7.895 / 7.925 | Large control drift; inconclusive |
| Token-input M8 pilot | 6.835 / 6.985 | 7.093 / 7.207 | +3.47% mean pilot |

Temperature-0.7/seed-42 M4 trials also matched rendered outputs, with noisy
throughput and no demonstrated M4 gain.

Actual target graph captures confirm that two active rows/capacity M4 retain
the identical workload ID and graph ID (1029 dispatches, 856 API barriers).
The retained eight-row graph selects packed Q8 and has 1053 dispatches and
880 API barriers. Thus this Q8 change **adds** dispatch boundaries; its pilot
benefit does not establish a reduction in barriers or memory stalls.
The fresh captures use timestamps only, without cache/OA counters. Historical
stall percentages must not be presented as measurements of this candidate.

## Rejected tiny-tile experiment

A separate experiment combined three activation planes into six matrix rows.
Numerical tests and full gates passed; synthetic tiny Gate/Down registers fell
from 52/49 to 42/43, without a clear additional single-expert win. One later
full-model process failed during M8 prefill at context 152..160 with
VK_ERROR_DEVICE_LOST. The kernel reported an Engine memory CAT error and reset.
Available host memory remained above 7.4 GB and the guard did not kill the run.
The causal link is unknown. That incomplete comparison is not a gain result.
The experimental shader was removed before the successful confirmation above;
the independent cancellation regression remains.

## Reproduction and limits

`src/moe_q8_window_bench.cpp` is a maintained manual operator benchmark, outside
CTest. It uses production recording/submission, original Q8 CPU spot checks,
full GPU parity and output guards, 24 balanced rounds per case, and synthetic
H2304/I1152, sixteen-expert Top8 fixtures. Build and run with:

```sh
cmake -S . -B build
cmake --build build --parallel
ctest --test-dir build --output-on-failure
flock /tmp/zero-gpu-benchmark.lock \
  flock /tmp/zero-arc140t-gpu-$UID.lock ./build/moe_q8_window_bench
```

Synthetic shared-expert cases substantially favor XMX; disjoint one/two-token
expert jobs can regress. These warm operator numbers are not model throughput.
For model comparisons freeze each arm's executable and SPIR-V, then run each
from its own root with the same fixtures and environment:

```sh
ZERO_MTP_ADAPTIVE=0 ZERO_MTP_HEAD_PROXY=0 ZERO_Q8_HEAD_INT8=1 \
./build/zero --gguf "$MODEL" --mtp "$MTP" --prompt "$(cat prompts/qa200.txt)" \
  --mtp-drafts 7 --mtp-verify-width 8 --max-tokens 64 \
  --no-prefill-fallback --trace-token-ids
```

Use both GPU locks and `scripts/benchmark_gpu_guard.sh`; run graph capture and
profiling separately. Raw logs, frozen source/binary manifests and captures are
ignored under `build/q8-window/{initial,token-packing,selected,retained}`;
they are local evidence, not clean-checkout dependencies. Maintained tests,
benchmark sources and this report preserve the contracts and conclusions.
