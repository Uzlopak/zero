# Mermaid performance analytics

## Traffic and heat refinements after the first captures

Traffic models cover `block_ops`, direct `inkling_moe_gate`, `inkling_moe_down`,
`inkling_moe_down_output`, `fused_attention_proj`, `dense_proj`,
`dense_prefill` / `dense_prefill_simd`, and `lm_head_q8` / `lm_head_q8_staged`.
The actual cooperative `dense_prefill_xmx` and its SIMD16 fallback do not use
the former four-token traffic estimate: their row selection depends on runtime
FP32 reconstruction flags, which the static graph does not capture.
Top-consumer cards expose available traffic even when their scope is not
expanded. Embedding modes, unknown formats and indirect expert bucket/fallback
kernels remain unmodeled. Missing information omits the metric.

These are algorithmic global-tensor accesses, including quantization scales,
repeated matrix projections and operand reuse within a token/output tile.
They exclude SLM traffic, scalar routing/control/global-scale operands,
compiler-generated duplicate word loads, allocation padding and hardware
cache/transaction effects. Descriptor sizes validate accesses; they do not
supply tensor dimensions or traffic. The builder records auxiliary matrix
rows, expert/top-k counts and visible vocabulary explicitly. Capture supplies
each submission's active tokens and starting context.

Let `M` be the padded batch, `A=min(M, active_tokens)`, `K` the input width,
`N` the matrix's output rows, `H` the hidden width, `I` the expert width and
`T` the routing top-k. Packed bytes per weight row are `4K` for F32, `2K`
for F16/BF16, `34K/32` for Q8_0 and `36K/64` for NVFP4. Reordering Q8 or
NVFP4 does not change this logical storage count.

| Projection | Modeled global reads | Modeled global writes |
| --- | --- | --- |
| Matrix primitive | `C*N*packed_row_bytes + P*ceil(N/R)*K*4` | `A*N*4` |
| Expert Gate/Up | `A*T*(2*I*packed_row_bytes(H) + I*H*4)` | `A*T*I*4` |
| Expert Down | `A*T*(H*packed_row_bytes(I) + H*I*4)` | `A*T*H*4` |
| Fused M1 Down/reduce | Same expert Down reads | `H*4`, plus history publication below |

For `dense_proj`, `C=P=A=M`: the shader processes padded token rows even if
the submission's active count is smaller. Its QKV mode sums three matrix
primitives and uses `R=8` for workgroup-shared input. Other ordinary matrix
paths use `R=1`. For Q8 prefill, a weight tile serves two tokens, or four in
`dense_prefill_simd`: `C=ceil(A/tile)`, `P=C*tile`. Padded input rows computed
inside a partial tile count as reads; masked output rows do not count as writes.

The paired LM head uses `C=ceil(A/2)`, `P=A`, without reading a padded partner
for a singleton tail. A staged head uses `C=1` for nonempty input, `P=A` and
`R=4`, sharing both weight tiles and activation values across four output rows.
Scalar unfused head mode retains all `M` rows; fused modes obey their shader's
active-row guard. The complete padded vocabulary matrix/output is counted;
visible-vocabulary argmax partials add `A*ceil(visible_vocab/row_tile)*8` bytes
of writes. Softcap introduces no extra global-tensor pass.

Fused attention sums six primitives: Q, K, V, gate, sink and relative position.
Each uses its own format, row count and mode: ordinary matrix, M1 QKV input
SLM (`R=8`), Q8 prefill token sharing, or staged four-row reuse (`R=4`). This
includes mixed F32/F16/BF16/Q8 matrices and partial token/output tiles.
The fused Q8 path uses sixteen-token tiles for `M=64` and eight-token tiles
for unstaged `M=8`, with the shared constants in `specialization_ids.hpp`.
Prefill M8/M64 uses SIMD8 with eight subgroups per 64-thread workgroup.
Each subgroup owns one output row and reuses a decoded Q8 word across all
8/16 token accumulators in registers. Runtime tails of at most eight tokens
use the eight-accumulator variant, including the final M64 graph submission.
The traffic model counts one global weight copy per token tile and only active
input rows. Legacy two-token ranges retain their padded reads. Legacy M1 QKV
input SLM and staged four-row ranges keep their existing reuse models. SLM
traffic is excluded. F32/F16/BF16 ranges retain per-token dispatch geometry.


