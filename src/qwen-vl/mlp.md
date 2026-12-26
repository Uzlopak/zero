# First-block MLP development

The measurements below describe the initial block implementation. The
[current pipeline](pipeline.md) uses updated SIMD8 assembly for both MLP
projections and QKV. Its checks include the full decoder and text throughput.

The standalone capture copies each tensor at its producing mtmd callback. The
640×488 newspaper source yields a 20×15 merged grid (1,200 patches); its
post-attention residual matches the row 6 capture byte-for-byte. Two independent
runs of a second newspaper image were byte-identical across all ten captured
stages. A 1024×1024 black source yields the maximum 4,096-patch grid.

`record_mlp` borrows distinct device buffers and preserves the residual. With
`vl_mlp_up`, scratch0 is FP32 `[P,4304]` and scratch1 is F16 `[P,4304]`. The
row 5 norm pack writes `[P,1152]` into scratch1, up writes biased FP32 values
into scratch0, GELU converts into scratch1, and down writes bias plus residual
to the caller's FP32 `[P,1152]` output. This four-dispatch path matches the
captured norm after FP16 conversion, biased up values, GELU after FP16
conversion, and final output bit-for-bit.

The groups of `vl_mlp_up_fused` are {block of 64 rows in a pass, chunk of 128
channels, pass of 32 blocks}: rows go first inside a pass, so that the pass's
input stays in the L2.

With `vl_mlp_up_fused`, the producer adds bias, evaluates the reference tanh
GELU and stores F16 in scratch0. Down consumes it directly. Scratch0 then needs
only F16 `[P,4304]`; scratch1 needs only F16 `[P,1152]`. Three dispatches produce
the same final output exactly on 4, 1,200 and 4,096 patches. Guarded, poisoned
scratch and changed-input replay pass. Kernel ABI, resources and buffer
addresses must remain live through replay.

All kernels use logical SIMD8 and zero spills. The up projection's final
128-channel workgroup includes a tail: inactive channels still reach both
barriers and do not write outside the 4,304 channels. Down's two additions keep
the same bias and residual rounding points as mtmd. The tanh path preserves the
reference's fused polynomial and `-cl-mad-enable` behavior.

Paired unprofiled replay, 21 samples each in both orders, gave the following
median milliseconds. Inputs and weights were already device-resident; each arm
verified the complete output before timing. Raw samples are under
`build/qwen-vl/row7/`.

| Patches | Separate norm/up/GELU/down | Fused up/GELU |
| --- | ---: | ---: |
| 1,200 | 5.604 / 5.595 | 5.645 / 5.643 |
| 4,096 | 18.862 / 18.856 | 18.080 / 18.229 |

The fused path ties for newspaper and is faster for the largest fixture, while
using less live scratch. A 256-patch scratch-tiled implementation matched
exactly but was slower in both cases; at 4,096 patches the fused full/tiled
medians were 18.139/18.543 vs 22.308/22.912 ms. The tiled trial was removed.
A 96-row SLM tile, an interleaved producer/consumer layout, and paired 32-bit
stores did not show a reliable complete-graph gain and were removed.

Against an isolated ggml/SYCL graph of the same captured MLP, six alternating
process pairs with 21 samples each show that the row-7 gate is still unmet:

| Patches | mtmd process medians | Fused native process medians |
| --- | ---: | ---: |
| 1,200 | 4.752–4.851 ms | 5.708–6.106 ms |
| 4,096 | 15.013–15.341 ms | 18.021–18.189 ms |

Both graphs verify exact final output before timing and time resident inputs
through synchronous graph completion. `xe-forge-skill` independently reported
`SLOWER` on the newspaper input (4.932 vs 6.197 ms) using the external adapter.
Full inference acceptance remains pending.

A paired complete first-block comparison includes the preceding native LN1,
QKV/RoPE, interleaved attention and projection/residual. Both MLP paths match
the captured final block output. At 1,200 patches, 21 paired samples in each
order gave separate/fused medians 16.014/15.830 ms and 18.950/18.748 ms; at
1,024 patches they were 12.010/12.222 ms and 13.078/13.298 ms. Ranges overlap;
the fused path's performance is indistinguishable by the paired spread rule,
so its smaller scratch is the deciding benefit.

The complete mtmd-equivalent GGML graph was also checked bit-for-bit. Xe-Forge
paired first-block comparisons, resident patch input through completed output,
reported `SLOWER`: newspaper mtmd/native 10.505/14.500 ms (0.73×) and PNG
9.349/12.375 ms (0.76×), six alternating process medians with 21 samples each.
Raw results are `block-xeforge/` and `block-xeforge-png/`. Full inference pp/tg
acceptance remains pending.
A 1,024-patch fused scratch tile also matched the maximum-grid output but was
slower: full 18.358/18.408 ms versus tiled 20.912/21.072 ms in both orders.
A 48-row down tile, an unchanged 256-GRF mode and lane-paired 32-bit stores
were also slower; 64-channel workgroups spilled. Trial sources were removed.
A 96-row fused-up tile with 64-row down also remained indistinguishable across
1,200 and 4,096 patches; its trial source was removed.
