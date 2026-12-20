# Joint decoding on Arc 140T

The baseline is the [packed decode checkpoint](decode-performance.md) at
`e8f80ab`. The two-sequence scheduler grouped work, but the resident packed
NVFP4 runner executed each sequence separately. The candidate runs the
packed projections and expert layers once across the live rows. Attention,
DeltaNet, PLE history, draft taps and acceptance remain sequence-specific.
The runner now reports whether a successful call actually shared a target
pass. Earlier counts of grouped requests cannot establish GPU sharing.

## Measurements

Qwen4-35B-A3B UD-IQ4_XS ran with the BF16 engram, NVFP4 KV and FP32
recurrent state on Intel Arc 140T via Level Zero. Both arms used GCC 15.2
Release and the same 167 kernel binaries. The baseline executable had
SHA-256 prefix `1cc2a1a43497` and the candidate `ebe832c636ac`.
The baseline binary was built before the checkpoint commit and reports
`57f9afc` with working tree `627d2703ee61`.

For each workload, launch order was baseline, candidate, candidate,
baseline. Each launch measured two repetitions after warmup. The table
gives medians and ranges in tokens/s from four [samples](joint-samples.csv)
per arm. The two-request rows include prompt processing and generation
through the last completion. Each request had 88 input tokens and 32 output
tokens. The fixed-input rows measure one sequence at a time.

| Workload | Baseline tokens/s | Candidate tokens/s | Median change |
| --- | ---: | ---: | ---: |
| Plain, two requests | 16.79 (16.56–16.86) | 19.28 (18.87–19.82) | +14.9% |
| MTP, two requests | 16.69 (16.45–16.83) | 17.69 (14.95–18.40) | +6.0% |
| PP512 | 655.13 (627.36–670.74) | 648.89 (623.27–656.72) | −1.0% |
| TG128 | 22.55 (22.22–22.73) | 22.62 (22.54–22.81) | +0.3% |

For each adjacent launch pair, divide the baseline median wall time by
the candidate median wall time. Plain generation improved in both pairs.
MTP varied from −1.1% to +6.2% by pair. Only plain generation cleared a 2% improvement
in both pairs. The fixed-input controls show no consistent change.
All requests generated identical token IDs across both builds and modes.
Every MTP repetition accepted 18/30, 6/14 and 2/6 proposals by position.
The candidate recorded 24–27 shared passes per plain repetition and 10–13
with MTP. The CSV omits the baseline's unreliable shared-pass counts.

The standard 4 GiB memory guard stopped a preliminary 256-position run.
Both generation arms used 128 positions and a local benchmark guard that
monitored `MemAvailable + GPUReclaim` every 250 ms. It stopped jobs below
2 GiB immediately or below 2.5 GiB for three samples. Engine limits and
the repository guard are unchanged. These measurements cover short prompts.

