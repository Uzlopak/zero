# Native projector to decoder handoff

The test uses the decoder runner's own Level Zero context with all experts
resident (`max_expert_cache=0`), checks that no expert reads occur, and compares
both all 248,320 logits bit-for-bit and the selected ID. It runs the fused
merger from a pinned mtmd final residual, checks all output row bits and the
finite flag, and repeats after reset. It then runs the full native pipeline
from compressed JPEG and repeats the same comparisons. The device handoff
synchronously copies rows into decoder-owned device storage; releasing the
source view after the call is valid, but this is not zero-copy.

The original `build/qwen-vl/newspaper` decoder fixture matches the old
`row9/newspaper` output. That source had already been resized to 640×480 and
is suitable for the merger-only test. The actual `test-1.jpeg` decodes to
640×488 before mtmd resizes it. Its independent pinned mtmd merger callbacks
are `build/qwen-vl/row10/jpeg.{residual,output}.f32`; these must not be mixed
with the old fixture. The fresh decoder fixture copies the same prompt and
positions, uses the new mtmd output as host rows, and saves the host decoder's
logits using `vision_native_handoff_capture`. The fresh native pipeline and
merger both passed, with selected ID 1919 and zero expert reads.

Two opposite-order locked resident benchmark waves each measured seven pairs;
the first two pairs are warmups. Every timed decoder result was checked against
the saved host logits. In the intermediary-only old fixture, host/device
handoff medians were 2.755/1.462 ms and handoff plus prefill medians were
639.559/638.998 ms (ranges 604.978–695.157 / 601.546–668.496 ms). The fused
merger, timed separately, had median 13.709 ms. Both arms copy 2,457,600 row
bytes, host-to-device or device-to-device, plus the position map.

With the actual compressed JPEG and fresh reference, synchronous native
`Pipeline::encode` had median 381.898 ms (range 351.142–431.704 ms), including
compressed decode through device row output. After an untimed exact readback,
paired host/device handoff plus prefill medians were 617.066/613.734 ms (ranges
598.037–652.605 / 594.164–676.558 ms); handoff medians were 2.305/1.328 ms.
The paired handoff samples do not establish an overall inference speedup; the
pipeline timer is a separate native-only full-image scope. Raw samples are in
`build/qwen-vl/native-handoff/{host-first,device-first,pipeline-host-first,pipeline-device-first}.csv`.
The scripts `bench_qwen_vl_native_handoff.sh` and
`bench_qwen_vl_native_handoff_pipeline.sh` serialize each full paired wave
with the shared GPU lock and take the model, PLE, kernel directory, decoder
capture prefix, projector, merger capture prefix, width and height; the latter
also takes the compressed image path. Model load and expert residency occur
inside the lock and before timing.

A cache test also reserves device rows, runs the synchronous, finite-checked
pipeline directly into that allocation, publishes and looks up a device lease,
then releases the cache and lease after handoff but before prefill. The saved
logits and selected ID still match, demonstrating the decoder copy's lifetime.
`bench_qwen_vl_native_handoff_build.sh` builds the test and three benchmark or
capture tools through CMake in `build/`. The kernel directory must
contain the decoder and native pipeline kernels. The fresh logit capture uses
`vision_native_handoff_capture MODEL PLE KERNELS DECODE_PREFIX ROWS OUTPUT_PREFIX`;
copy the reference tokens, positions and pinned mtmd rows to the output prefix
before running it under the same GPU lock. The integration test takes
`MODEL PLE MMPROJ KERNELS DECODE_PREFIX MERGER_PREFIX GRID_W GRID_H [IMAGE]`.


The production check also sends the original compressed image through
`Projector::prepare_lease` twice, once cold and once from the device cache.
It compares the token and position maps with the capture, destroys the
projector before installing the warm request and releases the prompt before
prefill. Both runs must match the captured logits and selected ID with
the multi-slot FP32 queue layout enabled.
