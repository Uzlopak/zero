# Vulkan compute shaders and Intel GPU assembly

This document records the assembly workflow tested on the Intel Arc 140T on
2026-12-01, the evidence behind the current MoE optimization work, and the
checks required before accepting a change. Native-code replacement worked and
preserved the tested output bytes. The assembly edits tested so far did **not**
produce a repeatable performance win.

## What we replace

Our application supplies SPIR-V to Vulkan. Mesa ANV compiles it into Intel GPU
machine instructions. We can disassemble those instructions, edit them,
assemble a replacement binary, and ask Mesa to substitute that binary while
creating the original pipeline.

```mermaid
flowchart LR
    GLSL[GLSL shader] --> SPV[SPIR-V]
    SPV --> ANV[Mesa ANV compiler]
    ANV --> Native[Intel native binary]
    Native --> Pipeline[Original Vulkan pipeline and metadata]
    Native --> Decode[IGA disassembler]
    Decode --> Edit[Edit Intel assembly]
    Edit --> Encode[IGA assembler]
    Encode --> Override[Mesa native-code override]
    Override --> Pipeline
    Pipeline --> GPU[GPU execution]
```

The shader module still uses the normal Vulkan input format; an Intel `.bin`
is not a substitute for our `.spv` at `vkCreateShaderModule`. See the
[Khronos shader-module contract](https://docs.vulkan.org/refpages/latest/refpages/source/VkShaderModuleCreateInfo.html).
The replacement mechanism is a Mesa debugging facility, rather than a portable
Vulkan assembly API.

| Term | Meaning in this work |
| --- | --- |
| SPIR-V assembly | Text representation of the shader intermediate representation; it still needs driver compilation. |
| Intel native assembly | Hardware instructions such as `send`, `dpas`, `mad`, and `sync`; this is what we edited. |
| IGA | Intel Graphics Assembler, used to decode and encode native instructions. |
| vISA | A separate Intel compiler intermediate representation; it is not the native binary used by this workflow. |
| SIMD8 | Eight execution lanes per subgroup in the XMX projection kernels. |
| M8 / M16 | Eight or sixteen token rows in an expert tile; both variants here use SIMD8. |
| Active batch 256 | The complete layer workload processed by both benchmark arms. |

M8 taking 30 ms and M16 taking 30 ms for the same active batch means equal
layer throughput. A larger internal tile does not itself double throughput.

## Tested environment and preserved artifacts

The recorded environment is Intel Core Ultra 7 265H / Arc 140T, PCI device
`0x7d51`, 32 GB unified RAM, Linux Xe KMD `7.3.4-070304-generic`, Mesa
`26.0.8-1ubuntu0.3`, and Vulkan `1.4.335`. The actual GGUF configuration used
for these experiments is hidden=2304, intermediate=1152, experts=128, Top-8.
Check the current device and model rather than applying these constants to
another machine.

The local experiment directory is
[`build/prefill16-simd8/native-counters/`](build/prefill16-simd8/native-counters/).
Its important files are:

| Artifact | Purpose |
| --- | --- |
| `environment.txt`, `hashes.txt`, `assembly-hashes.txt` | Recorded stack and artifact checksums. |
| `REPORT.md`, `summary-*.csv`, raw CSVs and logs | Counter methodology and measurements. |
| `dump-pipelines.cpp` | Creates four specialized M8/M16 gate/down pipelines without dispatching GPU work. |
| `assembly.log`, `inkling_moe_prefill*.asm` | Mesa's readable native-code dumps. |
| `iga-tool.cpp` | Checked C++ wrapper around the IGA C API. |
| `isa-original/`, `isa-roundtrip/` | Original binaries and unedited disassemble/reassemble controls. |
| `dedupe-waits.cpp`, `coalesce-waits.cpp` | Two limited wait-rewriting experiments, including self-checks. |
| `isa-control/`, `isa-deduped/`, `isa-coalesced/` | The tested replacement binaries. |
| `run-isa.sh`, `isa-probe/` | Guarded, isolated execution and output comparison. |
| `capture.cpp`, `probe.cpp`, `summarize.cpp` | Native Vulkan counter capture and reporting. |

These are **local development artifacts under ignored `build/`**, not tools
shipped by a clean checkout. Commands below that reference them require this
preserved workspace. A maintained implementation should first move the needed
helper sources into reviewed C++ tools and shell scripts. Keep generated
binaries, SPIR-V, large logs, and model data in `build/`; do not introduce Python
scripts in `scripts/`.

The comparison snapshots are
[`baseline-trimmed/`](build/prefill16-simd8/baseline-trimmed/) and
[`candidate-trimmed/`](build/prefill16-simd8/candidate-trimmed/). The former uses
the `fb6e78b` M8 implementation; the latter contains the experimental M16
hierarchy. Both have the same weight-preparation cleanup patch. Link helpers
against the headers and libraries from the same snapshot: the frozen snapshots
and current engine have different `Error` layouts. Also preserve the working
directory: these executables resolve shader paths relative to it.

## Dump the exact production specialization

First freeze the source revision, SPIR-V, specialization constants, subgroup
size, workgroup geometry, descriptor ABI, fixture, and driver version. A small
synthetic matrix is useful for a smoke check but cannot establish production
register usage or performance.

For the local pipeline-dump helper, run from the repository root:

```sh
cd /home/aras/workspace/zero
probe_root="$PWD/build/prefill16-simd8/native-counters"
model_path=/home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf
asm_run="$PWD/build/vulkan-asm/$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$asm_run/original" "$asm_run/control" "$asm_run/edited"

env INTEL_DEBUG=cs MESA_SHADER_CACHE_DISABLE=true \
  INTEL_SHADER_BIN_DUMP_PATH="$asm_run/original" \
  "$probe_root/dump-pipelines" "$model_path" \
  > "$asm_run/dump.stdout" 2> "$asm_run/dump.log"
```

This creates pipelines and requires device access, but submits no compute
dispatches. `INTEL_DEBUG=cs` exposes the compute disassembly;
`INTEL_SHADER_BIN_DUMP_PATH` saves the native binaries. Disabling Mesa's disk
shader cache makes compilation diagnostics easier to reproduce; also use a
fresh application pipeline cache if the harness has one. These are diagnostic
settings, not benchmark settings to add to normal program startup.

Mesa identifies replacement files by the exact key printed in its dump, with
the suffix `.bin`. Copy that key verbatim. It is not a filename to derive by
running `sha1sum` on the exported file. Although the installed driver's message
calls it `sha1`, the keys recorded in this experiment contain 64 hexadecimal
characters. Record separate SHA-256 checksums for file integrity.

The dump, filename convention, and override confirmation are described in
[Mesa's Intel environment-variable documentation](https://docs.mesa3d.org/envvars.html).
That documentation recommends `INTEL_DEBUG=cs,nocompact` when experimenting
with assembly replacement. Our preserved experiments used compacted code with
`INTEL_DEBUG=cs`; adding `nocompact` creates a different experiment. Obtain new
dumps, use the keys printed for that run, and repeat controls and measurements.

## Disassemble and reassemble before editing

IGA is available locally through the oneAPI debugger installation:

```text
/opt/intel/oneapi/debugger/2026.2/opt/debugger/include/iga/iga.h
/opt/intel/oneapi/debugger/2026.2/opt/debugger/lib/libiga64.so
```

The local wrapper reports IGA 1.1.0 and explicitly selects `IGA_XE_HPG`.
That selector decoded, encoded, and executed the tested Arc 140T instructions;
it is not a claim that every Intel GPU uses this encoding. Select and validate
the appropriate platform again for another device or IGA version.

To rebuild the wrapper without installing anything system-wide:

```sh
iga_root=/opt/intel/oneapi/debugger/2026.2/opt/debugger
c++ -O2 -std=c++23 -fno-exceptions -Werror=unused-result \
  -Isrc -I"$iga_root/include" \
  "$probe_root/iga-tool.cpp" -L"$iga_root/lib" \
  -Wl,-rpath,"$iga_root/lib" -liga64 -o "$asm_run/iga-tool"
```

The wrapper creates an IGA context, calls `iga_context_disassemble`, copies the
returned text, calls `iga_context_assemble`, checks the returned status, and
retains RAII cleanup. It saves hexadecimal floating-point literals and reports
assembler diagnostics. New tooling should inspect warnings as well as errors.
The authoritative interface and memory-lifetime rules are in
[Intel's IGA C API](https://github.com/intel/intel-graphics-compiler/blob/master/visa/iga/IGALibrary/api/iga.h).

For example, the recorded M16 gate/up key is:

```sh
gate_key=2908d8ad3cb0b9a917e8a0af945707253ee6054391f9c0711f9bfa4ba4a997d2
"$asm_run/iga-tool" roundtrip \
  "$asm_run/original/$gate_key.bin" "$asm_run/control/$gate_key.bin"
```

Use the key from the new dump if it differs. The readable output is
`control/<key>.bin.iga`. Mesa's text dump and IGA's text use different syntax;
the IGA-generated text is the input to this wrapper's assembler.

Two details mattered in the actual round trip:

1. Some exported programs ended with the eight bytes
   `60 00 00 20 00 00 00 00`, a compact NOP after end-of-thread. This IGA version
   rejected that trailer. The wrapper recognizes and retains that exact suffix
   outside disassembly; its assembly path restores the observed alignment.
   This is a local workaround, not a rule to truncate arbitrary shader bytes.
2. IGA canonicalized some encodings, including unused fields, so the resulting
   file was not always byte-identical to Mesa's file. The wrapper decoded it
   again and required identical instruction text. Logs distinguish
   `roundtrip_byte_parity=different` from `decoded_instruction_parity=pass`.

Instruction-text equality is an initial control. Execute the unedited
round-trip binary and compare outputs before attributing anything to an edit.
**Machine-code byte equality, decoded-instruction equality, and model-output
byte equality are three different checks.**

## Make a small edit and prove it was loaded

Start with one hypothesis and one transformation. Keep the original binary,
round-trip control, edited text, assembled result, hashes, and logs separately.
For a manually reviewed gate/up edit:

```sh
cp "$asm_run/control/$gate_key.bin.iga" "$asm_run/edited/gate.iga"
# Edit and review gate.iga before assembling it.
"$asm_run/iga-tool" assemble \
  "$asm_run/edited/gate.iga" "$asm_run/edited/$gate_key.bin"
sha256sum "$asm_run/original/$gate_key.bin" \
  "$asm_run/control/$gate_key.bin" "$asm_run/edited/$gate_key.bin"
```

An application process uses the replacement directory through
`INTEL_SHADER_ASM_READ_PATH`, with `INTEL_DEBUG=cs` enabled. The installed Mesa
driver confirms a match with:

```text
Successfully overrode shader with sha1 <key>
```

Require that message for **each intended kernel**, check the process result,
and compare output bytes. A successful process or an existing `.bin` file
alone does not establish that the edited kernel ran. Keep overrides scoped to
the diagnostic process rather than exporting them into the login environment.

The already reviewed local variants can be exercised with:

```sh
run_label="review-$(date -u +%Y%m%dT%H%M%SZ)"
bash "$probe_root/run-isa.sh" control timing "$run_label"
bash "$probe_root/run-isa.sh" deduped timing "$run_label"
bash "$probe_root/run-isa.sh" deduped execution "$run_label"
```

These commands execute GPU work serially. The script selects the frozen
candidate working directory, applies the existing memory/time guard, verifies
both replacement messages, and compares FP32 outputs and routes with the M8
reference. Its diagnostic resource handling covers only the reviewed binaries
and exact specialization described below. It is not a general runner for an
arbitrary file placed in `edited/`.

The replacement must honor the original pipeline's register payload, binding
layout, message descriptors, subgroup and workgroup geometry, scratch/SLM
requirements, control flow, and termination protocol. Changing native code
does not provide an interface for updating those contracts. Requirements beyond
the original register or shared-memory allocations need matching metadata and
new validation. Vulkan validation layers do not establish native instruction
dependency correctness.

## Understand waits before removing them

`send` memory operations and XMX `dpas` instructions can have outstanding
dependencies. Software scoreboard IDs (SBIDs) and distance annotations order
their use. In the tested IGA syntax:

| Annotation | Role |
| --- | --- |
| `{$N}` | Associates an asynchronous operation with an SBID. |
| `{$N.src}` | Waits for that operation's source consumption before conflicting reuse. |
| `{$N.dst}` | Waits for its destination completion before conflicting access. |
| Distance annotations such as `I@1` | Track a different class of instruction dependency; they are not interchangeable with SBID waits. |

These are GPU instruction dependencies, distinct from a CPU fence wait,
workgroup barrier, or Vulkan memory barrier. Intel's
[SWSB implementation](https://github.com/intel/intel-graphics-compiler/blob/master/visa/iga/IGALibrary/IR/SWSBSetter.cpp)
shows the separate source/destination tracking and handling of multiple
dependencies. It is a reference for the model, not evidence that ANV runs IGC's
scheduler.

We tested two conservative transformations:

- **Deduplicate satisfied waits.** Track unconditional waits inside a basic
  block; forget the relevant state whenever an SBID is reassigned, and reset
  at labels, control-flow boundaries, or unmodeled synchronization. Respect
  source versus destination completion. Do not remove a wait merely because
  its text appeared earlier in the file.
- **Combine adjacent waits.** Where supported for this target, combine adjacent,
  unconditional waits of the same kind into a masked `sync.allwr` or
  `sync.allrd`, retaining exactly the original SBID set. No arithmetic or
  memory instruction may move across the group.

For example, the tested assembler accepts this destination-wait combination:

```text
(W) sync.nop null {$1.dst}
(W) sync.nop null {$3.dst}

// Replaced by a mask containing bits 1 and 3:
(W) sync.allwr (1|M0) 0xa:uw
```

Predication, execution masks, SBID reuse, instruction-distance dependencies,
and control-flow joins remain part of the proof. The limited text rewriters
are prototypes for the observed dumps, not general optimizing assemblers.
Assembler acceptance alone does not prove a rewrite safe.

## Register evidence and its limits

For normally compiled pipelines, enable `pipelineExecutableInfo`, create them
with `VK_PIPELINE_CREATE_CAPTURE_STATISTICS_BIT_KHR`, and query named executable
statistics. Record the reported maximum live GRFs, subgroup size, spills,
fills, scratch, and workgroup memory. These are compiler diagnostics; the
available statistic names and meanings are implementation-dependent. See
[Khronos executable statistics](https://docs.vulkan.org/refpages/latest/refpages/source/vkGetPipelineExecutableStatisticsKHR.html).

The highest register number in disassembly is **not** maximum simultaneous
liveness. For example, a payload or end-of-thread use can name a high register
without that many registers being live through the main loop. Also distinguish
maximum live GRFs from the hardware's allocated register footprint.

With native-code overrides, this Mesa installation stopped exposing the
normal executable diagnostics used by our gate. The original strict check
therefore rejected the diagnostic run. We did not change production resource
validation to accept unavailable statistics.

The local `native-counters/vk_pipeline.cpp` instead has a diagnostic-only path
for the exact original M16 shape: active capacity 256, hidden 2304,
intermediate 1152, experts 128, Top-8, SIMD8, workgroup 64. For the reviewed
wait-only rewrites it records the original compiler bounds, gate/up=63 GRFs
and down=60, under:

```text
assembly_resource_evidence=original_liveness_bound_preserved_by_sync_only_rewrite
```

This is **inherited static evidence**, not a fresh Mesa measurement of the
edited binary. The accompanying `resource.proof` marker is bookkeeping; the
marker itself does not prove a transformation correct, and the prototype does
not hash-bind it to the replacement binary. Review the instruction and register
dataflow, resource requirements, and output comparisons behind it. Never reuse
that path for new registers, changed arithmetic, changed
geometry, or a different specialization. If resource evidence is unavailable,
report it as unavailable rather than treating missing values as zero.

## Measure the cause and the result separately

Native hardware counters worked through `VK_KHR_performance_query` on this
machine. Queue family 0 exposed 267 counters; the usual compute-only family 1
exposed none. The probe therefore uses family 0 for both diagnostic arms.
Those measurements do not replace production-family-1 timing.

Enumerate the current counter descriptions, units, storage types, and scopes.
Acquire the profiling lock, query the required pass count, reset the queries
before the pass sequence, and replay identical work with the appropriate
`VkPerformanceQuerySubmitInfoKHR::counterPassIndex`. The local stateless layer
probe checks output bytes after each replay. A stateful model replay would
also need its state restored. Follow the lifetime and synchronization rules in
[KHR performance queries](https://docs.vulkan.org/refpages/latest/refpages/source/VK_KHR_performance_query.html)
and the [counter-scope definitions](https://docs.vulkan.org/refpages/latest/refpages/source/VkPerformanceCounterScopeKHR.html).

Use three separate kinds of run:

1. **Correctness/resource checks:** original-versus-candidate FP32 bytes,
   routes, inactive canaries, and compiler diagnostics.
2. **Diagnostic profiles:** per-dispatch timestamps and hardware counters to
   test a bottleneck hypothesis. Counter replay can perturb timing.
3. **Performance acceptance:** identical whole-workload harnesses, inputs,
   warmups, cache policy, and timing boundaries, with profiling disabled.
   Alternate arm order and preserve ties and regressions.

Compare memory traffic at the same hierarchy level. Fewer modeled weight
loads or fewer L3 bytes do not establish fewer external-memory reads. Similarly,
a high stall percentage suggests a direction to investigate but does not
identify a particular instruction or register-bank conflict as the cause.
Static compiler cycle estimates are not measured runtime cycles.

## What the experiments actually showed

The original comparison processed the same real NVFP4 layer at active batch
256, using a fixed diagnostic activation fixture. Both XMX variants used
SIMD8 and reported zero spills/fills.

| Measurement | M8 baseline | Original M16 |
| --- | ---: | ---: |
| Gate/up maximum live GRFs | 54 | 63 |
| Down maximum live GRFs | 52 | 60 |
| Timestamp-profile whole-layer median | 27.57 ms | 38.88 ms |
| Whole-layer GPU-memory bytes read | 191.30 MB | 191.39 MB |
| Whole-layer L3 bytes read | 2.637 GB | 1.748 GB |
| Gate/up XVE stall | 21.88% | 60.07% |
| Gate/up thread occupancy | 97.31% | 97.25% |
| Gate/up XMX execution-slot count | 306,561,024 | 306,561,024 |

MB/GB above are decimal. The timing row comes from the timestamp-only run;
counter rows come from separate profiling passes. Full records and methodology
are in the local [counter report](build/prefill16-simd8/native-counters/REPORT.md).

The wider tile reduced L3 traffic and some ALU work but left measured external
reads essentially unchanged. Its higher stall fraction at similar occupancy
motivated investigation of operand scheduling and register lifetime.

In the dumped gate K loop, M8 placed 24 activation-load instructions before
its first matrix instruction and none afterward. Original M16 placed 16
before and 32 afterward, interleaved with six matrix instructions. Its compiler
scheduler mode also changed from `top-down` to `non-lifo`. Because M16 covers
twice the rows per tile, those static counts must not be interpreted as twice
the work for the whole layer. The interleaving is evidence supporting a
latency-hiding hypothesis, not proof of one particular stall source.

The wait-deduplication edit removed 458 gate/up and 113 down static wait
instructions. Combining adjacent waits removed a further 71 and 52
instructions. The tested variants matched all 589,824 FP32 output values and
the route bytes for the layer. The unedited reassembled M16 control and
deduplicated version measured:

| Timestamp-profile arm order | Control | Deduplicated |
| --- | ---: | ---: |
| Control first | 39.80 ms | 38.39 ms |
| Edited first | 38.69 ms | 38.75 ms |

These are three-repetition diagnostic medians, not confidence intervals.
Gate/up stall remained about 60.27% versus 59.61% in the counter run. The
initial apparent gain did not repeat when arm order changed; this edit does
not qualify as an accepted speedup. Coalescing waits also failed to establish
a win. Deleting instruction text did not remove the main measured bottleneck.

We then wrote a separate GLSL M16 kernel in
[`fresh16/`](build/prefill16-simd8/fresh16/), assigning each eight-row half to
an independent SIMD8 subgroup. This kept the original output-channel grids
but used 128 threads per workgroup. It reported gate/up=55 and down=53 live
GRFs, zero spills/fills, and byte-exact results across 3,022,848 tested FP32
values, including NVFP4/Q8 layers, active 256/64/8, and forced fallback cases.

The longer matched layer benchmark used eight excluded warmups and 21 samples,
only the outer GPU timestamps, and no per-dispatch queries or hardware counters:

| Arm order | M8 median | Fresh M16 median |
| --- | ---: | ---: |
| M8 first | 28.30 ms | 31.02 ms |
| Fresh M16 first | 30.02 ms | 30.77 ms |

Both runs used queue family 0 and the same active-256 fixture. The fresh layout
improves substantially over the original M16, but it has not beaten M8. Lower
GRF usage is useful evidence, not sufficient performance acceptance. These
layer timings are not full-model prefill or decoded-token throughput.

An additional fresh-M16 counter comparison returned gate/up stall fractions
of 20.05% for M8 and 19.27% for fresh M16, with unchanged XMX execution-slot
counts. However, the corresponding frequency summaries were 2.00 versus
1.37 GHz; down was 2.28 versus 1.83 GHz. Keep that run as diagnostic evidence,
not an accepted timing comparison. The raw data is in
[`fresh16/summary-execution.csv`](build/prefill16-simd8/fresh16/summary-execution.csv).
It suggests the original M16 stall problem is no longer the same bottleneck;
it does not establish a performance win or explain the clock difference.

## Adapt general Xe advice to this Xe-LPG+ kernel

General Xe tuning guidance provides hypotheses, not a configuration to apply
unchanged across Xe-LP, Xe-LPG+, Xe-HPG, and Xe2/3. In particular:

| Suggestion | Application here |
| --- | --- |
| Prefer SIMD16 by default | Keep **explicit SIMD8** for these XMX kernels. The tested matrix-fragment lane mapping and resource gates depend on it. Wider execution is a different implementation to validate, not an automatic utilization improvement. |
| Always enable varying subgroup size | Do **not** combine `ALLOW_VARYING_SUBGROUP_SIZE` with our required-subgroup-size structure. Vulkan forbids that combination. Our host already requests size 8 and checks executable widths. |
| Omitting that flag always emulates subgroup 32 | Too broad. Effective subgroup size depends on the explicit request, device properties, and SPIR-V version. SPIR-V 1.6 also permits varying subgroups without that flag. There is no missing flag to fix in our explicitly sized XMX path. |
| Reduce GRF pressure | Useful for operand lifetimes and scheduling even without spills. All accepted variants must still satisfy <=64 live GRFs and zero spills/fills. Do not equate that cap with the architecture's allocated per-thread register footprint. |
| Use FP16 everywhere | Keep packed FP16 operands and exact reconstruction, while preserving FP32 accumulation and the original operation order. `mediump` is not a guarantee of native 16-bit arithmetic or half the live register use. |
| Replace scalar loads with `vec4` | Test alignment, layout, and emitted `send` messages. A vector expression may be split, and contiguous lane addresses do not by themselves guarantee a uniform block/transpose message. Existing matrix loads are coalesced within a row but still address separate rows at a large stride. |
| UBOs or uniform reads eliminate memory messages | Some data can be pushed into the dispatch payload; an ordinary UBO or uniform SSBO access can still require a load. Moving every parameter to another buffer type does not establish a win. |
| Apply/remove `nonuniformEXT` as a speed control | It expresses a resource-indexing correctness requirement. Our hot projection uses fixed SSBO bindings and has no bindless descriptor-array selection to simplify. Ordinary per-lane element addresses inside one SSBO are a different issue. |
| Runtime local-array indexing always spills | It can produce indirect access, selection logic, or scratch; inspect the actual lowering. Small compile-time fragment accesses are preferable here, but do not assume scratch without compiler evidence. |
| Remove `precise`, approximate activation functions, or replace FP16 XMX with integer dots | These are numerical algorithm changes. They do not meet the current bitwise-parity contract. Keep explicit FMA/reconstruction and the existing SwiGLU expression tree. |
| Keep SLM below a fixed number of bytes per lane | Evaluate total workgroup SLM, its allocation granularity, bank mapping, barriers, and residency together. A universal 64–73 bytes/lane rule is not an occupancy model. |
| Upgrade to Mesa 26.3 to get Jay | That release enables Jay by default on **Xe2 and Xe3**. It does not establish a Jay optimization path for our Xe-LPG+ device or the installed Mesa 26.0.8. |

The subgroup restrictions are specified by
[Vulkan pipeline-stage valid usage](https://docs.vulkan.org/refpages/latest/refpages/source/VkPipelineShaderStageCreateInfo.html)
(`pNext-02754`) and the
[effective subgroup rules](https://docs.vulkan.org/spec/latest/chapters/shaders.html#shaders-subgroup-size).
See also the [Khronos descriptor-indexing example](https://docs.vulkan.org/samples/latest/samples/extensions/descriptor_indexing/README.html),
[Intel's SLM guidance](https://www.intel.com/content/www/us/en/docs/oneapi/optimization-guide-gpu/2025-0/shared-local-memory.html),
and the [Mesa 26.3 release notes](https://docs.mesa3d.org/relnotes/26.3.0.html).
The table's statements about our bindings, loads, and arithmetic come from the
local shader sources and assembly dumps, not a cross-generation throughput
assumption.

The most useful ideas for the next trial are therefore to make input loads
available earlier, shorten temporary lifetimes, and reuse decoded B operands
without holding two full row tiles live for too long. A possible later trial
is packing A operands by K panel so adjacent token rows occupy one contiguous
region. That requires matching gather, gate-to-down packing, all tail kernels,
and rare-row handling; it is not a safe one-line `vec4` substitution.

Three isolated prototypes are now in
[`scheduling/`](build/prefill16-simd8/scheduling/):

| Trial | Hypothesis | Current evidence |
| --- | --- | --- |
| `pair` | One SIMD8 subgroup reuses B for both eight-row halves, interleaving their three residual components. | CPU SPIR-V compilation passed. |
| `pair-preload` | The same implementation loads both A halves before the first matrix instruction. | CPU SPIR-V compilation passed. |
| `slm` | Two independent SIMD8 subgroups share one decoded B tile through 2 KiB of packed SLM, reducing duplicated weight decoding. | CPU SPIR-V compilation passed. |

The SLM trial uses consecutive 32-bit words across SIMD8 lanes at each access,
packs two FP16 values per word, and uses workgroup barriers before reading and
before overwriting the panel. Its barriers and extra messages are real costs
to measure. These prototypes are **not yet driver-resource-verified,
GPU-correctness-verified, or benchmarked**. GPU testing is deferred while the
user uses the device; none is enabled in the production executable.

## How to pursue a useful optimization

The objective is a shorter execution time for the **same complete workload**.
Use the assembly to decide what to change and the measurements to decide
whether to keep it.

1. **Target operand availability.** Identify activation loads, weight loads,
   unpacking, and their first consumers in the hot K loop. Test issuing
   independent loads earlier or preparing the next K panel while the current
   panel executes. Check every source/destination hazard and the extra live
   state; software pipelining may exceed the register budget.
2. **Balance tile reuse against scheduling freedom.** Experiment with smaller
   per-subgroup accumulators, different workgroup packing, or narrower output
   tiles. If the tile geometry changes, update the indirect dispatch grid and
   compaction contract together. Count the resulting duplicated loads and
   extra workgroups rather than assuming a larger M tile saves bandwidth.
3. **Investigate cooperation only where it saves measured work.** Sharing
   activation or decoded-weight panels could reduce repeated loads, but adds
   SLM, barriers, and occupancy constraints. Compare that complete cost with
   the existing cached loads before adopting it.
4. **Preserve numerical operations.** Keep NVFP4 decoding, FP16 residual-plane
   reconstruction, FP32 accumulation order, and the inline epilogue expression
   tree. An earlier helper-function extraction changed FP32 results despite
   apparently equivalent formulas; direct byte comparison caught it.
5. **Express a successful idea in maintained source where practical.** A GLSL
   lifetime/layout change lets Mesa regenerate register allocation, scheduling,
   and resource metadata. If the problem is in the compiler, a narrowly
   reproduced Mesa change is another route. A production native-code path
   would need explicit device/driver matching, metadata/resource validation,
   and a checked fallback; the current debug override is not that path.

Run one controlled variant at a time. Preserve the SIMD8 XMX requirement,
maximum live GRF <=64, zero spills/fills, and exact parity. Before accepting a
production change, run the repository configure/build/CTest gates, full prompt
logit and greedy-ID comparisons, and matched uninstrumented QA200/stress570
benchmarks. Capture the Mermaid profile separately. Commit an optimization
only after it meets the agreed correctness and performance criteria.

GPU experiments remain serial. Keep the existing 4-GiB available-memory guard
and 180-second host limit, and stop the batch after a real device loss. The
recorded Xe job timeout was 10,000 ms, or ten seconds. Changing that system
setting is not an optimization. Keep large artifacts on the workspace disk;
this machine's `/tmp` is tmpfs and consumes the same RAM budget.

## Sources and how to use them

The external references below were checked while preparing this document.
They describe interfaces and implementation models; all performance numbers
above come from this workspace's saved measurements.

| Reference | Use and limitation |
| --- | --- |
| [Mesa Intel environment variables](https://docs.mesa3d.org/envvars.html) | Dump/override controls and success messages. These are debug facilities; verify behavior against the installed Mesa version. |
| [Intel IGA source](https://github.com/intel/intel-graphics-compiler/tree/master/visa/iga) and [C API](https://github.com/intel/intel-graphics-compiler/blob/master/visa/iga/IGALibrary/api/iga.h) | Native assembly/disassembly and diagnostics. Match the platform and installed API version. |
| [Intel's kernel-ISA walkthrough](https://github.com/intel/opencl-intercept-layer/blob/main/docs/kernel_isa_gpu.md) | Explains building and using IGA. Its capture mechanism is OpenCL-specific; we use Mesa's Vulkan capture path. |
| [Intel SWSB source](https://github.com/intel/intel-graphics-compiler/blob/master/visa/iga/IGALibrary/IR/SWSBSetter.cpp) | Concrete scoreboard dependency handling. This is IGA/IGC code, not ANV's scheduler. |
| [Mesa NIR-to-Intel lowering, pinned source](https://chromium.googlesource.com/external/gitlab.freedesktop.org/mesa/mesa/+/03bff227db3d13b1ae95d717258a0e49fb5ab1b2/src/intel/compiler/brw/brw_from_nir.cpp) | Helps relate shader operations to Intel compiler instructions. This source snapshot is not the exact installed Mesa 26.0.8 build. |
| [Khronos shader modules](https://docs.vulkan.org/refpages/latest/refpages/source/VkShaderModuleCreateInfo.html) | The application-side shader input contract. |
| [Khronos executable statistics](https://docs.vulkan.org/refpages/latest/refpages/source/vkGetPipelineExecutableStatisticsKHR.html) | Compiler resource diagnostics and capture requirements. |
| [Khronos performance queries](https://docs.vulkan.org/refpages/latest/refpages/source/VK_KHR_performance_query.html) and [counter scopes](https://docs.vulkan.org/refpages/latest/refpages/source/VkPerformanceCounterScopeKHR.html) | Hardware-query setup, passes, locks, and scope rules. |
| [Khronos pipeline-stage rules](https://docs.vulkan.org/refpages/latest/refpages/source/VkPipelineShaderStageCreateInfo.html) and [subgroup rules](https://docs.vulkan.org/spec/latest/chapters/shaders.html#shaders-subgroup-size) | Required-size versus varying-size restrictions and SPIR-V version behavior. |
| [Intel SLM guide](https://www.intel.com/content/www/us/en/docs/oneapi/optimization-guide-gpu/2025-0/shared-local-memory.html) | Workgroup-level capacity, banking, and synchronization tradeoffs; translate the principles to Vulkan rather than copying SYCL calls. |
| [Mesa 26.3 release notes](https://docs.mesa3d.org/relnotes/26.3.0.html) | The documented Xe2/Xe3 Jay default; does not justify treating Xe-LPG+ as Xe2. |
| [Local counter report](build/prefill16-simd8/native-counters/REPORT.md), raw CSVs, assembly dumps, and [fresh-kernel logs](build/prefill16-simd8/fresh16/) | Evidence for this GPU, driver, model shape, and fixtures. Retain the artifacts when reproducing or reviewing a claim. |
