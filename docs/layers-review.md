# Review of `src/layers`

Date: 2026-12-26, against `405bc548`. Covers all 51 `.cpp` files (9 sources, 42 tests) and the 9 headers.
No source file was changed. The kernel assembly in `shaders/` was not reviewed.

"Reproduced" means a small program built from the current layer sources showed the behaviour. It only records
dispatches and never runs them. Everything else comes from reading the code. The layer tests were not run,
because another session was using the GPU.

## Summary

No defect found in what the layers record for the shapes of the real model, as far as reading shows. The most
serious problem is in the tests: eight of them accept an output that is not a number.

| # | Severity | Where | Issue |
|---|----------|-------|-------|
| B1 | Medium | `close()` in 8 tests, `group_experts_test.cpp` | A NaN output passes the comparison with the CPU reference |
| B2 | Medium | most `record()` functions | Buffer sizes are not checked, so a short buffer is accepted |
| B3 | Low | `hc.cpp:56`, `head.cpp:38`, `moe.cpp:83` | A refused record call leaves dispatches in the batch |
| B4 | Low | `moe.cpp:33`, `attn.cpp:48`, `hc.cpp:23` | Unusable shapes and parameters are accepted |
| B5 | Low | `split_kv.cpp:93` | `record()` of full rows does not keep them alive |
| B6 | Low | `CMakeLists.txt:1119` | `qwen4_ze_head_test` does not depend on two kernels it loads |
| B7 | Low | `moe_joint_test.cpp:250` | The final guard check reads whatever was copied last |
| B8 | Low | `qsa_pair_test.cpp:67` | `memcpy` into an empty vector |

## Bugs

### B1. NaN outputs pass the tests (reproduced)

```cpp
largest=std::max(largest,std::abs(double(got[i])-want[i]));
```

`std::max(a,b)` returns `a` when `a<b` is false, and every comparison with NaN is false. A NaN difference is
therefore dropped, and `largest<=tolerance*scale` holds. An output that is NaN everywhere reports a largest
difference of 0.

| File | Line |
|------|------|
| `attn_test.cpp` | 20 |
| `attn_sparse_test.cpp` | 25 |
| `gdn_test.cpp` | 20 |
| `hc_test.cpp` | 18 |
| `moe_test.cpp` | 21 |
| `kv_attn_test.cpp` | 35 |
| `qsa_test.cpp` | 27 |
| `qsa_fp8_test.cpp` | 48 |
| `group_experts_test.cpp` | 183, 220, 290 (the same pattern inline) |

These are the comparisons of the attention, DeltaNet, hyper-connection and MoE layers with the CPU reference.
`merged()` in `kv_attn_test.cpp` and `qsa_test.cpp` divides by a total that is 0 when every run is empty, so a
kernel that wrongly emptied them all would give such a NaN.

`qwen4_test_close` in `runner/test_support.hpp` already checks `std::isfinite`. Add the same check to the
local helpers, or replace them with one shared helper that takes a tolerance. Run the tests afterwards: this
may show a failure that is hidden today.

### B2. Short buffers are accepted (reproduced for MoE and DeltaNet)

`ZeArg::validate()` only checks that the argument's offset is inside the buffer. It cannot know how much a
kernel reads or writes, so that check is up to the layer. Most layers do not make it.

| Layer | Checked | Not checked |
|-------|---------|-------------|
| `moe` | router sizes, expert tensors are whole experts, slot buffer | all of `Scratch`, `x`, `y`, shared matrices |
| `gdn` | scratch, fused residual buffers | `state.history`, `state.memory`, all weights, `x`, `y` |
| `attn` | nothing | everything |
| `hc` | nothing | everything |
| `ple` | the row buffer | weights, `history`, scratch, `residual` |
| `screen` (`record`) | nothing | `x`, `output`, `logits`, `token` |
| `head` | output, logits, partials, token, embedding table | residual, mixer state |
| `split_kv` | every buffer argument | no gap found |

Reproduced: `moe.record` succeeds with every scratch buffer at 64 bytes, and `gdn.record` succeeds with
64-byte state and weights. Running either would write past the end of a device allocation. I did not check how
the runner sizes these buffers, and I know of no shipped path that passes a short one.

The `holds` lambda in `gdn.cpp:26` is a good pattern to share.

### B3. A refused record call leaves dispatches behind (reproduced)

| Call | Refused at | Dispatches left |
|------|------------|-----------------|
| `hc.mix`, Q6_K up, rank 128 | `hc.cpp:56` | 1 |
| `hc.mix`, Q5_K, rank 100 | `hc.cpp:37` (`qwen4_ze_dense`) | 3 |
| `head.record`, 3 streams | `hc.mix` at `head.cpp:39` | 1 (`head_choice`) |
| `moe.record`, `prepare()` fails | `moe.cpp:83` | 6 |

`hc_test.cpp` and `head_test.cpp` say that refused shapes record nothing, and `moe.cpp:31` says "Everything is
checked here, so a refused call leaves the batch as it was". The callers I saw pass the error up, so I know of
no path that runs such a batch.

