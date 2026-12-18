# RAM checkpoint reuse on Arc 140T

A request can reuse an immutable prompt checkpoint from a busy sibling
without configuring a disk prompt cache. Each slot still has private live
state. The [checkpoint index](../src/runner/checkpoints.cpp) holds weak
references and checks both model identity and the exact token prefix.
The [cache guide](disk-cache.md) explains the limits and metrics.

## Resident and streamed output parity

The original streamed run used a different decode path from the resident
run. For the second prompt of repetition 4, the 320-token prefill matched
bit for bit. The first decode step changed logits, and the fourth output
token was 16 instead of 17. Both modes now use the same packed NVFP4
projections. Streaming still loads only the selected experts into the
bounded cache.

After the fix, all 360 output IDs and 90 cache lengths matched between
modes and against the original resident reference. The real-model
`expert_cache_check --nvfp4` compared 20 complete FP32 logit vectors and
selections against resident execution at both 8 and 64 expert slots per
layer. Every bit matched. Streamed joint decoding at 8 slots also matched
independent decoding for greedy, sampled and mixed-temperature pairs,
both with and without MTP.

## Resident performance after the parity fix

All experts were loaded into unified RAM before timing. The table gives
median TTFT in milliseconds per request for five waves on the corrected
build (SHA-256 prefix `249124bba6f9`). See the `packed-resident` rows in
the [TTFT samples](ram-ttft-samples.csv). Each request had a 512-position
context and no disk prompt cache.

| Concurrent requests | Cold | Same slot | Different slot |
| ---: | ---: | ---: | ---: |
| 2 | 1,002 | 87 | 77 |
| 4 | 1,823 | 170 | 155 |

### Resident throughput

Four pairs of unprofiled `zero bench` launches compared the binaries
before (`6ddd06a39199`) and after (`5ec36be5d48e`) the parity fix.
Each binary went first twice. Each launch measured three repetitions
using the same kernels, fixed inputs, seed and repeat penalty. All eight
JSON records reported `runtime.max_expert_cache_slots_per_layer` equal
to 0 and `runtime.expert_cache_file` equal to null. See the
`resident-parity-before` and `resident-parity-after` rows in the
[control samples](ram-control-samples.csv).

| Workload | Before, median tokens/s | After, median tokens/s | Change |
| --- | ---: | ---: | ---: |
| PP128 | 456.70 | 440.37 | −3.57% |
| TG32 | 22.51 | 22.63 | +0.50% |

The table pools 12 samples per build. Comparing the medians within each
launch pair, PP128 changed by +0.20%, −5.76%, −0.33% and −0.27%. TG32
changed by −1.08%, +2.68%, +2.85% and −1.26%. The runs do not establish
a repeatable slowdown of the size suggested by the pooled PP128 result.

The default memory guard interrupted an initial load. That attempt was
excluded. All eight completed launches used the same local guard, which
monitored `MemAvailable + GPUReclaim` every 250 ms and stopped below
2 GiB immediately or below 2.5 GiB for three consecutive samples. The
minimum observed across completed launches was 4.36 GiB.

The parity fix changed which graph runs when streaming experts. Both
resident builds already selected the packed NVFP4 graph. The single-slot
controls measure prefill and generation separately from checkpoint reuse.

The remaining sections include historical measurements. Only runs with
all experts resident qualify for performance comparisons.

## All experts resident in RAM

On `d8774de` with P1 applied, the server kept all experts resident and
used no disk prompt cache. The table shows median milliseconds to first
token and the observed range across five measured waves per condition.
The [individual samples](ram-ttft-samples.csv) are marked `resident`.

| Concurrent requests | Cold | Same slot | Different slot |
| ---: | ---: | ---: | ---: |
| 2 | 1,097 (685–1,628) | 91 (54–189) | 93 (55–147) |
| 4 | 2,098 (670–3,535) | 173 (63–296) | 152 (65–343) |

