# Kernel studio

Goal: try variants of one Level Zero kernel (or one chain of kernels) outside the model,
then fuse the fastest ones along the critical path.

## What exists (2026-12-22)

```sh
scripts/studio_build.sh                                  # build/studio/<kernel>/<variant>/
build/ze_studio studio/add/bench/1g.yaml                    # output check only, nothing timed
build/ze_studio studio/add/bench/1g.yaml --repeat 20 --results studio/add/results/1g.jsonl
```

A variant is a folder `studio/<kernel>/variants/<variant>/` holding an `ocloc disasm` dump; its
`.text.<kernel>.asm` is the source. A different launch size goes in the case file.

`--repeat` times each dispatch by its own events, which write the GPU's caches back, so data that fits the L2 comes from memory
every time: 3-5x too slow there, and variants can rank wrongly. Add `--plain CALLS` to time the engine's kind of list instead,
each chain CALLS times back to back, by the host clock. A time is then the whole chain's per call, for every stage of it, and a
kernel that writes its own input keeps adding to it between those calls.

**Tests.** A case names a CPU reference that states what the kernel computes
(`studio/<kernel>/reference/`). The shipped kernel and every variant must match it bit for bit.
`ctest -R ze_studio_case` runs every `studio/<kernel>/tests/*.yaml`: small, extreme values, guard tail.
Only `add` has a case so far. A folder with a `BROKEN` file is kept but not built.

`add` variants, all on three 340 MiB buffers: `block8`, `load256`, `load512`,
`block8x4-grf256`, `block8x4-load512` are correct; `load512-store512` gives wrong output.
None has been timed.

The normal build and `ctest` leave the studio out. `scripts/build-studio.sh` builds it (`--test` also runs
its tests); `-DZERO_STUDIO=ON` keeps it in the build.

`ze_studio_report [STUDIO_DIR] [OUT.html]` writes the kept results as one HTML page
(`build/studio/report.html`). Not built yet: layouts and the path graph, and real model data.
Related shipped kernels share one folder (`studio/q8_xmx/`): a stage names one and lists the others under
`siblings:`, each with its grid and group, and its own `args` where it reads them differently. Variant folders
stay under the kernel's entry name (`studio/<kernel>/variants/`).
Cases take 2 to 16 kernel arguments. Buffers fill with `noise`, `edges`, `bits`, `bf16`, `fp16`, `fp16_low`, `small`, `iq4xs`,
`nvfp4`, `nvfp4_positive` (no sign bit in any code, so sums of values do not cancel) or `words`; an input that is also an output is restored before every run. A packed output says what
it holds (`as: fp16`, `bf16`, `i16` or `i8`), so the error figure compares its elements.

