# Optimization and profiling

## Apply the paper's method

The paper starts from an already working Triton kernel. An analyzer classifies its opportunities, the planner selects stages whose issues are present, and each transformation is verified against the workload. Re-analysis follows every stage. A rejected candidate leaves the last accepted implementation available. Use this method for manual optimization as well as for interpreting a Xe-Forge log. [Paper, sections IV–V](https://arxiv.org/abs/2605.26118v1).

Chain-of-Verification-and-Refinement (CoVeR) uses a small retry budget. Propose one change, check syntax and structure, build and run on the target, compare outputs and state, then measure. Feed the first concrete failing observation into the next edit. Save the patch, input case and diagnostic before changing direction. Preserve the fixed harness and oracle throughout the loop. Recheck a fallback candidate through the same gates. For best-of-k searches, remeasure finalists with fresh pairs so the winner can clear measurement variation.

| Stage | Investigate | Evidence for acceptance |
| --- | --- | --- |
| `analysis` | Trace actual launches, identify dominant work and collect a few real shapes. | Baseline correctness, dispatch and warm timings are reproducible. |
| `algorithmic` | Hoist invariant work, remove redundant arithmetic, use algebraic structure or a different reduction. | Derive equivalence, check accumulation order, cancellation and edge cases, and include any preprocessing. |
| `discovery` | Explore a workload-specific idea outside standard templates, such as a reusable weight statistic. | Write the invariant, ownership, invalidation and amortization assumptions, then measure across representative reuse lengths. |
| `dtype_fix` | Remove redundant conversions or change accumulator or intermediate precision. | Compare outputs against the original oracle and follow errors through any downstream quantization or nonlinearities. |
| `fusion` | Combine launches, fold epilogues and avoid materializing intermediate tensors. | Check external consumers, layouts, aliasing and state, and measure removed launches and traffic against extra register or SLM pressure. |
| `memory_access` | Coalescing, masks, access order, prefetch, shorter live ranges and traffic. | Test strides, partial tiles and padding. Check actual memory and spill behavior. |
| `tensor_descriptors` | Triton address generation and descriptor-based loads. | Check alignment, shape, strides, boundary behavior and lowering for the installed backend. |
| `persistent_kernel` | Reuse data across tiles in long-lived programs. | Check work distribution, synchronization, oversubscription and tail coverage. Derive grid sizing from the target. |
| `device_specific` | Tile shapes, workgroup/subgroup or warp counts, GRF mode and tile scheduling. | Verify launch geometry, occupancy, XMX instructions where expected, and timings on the actual GPU. |
| `autotuning` | Search a bounded set of viable configurations keyed on the dimensions and formats that change the winner. | Keep cold autotuning separate, check all supported keys and tails, and rerun close winners. |

Planner edges apply when the participating stages are selected. Algorithmic and discovery precede dtype and fusion. Dtype precedes fusion. Memory access precedes descriptor rewrites. Fusion and descriptor work precede device tuning, which precedes autotuning. The pinned implementation calls the Triton stage `tensor_descriptors` and accepts `block_pointers` as an alias. The paper describes the earlier `tl.make_block_ptr` pass. Verify supported DSL stages with the installed registry and use `tl.make_tensor_descriptor` only where the backend and workload support it. [Planner](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/src/xe_forge/planner.py), [Stage and DSL matrix](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/KERNEL.md#dsls-and-their-stages).

The authors evaluated on Arc Pro B70 (Battlemage Xe2). Their abstract reports a 1.17× geometric mean over PyTorch eager across 97 Level-2 KernelBench cases and 2–13.3× over the original Triton implementation for tested Flash Attention shapes. Their warmup, cache flushing, compiler/backend, and tolerance settings describe that experiment. Label equivalent FLOP/s based on work in the original algorithm when a candidate eliminates operations. For Arc 140T or native ESIMD, query and measure the local hardware. Treat 32 Triton warps, large GRF mode, tile sizes and occupancy advice from the paper as hypotheses. [Paper, sections V–VII](https://arxiv.org/abs/2605.26118v1).

## Select an Intel Xe optimization hypothesis

- **Idle GPU or too little parallel work.** Count actual tiles, including tails, and compare the eligible workgroups with the device's geometry. Try smaller output tiles or bounded Split-K when the added reduction and scratch traffic can pay for themselves. Check each slice boundary and cover cases on both sides of the dispatch cutoff.
- **High GRFs or spill.** Shorten lifetimes, shrink accumulator tiles or split an epilogue. Check the compiler's selected GRF count and scratch usage after each candidate. More registers can reduce spilling and also reduce resident threads. Verify on the specific instantiation and target.
- **Memory-bound.** Check requested bytes against measured throughput and cache behavior. Coalesce contiguous lanes, reuse data already in registers, reduce written intermediates or use supported block loads. Compare alignment, pitch, tile and tail cases. Hold the arithmetic and layout constant where possible when comparing Gather, SLM and Native-2D.
- **Compute-bound.** Confirm DPAS or another intended XMX lowering, opcode shape, accumulation precision and source packing. Compare instruction mix and utilization where counters support it. Validate accumulation and output handling across full and partial tiles.
- **Many small launches or copies.** Trace operator boundaries, graph replay and waits. Try fusion or graph submission changes only within the lifetime and dependency contract. For an `in_order` queue or graph, check the storage addresses stay valid over replays and that the consumer observes the most recent write.
- **Lowering error or compile regression.** Save TTIR/TTGIR or SPIR-V/IGC diagnostics as available. Reduce to the smallest failing shape and configuration. Check ISA for unexpected emulation, spills or scalarized loads. Use repository-specific fallback dispatch for ineligible shapes and validate it directly.

When extending Xe-Forge's knowledge base in an upstream contribution, use the device and DSL paths already present under `knowledge_base/`. Distinguish compiler constraints from tuning patterns. Tag the stage, affected target and workload and include a reproducible case for a new constraint. Review how the loader handles unknown stages and aliases. [Pinned knowledge base](https://github.com/IntelLabs/Xe-Forge/tree/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/knowledge_base).

## Profile source modules and native workloads

For a supported standalone `Model` with a spec or reference, profile the same workload and variant measured by the benchmark. `--metric-group all` collects the two unitrace groups sequentially. Add `--assembly` for JIT IGC shader dumps and `--parent-profile DIR` to compare with retained resources from the control. `--tool auto` can fall back to VTune. Check the log for which tool ran and what it collected. [Xe-Forge profiling](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/PROFILING.md).

```bash
unitrace --metric-list
xe-forge-skill profile candidate.py --spec workload.yaml --reference reference.py \
    --variant decode --tool unitrace --metric-group all --warmup 5 --iters 20
```

For an existing SYCL executable, use Unitrace directly with the same native launcher and device environment used by the application. Use the device timeline to identify launches, copies, host gaps and graph replay. Check `unitrace --help` on the installed build for timeline flags. Preserve the verbose timing output and a separate timeline if both answer different questions.

```bash
unitrace --device-timing --verbose ./native-launcher "${native_args[@]}"
```

- In verbose output match the full kernel instantiation and record group size, launch count and geometry, GRFs, private memory, scratch bytes and SLM. Compare the same launch role between arms. Reordering kernel calls or running another dispatch can change which kernels are aggregated under a similar name.
- `ComputeBasic` can provide memory traffic, occupancy and EU/ALU activity, including the XMX pipe where the device reports it. `EuStallSampling` localizes stalls by instruction address. Missing groups, insufficient samples, parser failures and measured zero each mean something different. About 25 µs is the pinned frontend's starting interval. Coarser sampling misses short kernels, and some builds can emit truncated data at tighter intervals. Preserve device timing when counter collection is unavailable.
- Use VTune `gpu-offload` for supported hardware-counter diagnosis when appropriate. Use GTPin to study instruction or basic-block hotspots in a known native kernel instance. Use `ocloc` to inspect actual AOT lowering. Reconcile resources and spill with ordinary Level Zero launch properties, and measure performance again without profiling.