Fused M1 Down with ShortConv adds
`H*4*(min(context_begin,taps-1)+taps+1)` read bytes for valid past frames,
convolution taps and residual, plus `H*4` written history bytes. Without known
context its complete model is omitted. MoE models count each active
token/expert matrix access separately; they make no distinct-expert or
cross-route cache-hit assumption.

`modeled_effective_gbs = (reads+writes)/(dispatch_us*1000)` remains an
**algorithmic traffic estimate, not a hardware DRAM counter**. Its units are
decimal GB/s, it can exceed theoretical DRAM bandwidth through operand reuse,
and it is omitted for unresolved/zero intervals or incomplete models.

Heat thresholds are inclusive (`>=`) and apply to the existing `pct_gpu`
denominator, not to a percentage of only the displayed nodes:

| Capture mode / level | Warm pct_gpu | Hot pct_gpu |
| --- | ---: | ---: |
| Decode dispatch/detail/top consumer | 0.35 | 0.85 |
| Decode overview scope / logical block | 1.8 | 2.3 |
| Decode shader aggregate | 2.0 | 10.0 |
| Prefill, all levels | 2.0 | 10.0 |

The `capture` node lists the resolved dispatch, block and shader thresholds.
Existing `--mermaid-hot-pct` / `--mermaid-warm-pct` explicitly override all
levels. New `--mermaid-block-hot-pct` / `--mermaid-block-warm-pct` override
only block/overview colors. Validate finite, nonnegative values and hot >=
warm after resolving defaults and overrides at every level. Static exports
retain geometry/resources and omit timing heat assignments and rates.

Add measured GPU time first. The current diagram describes the recorded graph
without executing GPU work; it identifies profiling targets rather than
measured bottlenecks.

## Proposed additions

| Priority | Addition | What it helps detect |
| --- | --- | --- |
| 1 | Median GPU duration, p95, and share of total GPU time | Kernels that dominate runtime |
| 2 | Total GPU time grouped by shader and logical block, with invocation counts | Small costs that become expensive through repetition |
| 3 | SIMD width, threads per workgroup, grid, and active work | Limited parallelism, padding, and mostly inactive launches |
| 4 | Live GRFs, spills, fills, and SLM bytes | Resource pressure worth investigating |
| 5 | Estimated bytes read and written, including weights | Potentially expensive memory traffic; clearly label estimates |
| 6 | Start/end times and gaps between dependent kernels | Scheduling gaps and synchronization candidates |

For indirect dispatches, capture the actual runtime grid when available. For
expert-prefill, active token counts, bucket sizes, padding, and fallback counts
help distinguish useful work from masked or idle launches.

## Presentation

- Color node fills by measured GPU time contribution.
- Use a separate border or icon for fusion candidates; fusion eligibility is
  independent of measured cost.
- Show totals per logical block and a ranking of the most expensive shaders.
- Automatically expand the hottest blocks alongside `v0_detail` and
  `v1_detail`.
- Show whole-pass GPU elapsed time alongside wall time for the same workload.

Each diagram should identify the source revision and working-tree state,
decode versus prefill, prompt and context lengths, active batch size, sample
count, and timing scope. Measurements must come from the same graph and
workload displayed in the diagram. Decode and expert-prefill need separate
captures.

## Measurement safeguards

