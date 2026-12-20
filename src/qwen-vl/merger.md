# Merger development notes

The standalone newspaper capture uses a 20×15 merged grid: 300 output rows and
1,200 patch rows. `vision_capture_merger` records the last residual and raw
normalization at their producing callbacks, followed by each affine, matmul,
bias and GELU result at its producing callback. Two runs produced byte-identical
captures for all nine stages. Captures are under `build/qwen-vl/row9/`.

The caller owns the FP32 residual and norm output, each `[1200,1152]`. The norm
output is also a zero-copy `[300,4608]` view for mm.0. The mm.0 and mm.2 weights
are F16 `[4608,4608]` and `[2048,4608]`; each matmul writes FP32 and each bias
is FP32. The two FP32 intermediate buffers may be reused after their last reads;
output `[300,2048]` and the four-byte finite flag are caller owned. All storage
must remain live through command replay. Post-norm, both matmuls, both biases,
GELU and the finite flag have passed standalone GPU correctness checks, as has
the full merger graph. GELU reproduces the reference's fused polynomial and its
tanh contraction (`-cl-mad-enable`). OpenCL's default contraction differed in
1,335 of 1,382,400 values; disabling contraction differed in 2,034.

The fused mm.0 bias, GELU and FP16 packing reuses the post-norm scratch and
feeds a packed mm.2. The packed values match a correctly rounded FP16 conversion
of all captured GELU values and the complete final FP32 output is bit-identical.
Paired unprofiled full-merger replay measurements, 21 samples per arm in each
order under one GPU lock, give:

| Variant | Forward median | Reverse median |
| --- | ---: | ---: |
| Separate bias, GELU and mm.2 | 29.416 ms | 28.794 ms |
| Fused pack and packed mm.2 | 24.105 ms | 23.676 ms |

Raw samples: `build/qwen-vl/row9/packed.csv` and `packed-reverse.csv`. An exact
float4 pack was indistinguishable from float2 across the same test and removed;
raw samples are `pack4.csv` and `pack4-reverse.csv`. This is a standalone replay
comparison, not inference throughput acceptance.

The last-residual-to-decoder-overlay comparison uses the packed merger and the
actual `vision_embed` kernel. Each arm checks the full overlay and finite flag
against the capture before timing. Under one lock, 21 alternating samples in
each order yielded:

| Handoff | Forward median | Reverse median |
| --- | ---: | ---: |
| Host readback and upload | 28.470 ms | 27.404 ms |
| Device copy | 25.040 ms | 24.438 ms |
| Direct device input | 24.493 ms | 24.277 ms |

Raw samples: `build/qwen-vl/row9/overlay.csv` and `overlay-reverse.csv`.
The device-copy and direct ranges overlap. Direct avoids a 2,457,600-byte copy
and a separate submission. This does not yet test logits, selected IDs, other
grid sizes, or a full image request.

A second 16×16 capture and a 28×28 black-image capture also pass exact GELU,
standard merger, and packed merger comparisons. Packed replay with both scratch
buffers poisoned with NaNs passes at 20×15 and 28×28. On the 784-row capture,
paired 21-sample full-merger replay medians were 86.754/84.156 ms standard and
71.628/70.498 ms packed, forward/reverse; raw samples are `packed-black.csv`
and `packed-black-reverse.csv`.

Prepacking the post-norm rows permits mm.0 and mm.2 to read FP16 input once per
row rather than convert it in each output tile. This reuses the same two scratch
allocations. At 300 rows, paired full-graph replay medians fell from
24.915/26.071 ms to 13.713/13.962 ms. The QKV-derived 64-row × 128-channel
SLM tile reduced them further to 6.044/5.950 ms; at 784 rows the 64-row SLM
medians were 18.805/16.797 ms versus 37.894/36.210 ms for global packed loads.
The 96-row SLM tile matched both captures and was indistinguishable at 300 rows
but faster at 784 rows: 13.403/12.826 ms versus 15.380/14.801 ms. Both SLM
kernels use SIMD8 and 128 GRFs with zero spills. The caller selects the kernel;
no unvalidated grid threshold is encoded.

Fusing flag initialization into the input pack and nonfinite detection into
final bias reduced 300-row full-graph medians from 5.285/5.250 ms to
5.058/5.044 ms, and 784-row medians from 14.292/14.317 ms to 13.679/13.654 ms.
The finite flag resets on every replay and correctly detects a nonfinite input
through the graph. The original, unfused paths remain available for comparison.

An isolated ggml/SYCL graph implements the same post-norm, two matmuls, biases
and GELU from captured residuals, with device-resident weights and inputs. It
matches the capture byte-for-byte before timing. Six alternating process pairs
at 300 rows gave mtmd graph medians 3.388–3.760 ms versus 5.094–6.232 ms for
the fused SLM64 graph. Both cover submission through completion; native also
checks finiteness. Raw per-sample evidence is in `mtmd-fused-pairs/`. Thus the
mtmd parity gate remains unmet. This result is independent of the model-level
image latency and pp/tg tests, which remain outstanding.

With the fused SLM64 graph and actual decoder overlay, 300-row medians for host
roundtrip, device copy and direct consumption were 8.214/9.168, 5.513/5.921,
and 5.285/5.792 ms, respectively, in forward/reversed order. Device and direct
ranges overlap; direct avoids a 2,457,600-byte copy and one extra submission.
Raw samples are `fused-overlay.csv` and `fused-overlay-reverse.csv`.

Eight alternating profiled dispatch samples clarify the tile tradeoff. At 300
rows the 64-row tile's median mm.0/mm.2 times were 3.295/1.251 ms and the
96-row tile's were 3.676/1.020 ms. At 784 rows these were 9.687/2.651 ms and
7.482/3.169 ms. The mixed 96-row mm.0 plus 64-row mm.2 choice did not show a
repeatable full-graph gain over 96/96. Profiles are diagnostic, and these two
grid sizes do not establish a dispatch boundary.

Other screened variants: a 128-row tile spilled in both GRF modes; staging K32
instead of K16 was slower; replacing contiguous lane gathers with an SLM block
read did not improve full-graph timing; and 16 output channels per subgroup in
256-GRF mode was slower. These trial sources were removed. The raw samples are
under `build/qwen-vl/row9/`.

With flag/bias fusion and SLM96 at 784 rows, six alternating process pairs
against the exact ggml graph gave 7.541–8.015 ms mtmd versus 11.781–12.773 ms
native process medians, 21 samples each. Native checks finiteness; the ggml
reference does not. Raw samples are in `mtmd-fused96-black-pairs/`. At 300 rows,
a 32-row SLM tile and a two-output-panel 256-GRF tile were both slower than
SLM64; moving the weight load before the barrier was slower as well.