Cross-slot reuse cut median TTFT by 91.5% and 92.8% relative to cold
prefill. Same-slot and cross-slot times overlap. Compared with the
[streamed run on the same revision](#recheck-after-the-image-input-merge),
resident cold medians were 61% and 58% lower. Both modes use the same
321-token fixture, 512 positions per slot and 2,048 MiB checkpoint budget.
The resident backend reported zero streaming slots per layer.

All 30 cold requests reported zero reused tokens. All 60 warm requests
reused 320 tokens and matched all four output IDs from their resident
cold run. The separate resident RAM check compared both restore paths
with uninterrupted execution at temperatures 0 and 0.7. Each matched
eight token IDs and nine complete FP32 logit vectors bit for bit. The
short resident joint check also matched independent decoding for greedy,
sampled and mixed-temperature pairs.

The four-slot `--resident --stress` run repeated the fourth fixture for
180 warm waves. All 720 warm requests matched the original resident cold
outputs and restored exactly 320 tokens.

Before the parity fix, resident and streamed decoding differed on one prompt. In repetition 4,
prompt index 1, the fourth output was ID 17 with resident experts and ID
16 with streaming. This occurred in all three conditions at both concurrency
levels, so 354 of 360 token IDs matched across modes. The resident path
uses packed NVFP4 decode arithmetic. The same difference was present in
the original two-slot resident build before the memory changes.

### Fitting four slots on Arc 140T

The original four-slot launch hit the memory guard during setup. Paged
NVFP4 prefill now records all layers together when expert activity capture
is off, keeping separate expert counts for profiling. Packed joint graphs
grow private scratch in 8 MiB blocks because they already borrow prefill
activations. The two-slot output IDs were unchanged. The final benchmark
executable's SHA-256 prefix was `ffce7df354f2`.

The resident runs used the local P0 guard. It samples `MemAvailable` plus
`GPUReclaim` every 250 ms and stops below 2 GiB immediately or below
2.25 GiB for three consecutive samples. The minimum was 4.84 GiB with
two slots and 2.67 GiB with four. The repository's default benchmark
guard stops below 4 GiB of `MemAvailable`. Interrupted attempts were
excluded. Use `--resident` on the TTFT benchmark and omit `--stream`
from the model checks in the [reproduction steps](#reproduce).

## Historical streamed TTFT measurements

The table gives median milliseconds per request, followed by the observed
range. Each row represents five synchronized waves per condition. See the
[individual samples](ram-ttft-samples.csv) for every slot and output token.

| Concurrent requests | Cold | Same slot | Different slot |
| ---: | ---: | ---: | ---: |
| 2 | 2,915 (1,817–4,095) | 85 (50–183) | 92 (52–146) |
| 4 | 5,160 (1,863–9,050) | 219 (61–576) | 205 (65–420) |

Every cold request reused zero tokens. Both repeat paths reused 320 of
321 tokens and returned the same four output IDs as the cold request.
The two warm paths have overlapping latency ranges. Slot scheduling and
the number of other requests still processing prompts affect each sample.

On the pre-change build, the rotated requests missed every time. Their
median TTFT was 2,806 ms with two requests and 5,494 ms with four. The
median fell by 96.7% and 96.3% respectively. The corresponding baseline
cold medians were 2,917 and 5,622 ms. Same-slot medians were 88 and 199 ms.
All output IDs matched across builds. These measurements establish the
benefit of avoiding a repeated prefill on this fixture. They provide no
clear evidence of a change to cold or same-slot performance.

## Method

The [opt-in benchmark](../src/bench/cache_ttft.cpp) uses the serving
backend, scheduler and session code with fixed slot assignments. A barrier
releases two or four workers together. Each worker records the time from
that release to the first token delivered to its sink. The interval includes
scheduling, checkpoint lookup, restore or capture, prompt evaluation and
token selection. It excludes model load, tokenization and HTTP transport.

Each wave starts with a distinct 321-token input per slot. The first token
identifies the repetition and original slot. The other 320 IDs follow a
fixed pattern. After the cold wave, the same prompts run on the original
slots and rotated by one slot. Their order alternates by repetition.
One full triplet warms up the engine before the five measured triplets.
The benchmark checks every cache length and output before reporting it.

The model was Qwen4-35B-A3B UD-IQ4_XS with BF16 engram, NVFP4 KV, 512
positions per slot, greedy selection, seed 42 and no drafting. Each process
used a 2,048 MiB RAM checkpoint budget divided equally, at most two
checkpoints per slot, and no prompt cache directory or file. The separate
expert weight cache used 64 slots per layer. These results cover this
streamed-expert configuration on Intel Arc 140T with Level Zero.

The baseline was `11c407f` with the benchmark target added. Its
`--baseline` flag expects a miss on every rotated request. The frozen
baseline and candidate executables had SHA-256 prefixes `1c2b0cedaf8a`
and `022bd3384cf0`. Both ran unprofiled with the same kernel binaries.
The two-slot baseline ran first, followed by the two-slot candidate,
four-slot candidate and four-slot baseline. Only complete runs that passed
the 4 GiB guard were used. Interrupted four-slot launches were discarded.

## Recheck after the image-input merge

The first four-request run on `d8774de` with P1 stopped with
`invalid joint selected token` during the fourth repetition's same-slot
wave. Two retries passed. Repeating the fourth fixture reproduced the
failure after 19 warm waves, before any prompt changed slots. Diagnostic
runs showed divergent routing after attention and, in one case, a full
row of NaN logits. The failure does not require a cross-slot restore.

The joint NVFP4 path now waits after each attention dispatch. The
sequences still share a verifier pass. The exact cause of the intermittent
failure remains unconfirmed. With these waits, the four-request stress
check passed 180 warm waves. The first 96 used the original slots, then
84 alternated between original and rotated assignments. All 720 warm
requests reused 320 tokens and matched all four cold output IDs.
The short streamed NVFP4 joint check also matched independent decoding
bit for bit on tokens and continuation logits for greedy, sampled and
mixed-temperature pairs. The streamed MTP RAM check matched all eight
tokens and nine logit vectors at each temperature.

The historical streamed run gives median TTFT in milliseconds for five
repetitions after this change, excluding the stress check. The executable's
SHA-256 prefix was `02253fba1cc6`. The [samples](ram-ttft-samples.csv)
marked `d8774de+p1` are separate from the original `base` and `trial`
comparison above. All 90 cache lengths and 360 output token IDs matched
`trial`.

| Concurrent requests | Cold | Same slot | Different slot |
| ---: | ---: | ---: | ---: |
| 2 | 2,816 | 92 | 84 |
| 4 | 5,035 | 165 | 168 |

## Reproduce

Set `MODEL` and `PLE` as in the [run guide](../README.md#run-qwen4) and
use the BF16 engram. Run from the repository root with the GPU idle.

```bash
cmake --build build --parallel 4 --target qwen4_cache_ttft qwen4_ram_check qwen4_joint_check expert_cache_check
export ZERO_KERNELS="$PWD/build/ze"
./build/expert_cache_check "$MODEL" "$PLE" "$ZERO_KERNELS" --nvfp4
for n in 2 4; do
  bash scripts/benchmark_gpu_guard.sh "ttft-$n" "build/ttft-$n.log" \
    ./build/qwen4_cache_ttft "$MODEL" "$PLE" "$n" --resident
done
bash scripts/benchmark_gpu_guard.sh stress build/ttft-stress.log \
  ./build/qwen4_cache_ttft "$MODEL" "$PLE" 4 --resident --stress
./build/qwen4_joint_check "$MODEL" "$PLE" "$ZERO_KERNELS" --nvfp4 --short
./build/qwen4_ram_check "$MODEL" "$PLE" "$ZERO_KERNELS"
```

The expert cache check is a separate, untimed correctness test. It
compares streamed execution against the resident reference.

The [real-model check](../src/runner/ram_check.cpp) compares a sequence
that continues from prefill with a sibling restored from RAM. Greedy and
temperature 0.7 runs matched all eight generated token IDs, each full FP32
logit vector and the next continuation vector, bit for bit. The check ran
both with and without MTP state. It uses ordinary target steps to compare
every row. The same check passed on the fully resident packed NVFP4 path
without MTP. The 4 GiB guard stopped the first resident attempts. Only for
that untimed check, a local guard monitored `MemAvailable + GPUReclaim`,
stopping immediately below 2 GiB or after three samples below 2.5 GiB.
The minimum observed by that guard was 3.60 GiB.

## Concurrent generation checks

The historical functional checks used streamed experts. The commands
below select resident weights for new runs. The code fixture used two requests with plain, MTP, n-gram and DFlash2
generation. The JSON fixture used four requests with plain and MTP.
Each ran at additional depths 0 and 32. All 32 eight-token outputs matched
the plain output for the same fixture and depth. The following counts are
accepted over proposed drafts across each wave. These are short functional
checks with one wave per case. The n-gram mode proposed no drafts on this
input.

| Fixture and mode | Depth | First draft | Second draft | Third draft |
| --- | ---: | ---: | ---: | ---: |
| Code, MTP | 0 | 6/6 | 4/4 | 2/4 |
| Code, MTP | 32 | 4/4 | 4/4 | 4/4 |
| Code, DFlash2 | 0 | 4/4 | 4/4 | 4/4 |
| Code, DFlash2 | 32 | 4/4 | 4/4 | 4/4 |
| JSON, MTP | 0 | 8/8 | 8/8 | 8/8 |
| JSON, MTP | 32 | 8/12 | 8/12 | 8/8 |

The memory guard stopped the first code sweep while loading DFlash2.
The completed plain, MTP and n-gram records were used only to compare
outputs and acceptance. DFlash2 ran separately. Neither eight-token
DFlash2 wave had a shared target pass. A 32-token repeat at depth 0
recorded three shared DFlash2 passes, accepted 16/20, 14/20 and 14/20
drafts by position and matched plain generation on both requests.

```bash
args=(--generate -m "$MODEL" --ple "$PLE" -ctk nvfp4 -ctv nvfp4
      --expert-cache-max-slots 0 -c 512 -n 8 -r 1 --warmups 0 --seed 42 -o json)
./build/zero bench "${args[@]}" --prompt-file prompts/bench-code.txt \
  --parallel 2 -d 0,32 --modes plain,mtp,ngram --spec-draft-n-max 3
./build/zero bench "${args[@]}" --prompt-file prompts/bench-code.txt \
  --parallel 2 -d 0,32 --modes dflash2 --spec-draft-n-max 3 -md "$DRAFT"
./build/zero bench "${args[@]}" --prompt-file prompts/bench-json.txt \
  --parallel 4 -d 0,32 --modes plain,mtp
```

## Live server checks

A separate two-slot server used a 512 MiB RAM budget and no disk prompt
cache. A cold request read a 321-token prompt. While the original slot was
repeating it, a second slot reused 320 tokens and returned the same eight
output tokens. The [metrics](disk-cache.md#verify-reuse) reported one
local restore, one shared restore, zero disk reads and eight joint passes.
After a five-second idle unload, two simultaneous requests triggered a
reload. The first read the prompt cold and the second reused 320 tokens.
Both returned the original text.

On the same server, `/v1/responses` with a greedy text prompt and
`top_logprobs: 3` returned the same three token records in the complete
response, concatenated output deltas and final streaming event. Each
record contained three alternatives.

With `--cache-ram 0` and an empty disk cache directory, a separate server
published a 69,746,745-byte file. After publication the repeated request
restored 320 tokens and returned the same text. The counters reported one
disk restore, no RAM restores and the expected file size for both reads
and writes.

## Fixed-input controls

Run the same command for both builds and check the two residency fields
in each JSON result before comparing the samples.

```bash
./build/zero bench -m "$MODEL" --ple "$PLE" -ctk nvfp4 -ctv nvfp4 \
  --expert-cache-max-slots 0 -p 128 -n 32 --repeat-penalty 1.1 \
  --repeat-last-n 64 -r 3 --seed 42 -o json
```

An earlier two-pair control kept all experts resident. The rows marked
`resident-base` used `11c407f`, and
`resident-trial` used `d8774de` with P1. This comparison spans the
image-input merge. The single-slot control does not isolate cache reuse
or the multi-slot memory changes.

| Test | Baseline median tokens/s | Candidate median tokens/s | Change |
| --- | ---: | ---: | ---: |
| PP128 | 373.54 | 396.53 | +6.16% |
| TG32 | 20.45 | 21.52 | +5.26% |
