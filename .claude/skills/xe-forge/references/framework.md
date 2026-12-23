# Framework capture and proof

Open this reference for a user-requested model-wide Xe-Forge workflow. `xe-forge run` drives framework setup or reuse, model capture, kernel mapping and ranking, per-kernel optimization, optional fusion, and optional proof of the resulting patches. Start with the existing framework build when available. If the user already has a harness and wants one A/B or dispatch trace, use that harness through the [native workflow](native-benchmarks.md).

## Scope a run from captured work

- Choose the model revision/checkpoint, framework revision and backend, device, workload, dtypes, quantization and cache formats from the workload the user wants optimized. Record prompts or inputs, batch, context and repeat count. For text, separate prefill from decode and use `--rows` for distinct workload points where appropriate. Vision and action modes take different workload inputs. Verify the actual device placement and total memory budget before capturing a large model.
- Choose a separate run directory for a new workload. Pass `--framework-python` for an existing environment or pin `--framework-source URL@REV` when the task includes building one. The setup and capture engines may install dependencies, build frameworks or fetch/convert model files when those are missing. Keep builds, caches and temporary repositories within the scope of the task. Use `--reference-python` for patch checks when the framework runtime does not provide the reference dependencies.
- Use `--analyze-only` when the immediate goal is the dispatch map and ranked workload manifest. Choose a small `--top` or `--only` for targeted optimization. `--fuse` explores chains and `--prove` measures patched and control stacks together. Recheck which engine is configured before starting agent-driven steps. [Framework modes and flags](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/FRAMEWORK.md).

The following template assumes the assigned framework, interpreter, model and clone directory have been set in shell variables. The workload sizes are example values. Omit a flag only when its default matches the experiment.

```bash
xe-forge run --framework "$framework" --model "$model" \
    --framework-python "$framework_python" --device xpu \
    --workload text --batch 1 --input-len 512 --output-len 32 \
    --kernel-repos "$kernel_repos" --top 3 --analyze-only \
    -o results/xe-forge-capture

xe-forge optimize results/xe-forge-capture/kernels.yaml \
    --device xpu --kernel-repos "$kernel_repos" --only "$captured_kernel"
```

## Measure and map the launcher

A custom launcher writes `meta.json` in `$RAW_DIR` with framework, model, device, runtime settings, input hashes and repeats. For PyTorch it emits profiler traces. For non-PyTorch runtimes it writes `ops.json`, including op arguments and regexes identifying actual device kernel names. It honors `$FRAMEWORK_PYTHON` if proof overrides the interpreter. The installed capture template documents the precise environment and artifact schema. Check that any abbreviated instrumented pass still exercises the launches of interest. For speculative decode, a short trace can omit verification widths or rollback behavior exercised later. [Launcher contract](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/FRAMEWORK.md#the-launcher-contract).

```bash
xe-forge-skill capture run ./launcher/run.sh -o results/raw
xe-forge-skill capture parse results/raw -o results/capture.json
xe-forge-skill bound results/capture.json --json
```

- Capture collects plain workload outputs and instrumented device launches. Parse checks retained input hashes, data types, the raw capture manifest, and coverage against Unitrace. Inspect unmatched, missing or doubly claimed kernels and fix the mapping. Low coverage limits any claim about the full model.
- Determine whether the gain is in a kernel body, a vendor library call site, or a chain requiring a fusion. For a library route reproduce the actual primitive through the library's own API. For a fusion, confirm each producer and consumer, state boundary, launch dependency and realistic shape before optimizing. For memory/compute bounds, use representative calibration on the same device and name the assumed operations and bytes. A missing bound leaves the entire device-time share as a prioritization signal.
- Derive shape groups from captured inputs that select the same dispatch. Verify the measured representatives with `xe-forge-skill inputs check inputs.json --manifest kernels.yaml`. A `fuse check FUSIONS_JSON --capture CAPTURE_JSON` gate verifies captured ops and reference contracts. Coverage here depends on what the input workload actually did.
- `xe-forge calibrate --device xpu -o results/xe-ceilings.json` uses substantial buffers and a matmul. Set `--read-bytes`, `--matmul-n`, `--iters` and `--dtypes` for a bounded representative calibration if needed. Pass its path via `--calibration` when analyzing. Record calibration conditions and report GFLOP/s or GB/s under the stated scope.

## Keep evidence through integration

| Artifact | Inspect |
| --- | --- |
| `launcher/run.sh`, `raw/`, `capture.json` | Settings, repeats, actual runtime options, dispatch and device timing. |
| `name/`, `names.json` | Source and call-site attribution, library routes, unidentified share. |
| `analysis.json`, `kernels.yaml`, `specs/`, `records/` | Bounds, cutoffs, shape weights, the reasons each kernel was included or skipped. |
| `workspaces/`, `results/` | Trial logs and evidence, winners and patch application context, `SUMMARY.md`, `summary.json`, `PORT.txt`. |
| `fuse/`, `prove/` | Fusion validations and paired captures on the patched and control stack. |

Resuming the same request can reuse capture, kernel mappings and successful workspaces. Inspect their recorded workload, hashes and revisions. Preserve prior evidence by choosing a new directory when the workload changes. To optimize a manifest from an earlier `--analyze-only` run, use `xe-forge optimize` as shown above. Consult the upstream run docs for which steps rerun automatically. [Framework artifacts and resume behavior](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/FRAMEWORK.md#resuming).

For an authorized port, `xe-forge-skill upstream clone REPO --rev REV` creates a private shared checkout within the workspace. `upstream patch KERNEL_NAME --kind upstream` produces a patch preserving the operator interface. Use `--kind serving-only` when the integration needs a changed dispatch or interface. Save `PORT.txt`, `PR.md`, the patch and base revision. Sources such as native C++ still need a full build and normal-entry-point tests even when a patch applies. When stack checks are configured, include the evidence path in the stack verdict. [Port-back workflow](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/KERNEL.md#port-back-output).

`--prove` measures device time over alternating captures, and the framework's `patch check` has workload-specific output gates. If the user needs end-to-end performance or stronger domain-specific equivalence, run the project's own paired model harness and numerical checks too. For text, identify the token and state agreement contract as well as TTFT, prefill rate or steady decode throughput being reported. Preserve the raw paired samples, actual dispatched widths, and commands for the control and patched arm. [Proof and quality gates](https://github.com/IntelLabs/Xe-Forge/blob/0c0dfd799974f3ecfd60dc9b9a2d37a7514758fc/docs/FRAMEWORK.md#output-quality-checks).
