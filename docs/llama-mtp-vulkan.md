# llama.cpp Vulkan DSpark diagnostic

Local llama.cpp commit `a4e5552dbbb8128d5a3335b7dafba40a45a24eac`
builds and runs Inkling-2-Mini DSpark on Arc 140T through Vulkan. On the fixed
QA200 prompt, speculative decoding is slower than ordinary decoding in this
implementation too. Matching target tokens does not establish intermediate
drafter parity.

## Measured workload

Each mode starts a fresh server process. The request supplies the exact 200
token IDs produced by zero's chat formatter for `prompts/qa200.txt`, followed
by 64 greedy output tokens, seed 42, prompt cache disabled. An eight-token
HTTP warmup precedes the measured request; its acceptance counts are excluded.
Reported throughput is the response's decode timing, excluding prefill and
model loading. The ordinary run times 63 decode steps for 64 output tokens.

| llama.cpp mode | Decode tokens/s | Accepted/proposed drafts | Acceptance |
| --- | ---: | ---: | ---: |
| Ordinary | 7.4901 | — | — |
| Three additional drafts | 6.6996 | 34 / 82 | 41.46% |
| Seven additional drafts | 3.6794 | 35 / 180 | 19.44% |
| Ordinary, final confirmation | 7.5285 | — | — |

The final ordinary run is 0.51% faster than the initial anchor; it does not
show a baseline slowdown that would explain the speculative results.
All four runs produce byte-identical arrays of 64 target token IDs, also
identical to zero's recent Q8 production-graph experiment. At three drafts,
zero likewise accepts 34/82; at seven it accepts 36/173. Thus low acceptance
is reproduced outside zero on this prompt, but the seven-draft trajectories
are not identical. A direct comparison of intermediate values and rejected
draft proposals is still needed before claiming drafter parity.

For context, the earlier zero runs observed 14.326 tokens/s ordinary,
10.1525 at three drafts and 7.3975 at seven with the vector Q8 head. These
are historical observations, not simultaneous paired engine comparisons.
The llama.cpp drafter is Q8_0; zero uses its existing safetensors drafter.
Model format, graph scheduling, timing boundaries and drafter precision differ.
This diagnostic does not establish the cause of the cross-engine speed gap,
nor a general acceptance rate or a statistically supported performance win.

## Models and build

Target: `/home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf`,
17,629,760,736 bytes, SHA256
`e64276656f072e9b2197a61723667cbdb71da66a716ffd966e572c21088f3cd3`.
This matches the published Mainline_Support target; no second target was
downloaded.