Bit-exact is the rule. A kernel is loose only where its case says so: `tolerance` (and `absolute`,
for results near zero) with `loose:` giving the reason, which the run prints. Outputs are marked
`exact` (the reference's bits), `loose` or `WRONG`, with the largest error and whether the bits are
the shipped ones. A variant keeps the shipped bits or hits the reference exactly; one whose numbers
differ on purpose, such as a more precise one, says `numerics: own` and is held to the case's limits.
The limits apply to elements of the buffer's `as` type (`fp16`, `bf16`, `i16`, `i8`, else FP32). An expected zero asks equal bits.
So does an expected bit pattern below 2^18 in a buffer without `as`, as indices and token ids among floats read like that. A
buffer of floats only that holds denormals says `as: f32`.

### Writing variants by hand

- A thread with 128 registers has only `acc0..3`; `acc4..7` need 256. Using them anyway hangs the GPU.
- `sync.allrd` waits only until the sends in flight have read their sources. Before using what they load, wait with `sync.allwr` (or
  `{$n.dst}`). With `allrd` pointers are copied before they arrive, and the stores vanish without a fault.
- A carry leaves `acc0` through a `mov`. As the source of an `add` it gives wrong address bits, and not on every run.
- Read `acc0.0` into the same position of a register: `mov r9.0 acc0.0`, not `mov r7.1 acc0.0`. Both operands of `addc` are
  `:ud`, constants too. Either mistake gives wrong addresses now and then, and resets the GPU.
- The sum of a scalar `addc` must go to element 0 of a register: `addc (1|M0) r5.0 ...`, `mov r4.2 r5.0`, `mov r5.0 acc0.0`. With `addc (1|M0) r4.2`
  the carry reaches neither `acc0.0` nor `acc0.2`. The address is then right until its buffer crosses a 4 GiB boundary, which depends on where the
  driver places it. `ple_gate`, `hc_norm`, `gdn`, `gdn_decode` and `gdn_replay` had this until 2026-12-24.
  The `carry` rule of `build/asm-check` finds both mistakes.
- For renaming registers by hand: `build/asm-check --map FIRST-LAST PATH` shows which registers are free on those lines (one that
  an access through `a0` may reach is marked `a` and listed with the lines of those accesses, not among the free), and
  `build/asm-check --renamed BEFORE PATH` that a renamed copy gives every source the value it had (only registers, FP32
  accumulators among them, and plain `mov`s may differ; waits are not compared, and `a0` is not followed).
- For a `stall` report: `build/asm-check --order LINE PATH` prints the lines of the straight stretch around `LINE` in the
  order the rule's scheduler takes, with the clocks of both. The `sync` lines are left out and the waits are written anew.
- `build/asm-check [PATH...]` (`.asm` files, the `.ze_info` beside each, or folders: every kernel in and below them; without a
  PATH `./shaders`) checks the assembly without the GPU; the `ze_asm_check` test runs it on every shipped kernel. Every
  finding of every level goes to stdout; `--view` shows the findings in the files, `--only RULE` picks rules:
  `forms` (instructions that hang or compute wrong values; a warning where the second half of a compressed instruction reads
  what the first half wrote, as `math.exp (16|M0) r80:f r79:f`), `waits` (registers, flags and accumulators used up to 11 instructions
  after another instruction wrote them, without a wait; at level `report` also along a taken jump), `pointer`, `carry`, `tokens` (registers of a
  `send`, `math` or `dpas` touched before its `$n` wait; a load open at a thread's end is a warning), `bytes` (a `d8u32` load read
  wider than a byte), `unset` (a read of a register that cannot hold what the line names, as after a `:uw` subregister slip),
  `pairs` (jumps that may differ in a fused pair; at level `report` also the `(W) send` behind such a `goto`), and at level `speed`
  `banks` (float instructions that lose clocks to register banks), `latency` (a load in a loop waited for at once), `ahead` (a loop that waits every turn for its own loads, although the next
  turn's could be under way), `fusion`
  (EU fusion switched off) and `serial` (most instructions wait for all earlier work). Only
  an `error` fails. A `speed` finding costs clocks, not results. A `warning` is printed, `ctest` passes, and many of them are right code: after changing a kernel, compare its
  warnings with those from before and read the new ones. A `tokens` finding is an error when no route to the use waits, so
a wait that only some route lacks is still a warning. Details: [asm-check-plan.md](asm-check-plan.md).
- `build/ze_studio CASE.yaml --boundary 1` runs the shipped kernels again with every buffer across a 4 GiB boundary and names the buffers that
  change the output. A lost carry lands in memory the test owns.
- The thread-end message must not sit in a register a store is still reading: with 256 registers use `r240`, not `r127`.
- `ocloc asm` exits 0 on a parse error; the module then fails to load.
- EU fusion, on by default, runs threads in pairs (0 and 1, 2 and 3, and so on; one-thread groups pair up with their neighbour), and the even
  thread's flag decides a `jmpi` for both. A condition that can differ within a pair needs `goto`/`join`, stores predicated off
  (`embed_q5k`), or `require_disable_eufusion: true` under `execution_env` in `.ze_info`, which lets each thread jump on its own. Loop counts
  equal in all threads are fine. A thread taken along runs code its own condition would have skipped, so check what that code reads and
  writes: `typical_probe` read logits past its row until 2026-12-28. Seven kernels keep fusion on with a thread-dependent `jmpi` and are
  right only for their present sizes:
  - The limit falls between two pairs: `dense_q5k_gdn` (row 64), `hc_up_mix_row` (thread 2), `moe_q4k_decode` (thread 4).
  - Sizes keep pairs together: `dense_q5k_prefill` (rows a multiple of 32), `hc_down_prefill` (tokens a multiple of 8;
    with one token it hung the GPU on 2026-12-25).
  - The odd thread comes along and stores the same value again: `hc_pack`, `moe_router_decode`.
- A float instruction reads its source from the same lane positions as its destination. `mov r38.0<1>:f r38.4<1;1,0>:f` moves nothing useful:
  use `:ud`. Packed `:uw` does not convert to `:f` or `:hf` either: widen to `:ud` first.
- `mad` reads packed `:bf` directly, eight lanes at a time, but only as its second operand (`mad r1:f r1:f r2:bf r3:f`). As the third it gives
  wrong values without an error.
- A thread has 16 message ids (`$0` to `$15`) with 256 registers too. More loads in flight must share them, and wait.
- `I@n` in a float instruction counts integer instructions only. A run of conversions after a run of integer writes needs `I@1`.

## Design

- One binary, `ze_studio`, driven by a case file per kernel: grid, arguments, buffers
  (size, memory kind, data generator), and which buffers are outputs.
- Baseline is the shipped `build/ze/<name>.bin`.
- Variants are assembly (`ocloc disasm` dumps, edited by hand). Only a winner moves to `shaders/`.
- Per variant: median ms, GB/s, instructions, sends, spills, GRF, and a bit-exact output check.
- Variants run interleaved (A B A B), because the GPU clock swings 770-2298 MHz.
- A dispatch's time includes writing the GPU's dirty cache lines back: its timing event signals at host scope. That is
  about 30 µs for 2 MB of output and matters for kernels that write much (`studio/dense_q5k_parts/flush_probe.cpp` measures it).
- Kernel shapes and dispatch order match the model. The data set (about 1 GB) is larger than
  any cache, and structured inputs (routes, expert lists, KV segments) follow model distributions.
- Each variant declares its input and output layouts. A converter (pack, tile, merge) is a
  timed stage of its own, or is folded into the producer or consumer.
- Shortest path: layouts are the nodes, kernel variants the edges, measured time the cost.
  Times do not simply add (cache state, clock), so the best few paths are timed as whole chains.
- `zero bench` (pp and tg) confirms the chosen chain in the model.

## Keeping variants

Every variant that was built and measured is committed, winner or not.

```
studio/<kernel>/README.md           what was tried, how fast it was, what ships and why
studio/<kernel>/<kernel>.cl         its OpenCL baseline; shared bodies and headers are in studio/_opencl/
studio/<kernel>/reference/          what the kernel computes, on the CPU
studio/<kernel>/tests/*.yaml        small cases with edge values; ctest runs them
studio/<kernel>/bench/*.yaml        large cases for timing
studio/<kernel>/variants/<name>/    the whole asm dump, never a diff; BROKEN marks a wrong one
studio/<kernel>/results/*.jsonl     one line per timed run
```

- Full source, because the shipped kernel moves on and old patches stop applying.
- A variant that no longer builds or matches stays, marked as stale with the commit where it last worked.
- Binaries, captured buffers and weights stay out of git.
- `shaders/` holds only what ships. A winner is copied there and remains in `studio/`.

Older variants to import: stashes 2, 3, 4, 7 and 9 contain shader files.

## Where prefill time goes (40 layers, 2026-12-12, GPU ms/token)

moe_iq4xs_f16 0.50, attn_qsa 0.34, dense_q5k_f16 0.31, moe_q4k_f16 0.25, hc_up_mix_batch 0.21,
dense_q8_f16 0.20. These predate the speedups made later that day; re-profile before picking.
Since then `moe_iq4xs_joint` and `moe_iq4xs_a16` replaced `moe_iq4xs_f16` in prefill.

## Atomics

A 64-bit maximum by a 64-bit address works on the Arc 140T: `send.ugm ... 0x04000791`, two registers of addresses and two of data. Even with one lane the message
needs all four. With one register each (`0x02000791`) the GPU hung and was reset (2026-12-25). A first attempt through a bindless surface hung as well, also with too
little data, so whether a surface works is open. See `studio/head_choice/`.

## Inventory

`refs` counts non-test source files naming the kernel literally. 0 can mean the name is built
at run time, so it does not prove the kernel is unused.

| group | kernel | SIMD | GRF | instr | dpas | send | spill B | refs |
|---|---|---|---|---|---|---|---|---|
| common | add | 8 | 128 | 24 | 0 | 8 | 0 | 4 |
| common | advanced_dry | 8 | 128 | 259 | 0 | 27 | 0 | 1 |
| common | advanced_filter | 8 | 128 | 2174 | 0 | 903 | 0 | 1 |
| common | dense_q6k_m8 | 8 | 128 | 861 | 0 | 81 | 0 | 3 |
| common | embed_q5k | 8 | 128 | 12 | 0 | 9 | 0 | 5 |
| common | grammar_commit | 8 | 128 | 42 | 0 | 19 | 0 | 1 |
| common | grammar_counted_commit | 8 | 128 | 50 | 0 | 19 | 0 | 1 |
| common | grammar_counted_mask | 8 | 128 | 98 | 0 | 13 | 0 | 1 |
| common | grammar_counted_prefix | 8 | 128 | 46 | 0 | 16 | 0 | 1 |
| common | grammar_mask | 8 | 128 | 83 | 0 | 13 | 0 | 1 |
| common | grammar_prefix | 8 | 128 | 37 | 0 | 16 | 0 | 1 |
| common | grammar_stack | 8 | 128 | 1452 | 0 | 114 | 0 | 1 |
| common | greedy | 8 | 128 | 199 | 0 | 13 | 0 | 3 |
| common | head_choice | 8 | 128 | 16 | 0 | 4 | 0 | 4 |
| common | hc_norm | 8 | 128 | 436 | 0 | 62 | 0 | 9 |
| common | penalties | 8 | 128 | 204 | 0 | 14 | 0 | 1 |
| common | read_bw | 16 | 128 | 45 | 0 | 7 | 0 | 1 |
| common | sample | 8 | 128 | 745 | 0 | 98 | 0 | 13 |
| common | sample_mass | 8 | 128 | 128 | 0 | 17 | 0 | 2 |
| common | sample_pick_pairs | 8 | 128 | 398 | 0 | 48 | 0 | 1 |
| common | sampler_chain | 8 | 128 | 3182 | 0 | 1240 | 0 | 2 |
| common | sampler_compact | 8 | 128 | 1630 | 0 | 671 | 0 | 1 |
| common | sampler_shortlist | 8 | 128 | 1111 | 0 | 590 | 0 | 3 |
| common | sampling_filter | 8 | 128 | 999 | 0 | 596 | 0 | 0 |
| common | sampling_report | 8 | 128 | 322 | 0 | 128 | 0 | 2 |
| common | swiglu | 8 | 128 | 61 | 0 | 17 | 0 | 5 |
| common | synthetic_accept | 8 | 128 | 61 | 0 | 7 | 0 | 1 |
| common | tap_copy | 8 | 128 | 41 | 0 | 7 | 0 | 3 |
| common | typical_probe | 8 | 128 | 2491 | 0 | 653 | 0 | 1 |
| dflash2 | dflash2_attn_ze | 8 | 128 | 568 | 0 | 83 | 0 | 2 |
| dflash2 | dflash2_bf16 | 16 | 128 | 150 | 0 | 20 | 0 | 3 |
| dflash2 | dflash2_conv_ze | 8 | 128 | 82 | 0 | 8 | 0 | 2 |
| dflash2 | dflash2_heads_ze | 8 | 128 | 100 | 0 | 52 | 0 | 2 |
| dflash2 | dflash2_select_ze | 8 | 128 | 861 | 0 | 72 | 0 | 1 |
| dflash2 | dflash2_topk_merge_ze | 8 | 128 | 1160 | 0 | 166 | 0 | 1 |
| dflash2 | dflash2_topk_ze | 8 | 128 | 1089 | 0 | 164 | 0 | 1 |
| ngram | ngram_draft | 8 | 128 | 55 | 0 | 18 | 0 | 1 |
| qwen4/attn | attn_g8 | 8 | 128 | 428 | 0 | 98 | 0 | 9 |
| qwen4/attn | attn_g8_dual_nvfp4 | 8 | 128 | 1558 | 0 | 165 | 0 | 2 |
| qwen4/attn | attn_g8_nvfp4 | 8 | 128 | 954 | 0 | 137 | 0 | 1 |
| qwen4/attn | attn_merge | 16 | 128 | 204 | 0 | 41 | 0 | 3 |
| qwen4/attn | attn_merge_q16_compact | 8 | 128 | 509 | 0 | 43 | 0 | 3 |
| qwen4/attn | attn_prep | 16 | 128 | 166 | 0 | 19 | 0 | 9 |
| qwen4/attn | attn_prep_nvfp4 | 16 | 128 | 180 | 0 | 55 | 0 | 1 |
| qwen4/attn | attn_prep_split8_nvfp4 | 16 | 128 | 751 | 0 | 101 | 0 | 2 |
| qwen4/attn | attn_prep_split_nvfp4 | 16 | 128 | 167 | 0 | 25 | 0 | 2 |
| qwen4/attn | attn_qsa | 8 | 128 | 447 | 0 | 105 | 0 | 9 |
| qwen4/attn | attn_qsa_dual_nvfp4 | 8 | 128 | 1854 | 0 | 190 | 0 | 2 |
| qwen4/attn | attn_qsa_nvfp4 | 8 | 128 | 987 | 0 | 143 | 0 | 1 |
| qwen4/attn | qsa_keys | 8 | 128 | 625 | 0 | 73 | 0 | 8 |
| qwen4/attn | qsa_keys_e4m3 | 8 | 128 | 613 | 0 | 83 | 0 | 0 |
| qwen4/attn | qsa_score | 8 | 128 | 220 | 0 | 33 | 0 | 8 |
| qwen4/attn | qsa_score_e4m3 | 8 | 128 | 228 | 0 | 27 | 0 | 0 |
| qwen4/attn | qsa_score_e4m3_pair | 8 | 128 | 704 | 0 | 39 | 0 | 1 |
| qwen4/attn | qsa_select | 8 | 128 | 256 | 0 | 64 | 0 | 8 |
| qwen4/attn | vision_attn_g8_rows8_nvfp4 | 8 | 128 | 868 | 0 | 121 | 0 | 1 |
| qwen4/attn | vision_attn_prep | 16 | 128 | 182 | 0 | 20 | 0 | 0 |
| qwen4/attn | vision_attn_prep_nvfp4 | 16 | 128 | 189 | 0 | 29 | 0 | 0 |
| qwen4/attn | vision_attn_qsa_rows8_nvfp4 | 8 | 128 | 886 | 0 | 128 | 0 | 1 |
| qwen4/attn | vision_qsa_keys | 8 | 128 | 634 | 0 | 42 | 0 | 0 |
| qwen4/attn | vision_qsa_keys_e4m3 | 8 | 128 | 619 | 0 | 48 | 0 | 0 |
| qwen4/deltanet | conv | 16 | 128 | 113 | 0 | 20 | 0 | 10 |
| qwen4/deltanet | conv_commit | 16 | 128 | 65 | 0 | 8 | 0 | 3 |
| qwen4/deltanet | gdn | 8 | 128 | 228 | 0 | 26 | 0 | 6 |
| qwen4/deltanet | gdn_decode | 8 | 128 | 190 | 0 | 33 | 0 | 2 |
| qwen4/deltanet | gdn_out_q16 | 8 | 128 | 331 | 0 | 28 | 0 | 2 |
| qwen4/deltanet | gdn_out_sigmoid | 8 | 128 | 149 | 0 | 36 | 0 | 3 |
| qwen4/deltanet | gdn_prefill | 8 | 256 | 700 | 0 | 81 | 0 | 4 |
| qwen4/deltanet | gdn_proj | 8 | 128 | 476 | 0 | 31 | 0 | 2 |
| qwen4/deltanet | gdn_rates | 8 | 128 | 313 | 8 | 52 | 0 | 2 |
| qwen4/dense | dense_bf16_decode | 8 | 128 | 86 | 0 | 9 | 0 | 2 |
| qwen4/dense | dense_bf16_prefill | 8 | 128 | 755 (all) | 0 | 22 | 0 | 2 |
| qwen4/dense | dense_bf16_verify | 8 | 128 | 418 | 0 | 52 | 0 | 3 |
| qwen4/dense | dense_iq4xs | 16 | 128 | 297 | 0 | 14 | 0 | 1 |
| qwen4/dense | dense_proj_q8 | 16 | 128 | 233 | 0 | 13 | 0 | 5 |
| qwen4/dense | dense_proj_q8_m8 | 16 | 128 | 538 | 0 | 44 | 0 | 2 |
| qwen4/dense | dense_q4k | 16 | 128 | 235 | 0 | 16 | 0 | 1 |
| qwen4/dense | dense_q5k | 8 | 128 | 289 | 0 | 13 | 0 | 5 |
| qwen4/dense | dense_q5k_f16 | 8 | 256 | 637 | 34 | 140 | 0 | 0 |
| qwen4/dense | dense_q5k_prefill | 8 | 256 | 877 | 66 | 121 | 0 | 2 |
| qwen4/dense | dense_q5k_gdn | 8 | 256 | 527 | 0 | 49 | 0 | 1 |
| qwen4/dense | dense_q5k_m8 | 8 | 128 | 639 | 0 | 77 | 0 | 5 |
| qwen4/dense | dense_q5k_row | 8 | 128 | 1115 | 64 | 47 | 0 | 3 |
| qwen4/dense | dense_q5k_verify | 8 | 256 | 1306 | 64 | 54 | 0 | 2 |
| qwen4/dense | dense_q6k | 8 | 128 | 235 | 0 | 16 | 0 | 2 |
| qwen4/dense | dense_q6k_head | 8 | 256 | 396 | 0 | 28 | 0 | 2 |
| qwen4/dense | dense_q6k_screened | 8 | 128 | 252 | 0 | 22 | 0 | 1 |
| qwen4/dense | dense_q8_f16 | 8 | 128 | 462 | 8 | 62 | 0 | 0 |
| qwen4/dense | f16_pack | 8 | 128 | 47 | 0 | 8 | 0 | 3 |
| qwen4/dense | f16_pack_tiled | 8 | 128 | 56 | 0 | 7 | 0 | 3 |
| qwen4/dense | q16_pack | 8 | 128 | 125 | 0 | 9 | 0 | 3 |
| qwen4/dense | q8_xmx_a16 | 8 | 256 | 1343 | 64 | 125 | 0 | 2 |
| qwen4/dense | q8_xmx_row | 8 | 128 | 183 | 8 | 29 | 0 | 3 |
| qwen4/dense | q8_xmx_verify | 8 | 256 | 324 | 8 | 28 | 0 | 2 |
| qwen4/dense | vision_embed | 8 | 128 | 35 | 0 | 8 | 0 | 7 |
| qwen4/hc | hc_combine | 8 | 128 | 41 | 0 | 8 | 0 | 5 |
| qwen4/hc | hc_down_decode | 8 | 128 | 843 | 0 | 48 | 0 | 3 |
| qwen4/hc | hc_down_prefill | 8 | 256 | 33 | 0 | 60 | 0 | 2 |
| qwen4/hc | hc_down_verify | 8 | 128 | 8362 | 0 | 273 | 0 | 2 |
| qwen4/hc | hc_low | 8 | 128 | 53 | 0 | 6 | 0 | 2 |
| qwen4/hc | hc_mix | 8 | 128 | 96 | 0 | 7 | 0 | 4 |
| qwen4/hc | hc_pack | 8 | 128 | 10 | 0 | 18 | 0 | 2 |
| qwen4/hc | hc_up_mix_batch16 | 8 | 256 | 2915 | 0 | 49 | 0 | 2 |
| qwen4/hc | hc_up_mix_8 | 8 | 128 | 772 | 0 | 75 | 0 | 2 |
| qwen4/hc | hc_up_mix_gdn | 8 | 256 | 2920 | 0 | 50 | 0 | 2 |
| qwen4/hc | hc_up_mix_row | 8 | 128 | 756 | 0 | 31 | 0 | 2 |
| qwen4/hc | hc_up_q6k | 8 | 128 | 571 | 0 | 38 | 0 | 1 |
| qwen4/hc | hc_up_q6k_m8 | 8 | 128 | 633 | 0 | 48 | 0 | 2 |
| qwen4/moe | expert_fill | 8 | 128 | 127 | 0 | 20 | 0 | 1 |
| qwen4/moe | expert_lists | 8 | 128 | 82 | 0 | 15 | 0 | 1 |
| qwen4/moe | expert_plan | 8 | 128 | 274 | 0 | 62 | 0 | 1 |
| qwen4/moe | moe_group | 8 | 128 | 192 | 0 | 24 | 0 | 3 |
| qwen4/moe | moe_hc_pack | 8 | 128 | 28 | 0 | 36 | 0 | 2 |
| qwen4/moe | moe_iq4xs | 8 | 128 | 398 | 0 | 79 | 0 | 2 |
| qwen4/moe | moe_iq4xs_a16 | 8 | 128 | 1158 | 16 | 55 | 0 | 2 |
| qwen4/moe | moe_iq4xs_f16 | 8 | 128 | 537 | 16 | 137 | 0 | 0 |
| qwen4/moe | moe_iq4xs_joint | 8 | 256 | 1401 | 64 | 180 | 0 | 4 |
| qwen4/moe | moe_iq4xs_m8 | 8 | 128 | 844 | 0 | 71 | 0 | 2 |
| qwen4/moe | moe_iq4xs_row | 8 | 128 | 503 | 16 | 151 | 0 | 4 |
| qwen4/moe | moe_iq4xs_verify | 8 | 128 | 390 | 8 | 95 | 0 | 2 |
| qwen4/moe | moe_q4k | 8 | 128 | 355 | 0 | 7 | 0 | 2 |
| qwen4/moe | moe_q4k_decode | 8 | 128 | 647 | 0 | 23 | 0 | 1 |
| qwen4/moe | moe_q4k_f16 | 8 | 256 | 1667 | 80 | 75 | 0 | 3 |
| qwen4/moe | moe_q4k_m8 | 8 | 128 | 1017 | 0 | 30 | 0 | 2 |
| qwen4/moe | moe_q4k_row | 8 | 128 | 864 | 32 | 11 | 0 | 3 |
| qwen4/moe | moe_q5k | 8 | 128 | 284 | 0 | 15 | 0 | 1 |
| qwen4/moe | moe_router_batch | 16 | 128 | 167 | 0 | 38 | 0 | 2 |
| qwen4/moe | moe_router_block | 16 | 128 | 48 | 0 | 23 | 0 | 3 |
| qwen4/moe | moe_router_decode | 8 | 128 | 4 | 0 | 12 | 0 | 5 |
| qwen4/moe | moe_router_m8 | 16 | 128 | 360 | 0 | 70 | 0 | 2 |
| qwen4/moe | moe_sum | 8 | 128 | 52 | 0 | 9 | 0 | 5 |
| qwen4/moe | moe_tile_a16 | 8 | 128 | 245 | 0 | 25 | 0 | 2 |
| qwen4/moe | moe_tile_f16 | 8 | 128 | 472 | 0 | 64 | 0 | 3 |
| qwen4/moe | moe_top | 16 | 128 | 287 | 0 | 20 | 0 | 5 |
| qwen4/moe | route_log | 8 | 128 | 34 | 0 | 6 | 0 | 3 |
| qwen4/moe | vision_expert_rank | 8 | 128 | 1 | 0 | 5 | 0 | 3 |
| qwen4/ple | ple_accept | 8 | 128 | 74 | 0 | 5 | 0 | 5 |
| qwen4/ple | ple_conv_batch | 8 | 128 | 299 | 0 | 20 | 0 | 5 |
| qwen4/ple | ple_conv_decode | 8 | 128 | 119 | 0 | 14 | 0 | 1 |
| qwen4/ple | ple_decode | 8 | 128 | 53 | 0 | 7 | 0 | 1 |
| qwen4/ple | ple_decode_bf16 | 8 | 128 | 41 | 0 | 6 | 0 | 1 |
| qwen4/ple | ple_gate | 8 | 128 | 1012 | 0 | 167 | 0 | 5 |
| qwen4/speculation | mtp_gate | 8 | 128 | 160 | 0 | 74 | 0 | 1 |
| qwen4/speculation | mtp_join_m | 8 | 128 | 263 | 0 | 44 | 0 | 2 |
| qwen4/speculation | screen | 8 | 128 | 75 | 4 | 14 | 0 | 2 |
| qwen4/speculation | screen_pack | 8 | 128 | 258 | 0 | 15 | 0 | 2 |
| qwen4/speculation | screen_pair | 8 | 128 | 104 | 2 | 16 | 0 | 2 |
| qwen-asr | asr_decoder_argmax | 8 | 128 | 226 | 0 | 81 | 0 | 1 |
| qwen-asr | asr_decoder_attention | 8 | 128 | 805 | 0 | 172 | 0 | 1 |
| qwen-asr | asr_decoder_embed | 8 | 128 | 30 | 0 | 7 | 0 | 2 |
| qwen-asr | asr_decoder_head | 8 | 128 | 1086 | 0 | 165 | 0 | 1 |
| qwen-asr | asr_decoder_head_pair | 8 | 128 | 173 | 0 | 50 | 0 | 1 |
| qwen-asr | asr_decoder_linear | 8 | 256 | 1573 | 0 | 158 | 0 | 0 |
| qwen-asr | asr_decoder_linear_pair | 8 | 128 | 352 | 0 | 74 | 0 | 0 |
| qwen-asr | asr_decoder_norm | 8 | 128 | 494 | 0 | 46 | 0 | 1 |
| qwen-asr | asr_decoder_silu | 8 | 128 | 193 | 0 | 16 | 0 | 1 |
| qwen-asr | asr_encoder_attention | 8 | 128 | 169 | 0 | 35 | 0 | 2 |
| qwen-asr | asr_encoder_mlp | 8 | 128 | 920 | 0 | 94 | 0 | 1 |
| qwen-asr | asr_encoder_norm | 8 | 128 | 1450 | 0 | 131 | 0 | 2 |
| qwen-asr | asr_encoder_project | 8 | 128 | 908 | 0 | 94 | 0 | 2 |
| qwen-asr | asr_mel_log_sparse | 8 | 128 | 238 | 0 | 14 | 0 | 12 |
| qwen-asr | asr_mel_max_vec4 | 8 | 128 | 72 | 0 | 15 | 0 | 12 |
| qwen-asr | asr_mel_scale | 8 | 128 | 34 | 0 | 7 | 0 | 13 |
| qwen-asr | asr_mel_validate | 8 | 128 | 50 | 0 | 6 | 0 | 12 |
| qwen-asr | asr_pcm16_to_f32 | 8 | 128 | 45 | 0 | 7 | 0 | 11 |
| qwen-asr | asr_resample_frame_radf4 | 8 | 128 | 219 | 0 | 16 | 0 | 3 |
| qwen-asr | asr_resample_radf4_three | 8 | 128 | 1378 | 0 | 225 | 0 | 1 |
| qwen-asr | asr_stem_conv_tile | 8 | 128 | 656 | 0 | 54 | 0 | 1 |
| qwen-asr | asr_stem_input | 8 | 128 | 120 | 0 | 26 | 0 | 2 |
| qwen-asr | asr_stem_project1 | 8 | 128 | 150 | 0 | 42 | 0 | 1 |
| qwen-asr | asr_stem_project8 | 8 | 128 | 263 | 0 | 40 | 0 | 1 |
| qwen-asr | asr_stft_power | 8 | 128 | 211 | 0 | 28 | 0 | 12 |
| qwen-vl | vl_attention | 8 | 128 | 1674 | 9 | 152 | 0 | 2 |
| qwen-vl | vl_attention_interleaved_nr128 | 8 | 128 | 1149 | 4 | 189 | 0 | 4 |
| qwen-vl | vl_attention_interleaved_qslm | 8 | 128 | 1130 | 4 | 191 | 0 | 3 |
| qwen-vl | vl_attention_interleave_nr | 8 | 128 | 180 | 0 | 9 | 0 | 5 |
| qwen-vl | vl_attention_packed_out | 8 | 128 | 1158 | 4 | 190 | 0 | 3 |
| qwen-vl | vl_attention_small_slm | 8 | 128 | 1096 | 0 | 226 | 0 | 4 |
| qwen-vl | vl_attn_projection | 8 | 128 | 801 | 4 | 131 | 0 | 2 |
| qwen-vl | vl_attn_projection_epilogue | 8 | 128 | 34 | 0 | 8 | 0 | 2 |
| qwen-vl | vl_attn_projection_pack | 8 | 128 | 25 | 0 | 6 | 0 | 9 |
| qwen-vl | vl_attn_projection_packed | 8 | 128 | 725 | 4 | 131 | 0 | 9 |
| qwen-vl | vl_layer_norm_pack | 8 | 128 | 134 | 0 | 29 | 0 | 5 |
| qwen-vl | vl_layer_norm_simd8 | 8 | 128 | 123 | 0 | 29 | 0 | 11 |
| qwen-vl | vl_merger_bias | 8 | 128 | 47 | 0 | 7 | 0 | 4 |
| qwen-vl | vl_merger_bias_finite | 8 | 128 | 25 | 0 | 8 | 0 | 7 |
| qwen-vl | vl_merger_finite | 8 | 128 | 94 | 0 | 48 | 0 | 4 |
| qwen-vl | vl_merger_gelu_mad | 8 | 128 | 107 | 0 | 6 | 0 | 4 |
| qwen-vl | vl_merger_input_pack | 8 | 128 | 25 | 0 | 6 | 0 | 2 |
| qwen-vl | vl_merger_input_pack_init | 8 | 128 | 26 | 0 | 7 | 0 | 7 |
| qwen-vl | vl_merger_matmul | 8 | 128 | 408 | 4 | 67 | 0 | 4 |
| qwen-vl | vl_merger_matmul_packed | 8 | 128 | 338 | 4 | 67 | 0 | 6 |
| qwen-vl | vl_merger_matmul_slm | 8 | 128 | 673 | 8 | 145 | 0 | 5 |
| qwen-vl | vl_merger_matmul_slm96 | 8 | 128 | 933 | 12 | 203 | 0 | 1 |
| qwen-vl | vl_merger_pack | 8 | 128 | 212 | 0 | 7 | 0 | 9 |
| qwen-vl | vl_mlp_down | 8 | 128 | 822 | 8 | 225 | 0 | 5 |
| qwen-vl | vl_mlp_gelu_pack | 8 | 128 | 200 | 0 | 6 | 0 | 4 |
| qwen-vl | vl_mlp_up | 8 | 128 | 935 | 8 | 209 | 0 | 3 |
| qwen-vl | vl_mlp_up_fused | 8 | 128 | 6570 | 8 | 161 | 0 | 6 |
| qwen-vl | vl_norm_pack256 | 8 | 128 | 218 | 0 | 42 | 0 | 2 |
| qwen-vl | vl_patch_bias | 8 | 128 | 28 | 0 | 7 | 0 | 2 |
| qwen-vl | vl_patch_conv_post | 8 | 128 | 509 | 8 | 132 | 0 | 3 |
| qwen-vl | vl_patch_conv_xmx32_128 | 8 | 128 | 381 | 8 | 68 | 0 | 3 |
| qwen-vl | vl_patch_input | 8 | 128 | 79 | 0 | 9 | 0 | 4 |
| qwen-vl | vl_patch_position_ir | 8 | 128 | 98 | 0 | 9 | 0 | 3 |
| qwen-vl | vl_qkv | 8 | 128 | 484 | 4 | 99 | 0 | 3 |
| qwen-vl | vl_qkv_pack | 8 | 128 | 25 | 0 | 6 | 0 | 3 |
| qwen-vl | vl_qkv_packed64_slm | 8 | 128 | 607 | 8 | 98 | 0 | 7 |
| qwen-vl | vl_qkv_packed | 8 | 128 | 430 | 4 | 99 | 0 | 1 |
| qwen-vl | vl_resize | 8 | 128 | 126 | 0 | 8 | 0 | 4 |
| qwen-vl | vl_resize_patch | 8 | 128 | 128 | 0 | 8 | 0 | 4 |
| qwen-vl | vl_rope_interleave | 8 | 128 | 579 | 0 | 29 | 0 | 4 |
| qwen-vl | vl_vision_rope | 8 | 128 | 457 | 0 | 21 | 0 | 1 |
| qwen-vl | vl_vision_rope_joint | 8 | 128 | 466 | 0 | 25 | 0 | 7 |

Instruction, dpas and send counts are static lines in the .asm, not executed counts.
