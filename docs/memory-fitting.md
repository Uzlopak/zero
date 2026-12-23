# Choosing an expert cache to fit available memory

Use `--fit-dry-run` with `zero` or `zero serve` to see how much memory a
configuration is expected to need. Set [the model and engram paths](../README.md#run-qwen4)
and use the same context, draft options and parallelism as the intended run.

```sh
./build/zero serve -m "$MODEL" --ple "$PLE" -c 262144 --fit-target 4096 --fit-dry-run
./build/zero serve -m "$MODEL" --ple "$PLE" -c 262144 --fit-target 4096
```

The first command prints a plan to stdout and exits. It reads model metadata
and checks any existing packed experts. If the plan uses disk-backed experts,
it opens a temporary Level Zero context to check driver support for command
list jumps. It does not upload the weights, create an expert file or start
the server. The second command recalculates the plan with current memory,
prints it to stderr and starts the server.

| Option | Effect |
| --- | --- |
| `--fit` | Select expert placement automatically, leaving 2,048 MiB free by default. |
| `--fit-target N` | Enable fitting with an additional reserve of N MiB. Zero leaves only the engine's mandatory memory checks. |
| `--fit-dry-run` | Enable fitting and exit after printing the estimate. |

With no fit option, placement stays as specified, with all experts resident by
default. Fitting preserves the requested context, KV types, number of sequences
and drafting settings. It prefers resident experts. If they exceed the available
budget, it tries [disk-backed experts](expert-streaming.md), largest slot count
first. An explicit `--expert-cache-max-slots N` fixes placement, including zero
for all resident. Specifying `--expert-cache-unpacked-path DIR` requests disk
placement. With multiple sequences, the planner counts expert storage,
overflow and readers once. With resident experts, paged slots also share
[temporary prompt buffers](prefill-investigation.md#sharing-scratch-across-serving-slots).
Each slot still needs its own state, routing lists, prompt inputs and
intermediates that survive a scheduler pause. Streaming budgets every
slot's full prompt workspace. The joint graph allowance remains conservative
because command lists and sampling controls are private to each recording.

The fit target also becomes the expert cache's memory pressure target unless
`--expert-cache-memory-reserve-mib` is set explicitly. A higher explicit pressure
target reduces the number of slots that can fit. If no configuration fits,
Zero reports the estimated shortfall and exits. At runtime, memory growth
checks and cache eviction still apply.

The printed command fixes the chosen slot count and omits the fit options.
Set `ZERO_PROMPT` and `ZERO_API_KEY` before using it if the original command
included `--prompt` or `--api-key`. The report hides both values.

## Reading the estimate

For eligible single-sequence Qwen4 35B-A3B runs with either KV cache type, the optional
[adjacent prefill graph](prefill-investigation.md#routing-adjacent-chunks-in-the-runner)
appears separately from the required peak. On the tested model the
1,024-token prefill workspace uses 337.5 MiB. The optional graph adds
120.1 MiB, including 32 MiB for the second chunk's normalized rows and
88.1 MiB for command lists and host buffers. The ordinary graph borrows
its normalized rows from attention scratch. The paired graph needs both
sets of rows while the same scratch holds routed expert outputs.
The runner checks headroom when a full 2,048-token prefix arrives.
If the graph would consume the reserve, the two chunks run separately
with the same resident experts.

All amounts are MiB. On an integrated GPU, available host memory includes
`MemAvailable` and the driver's `GPUReclaim`. A tighter Linux cgroup memory
limit reduces that budget. Zero checks the remaining headroom in accessible
v1 memory or v2 cgroups, including parents. The charged usage can include
file cache that the kernel may subsequently reclaim.

- **Startup** includes shared weights, initial sequence state, prefill buffers,
  draft and verification buffers, command lists and temporary loading space.
  The engram stays on disk. A multi-sequence run allocates only the initial
  pages of each growing cache at startup.
- **Peak** takes the larger of startup and a run with full contexts and expert
  caches, the configured checkpoint RAM budget and room for cached joint
  graphs. Three expert projections per layer are rounded independently to
  2 MiB pages. The estimate includes a full layer of host staging even with
  packed experts, since direct placement can fall back to staging.
- **Disk prompt cache staging** applies with [`--cache-disk`](disk-cache.md).
  Peak memory includes one incoming checkpoint at full context and a heap
  copy for the shared background writer, capped by the disk limit for that
  copy. This allowance also applies when the RAM store is disabled.
- **Minimum available** includes the selected reserve and checks the runner's
  startup floor and the 1 GiB margin on growth of mapped buffers. The estimate
  includes allowances for driver command lists, allocation padding and
  workspaces. Other applications can change available memory after the check.

## Arc 140T validation

An initial real-model check used Qwen4-35B-A3B UD-IQ4_XS, a Q8_0 engram,
packed experts, 64 slots per layer, 8,192 context, one sequence and a
4,096 MiB fit target. The request processed 4,033 prompt tokens and filled
all 2,560 expert slots. The system-wide decrease in available memory was
5,414 MiB when the server became ready and peaked at 10,382 MiB during
the request, sampled every 200 ms. These figures include other processes
and reclaimable memory. The initial estimate of 5,113 MiB at startup was
low. The planner now allows for both native command lists at every prefill
width and layer, adding 640 MiB to this configuration.

Repeating that request with the revised planner produced the following
system-wide measurements. The 123.4 MiB difference at peak illustrates the
uncertainty of a forecast on a shared machine. Keep a reserve for other work.

| Measurement | Estimate (MiB) | Observed decrease in available memory (MiB) |
| --- | ---: | ---: |
| Startup | 5,752.6 | 4,917 |
| Peak during request | 11,656.6 | 11,780 |