Draft: `dspark-Inkling-2-Mini-Q8_0.gguf_file` from
`unsloth/Inkling-2-Mini-GGUF`, revision
`8078d149286eec7193795413b9e0643da6d11fa1`, 503,889,952 bytes, SHA256
`3da00cf7c31bbe5662b3c0d373ecf782d74d32ef43990acc158ce60c2add72e0`.
The download was verified before use. The mainline draft format is documented
in the [publisher's README](https://huggingface.co/unsloth/Inkling-2-Mini-GGUF/blob/main/Mainline_Support/README.md).

```sh
cmake -S /home/aras/workspace/llama.cpp \
  -B build/llama-mtp-vulkan/engine \
  -DGGML_VULKAN=ON -DLLAMA_BUILD_TESTS=ON \
  -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_APP=OFF \
  -DLLAMA_BUILD_SERVER=ON -DCMAKE_BUILD_TYPE=Release \
  -DVulkan_GLSLC_EXECUTABLE=/home/aras/opt/vulkan-build-deps/bin/glslc \
  -DVulkan_INCLUDE_DIR=/home/aras/opt/vulkan-build-deps/root/usr/include \
  -DVulkan_LIBRARY=/usr/lib/x86_64-linux-gnu/libvulkan.so.1 \
  -DCMAKE_PREFIX_PATH=/home/aras/opt/vulkan-build-deps/root/usr
cmake --build build/llama-mtp-vulkan/engine --parallel 4 \
  --target llama-server test-llama-archs test-speculative-rejection-sampling
```

Server settings: `-ngl 99 --device Vulkan0 -c 512 -np 1 -b 256 -ub 256
--no-context-shift --cache-type-k f16 --cache-type-v f16 -fa auto`.
Ordinary mode uses `--spec-type none`. DSpark adds
`-md DRAFT --spec-type draft-dspark --spec-draft-n-max 3` (or `7`),
`--spec-draft-p-min 0 --spec-draft-ngl 99`.
Logs confirm block size eight, four context taps, `sample_from_anchor=false`,
`has_markov_context=true`, and target features shared through a device buffer.
Live DRM information reports the `xe` device at `0000:00:02.0` and approximately
18.5 GB of resident GTT allocations. This proves device allocation, not that
every operation uses XMX or that there are no CPU fallbacks.

## Validation and retained evidence

The speculative rejection-sampling test and its generated-target fixture
both pass (2/2). The first test attempt lacked the fixture executable;
building that dependency and rerunning completed successfully. No llama.cpp
source modifications were needed, and its checkout remains clean.

GPU processes are serialized with both repository GPU locks and run through
`scripts/benchmark_gpu_guard.sh`. All four measured processes exit normally
without guard stops; minimum available system memory is 5,244,645,376 bytes
or greater. The guard observes the outer harness's RSS, so that small value
must not be reported as model-process memory usage.

Local ignored evidence is in `build/llama-mtp-vulkan/`: configure/build logs,
`ctest-speculative-complete.log`, model manifests and target hash,
`prompt.cpp`, `request.json`, `run-server-case.sh`, per-mode result JSON,
server logs, token IDs, guard records and device snapshots. These are local
artifacts, not clean-checkout dependencies. This maintained report records
the essential measurements and provenance independently of those files.

## Cross-task target-path differences

Later checks export exact zero chat-formatted input IDs for the German
explanation in `prompts/german97.txt` (38 tokens) and its English counterpart
(33). The English user text is “Explain in three short sentences how a
Mixture-of-Experts language model works.” Both use greedy decoding, 64 output
tokens and three additional drafts in the same pinned llama.cpp build.

| Prompt | llama.cpp accepted/proposed | zero accepted/proposed | First target ID differing from zero |
| --- | ---: | ---: | ---: |
| German explanation | 14/144 | 14/141 | output 47 |
| English explanation | 28/99 | 29/96 | output 28 |

Both implementations show low acceptance, but their different continuations
mean these counters are not an identical-trajectory drafter comparison. The
QA200 target-ID agreement above must not be generalized to these prompts.
The first German wrapper exits one because its explicit ID comparison fails;
the server request itself completes normally with 64 outputs and no guard
stop. Preserve that failed comparison as evidence. Subsequent diagnostic
wrappers report target-ID agreement separately from process completion.

### Common-prefix Q8 head check

A German llama.cpp ordinary run with `n_probs=5` differs from zero already at
output 15, after an identical 14-token continuation. zero chooses 159271
(“ besteht”); llama.cpp chooses 158337 (“ verwendet”). A captured zero M1
head input at that shared prefix yields:

| Token | zero GPU softcapped logit | Independent CPU FP64 dot + softcap |
| ---: | ---: | ---: |
| 159271 | 25.640657425 | 25.640659557 |
| 158337 | 25.392284393 | 25.392282821 |

All five checked highest logits differ from the independent CPU computation
by at most 2.262e-6, while the top-two GPU margin is 0.248373. This checks the
Q8 head on the captured input; it does not validate the upstream hidden
vector against llama.cpp. At output 47 on zero's continuation, a second
capture has top tokens 150292 and 220 separated by 0.004180908, with checked
top-five CPU errors at most 2.435e-6. The ordinary M1 head remains vector;
the opt-in batched INT8 head is not used for these M1 captures.

### Controlled llama.cpp arithmetic probes

All probes below use the German ordinary request, `n_probs=5`, the same
38 input IDs and seed 42. Log-probability differences compare candidates at
the same prefix and are not compared after a trajectory has diverged.

| Probe | First differing output from zero | Observation |
| --- | ---: | --- |
| Default arithmetic, requested FP16 K/V cache | 15 | 158337 leads 159271 by 0.0494499 in log probability |
| Default arithmetic, requested FP32 K/V cache | 15 | Same token-15 top probabilities; changing cache options alone does not resolve it |
| FP32 K/V options plus `GGML_VK_DISABLE_F16=1` | 15 | Ranking still differs |
| FP32 K/V options plus `GGML_VK_DISABLE_MMVQ=1` | 47 | First 46 target IDs match zero; token 15 now selects 159271 |
| FP32 K/V options plus both disable flags | 15 | Disabling FP16 as well does not establish parity; the early ranking differs again |

The local Vulkan implementation reads `GGML_VK_DISABLE_MMVQ` into
`mmvq_mode` and makes `ggml_vk_should_use_mmvq()` return false. Its default
Intel/Linux policy enables that quantized matrix-vector path for these large
K values, including Q8_0. Disabling it changes dispatch/arithmetic as well as
performance. The controlled result identifies a reference arithmetic-path
effect; it is not evidence that the earlier zero Q8 vector head was broken.
Cache CLI options are recorded as requested settings, not proof of every
internal state's storage type.

Sources of these local findings are the pinned
`ggml/src/ggml-vulkan/ggml-vulkan.cpp` and actual response JSON. The new
diagnostic artifacts remain under `build/llama-mtp-vulkan/`: per-task
requests/results/IDs, `run-task-case-initial.sh`, follow-up launchers, guard
records, `german-first-diff-head.txt`, `german-head-top.txt`, selected captures
and their standalone inspection/capture tool sources. This investigation
does not yet prove original DSpark intermediate parity or establish a cause
for the remaining target-path difference. No engine source or llama.cpp
source change is made by these probes.
