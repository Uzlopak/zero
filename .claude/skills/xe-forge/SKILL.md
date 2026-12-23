---
name: xe-forge
description: Use Intel Labs Xe-Forge to compare GPU kernel variants, run its Triton optimization stages, profile Intel Xe kernels, or validate model-level changes. Use for xe-forge and xe-forge-skill commands, native SYCL/XMX benchmarks, and Xe-Forge trial or capture results.
---

# Xe-Forge

## Choose the workflow

| User's task | Start here |
| --- | --- |
| Compare working Triton or Gluon kernel files | Use `xe-forge-skill benchmark --builtin-benchmark` with a workload spec or semantic reference. Read [Kernel CLI and trials](references/kernel-cli.md). |
| Compare native SYCL/ESIMD, C++, an existing application, or different dispatch modes in one binary | Use `xe-forge-skill benchmark --external-benchmark` with the host's harness. Read [Native and external benchmarks](references/native-benchmarks.md). |
| Improve an existing kernel | Use a manual trial loop for targeted changes or `xe-forge` for the requested optimization engine. Read [Kernel CLI and trials](references/kernel-cli.md) and [Optimization and profiling](references/optimization.md). |
| Find hot kernels, map dispatch, or explain a regression | Use the workload's existing launcher with Unitrace, or `xe-forge-skill profile` for a supported standalone `Model`. Read [Optimization and profiling](references/optimization.md). |
| Capture, rank, optimize, or prove patches across a framework | Read [Framework capture and proof](references/framework.md). For the local llama.cpp fork and its graph-enabled decode, also read [Arc 140T and llama.cpp](references/arc140t-llama.md). |
| Use Hugging Face’s bundled `xpu-kernels` skill or prepare a Triton kernel for Kernel Hub | Read [Hugging Face XPU Kernel Skill and Kernel Hub](references/hugging-face.md). |

## Run the comparison

1. Identify the actual target device, backend, workload and baseline dispatch. Record the Xe-Forge revision or package version and use its local `--help` to confirm flags. This skill's command examples were checked against Xe-Forge 0.4.0 at `0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc`. The paper describes an earlier Triton pipeline. [Pinned Xe-Forge source](https://github.com/IntelLabs/Xe-Forge/tree/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc), [Xe-Forge paper](https://arxiv.org/abs/2605.26118v1).
2. Keep the reference, input factories, benchmark boundary and tolerances fixed. Use the same inputs, weights and initial state in both arms. Check the baseline and candidate against the independent oracle when available. Include output buffers, state writes, tails and fallback dispatch whenever the change touches them. Verify correctness before timing each case.
3. Establish that both arms launch what you intend. Profile separately from the performance run. Explain a candidate using the dispatch, launch properties and counter evidence actually observed on the target. Use a small representative run before a sweep, following the host repository's GPU constraints.
4. Compare warm arms under the same timing scope. Pair or alternate runs when the host harness supports it, retain raw samples, and repeat close results and proposed dispatch boundaries. Keep device execution time, host submit-to-completion time, setup cost and model throughput distinct. Keep a tie or a failed gate visible in the result.
5. For optimization, change one hypothesis per trial, use compile, mismatch and timing diagnostics to choose the next edit, and remeasure the best correct candidate. Preserve the baseline and record the shape, format and dispatch scope where the candidate wins. Run the feature's normal integration path before drawing a model-level conclusion.

## Report the result

Give the exact command and input or variant names, GPU and toolchain, control and candidate dispatch, correctness coverage, timing boundary and units, paired estimates and spread where available, and links to raw evidence. When device, shape, correctness or measurement evidence is missing, state the specific gap. Report `SLOWER`, `SLOWER_ON` and `INDISTINGUISHABLE` when the evidence supports those verdicts. When the user only requests comparison of existing kernels, the external harness or built-in executor can answer it directly without an optimization session or LLM endpoint.
