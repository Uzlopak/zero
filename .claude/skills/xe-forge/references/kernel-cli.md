# Kernel CLI and trials

## Resolve the installation

```bash
command -v xe-forge
command -v xe-forge-skill
xe-forge --help
xe-forge-skill benchmark --help
xe-forge-skill trial --help
```

In the Arc 140T workspace the local Xe-Forge checkout is `~/opt/xe-forge`, with tools under `.venv/bin/`. Inspect its revision with `git -C ~/opt/xe-forge rev-parse HEAD`. For an editable install, check both the package version and Git revision. Record the device, driver, Python interpreter, PyTorch and Triton builds, and native compiler/runtime for the selected path. An XPU-visible PyTorch installation only confirms the Python side. Check the native harness's device selection independently.

If Xe-Forge is missing and the task calls for setup, use an isolated upstream checkout and preserve the resolved dependency versions for reproducibility. The pinned checkout uses Python 3.11+ and `uv sync --extra intel` for Intel GPU, with `uv run xe-forge-skill --help` from that checkout as a smoke test. Use the installed environment when it already works. The upstream requirements and flag names can change. [Pinned package manifest](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/pyproject.toml), [Xe-Forge setup](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/README.md).

## Built-in benchmark

Use two self-contained kernel files and choose a workload spec or an immutable PyTorch reference with input factories. A kernel module supplies `Model` with the same constructor, `forward` arguments and output semantics as the oracle. Pass `--triton-baseline` when the baseline is a Triton implementation. A single compiled source can use a supported built-in wrapper. Multi-file sources, native graph runs and application-specific build pipelines need the host's own command. [Kernel inputs and oracle rules](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/KERNEL.md).

```bash
xe-forge-skill analyze reference.py
xe-forge-skill validate candidate.py --dsl triton
xe-forge-skill benchmark baseline.py candidate.py --dsl triton --device xpu \
    --triton-baseline --builtin-benchmark --reference reference.py \
    --spec workload.yaml --variant decode
```

- `analyze` gives a static PyTorch AST inventory. `validate` checks source structure and DSL constraints. Running on the target establishes build and execution viability. A missing input-factory warning on a kernel module can be expected when the workload spec or separate reference supplies those inputs.
- The independent reference establishes semantic correctness for both arms. Without it the baseline is the comparison oracle, so known baseline defects require a separate test. Keep the reference under control and record its revision or hash.
- When a spec declares `inputs:`, the executor generates tensors using the shape and dtype contract. To supply sorted indices, ragged offsets, masks, positive quantization scales, representative weights or persistent state, use reference factories and omit `inputs:`. The reference provides `get_inputs()` and optionally `get_init_inputs()`, with the spec's dimension keywords in their signatures when supplied. Without a spec the factories take care of the whole workload. A reference `canonicalize` can normalize legitimate output ordering before the comparison when using the reference workload path.
- Record the tolerance for each output class. Treat packed bytes, padding, row indices and state that must replay exactly as discrete data. Preserve NaN/Inf and tie semantics where supported by the operation. Add a host correctness gate if the built-in result leaves aliasing, in-place writes or replay outside the observable outputs and registered buffers.

A synthetic spec for a matrix multiply with `A[M,K]`, `B[K,N]` and one output of shape `[M,N]` follows. The tolerances are examples for this workload. The byte formula expresses tensor payload including the output and assumes all three are FP32. It represents ideal traffic, so label resulting bandwidth accordingly.

```yaml
inputs:
  A: {shape: [M, K], dtype: float32}
  B: {shape: [K, N], dtype: float32}
default_variant: decode
decode:
  - params: [A, B]
    dims: {M: 256, N: 8, K: 128}
    dtype: float32
    flop: "2*M*N*K"
    bytes: "4*(M*K + K*N + M*N)"
    rtol: 1.0e-4
    atol: 1.0e-4
decode-tail:
  - params: [A, B]
    dims: {M: 255, N: 7, K: 127}
    dtype: float32
    flop: "2*M*N*K"
    bytes: "4*(M*K + K*N + M*N)"
    rtol: 1.0e-4
    atol: 1.0e-4
```

For a stateful `Model`, `inits:` takes ordered mappings such as `- D_HEAD: D`. The value can be a dimension or literal. Name variants for their actual shape and dispatch. Check `default_variant` and pass an explicit `--variant` for a single-shape diagnostic. Pin both arms to the same layouts, data types and cache treatment.

## Weighted workloads and verdicts