Run the following commands with the matching executable and kernel
directory for each arm. Set `MODEL` and `PLE` as in the
[run guide](../README.md#run-qwen4), using the BF16 engram.

```bash
args=(-m "$MODEL" --ple "$PLE" -ctk nvfp4 -ctv nvfp4 --seed 42 -o json)
for mode in plain mtp; do
  ./build/zero bench --generate "${args[@]}" --parallel 2 --modes "$mode" \
    --prompt-file prompts/bench-prose.txt -c 128 -n 32 --warmups 1 -r 2
done
./build/zero bench "${args[@]}" -p 512 -n 128 --repeat-penalty 1.1 --repeat-last-n 64 -r 2
```

## Correctness

The [joint check](../src/runner/joint_check.cpp) compares two distinct
prompts against independent decoding with identical seeds. It checks all
24 output IDs per sequence, then feeds the last token and compares every
byte of the next FP32 logit vector. Each check covers greedy, sampled and
mixed-temperature pairs. `--short` uses 128 positions and lowers the
test indexer cutoff to 64 so a sparse and a dense request share a pass.
The benchmark uses the normal model cutoff. A separate profile confirmed
that the shared pass dispatched `q8_xmx_verify`. The unprofiled check with
4,096 positions used prompts of 2,050 and 1,201 tokens to cross the model's
normal sparse attention threshold. All three temperature pairs matched
bit for bit on both the short and long checks.

```bash
cmake --build build --parallel 4 --target qwen4_joint_check
./build/qwen4_joint_check "$MODEL" "$PLE" build/ze --nvfp4
check=(./build/qwen4_joint_check "$MODEL" "$PLE" build/ze --nvfp4 --short)
"${check[@]}" --profile-joint --grammar --penalties
"${check[@]}" --mtp --grammar --penalties
"${check[@]}" --stream --penalties
```

The short DFlash2 check (`--dflash2 DIR`) used at most three proposals
per sequence. All three temperature pairs matched across two processes.
Memory pressure stopped the combined run after the greedy and sampled
pairs. A copy of the check restricted to the mixed pair passed separately,
linked against the same libraries. These correctness runs used
`MALLOC_ARENA_MAX=2` and a 2.25 GiB sustained guard with the same 2 GiB
hard stop. The seven-draft configuration did not fit the test budget.

In a separate two-sequence MTP diagnostic with `--spec-synth-rates 1,0,0`
and `-n 16`, each of two repetitions accepted 16/16, 0/16 and 0/16.
Synthetic acceptance checks the harness and says nothing about answer quality.

## Disk-backed experts

A two-sequence `--fit-dry-run` with 2,048 positions per sequence,
`--cache-ram 0` and `--fit-target 4096` selected 167 shared slots per
layer with 23,161 MiB available. This is a placement estimate.

The streamed check uses eight slots per layer to exercise eviction and
overflow with two sequences. For throughput, the candidate ran the same
prose fixture with 64 slots per layer. Median aggregate throughput was
7.55 tokens/s for one request and 8.73 for two. All nine measured requests
returned identical 32-token sequences. The two-request samples recorded
24, 30 and 25 shared passes. The baseline only supported one sequence
with disk-backed experts, so these numbers compare concurrency levels
within the candidate.

```bash
./build/zero bench --generate "${args[@]}" --parallel 1,2 --modes plain \
  --prompt-file prompts/bench-prose.txt -c 128 -n 32 --warmups 1 \
  --expert-cache-max-slots 64 -r 3
```

A live server with two slots, 512 positions, 64 experts per layer and
RAM and disk prompt caching enabled processed a 321-token cold prompt.
While slot 0 was busy repeating it, slot 1 reused 320 tokens and returned
the same eight-token completion as the cold request. The server reported
eight shared passes and 16 participating sequences.

## Paired MTP proposals

The [recorder](../src/speculation/propose_joint.cpp) pairs ready screened
MTP chains within a joint target pass. It submits one command list per pair,
in draft-depth order. Each chain computes its own block, packs its head
activation and retains its own KV. At a shared depth the
[SIMD8 screen](../shaders/qwen4/speculation/screen_pair/.text.screen_pair.asm)
loads each tile once and applies the same two complementary integer dots
to both activations with `dpas.8x2`. Each slot keeps the original FP32
accumulation order, greedy choice, exact Q6_K rescore and adaptive threshold.
A stopped chain leaves its scores untouched. With both gates closed, the
screen exits before reading weights. A longer chain uses the one-row
screen past its peer's cap.

The cache holds up to eight recordings per model group, keyed by both
sequences and their draft caps. Reversing the same pair can reuse a
recording. Rebinding or destroying either slot removes it. Siblings
share the immutable screen codes and steps even when generating alone.
For 248,320 rows of width 2,048 this saves 158,924,800 device bytes
(151.6 MiB) per additional slot. Activations and scores stay private.

### Arc 140T results

With resident Qwen4-35B-A3B UD-IQ4_XS, BF16 engram, NVFP4 KV and three
drafts per slot, two simultaneous 64-token completions gained **8.8%**
in aggregate throughput. The same generation harness, prompt scheduling,
screen weight allocation and kernel directory were used for both arms.
The control linked the serial proposal loop from `97e2b4d` in
`src/runner/joint.cpp` against the current runner. Launch order was
control, paired, paired, control. Each launch had one warmup and three
measured repetitions. Rates include prompt processing and generation.

| Metric across six repetitions | Serial proposals | Paired proposals |
|---|---:|---:|
| Total output tokens / total wall seconds | 32.99 tok/s | 35.90 tok/s |
| Median repetition | 33.35 tok/s | 36.18 tok/s |
| Repetition range | 30.15–35.31 tok/s | 34.12–36.71 tok/s |
| Mean first-token latency | 446 ms | 445 ms |
| Accepted / offered | 360 / 636 | 360 / 636 |

Every request matched its control's output IDs, finish reason and per-depth
acceptance counts. Each wave used one paired prefill. The separate
fixed-input `--draft` controls measured 624.2 vs 636.5 prompt tokens/s
and 22.69 vs 22.64 generated tokens/s. Fixed inputs exercise MTP cache
maintenance only. The isolated screen took 4.59 ms for two serial calls
and 2.35 ms for the pair, with identical score bits. The compiler's
paired DP4A version took 2.39 ms. Sharing the weight read accounts for
most of the gain.

### Reproduce

Use the same model paths and kernel directory for both executables.
Inspect `samples[].requests[].token_ids`, `accepted_at` and `proposed_at`
along with throughput. Use a fresh output directory for each trace.

```bash
cmake --build build --parallel 4 --target zero ze_screen_bench qwen4_joint_check qwen4_parallel_trace
export ZERO_KERNELS="$PWD/build/ze"
args=(-m "$MODEL" --ple "$PLE" -ctk nvfp4 -ctv nvfp4 --expert-cache-max-slots 0 --seed 42 -o json)
./build/zero bench --generate "${args[@]}" --parallel 2 --modes mtp \
  --prompt-file prompts/bench-prose.txt -c 256 -n 64 --warmups 1 -r 3
./build/zero bench "${args[@]}" --draft -p 512 -n 32 -r 3
./build/ze_screen_bench build/ze build/ze 248320 2048 --pair
./build/qwen4_joint_check "$MODEL" "$PLE" build/ze --mtp --nvfp4 --short --profile-joint --penalties
./build/qwen4_parallel_trace "$MODEL" "$PLE" build/mtp-trace \
  --independent --context 4096 --tokens 96 --mtp
```

The independent API trace used different prompts and compared its two
answers against an unprofiled pass. The original and paired runs emitted
the same answers, accepting 64/94, 24/55 and 4/19 drafts by depth.
The profiled graph shows `screen pair` between the two activation packs
and the private rescoring paths. Profiled durations are diagnostic.
