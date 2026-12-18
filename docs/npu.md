# Intel NPU experiments for speech and vision

Can the NPU process incoming audio while the Arc 140T generates text,
without slowing either request? Test this first. Keep the GPU implementation
as the baseline for both models. Neither build nor plan depends on npunlock,
and per-token work stays on the GPU.

## What we know

On the Core Ultra 7 265H development machine, Linux reports a Meteor Lake
NPU (`8086:7d1d`) bound to `intel_vpu` at `/dev/accel/accel0`. We have
verified device discovery only. No Zero workload has run on this NPU.

[npunlock](https://github.com/hsfzxjy/npunlock/tree/621fc2c2c02f8fc3674d15a7e5fdc615a851cacb)
compiles custom C kernels for the programmable ACT-SHAVE cores and can
combine them with operations on the NPU's dedicated compute hardware
(DPU). Peak device TOPS cannot predict custom kernel speed. At the linked
revision, upstream verified Windows x64 on NPU3720. The
[Linux probe](https://github.com/hsfzxjy/npunlock/blob/621fc2c2c02f8fc3674d15a7e5fdc615a851cacb/wiki/PORTING.md)
is experimental. Building new kernels requires MoviTools. Check the
[supported types and layouts](https://github.com/hsfzxjy/npunlock/blob/621fc2c2c02f8fc3674d15a7e5fdc615a851cacb/wiki/LIMITATIONS.md)
against each stage's exact arithmetic before investing in a port.

## Test one stage at a time

1. **Verify Linux execution outside Zero.** Record the PCI ID, kernel,
   firmware, user-mode driver, compiler and npunlock revision. Run a stock
   graph, then a small custom kernel with known outputs. Confirm execution
   on the NPU and compare output bits. If either fails, record the failing
   step here and continue the GPU plans independently.
2. **Measure the handoff.** Compare a buffer both devices can access, if
   supported, with explicit copies through reusable storage. Verify ownership
   and synchronization in both directions. Count packing, conversions,
   transfers, waits and peak live and reserved bytes, including any duplicate
   weights. Shared RAM alone does not establish zero-copy access.
3. **Try [Qwen-ASR row 5](../src/qwen-asr/PLAN.md) first.** Time from
   GPU-ready mel frames through all three convolutions, GELUs and projection
   to rows the GPU encoder can consume. Test full 100-frame groups and
   partial tails. Keep intermediate activations on the NPU where possible.
   Compare exact rows and transcripts, then repeat during Qwen4 generation.
4. **Consider [Qwen-VL](../src/qwen-vl/PLAN.md) separately.** Start with
   decoded pixels through resize, normalization and patch embedding. Check
   byte rounding and patch order on several grids. Only extend a successful
   experiment to larger encoder sections one at a time. Include the return
   to the GPU and use fresh images with resident weights.

## Decide from end-to-end measurements

For each candidate, verify bit-identical stage outputs, benchmark, tune and
repeat before expanding it. Compare each workload alone and the same pair
running concurrently on GPU alone versus GPU plus NPU. Use the same input
arrival times, fixtures and resident models. Follow the
[benchmark rules](inference-benchmark.md) for repeated unprofiled
`zero bench` prefill and generation runs with all experts resident. Collect
profiles separately.

Record cold setup separately from warm requests. Report ASR real-time
factor and time to first partial and final transcript, or image time to
first token, alongside text prefill and generation throughput and peak RAM.
Keep an offload only if the target workload improves beyond run-to-run
variation without a measurable regression in the concurrent workload.
Record failed comparisons here too, including the cost that erased the gain.
