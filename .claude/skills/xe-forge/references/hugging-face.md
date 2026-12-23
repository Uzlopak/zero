# The Hugging Face `xpu-kernels` companion

The repo also carries Hugging Face's [`xpu-kernels` skill](../../xpu-kernels/SKILL.md). It writes Triton kernels for
Battlemage with its own scripts and can package them for Kernel Hub
([article](https://huggingface.co/blog/danf/intel-xpu-kernels-skill),
[source](https://github.com/huggingface/kernels/tree/main/kernel-builder/skills/xpu-kernels)).

zero has no Triton kernels, runs no Triton at inference and publishes no kernel packages. Use this skill and
[tune-kernel](../../tune-kernel/SKILL.md) for kernel work here.

## What can be borrowed

Its references are a source of ideas, each to be tried as an assembly variant and measured on the 140T.

| Idea | Check in assembly |
| --- | --- |
| Estimate register pressure from live accumulators and operands before building. | Count GRFs for sums first ([worked example](../../../../docs/simd8-performance.md)). |
| Fold Gate/Up and other epilogues into the matrix kernel. | Extra accumulators can cost the gain; zero spills. |
| Cover attention's causal boundary and varied sequence lengths. | Add these cases to the studio tests. |
| Restore outputs that accumulate or are written in place before each variant. | List them under `outputs:`. |
| Handle the short final group when swizzling tiles. | Add a partial-tile case. |

## Do not carry over

- Its Xe2 tile sizes, warp counts, large-GRF advice and speedup figures.
- Tolerance-based correctness: zero requires identical bits unless a numerics change is agreed.
- Its Python scripts in `./scripts/`, which AGENTS.md forbids.

Publishing anything to Kernel Hub or another outside service needs the user's explicit request.