Vulkan timestamp queries provide GPU timings, although instrumentation can
affect execution. Collect profiles separately from uninstrumented throughput
benchmarks. See the [Khronos timestamp-query documentation](https://docs.vulkan.org/samples/latest/samples/api/timestamp_queries/README.html).

- Label inter-kernel gaps as **gaps**. They cannot automatically be attributed
  entirely to a barrier.
- Distinguish modeled traffic from measured DRAM bandwidth or cache counters.
  Bound buffer capacity is not the amount of traffic transferred by a kernel.
- Reused buffer IDs demonstrate aliasing, not cache hits or reduced DRAM
  traffic. Read-only weights are omitted from the current focused dataflow.
- Keep measured and estimated resource information distinct. Register counts
  and workgroup counts alone do not establish occupancy or a bottleneck.
- Account for overlapping intervals when reporting totals and percentages;
  summed kernel durations and whole-pass elapsed time have different meanings.
- Exclude warmup and report missing or unavailable measurements explicitly.

Before displaying expert-prefill percentages, fix profiling coverage in
`src/model_runner.cpp`: the `need_logits` path appends profiling entries, while
intermediate chunks submitted through `run_prefix` currently do not. The
profile must cover every chunk in the reported timing scope.

## First implementation

Start with **timing colors, per-shader totals, and explicit launch geometry**.
Combine these with complete profiling coverage and capture metadata before
adding more advanced bottleneck classifications.

## Integrated feedback: metric definitions

Adopt the proposed overview totals, richer dispatch labels, top-consumer list,
stable node IDs, and clean behavior when profiling is disabled. Correct the
following definitions before implementation so the graph does not present
estimates or timing gaps as proven bottlenecks.

### Timing and percentages

- Record `dispatch_us` as the GPU timestamp interval around a dispatch, rather
  than claiming it is pure, unperturbed execution time. Timestamp writes impose
  execution dependencies and the implementation can sample a later pipeline
  stage. See [vkCmdWriteTimestamp2](https://docs.vulkan.org/refpages/latest/refpages/source/vkCmdWriteTimestamp2.html).
- Collect multiple samples after warmup and report mean, median, p95, and sample
  count. Keep context lengths and active shapes fixed where possible; otherwise
  report the sampled range or separate results by shape.
- Define `pct_gpu` as `100 * sum(dispatch_us) / sum(gpu_pass_us)` over the same
  samples. If a percentage of wall time is also useful, give it a separate name
  and explicit denominator. Do not mix profiled GPU time with an unrelated
  uninstrumented decode measurement.
- Compute block and shader aggregates from each complete sample before deriving
  statistics. Summing node medians does not give a block's median duration.
- Record `inter_dispatch_gap_us` between successive intervals in actual replay
  order. Treat it as an observed gap that can include synchronization,
  scheduling, and measurement effects. It is not an isolated barrier duration.
- Do not duplicate a gap onto every barrier when several barriers separate two
  dispatches. Associate it with the intervening boundary, or render it once on
  a designated barrier with that attribution stated.
- Report summed dispatch intervals, observed positive gaps, and whole-pass
  elapsed time separately. Their ratio is not a measured compute-efficiency or
  occupancy percentage. Handle overlapping intervals explicitly rather than
  forcing their sums to equal the pass duration.

The header should distinguish `gpu_pass_ms` from `decode_wall_ms`. Derive
wall-clock `tok/s` from the actual number of completed tokens and the matching
wall-time interval. Any rate derived from GPU time must be labeled separately.

### Traffic and bandwidth

Use `modeled_bytes_read` and `modeled_bytes_written` for estimates based on
known tensor accesses and active shapes, including weights. Descriptor ranges
and buffer sizes are capacities: they do not establish how often, or how much
of, a buffer a shader accesses. Account for masks, quantized storage, repeated
reads, and shared buffers without counting capacity as traffic.

When both a traffic model and a positive timestamp interval are available:

```text
modeled_effective_gbs =
    (modeled_bytes_read + modeled_bytes_written) / (dispatch_us * 1000)
```

The proposed units conversion is correct. This value is modeled effective
bandwidth, not measured DRAM bandwidth; cache reuse can make it exceed the
configured DRAM peak. Display measured DRAM traffic or bandwidth under distinct
names only when supported counters were actually collected. Do not classify a
kernel as memory-bound solely from the modeled value.

### Shader resources and occupancy

- Show the resolved workgroup size `wg=(x,y,z)` separately from the dispatch
  grid and total workgroup count. Resolve SPIR-V specialization constants when
  necessary.
- Show the actual compiler-reported subgroup size, including SIMD8. If only
  the requested width is known, identify it as requested rather than verified.
- Preserve live GRFs, SLM bytes, and compiler spill/fill counts as separate
  fields with their availability and units.
- Add scratch or spill-allocation bytes only if a diagnostic explicitly
  supplies bytes and their scope, such as bytes per thread. Existing spill and
  fill counts must not be converted into `spill_bytes`.
- Pipeline executable statistics describe compiler resources, not measured
  runtime occupancy. Occupancy requires supported runtime counters, or an
  explicitly labeled estimate using a validated device resource model. See
  [pipeline executable statistics](https://docs.vulkan.org/refpages/latest/refpages/source/VkPipelineExecutableStatisticKHR.html)
  and [executable subgroup size](https://docs.vulkan.org/refpages/latest/refpages/source/VkPipelineExecutablePropertiesKHR.html).

Use the actual device identity and the configured hardware reference in
[task.md](task.md#target-hardware-and-linux-stack). This repository identifies
Arc 140T as Xe-LPG+ with dual-channel DDR5-5600 and a theoretical 89.6 GB/s
peak. Do not hardcode Xe2, LPDDR5X, or an 85 GB/s reference for this system.
Theoretical peak and measured sustainable bandwidth must remain distinct.

## Output and highlighting contract

- Preserve `s*`, `v0_d*`, `v0_b*`, and `f*` IDs, SSBO RAW arrows (`-->`), and
  recorded-order arrows (`-.->`). Join profiling entries by dispatch registration
  ID; profiling-vector order need not equal registration order.
- Append aggregate time and a clearly named percentage to overview nodes.
- Detail labels should show grid, resolved workgroup size, subgroup size, GRFs,
  and SLM. Add available timing and modeled traffic/bandwidth on separate lines.
  Include explicit spill/fill warnings when their measured counts are nonzero.
- Add a top-consumer subgraph containing the five largest dispatch time
  contributors and the three largest observed inter-dispatch gaps. Also retain
  totals grouped by shader so repeated small dispatches remain visible.
- Keep fusion candidates visible using a distinct marker or outline while
  reserving fill colors for measured time contribution.
- Replace automatic `memBound` and `latencyBound` diagnoses with descriptive
  candidate labels. A short interval is a short dispatch, not proof of launch
  overhead. High modeled bandwidth is not proof of DRAM saturation.
- Make thresholds configurable and state their provenance. Do not treat
  55 GB/s, 15 GB/s, or 10 microseconds as universal hardware limits.
- Use resource warnings for actual spills/fills or violation of the project's
  register budget. `GRF > 64` is a budget violation, not proof of spilling.

When timestamps are unavailable, omit timing, percentages, gap annotations, and
derived bandwidth cleanly. Retain independently available static geometry and
resource diagnostics. When a traffic model or counter is unavailable, omit its
fields even if timing exists. Unknown values must not become zero-valued facts,
`NaN`, or fabricated `0.0 GB/s`. Avoid division when an interval is zero or
below useful timestamp resolution.

## GPU cache counters

The decode, prefill and expert-prefill export wrappers enable
`--mermaid-cache-counters` by default. `export_mermaid_all.sh` enables it for
those same three measured views. Startup and static exports do not collect
cache counters. The lower-level `export_mermaid.sh` accepts the flag explicitly.

The capture discovers command-scope byte counters through
`VK_KHR_performance_query`. It selects a compute-capable queue with supported
counters; the header records its queue family. On the Arc 140T/Mesa stack,
the dedicated compute queue exposes none, while queue family 0 exposes L1
load/store bytes, GPU-driver-named L3 bytes, and GPU memory bytes. L2 counters
are unavailable. Keep the driver's names and descriptions in the legend:
its L3 label does not establish CPU LLC activity or an additional physical
cache beyond the device's documented hierarchy.

Counters that need different metric configurations are partitioned into
single-pass groups. Each group runs separately from the timestamp samples,
with a reset of model state and identical prompt, pending token and shapes.
The capture verifies exact logits and graph/workload identity before attaching
mean, median and p95 byte counts to dispatch registration IDs. Counter query
overhead is excluded from displayed timing statistics. Profiling on queue 0
can differ from ordinary inference on the dedicated compute queue; compare
captures with the same queue and settings.

Hardware values cover each dispatch, including traffic beyond an individual
SSBO. They do not identify which buffer was cached. Measured zero remains a
valid value. Missing levels are labeled unavailable; no cache hit rates,
residency or CPU cache activity are inferred from bytes or descriptor sizes.
An explicitly requested counter capture returns a checked error if the driver,
profiling lock, query readback or complete sample coverage is unavailable.

The Vulkan query rules are documented in
[VK_KHR_performance_query](https://docs.vulkan.org/refpages/latest/refpages/source/VK_KHR_performance_query.html)
and [counter scopes](https://docs.vulkan.org/refpages/latest/refpages/source/VkPerformanceCounterScopeKHR.html).

## Implementation order and validation

1. Fix profiling coverage, exclude warmup, and validate graph/sample identity.
2. Join existing per-dispatch timestamps to stable graph IDs. Add timing totals,
   metadata, measured-time colors, and top-consumer/gap lists.
3. Propagate resolved geometry and available compiler resource diagnostics.
4. Add validated traffic models and separately sourced hardware counters.
5. Add bottleneck-candidate labels only where their evidence is available.

Keep the existing static export usable without submitting inference work.
Add deterministic tests for disabled/partial profiling, missing statistics,
zero or invalid durations, reordered dispatches, aggregate calculations, gap
attribution across multiple barriers, and preservation of IDs and edge types.
Normal tests should not add benchmark timing loops. Keep C++23,
`-fno-exceptions`, and checked `Result`/`Status` error propagation throughout.

## Export commands

Use the separate entry points to build the engine and export each mode. Supply
the same prompt and sample settings when comparing captures:

```bash
./scripts/export_mermaid_startup.sh
./scripts/export_mermaid_decode.sh --prompt-file prompts/qa200.txt --mermaid-samples 5 --mermaid-warmup 1
./scripts/export_mermaid_prefill.sh --prompt-file prompts/qa200.txt --mermaid-samples 5 --mermaid-warmup 1
./scripts/export_mermaid_expert_prefill.sh --prompt-file prompts/qa200.txt --mermaid-samples 5 --mermaid-warmup 1
./scripts/export_mermaid_static.sh
```

Tracked workloads live in [prompts/](prompts/README.md): QA200, the longer
`prefill570.txt` stress workload and the shorter `german97.txt` prompt. They
preserve the existing benchmark inputs without depending on files in `build/`.

Run captures sequentially, with no other GPU benchmarks or profiling jobs.
The three profile scripts require `--prompt TEXT` or `--prompt-file FILE`.
Decode measures one token after the prompt; prefill measures the complete
prompt with the ordinary graph; expert prefill selects the packed expert path.
Static export records decode geometry and compiler resources without submitting
inference work and needs no prompt.
Startup export measures one initialization: file mapping and page faults,
tokenizer construction, expert repacking, coherent allocations, and pipeline/
graph setup. It requires no prompt and runs no inference. Inclusive and self
wall times are separate; virtual mapping bytes, cumulative Vulkan allocation
bytes, and process peak RSS describe different memory quantities.

| Script | Default output |
| --- | --- |
| `export_mermaid_startup.sh` | `mermaid/startup.mmd` |
| `export_mermaid_decode.sh` | `mermaid/decode.mmd` |
| `export_mermaid_prefill.sh` | `mermaid/prefill.mmd` |
| `export_mermaid_expert_prefill.sh` | `mermaid/expert_prefill.mmd` |
| `export_mermaid_static.sh` | `mermaid/static.mmd` |

`./scripts/export_mermaid_all.sh` creates all five files sequentially using
`prompts/qa200.txt` for inference captures. `--dry-run` prints its commands
without loading the model; `--gguf`, `--prompt-file`, and `--output-dir` override
the defaults. The destination directory is created automatically. Generation
runs when explicitly invoked, keeping model loading and inference out of
ordinary builds. Startup records one run and rejects prompt/sample/warmup flags.

All paths above are relative to the repository root. Each script delegates to
`scripts/export_mermaid.sh`, supplying the profile mode and expert flag where
needed. Model/output options (`--gguf FILE`, `--output FILE`), heat thresholds
and, for profiling, prompt/sample/warmup options pass through unchanged.
`--output` overrides that script's default; create its parent directory when
using a custom location. Relative input and output arguments resolve from the
caller's working directory. The model defaults to `$ZERO_GGUF`, or otherwise
`~/models/Inkling-2-Mini-UD-Q4_K_XL.gguf`. Profile defaults are five retained
samples after one excluded warmup.

The timed diagrams are instrumented performance captures. Use separate normal
benchmark runs for throughput or regression acceptance. Open the generated
`.mmd` files with `scripts/mermaid_viewer.html`.
