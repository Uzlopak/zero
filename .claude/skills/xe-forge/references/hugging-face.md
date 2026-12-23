# Hugging Face XPU Kernel Skill and Kernel Hub

## Choose the companion workflow

Hugging Face packages `xpu-kernels` as a companion Agent Skill with its own benchmark scripts and a curated Xe2 knowledge base. It starts from a PyTorch reference or an existing Triton kernel and produces a self-contained Triton module with a `Model` wrapper. Use the companion when the requested workflow is that standalone bundle or when the task includes packaging Triton for Kernel Hub. Use the installed Intel Labs Xe-Forge CLI for the workflows in this skill, including native SYCL benchmarking and framework captures. [Intel XPU Kernel Skill article](https://huggingface.co/blog/danf/intel-xpu-kernels-skill), [Companion skill source](https://github.com/huggingface/kernels/tree/main/kernel-builder/skills/xpu-kernels).

When asked to install the companion, the documented Codex command with a working `kernel-builder` is below. It installs into the current project by default. Read the installed skill's `SKILL.md` and `scripts/config.yaml` for the actual execution contract and record the bundle revision. [Hugging Face skill installation](https://huggingface.co/docs/kernels/cli-skills).

```bash
kernel-builder skills add --skill xpu-kernels --codex
```

## Use the trial evidence

The companion's `analyze_kernel.py`, `validate_triton.py`, `benchmark.py`, `trial_manager.py` and `xpu_profiler.py` belong to its bundled revision. Follow its own flags, tree layout, trial budget and optional VTune configuration. The standalone Xe-Forge CLI has its own benchmark opt-in, external-runner protocol, trial-recording logic and framework commands. To use this skill with the full CLI, follow [Kernel CLI and trials](kernel-cli.md) and [Optimization and profiling](optimization.md).

For Triton on Xe2, the companion references give useful hypotheses and debugging cases. Verify compiler and device capability on the target.

- Compare tensor descriptor and ordinary pointer paths with the real alignment, pitches and tails. Check the current descriptor API and inspect lowering. For block-pointer loads, cast offsets wide enough before multiplying a large batch index by its stride and use dimension indices in `boundary_check`.
- Preserve logical head dimension and layout when tuning Flash Attention. The companion reports correctness failures when treating `BLOCK_D` as an independent autotune knob in its attention templates. Keep it tied to the actual head dimension's padding rule in those templates, then sweep query/key tile sizes, stages and warps. Test causal mask boundaries and varied sequence lengths.
- Estimate GRF pressure from the live accumulator and operand tiles to prune obviously bad autotune candidates. Account for extra accumulator or weight tiles in fused Gate/Up and for multiple live pipeline stages. Keep a viable configuration and use measured resources and timings to choose among borderline candidates.
- Tie swizzling to the actual two-dimensional tile counts and handle a shorter final group. Restore output state before autotuning configurations with atomic accumulation or in-place writes. Recheck the finished kernel with the real caller and realistic data. [Companion Triton guidance](https://raw.githubusercontent.com/huggingface/kernels/main/kernel-builder/skills/xpu-kernels/SKILL.md).

The article reports a separate Arc Pro B70 evaluation, including 1.26× geometric mean over PyTorch eager across 100 KernelBench Level-2 workloads and 2.8× geometric mean over vLLM Triton attention and MoE baselines across 24 configurations. Those measurements are kernel-level. Preserve the exact baseline and workload count when citing either the article or the attached paper. The native Arc 140T workflow uses its own target and timing methodology. [Article evaluation](https://huggingface.co/blog/danf/intel-xpu-kernels-skill#evaluation), [Xe-Forge paper](https://arxiv.org/abs/2605.26118v1).

## Package an approved Triton result

If the user asks for a Kernel Hub deliverable, keep the correctness and timing evidence for the finalized kernel. Adapt the source to the project's `build.toml` and exported Python API, declare the XPU build variants, and retain upstream and licensing information. Verify the package locally and compare its normal exported entry point against the same oracle. Preserve any required autotune configuration files and test the supported shape ranges from the exported API. [Writing a kernel package](https://huggingface.co/docs/kernels/builder/writing-kernels), [Kernel Builder CLI](https://huggingface.co/docs/kernels/builder-cli).

```bash
kernel-builder check-config "$kernel_project"
kernel-builder build "$kernel_project"
```

Upload only on the user's explicit request and use their chosen repository, visibility and revision policy. Validate the uploaded artifact through `kernels.get_kernel` with the version or revision the consumer will use, then exercise the exported callable on XPU. Use the installed `kernel-builder upload --help` for the exact flags. [Kernel Builder upload](https://huggingface.co/docs/kernels/builder-cli#kernel-builder-upload), [Using Hub kernels](https://huggingface.co/docs/kernels/quickstart).
