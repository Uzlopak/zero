# Vision tower orchestration

The timings below predate the handwritten QKV and MLP loop changes. See
[current projector and inference measurements](pipeline.md) for the combined result.

The tower records 27 blocks into a synchronous replayable batch. It retains one
stable input, two FP32 residual buffers, an attention result and shared FP32/FP16
scratch. The production attention result uses FP16 from 32 patches upward.
Its allocation also fits up to 28 FP32 rows for the small-grid path on reuse.
FP32 scratch holds QKV until attention finishes, then MLP intermediates; FP16
scratch holds padded interleaved K/V, norm/projection packs, and MLP intermediates
at disjoint times. For fused MLP the FP32 allocation is the larger of QKV and
fused intermediate, and FP16 is the larger of norm packing and the attention
workspace: `622592 * ceil(P/128)` bytes for attention when P>=32. Smaller
grids use `vl_attention_small_slm` with no attention workspace. Growth
invalidates recordings before freeing buffers. The bounded LRU keys on the
ordered list of grid dimensions, including segment boundaries. Context,
kernels and weights must outlive the tower. Serialize calls.
The returned output is borrowed until the next run.

The [production pipeline](pipeline.md#fresh-image-batching) writes each
image's patches into its own slice of the replay input. For grouped runs
only row-independent operations use the combined row count. The fused
RoPE and attention kernels get slices of QKV and packed output, the local
patch count and the original grid width. They reuse the same padded K/V
scratch in sequence. No cross-image mask or padded batch tensor is needed.

The promoted interleaved-attention and fused-MLP tower matched the pinned mtmd
27-block output bit-for-bit on changed 3x3 inputs, 3x4 and 4x3, PNG 16x16 and
newspaper JPEG 20x15. Small tests cover replay, growth, eviction, same-area
transpose, fresh recording, invalid grid and short input. P=4, P=28 and P=32
exercise full-tower fresh/cached replay, input changes and the small/large
boundary. P=4 through P=28 small attention and P=32 Q-cache attention match
independent pinned ggml/SYCL real-QKV probes bit-for-bit. An independent
full 27-block reference at P<32 is not yet available. An earlier P=4 comparison
against the old native attention path was not a valid reference: both paths
were wrong for small grids. Reference captures copy at callbacks and are
correctness oracles, not timing measurements.

Locked, unprofiled ABBA and BAAB waves gave warm mtmd/native ranges 282–298 /
391–439 ms and 284.7–290.7 / 389.9–472.8 ms for newspaper; PNG ranges were
245–261 / 319–344 ms and 245.9–268.7 / 332.2–359.4 ms. mtmd is timed between
`inp_pos_emb` and `layer_out-26` callbacks without intermediate readbacks;
native includes a synchronous device input copy and tower replay, but excludes
model load and final readback. The scopes differ by the input copy, and neither
is end-to-end inference. This repeatable regression blocks acceptance. Raw CSVs
are `build/qwen-vl/row8/paired-{newspaper,png}{,-baab}.csv`.

Fused scratch reuse retains 44,933,120 bytes for newspaper and 38,010,880 bytes
for PNG, down from 53,107,200 and 45,318,144 bytes; these figures exclude weights,
command lists and driver allocations. An unprofiled ABBA comparison of the two
allocation sizes gave overlapping warm newspaper samples (large 390–409 ms,
small 390–456 ms) and PNG samples (large 319–368 ms, small 321–346 ms). PNG
BAAB also overlapped (large 326–383 ms, small 319–339 ms); no speedup is
claimed. Raw results are `memory-{newspaper,png}{,-baab}.csv` in the same
folder. The larger scratch comparison binary uses the same source and kernels,
with only the planner's fused flag forced off. After reducing scratch, another
locked ABBA wave remained bit-exact and measured mtmd/native 280–316/388–440 ms
for newspaper and 251–310/319–353 ms for PNG. Raw results are
`paired-{newspaper,png}-final.csv`.

An exact Q-cache attention candidate (`vl_attention_interleaved_qslm`) uses the
same ABI and workspace. Locked ABBA/BAAB tower waves, 12 warm samples per arm,
gave nr128/Q-cache medians 417.4/350.9 ms for newspaper and 336.9/303.9 ms for
PNG, improvements of 15.9% and 9.8%. Both full outputs match mtmd exactly; the
Q-cache path also passes the small replay and P=4 checks. Retain the candidate.
Its separate locked ABBA comparison to mtmd still shows a regression: mtmd /
Q-cache warm ranges 308–316 / 362–391 ms for newspaper and 245–261 / 299–345 ms
for PNG. The separately measured same-size synchronous device copy takes
approximately 0.15–0.18 ms after warmup, much less than this gap. It is not a
substitution for measuring the exact copy within each tower run. Raw data is
`qslm-{newspaper,png}-{abba,baab}*.csv` and `qslm-mtmd-{newspaper,png}.csv`
in `build/qwen-vl/row8/`.

Reproduction after building the opt-in targets and installing their kernels:

```sh
read -r _ MODEL PLE _ < build/adaptive/forward-0.jsonl.command
export LD_LIBRARY_PATH=/opt/intel/oneapi/2026.2/lib:${LD_LIBRARY_PATH:-}
MMPROJ=/home/aras/models/Qwen4-35B-A3B-GGUF/mmproj-F16.gguf
flock build/qwen-vl/gpu.lock build/qwen-vl/row8/tower_gpu_test build/qwen-vl/row8/kernels "$MMPROJ" "$MODEL" build/qwen-vl/row8
scripts/bench_qwen_vl_tower_compare.sh build/qwen-vl/row8/vision_tower_bench build/qwen-vl/row8/vision_tower_reference_bench build/qwen-vl/row8/kernels "$MMPROJ" "$MODEL" build/qwen-vl/row8/newspaper build/qwen-vl/patch-proof/rgb.rgb8 20 15
```

Set `TOWER_ORDER='native mtmd mtmd native'` for the reverse wave. Each process
performs one warmup and two warm samples; native checks the final result against
the mtmd capture. The first mtmd run includes driver compilation and is excluded.