- `hc.cpp`: move the rank checks up to line 28. The Q6_K path needs `rank==256`, the Q5_K path `rank%256==0`.
  The `width%32` check on line 57 can never fail, because line 23 already requires `width%128`.
- `head.cpp`: check the mixer shape, and `width%256`, before recording `head_choice`.
- `moe.cpp`: `prepare()` records the expert cache's dispatches, which need the routes, so it cannot move up.
  Correct the comment instead.

### B4. Unusable shapes and parameters are accepted (reproduced)

| Accepted | Where | Why it is unusable |
|----------|-------|--------------------|
| MoE with Q5_K matrices and `shared_width` 288 | `moe.cpp:33` requires `%32` | `dense_q5k` reads `shared_down` in blocks of 256 (line 76) |
| Attention with Q5_K matrices and `hidden` 320 | `attn.cpp:48` requires `%64` | the same block size |
| Attention with `hidden` 0 | `attn.cpp:48` | `record_cache` refuses it (line 8), `record` does not |
| `hc.mix` with `epsilon` -1 | `hc.cpp:23` | `ple.cpp` refuses such an epsilon |

The batch-add path skips the width check that `qwen4_ze_dense` would make, because `attn` and `moe` add the
dense kernels directly.

### B5. `Nvfp4Attention::record` of full rows does not retain them

`split_kv.hpp:43` says "Kernels and non-KV arguments follow the usual ZeBatch borrowing contract", which reads
as "KV arguments are retained". The split overload does call `batch.retain` (`split_kv.cpp:113-114`). The
`const Nvfp4Rows&` overload (line 93) cannot, so freeing the rows while the batch is alive is a use after free.
Its callers today are `bench/split_kv.cpp` and `split_kv_test.cpp`. State the difference in the header, or take a `shared_ptr`.

### B6. Missing kernel dependencies of the head test

`Qwen4ZeHc::create` loads `dense_q5k` and `hc_low`. The `add_dependencies` of `qwen4_ze_head_test`
(`CMakeLists.txt:1119`) lists neither. A full build hides this. Building only that target in a clean tree would
leave the test without the two kernels.

### B7. `moe_joint_test` guard check depends on an earlier copy

Lines 250-254 check `readback` without filling it. It holds whatever the last copy left there. For `tokens==1`
that is the output of the first of the two partial passes (line 238), not the final output. The later
whole-buffer comparison at line 248 covers the inactive region, so nothing escapes today. Copy `got_down` into
`readback` just before the check.

### B8. `memcpy` with no destination

`qsa_pair_test.cpp:67`. For position 0 (`mode==2`, odd token) `visible` is 0, the vector is empty, and
`memcpy` may get a null pointer. That is undefined even for 0 bytes. Use `std::copy_n`.

## Code smells

### Across the layers

- **Three styles of kernel ownership.** `attn`, `moe` and `ple` use a vector indexed by an enum. `gdn`, `hc`,
  `head` and `screen` use positional constructors with 4 to 8 parameters of one type, so swapping two compiles
  silently. The name list and the enum are coupled by order only; `attn`'s `count` enumerator checks nothing,
  and in `moe` and `ple` a missing name would leave a null pointer.
- **Format flags as `bool` and nullable pointers.** `hc` has `q5k` and `up_scales`, which exclude each other and
  are checked at run time. `moe` has `q5k` and `slots`.
- **Dummy buffers.** A Q5_K `Matrix` still needs a `scales` reference. Tests make one with
  `pack_q8_rows(std::vector<uint8_t>(34))`, and `mtp_cache.cpp` passes an unrelated buffer.
- **Unnamed numbers.** 256 and 260 (inject logits, `gdn.cpp`), `{17,1,1}` (router, `moe.cpp`), 258 (partial
  row, `split_kv.cpp`), `kKeys+8` (`screen.cpp`).
- **Stale header lines.** `attn.hpp`, `moe.hpp`, `gdn.hpp` and `hc.hpp` start with "for one token", but `attn`
  also has prefill predicates and an eight-token `record_cache`.
- **Missing includes.** `moe.hpp` uses `std::function` without `<functional>`. `split_kv.hpp` uses
  `shared_ptr`, `unique_ptr` and `weak_ptr` without `<memory>`. `screen.hpp` and `dense.hpp` rely on others for
  `uint32_t`.

### Per file

| File | Smell |
|------|-------|
| `attn.cpp` | The `project` lambda is written twice (lines 11 and 52). `record_cache` uses another layout style than the rest of the file. The name `dense` is shadowed, so `Kernel::dense` must be qualified. |
| `attn.hpp` | Holds prefill and early-QSA policy (thresholds, `_at`, `_width`) that the class does not use. |
| `dense.cpp` | `qwen4_ze_dense` picks the group size by comparing the kernel's name (line 157). AVX2 is used through a `target` attribute with no CPU check (line 13). Block sizes 144, 176 and 136 repeat the layouts of `format/qwen4_decode`. |
| `gdn.cpp` | The channel width `width` is reused as a workgroup size (line 48). |
| `screen.cpp` | Starts its own threads instead of using `parallel_ranges` (line 17). The padding of `pack.steps` does nothing, since the size is a multiple of 16 (line 75). `fill_zero` repeats what `ZeBuffer::create` already does for `ZeMemory::device` (line 69). A failed row is not named. |
| `split_kv.cpp` | `validate` refuses `width==1` with no explanation. |

