# Standalone projection cache

`ProjectionCache` belongs to one fixed projector and Level Zero context. Keys are immutable, shared compressed bytes; comparison uses all bytes. A sealed `ProjectionLease` owns immutable FP32 `[width * height, 2048]` rows on the host or device. The default resident LRU is limited to 64 MiB and 16 entries, including key capacity. A separate 128 MiB live limit also charges pending and evicted leased allocations. Host writers reserve their row bytes before allocation; `make_host` adopts an existing vector and thus cannot account for its earlier allocation. Driver allocation rounding and independently held request keys are outside these counters.

Device producers write into `make_device`'s reservation, wait for the GPU finite check, and pass its result to `seal`. Host copies of GPU-produced rows may use `seal_after_gpu` only after that same completed check and an exact copy. These methods trust the supplied flag. Do not retain writable aliases or replay a producer that writes sealed rows. The context must outlive the cache and all leases. Call `retain(ctx, batch)` when recording a device consumer: the batch pins rows through queued work, submission, cancellation and replay.

`project_image_ranges` deduplicates exact keys, validates every unique miss before publishing any, preserves occurrence order and one-based logical row IDs, and supports count-only requests without projection. `record_projection_overlay` records existing `vision_embed` kernels over relative row positions, pinning leases. Its position buffer must contain the plan's positions and its step buffer must remain zero through replay. `lookup` does not mutate LRU order; successful publication touches the used entries.

The standalone tests cover atomic failure with a hit and two misses, retry, count-only, duplicates, memory limits, eviction with outstanding work, cancellation, shutdown, finite checks, replay, and real overlay of mixed text and non-square image grids. GPU checks use the shared GPU lock. The decoder integration test separately observed bit-identical saved logits and token 1919 after a cache hit, cache clear and lease release; production integration and full inference acceptance remain separate.

## Measurements

The standalone Xe-Forge external adapter in `scripts/bench_qwen_vl_projection_cache.sh` compares host and device storage with captured merger inputs, real merger production for misses, and real embedding overlay. Each forward/reverse wave has six paired alternating samples, includes transfers, recording and waits, and excludes diagnostic readback. Setup for queued/evicted cases is reported separately. Both variants use the same resident weights and fixtures. Inputs are synthetic request identities over captured rows, not end-to-end image inference. Raw measurements are in `build/qwen-vl/row10/xeforge-{news,black}`.

| Rows | Case | Host median ms | Device median ms | Median paired host/device |
|---:|---|---:|---:|---:|
| 300 | fresh | 11.934 | 9.703 | 1.256 |
| 300 | repeated | 5.096 | 2.713 | 1.817 |
| 300 | mixed | 14.737 | 10.007 | 1.450 |
| 300 | queued | 6.143 | 3.537 | 1.790 |
| 300 | evicted | 11.583 | 8.154 | 1.356 |
| 1024 | fresh | 26.694 | 21.619 | 1.305 |
| 1024 | repeated | 6.561 | 4.362 | 1.665 |
| 1024 | mixed | 30.679 | 23.296 | 1.339 |
| 1024 | queued | 5.797 | 3.211 | 1.769 |
| 1024 | evicted | 25.718 | 22.524 | 1.164 |

Count-only was approximately equal (paired median 0.997 for both fixtures). Central observed paired-ratio ranges were 1.205–1.541 and 1.197–1.362 for fresh 300 and 1024 rows, respectively. Host fresh reads back and uploads 2,457,600 or 8,388,608 row bytes; device fresh does neither. Repeated host requests upload one copy per unique image despite three occurrences. For the 1024-row queued case, observed cache live peaks were 75,497,481 host and 67,108,872 device bytes; all cache live counters returned to zero after reset. Fixed model/workspace memory, driver rounding, and independent request identity ownership are separate. These stage timings do not establish end-to-end throughput acceptance.

The [native projector](projector.cpp) and HTTP leases share per-image keys
and immutable device rows. The [decoder upload](../runner/vision_upload.cpp)
copies each distinct allocation once into stable device storage and remaps
repeated image positions for replay. See the [resident inference timings](pipeline.md)
for the cost of the integrated path on a fresh JPEG.