- Add `weights: {decode: 0.8, decode-tail: 0.2}` when trace-derived baseline time shares support those weights. Omit `--variant` to benchmark the weighted set. Xe-Forge normalizes finite nonnegative weights with positive total and requires correctness at each shape. `--baseline-us` is rejected for a weighted run. Record the actual workload and trace used to derive each weight.
- Xe-Forge computes weighted speedup `1 / sum(weight / shape_speedup)`, treating withheld ratios as 1. Inspect the per-shape rows. `SLOWER_ON` signals a shape that clears the regression threshold even when the aggregate improves. Record shape-specific wins as dispatch candidates and validate the guard and fallback in the host.
- When a framework spec supplies `captured_us` per variant, the benchmark rejects a baseline slower than `XE_FORGE_BASELINE_SLACK` times the captured time per call (default `1.5` in the pinned implementation). Restore the real dispatch and compare equivalent timers when seeing `BASELINE_NOT_CAPTURED_KERNEL`. A host submit, multi-launch or whole-model time may be a different scope from captured device time for one kernel.
- `BENCHMARK_MIN_EFFECT` defaults to `0.02` in the pinned implementation. The built-in and weighted paths use it to gate small effects. A single-shape external harness supplies its own verdict and controls when it withholds `SPEEDUP`. `INDISTINGUISHABLE` records a timing tie under the stated gate. `NO_BENCHMARK_CONFIGURED` means choose the host runner or explicitly opt into the built-in executor. Read the verdict and timings as well as the exit code.
- A cached `--baseline-us` is useful only for the same shape and stable measurement conditions. Retiming both arms gives fresh evidence for a final claim. [Benchmark gate](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/src/xe_forge/skills/benchmark.py).

## Save and finalize trials

Run that sequence in a new experiment directory or set `--trials-dir` consistently. `trial init` snapshots the baseline. After `trial save`, use the returned ID and the saved trial path from the tree. Keep a one-change strategy label with each trial. Use `--parent ID` for a branch off a prior candidate.

```bash
xe-forge-skill trial init matmul baseline.py --triton-baseline --trials-dir trials
xe-forge-skill trial save matmul candidate.py --trials-dir trials \
    --strategy 'reduce accumulator tile size to lower register pressure'
xe-forge-skill trial status matmul --trials-dir trials
```

Set `trial_id` and `saved_trial` from the recorded tree before running the next block. `benchmark --trial-id` records a measured outcome for that saved source. The first passing measurement pins the tree to its variant or weighted set. Use another tree for incompatible workload contracts. For native builds, preserve the source-to-binary association as well.

```bash
xe-forge-skill validate "$saved_trial" --dsl triton
xe-forge-skill benchmark baseline.py "$saved_trial" --dsl triton --device xpu \
    --triton-baseline --builtin-benchmark --reference reference.py \
    --spec workload.yaml --variant decode --kernel-name matmul \
    --trial-id "$trial_id" --trials-dir trials
xe-forge-skill trial status matmul --trials-dir trials
xe-forge-skill trial best matmul --trials-dir trials
xe-forge-skill trial finalize matmul winner.py --trials-dir trials --require-measured
```

`trial result` can add validation metadata. It cannot create the tool-measured evidence required by `--require-measured`. A correct gated trial can finalize as parity. A correct but slower trial cannot. A finalized parity candidate still needs a user-relevant reason to adopt it. If using `trial init --require-profiles`, each specified counter group must be attempted for correct trials before saving or finalizing. [Trial manager](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/src/xe_forge/core/trial_manager.py).

## Launch an optimization engine

`xe-forge` is the optimization frontend. The API-based `dspy` engine runs the staged pipeline and reads `--stages`. `claude`, `codex` and `dspy-agent` use generated workspaces with an experiment tree and benchmark gate. `--engine codex` without `--auto-launch` prepares the workspace. `dspy-agent` starts its session directly. Use these modes within the user's optimization scope and restrict which code and artifacts the configured engine can read. Store endpoint credentials in the environment or a private config. [Engine and environment options](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/REFERENCE.md).

```bash
xe-forge -i baseline.py --reference reference.py -s workload.yaml \
    -n matmul --variant decode --dsl triton --device xpu \
    --engine dspy --stages memory_access,device_specific -o outputs/matmul_optimized.py

xe-forge -i baseline.py --reference reference.py -s workload.yaml \
    -n matmul --variant decode --dsl triton --device xpu \
    --engine codex --workspace workspaces/matmul --max-trials 8
```

In a workspace the explicit reference is the semantic oracle. In the pinned DSPy staged path the reference informs analysis and each stage compares against its parent. Independently compare the final output directly against the original semantic oracle, especially after several approximate transforms. Select a small relevant stage set and trial budget based on the measured bottleneck. Confirm the chosen engine can build and test the DSL on the actual device before starting a broad search. [Engine correctness behavior](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/KERNEL.md#what-decides-correctness).