### Tests

| File | Smell or gap |
|------|--------------|
| several | `upload`, `close`, `mul` and a `read` helper are copied from file to file, beside `runner/test_support.hpp`. |
| `hc_test.cpp` | No case for a Q6_K or Q5_K rank that is refused late (B3). |
| `head_test.cpp` | The refusal block (lines 37-49) never checks `refused.size()==0`. The fallback head path is recorded with `vocab-1` and checked by name only, never run. |
| `moe_test.cpp` | The `slots`/`prepare` cache path is not exercised. The IQ4_XS layout check overlaps `dense_test.cpp`. |
| all | No layer test calls `record_cache`, `Qwen4ZeScreen::score_pair` or `Qwen4ZeScreen::finish` directly. |
| `attn_merge_test.cpp` | Lines 30-35 fill partials that lines 46-55 overwrite completely. |
| `hc_up_mix_gdn_decode_test.cpp` | Allocates 40 layers of buffers and uses only layer 0 (lines 32-54). |
| `attn_test.cpp`, `gdn_test.cpp`, `moe_test.cpp` | Large loop bodies are not indented, so the closing braces are hard to match. |
| `group_experts_test.cpp` | One 300-line `main` tests several unrelated things, with batches named `third`, `fifth`, `seventh`. |
| `moe_combine_decode_test.cpp`, `moe_route_decode_test.cpp`, `hc_up_mix_gdn_decode_test.cpp`, `pack_decode_test.cpp` | Print and `return 1` instead of `test_require`, several statements per line. `pack_decode_test.cpp` includes `<chrono>` unused. |

No use of `throw`, `try`, `catch`, `<stdexcept>`, `.at()` or `std::sto*` was found in `src/layers`.

## Suggested order

1. B1, then run the layer tests. Until then their passing says less than it seems.
2. B3 and B4: small, local checks.
3. B2: one shared size-check helper, applied layer by layer.
4. B5 to B8, and the smells as the files are next touched.

## Status

All findings were fixed on 2026-12-26, on `3d3549e8`. The line numbers above are those of the reviewed sources.

### Bugs

| # | Fix |
|---|-----|
| B1 | One `qwen4_test_close` in `runner/test_support.hpp`, which refuses values that are not finite and sizes that differ. The inline comparisons of `group_experts_test.cpp` check the difference. All tests still passed, so the hole had hidden no failure. |
| B2 | Every `record()`, `record_cache()`, `mix()`, `combine()`, `finish()` and `pack()` checks the bytes of its buffers first (`layers/need.hpp`; matrices through `Qwen4ZeMatrix::holds`). |
| B3 | `Qwen4ZeHc::check` holds everything `mix` refuses; `head.record` calls it before `head_choice`. The comment in `moe.cpp` now names `prepare()` as the exception. |
| B4 | Q5_K matrices need whole 256-value blocks in `attn` and `moe`; attention refuses a hidden size of 0; `hc` refuses an epsilon that is not positive and finite. |
| B5 | The full-rows `record` takes a `shared_ptr` and retains it. |
| B6 | `qwen4_ze_head_test` depends on `dense_q5k` and `hc_low`. |
| B7, B8 | The guard check copies the output it reads; `qsa_pair_test` converts the words without `memcpy`. |

### Code smells

- `attn`, `gdn`, `hc`, `head`, `moe`, `ple` and `screen` hold their kernels in a vector indexed by an enum, loaded by
  `qwen4_load_kernels`, and each asserts that the name list has one name per entry. `split_kv` keeps named members.
- A matrix is a `Qwen4ZeMatrix` (Q8_0, Q5_K or Q6_K), which replaces the flags, the nullable scales and the dummy
  buffers. `moe` keeps its `q5k` flag, since the experts are plain buffers; the shared matrices must agree with it.
- The prompt paths' attention policy moved to `layers/attn_policy.hpp`.
- The per-file items of the table are done as described.

### Tests

The gaps of the table are closed: refusal cases for the new checks, `record_cache` against `record`, the screen's
`score_pair` and `finish` against its `record`, the unpaired head path, and the expert cache's slots. The IQ4_XS
layout check of `moe_test` went, its refusals to `dense_test`. `group_experts_test` is split into one function per
part, and the four decode tests use `test_require`.

Checked with the full ctest (540 of 540) and by breaking 18 of the new checks one at a time, each of which a test
caught. The real model's greedy answers were unchanged with FP32 and NVFP4 KV, the MTP block with both, and DFlash 2.
