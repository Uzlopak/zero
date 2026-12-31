---
name: tune-kernel
description: Improve a Level Zero kernel of this repo through the kernel studio - check review claims, build assembly variants, prove the bits, time them, ship the winner, record the result. Use when the user pastes a review or profile of a kernel, asks to hand-tune, speed up, fuse, replace or remove a kernel in shaders/, or asks to measure a kernel variant.
---

# Tune a kernel

New code starts in `studio/`, never in `shaders/`. Only a measured winner is copied to `shaders/`, under the kernel's own name.
No second production kernel such as `<kernel>_log1p`. The exception is a kernel for other token counts, which the engine picks
by itself (section 6).

A kernel in `shaders/` is named after its job: `<family>_<step>_<phase>`, such as `hc_down_prefill`.

- Phase, where versions of one step differ by it: `_prefill` (prompts), `_decode` (one token at a time), `_verify` (MTP check, 1-8 tokens).
  `_batch` is for several tokens in both prompts and the MTP check (`ple_conv_batch`).
- Look up every caller before naming. `hc_down_prefill` runs before attention, DeltaNet and the experts, so `attn_` would be wrong.
- Leave out number formats, token counts and techniques, unless two kernels for the same job differ only in that (`dense_q5k`, `dense_q6k`).
  They change with tuning: `hc_up_mix_batch16` takes 32 tokens today.
- Older names such as `_m8` or `_row` stay until the user asks for a rename. A rename changes only names: kernel, engine, profile labels, tests,
  build, docs and studio. The assembly stays byte-identical; `evidence/` and `studio/_archive/` keep the old names.

Read first: `docs/kernel-studio.md` (layout, case format, assembly pitfalls), `studio/<kernel>/README.md` (what was already tried,
so it is not tried again), and the kernel's `.asm`, `.cl` and callers in `src/`.

## 1. Know where it runs

- Find which kernel the engine really picks for Qwen4 (attention: 16 query and 2 KV heads; delta-net layers: 16 key and 32 value heads), in which
  phase (prompt, plain decode, MTP verify) and at how many tokens. Bench cases must have those shapes; a `1g` case may match no engine shape.
- Plain decode has two recordings. With an NVFP4 cache every generated token runs the one-token prefill recording (`prompt.cpp`, `exact_rows` ->
  `chunk()`, which settles first); with f32 it runs `step()`. A host or kernel change "for decode" must cover both (`gdn_decode`, 2026-12-27).
- Find every caller and its range of counts before calling a shape "not an engine shape": the MTP draft block (`draft_record.cpp`) runs
  `attn_qsa_nvfp4` with any count. Kernels loaded through a name table and an enum (`layers/attn.cpp`) are not found by their name alone.
- Take the tokens per dispatch from the host's formula and time its smallest, middle and largest result, re-ranking the variants at each. The
  ASR linear runs 8-33 rows on long audio; the winner at 128 rows lost 8-16 % there.
- Sweep the host's group count too (case copies, only `grid` changes): `qsa_score_e4m3` sends 64 groups whatever the rows, and fewer gave up to
  2.7x, more than rewriting the kernel. Where the engine runs some modes through specialised kernels, time the candidate's modes against them.
- Without drafting, images or several sequences, prompts have two recordings: one for 8 tokens and one made for 1,024 that takes every multiple of 8.
  The host changes only its group counts before a run, so arguments by value still say 1,024. A kernel takes the live count from its grid, the expert lists or
  the step header (`moe_group` reads `step[1]`). Test it with the arguments of 1,024 and the grid of 24 or 1,016 tokens.
- Say how much of a token or round the kernel takes. That bounds what tuning can give.
- Long prompts matter much more than short ones (the user, 2026-12-28): judge a change first at token chunks of 512-1,024, and say when a gain
  shows only below that.
- Measure a baseline at the engine's shapes before building anything. `ple_conv_batch`'s old `1g` case favoured `simd16` by 20 %; at 4 tokens it lost.
- Compare the bytes moved with the memory limit, about 69.5 GB/s. That shows the room left. A kernel that reads and writes the same rows may level
  off lower: a plain `y += x` reached about 52 GB/s, so time such an add at the same shape and take it as the limit.
  Rows that threads share come from the cache, not from memory: keeping them in registers saved `ple_conv_batch` nothing.
  That limit holds for data larger than the 8 MB L2. Smaller data goes far faster on the engine's list (`hc_pack` 532 GB/s at 192 tokens,
  bytes over time), so "memory-bound" is no answer there; time it as section 5 says.
- Moving less data and holding less intermediate memory is always preferred, and so is faster arithmetic that the memory limit hides (the user's
  rule, 2026-12-25). On battery or throttled, arithmetic sets the pace, and the faster kernel then keeps the throughput up. So the limit does not end the work:
  - Look for data that only one later kernel reads, such as the packed copy of `hc_pack` and `moe_hc_pack`, and let that kernel read the source.
  - Ship faster arithmetic even where `zero bench` cannot see it. Show the gain on copies of the old and new kernel without loads and stores.
- Look at the kernels right before and after. Fusing `ple_gate` with its three norms gave far more than tuning it alone.
  Work moved into a kernel that reads its input many times is repeated as often: `hc_down_prefill` reads each token 33 times, so taking over the
  packing of `hc_pack` made the pair no faster. `hc_down_prefill_long` reads each token once, and there the same move gave 19 % on the pair at 512
  and 1,024 tokens (`studio/hc_down_prefill_long`): retest such a result when the reading kernel changes.
  - The reader must not gather its way back to the packed order: with gathers it lost 0.2-0.4 ms per 1,024 tokens of what the pack kernel saved.
  - A reader that only needs other rows may gather them: `moe_iq4xs_joint_rows` finds each token's row through the route list, one `d64` SIMD16
    gather for 32 bytes of each of four rows, and was no slower than reading tiles. Dropping `moe_tile_f16` gave 1.7 % on prompts (2026-12-29).
    Probe it first: change only the messages and addresses of the reader and time it (`studio/moe_iq4xs_joint/probes/row-gather`).
    Choose which input a thread takes so that it can block-load contiguous source, and permute in registers. There a thread's quarter became 64
    adjacent channels. The bits stay as long as each row of local memory, and so each tile, holds the same channels as before.
- Look at what two kernels in a row pass each other through memory. `attn_g8` and `attn_qsa` wrote 1,032 bytes of partial sums a token, head and
  64 keys, and the merge read them back; tuning either alone gave at most 1.3x. One kernel for both, with the same order of additions and the same bits,
  gave 2.4x (`attn_full_prefill_nvfp4`) and 1.8x (`attn_qsa_prefill_nvfp4`).
  - What made it possible was a second pass. The sums had to wait in memory only because the highest score was not known yet. Score everything first and
    keep the small weights, then add the values once, in registers.
  - To see whether such traffic is the brake, time a copy without the stores of the partial results.
  - Where threads need nothing from each other, give each one whole chunks. That saves a barrier a chunk.
  - Measure small slices too: the full kernel loses below 32 tokens and the sparse one at a single token, so the engine keeps the old pair there.
  - Running two kernels in turns over slices of a chunk, so that the reader finds the data in L2, did not pay for `hc_pack` +
    `hc_down_prefill_long`: at 1,024 tokens, slices of 512 and 256 were 0-8 % slower and of 128 1.3-1.4x slower (`studio/hc_pack/chain/slices.cpp`,
    which views the same buffers, so no kernel changes).
- Below the memory limit, find what sets the pace: time throwaway copies, one without the arithmetic and one without the loads (keep
  every address valid). Write them by hand in `studio/<kernel>/probes/`, which `studio_build.sh` does not build, not in a scratchpad (the user,
  2026-12-28); the README says what each asked and gave. Read `fpu%` and `stall%` in the counters. A full-looking instruction count proves nothing:
  `hc_down_prefill` seemed saturated and was stalled 22 % of the time.
  - A copy without the barrier (results wrong) is the ceiling of any way to replace it: 3-4 % for `hc_pack`.
- Which memory the weights live in can change a kernel's time, so measure it per kernel. `text_gemm` reads `ZeMemory::host` as fast as device
  memory, which saves a copy; the DiT's kernels were about 4 % slower a step from it (same bits).
- Time a matrix kernel at the largest token count the engine really uses, not only the usual one. Time that grows faster than the tokens means data read
  again after it left the 8 MB L2: check that the bytes read again, at 69.5 GB/s, give the measured time. The grid's x goes by fastest, so `text_gemm` had
  all blocks of tokens in flight and every block of output rows read all their activations again: 510 ms a layer at 3,072 tokens against 10 ms at 512.
  A third grid dimension that takes the tokens in passes of 7 MB of activations gave 65 ms with the same bits (`studio/text_gemm/README.md`). Passes
  that are too small read the weights again and are slower at few tokens.
- A new grid order or store cache setting can change the time of the kernels that read the output, although their binaries are the same. Put the writer
  and its reader in one case as two stages, each timed: one `--kernels` folder per version and an empty `--variants` folder. In the vision encoder, rows first in `vl_qkv_packed64_slm` (1.4x) made `vl_rope_interleave` 1.5x slower and the attention 7 % slower at 1,024
  patches, which took back the whole gain there; at 256 and 4,096 patches nothing was lost (2026-12-26, `studio/vl_qkv_packed64_slm/README.md`). After
  such a change, time every kernel of the step at several sizes, old against new. To prove that the order is the cause, run the old host code (old grids)
  with the new kernels in their old-order form.
  - Do not explain it with what is left in the L2 before testing that: writing the channel chunks in the opposite order changed nothing, and `rope` read
    the same bytes from memory either way, at the same clock. Only its stalls rose (64 to 72 %).
  - Counters per dispatch inside the engine's recording: `unitrace -q -g ComputeBasic -o DIR/q.txt CMD` (DIR must exist) gives clock, stall, occupancy and
    bytes to and from memory. It crashed on exit after writing the metrics. `ZET_ENABLE_METRICS=1` gave none here (`zetMetricQueryPoolCreate` failed).

- Below the limit, test the *shape* of the reads too, not only where the data lies. `dense_q5k_prefill` seemed not to be held back by memory: with its
  weights in the cache it was hardly faster. The brake was the scattered read (eight rows, 1,408 bytes apart). One contiguous read of the same 256 bytes
  made it 9-15 % faster.
  - Try it before building the repacking: change only the messages and addresses. The results are wrong, the time counts.
  - Then list every kernel that reads the same weights. They all need the new order, or the weights are stored twice.
  - If the new order slows another reader, vary the size of the interleaved piece before giving up. Word by word cost `dense_q5k_gdn` 4 %; 32 bytes a row
    cost nothing, and `dense_q5k_prefill` kept its gain.
  - Many small loads instead of a few cost about 1 %. A 16-lane load with one word a lane fetches two separate 32-byte pieces in one message.
  - The readers include fallbacks for other head counts, small test shapes, tensors of other layers that use the same kernel, and the studio's
    references and old variants. Search for the tensor's name and for every kernel that gets it, not only for the hot kernels.
  - Take the lane's offset from the lane number. Masking it out of a finished address breaks as soon as that address also holds a block offset.
  - Results that are wrong in every row usually mean a wrong test, not a wrong kernel: a check program that chose the order from the variant's name
    gave a correct kernel the old order. Rule that out before changing the kernel.
  - Copy a winner's sources from `build/` to `studio/` at once, and assemble the copy to confirm it gives the measured binary. `build/` is not in Git.
  - Time cache setting 5 again after the order changes: it turned `dense_q5k_verify` from 0.98x to 1.01x and made `dense_q5k_gdn` 1 % slower.
  - Expect a smaller gain where each row already reads long pieces. Eight rows of 32 bytes: 11-22 % for `dense_q5k_prefill`, 3-9 % for `q8_xmx_a16`,
    1-5 % for `hc_up_mix_batch16` from 64 tokens on, and up to 5 % slower with fewer.
  - Time every token count for each piece size. For `q8_xmx_a16` 32 bytes won at 1,024 tokens (1.12x) and lost at 128 (0.86x); 128 bytes lost nowhere.
  - Regroup the scales too, and vary their piece on its own: 16 bytes a row beat 8.
  - Do not drop a gain because another reader might get slower. Convert that reader and time it: `gdn_proj` stayed level with 128-byte pieces, as its
    messages already read 128 bytes of a row. Choose the piece by the longest message the other readers send.
  - Say what the gain is worth in the model before converting many kernels: 8 % of `q8_xmx_a16` is about 0.4 % of a prompt.
- Cut such copies by hand and keep every wait. A script that dropped `mad`s also dropped their `$n.dst` waits, and the timing run with those copies
  hung the GPU three times. Run a copy once on a small case before looping it, and stop the loop at the first failure.
  - Three more resets on 2026-12-27 came from probes that replaced `{$n.dst}` waits by `{A@1}` to see the ceiling of loading ahead, or that widened a
    load's response while its registers were still read. Never drop a wait for a load. A copy that changes a response length is a new kernel:
    all static checks, every `$n` read by hand. It finished the small case and hung on the larger one.
  - A probe with wrong results runs alone in its own process, not beside the good variant.
  - For the ceiling of loading ahead keep every message and wait, and change only addresses: all loads of one kind at one address, or the address
    increments set to 0, or addresses masked into SLM. These are upper bounds.
- A copy without a part shows what that part costs, not why. Do not promise a gain from it: "memory plus arithmetic equals the total" suggested
  27 % from overlapping the two, and four ways to overlap them gave nothing.
- Sweep the number of rows, from one thread to far more than the GPU holds. If the time stays the same while the rows grow, each thread waits for its own
  loads, and loading ahead helps. Once GB/s is flat near the limit, other threads already fill the wait, and it gives little: `dense_q5k_verify` still got
  1.02-1.05x at 55-63 GB/s by sending each weight panel as soon as its registers were free. `q8_xmx_verify` took 20 us for 8 rows and
  for 512: loading ahead gave 1.7x and 1.1x there, and nothing from 1,024 rows on (4,096 x 2,048 excepted, cause unknown).

## 2. Check every claim of a review

Look each claim up in the `.asm`. Fix the true ones without asking, build what is untested, and say which claims were wrong and why.
"Already tried" needs the README's number beside it.
Check the shapes a review assumes against the model file: one assumed dilation 1, the model has 3.

## Rules from the oneAPI GPU guide

Run `build/asm-check FILE.asm` on the kernel before building variants (a folder gives every kernel in and below it). It prints the
findings of every level. Every finding is a lead, not a measured loss: read the line, then time it. Page numbers and the reason for each rule without a check are in `docs/references/oneapi-gpu-guide.md`.
A line it cannot read, such as two operands run together or a jump to a label that no line has, stops it with exit status 2.

| Do | `asm-check` | Guide pages |
|---|---|---|
| Fit the group into an Xe core: at most 128 threads (64 with 256 registers) and 64 KB of SLM with a barrier or SLM; a count that divides the slots, and is a multiple of the SIMD size | `slots` | 10, 20-23, 41, 65-72 |
| Give a group two threads or more; try larger groups where there is a barrier or SLM | `slots` (report) | 86-88 |
| Pad the first of two entries with `nop`s only up to the next multiple of 64 bytes | `entry` | - (ours, 2026-12-31) |
| One `add3` for two `add`s where only the second reads the sum | `add3` (report) | - (ours, 2026-12-31) |
| No spills, private memory or `printf` | `spills` | 44-45, 113-116 |
| 256 registers only under register pressure; consider them for matrix kernels | `registers`, `matrix` (report) | 45-49, 57-61, 111-113 |
| Neighbouring lanes, neighbouring elements: one block message, unit stride | `lanes` | 37-38, 56-57, 128, 211-215, 326 |
| Longer messages, and one for two neighbouring pieces, of a block or of each lane of a gather or scatter | `merge` | 38-39, 125-126 |
| Keep what a thread stored in registers, not loaded back from SLM or global memory | `reload` | 39-40, 53-55, 299-301 |
| Send loads long before their first use, and send independent ones together before waiting for any. Local memory too: it answers in about 30 clocks | `latency` (local memory and outside loops: report), `ahead` (a short loop that could have the next turn's loads under way: more items a turn, or load ahead) | 75, 111, 299-301 |
| Prefetch far enough ahead, once a cache line (not once a lane), with no fence before the use | `prefetch` | 90-94, 272-278 |
| SLM lanes on different banks (16 banks of 4 bytes) | `slmbank` | 66 |
| Add up in registers or SLM, then one atomic a group; no compare-exchange loop; no global atomic every round | `atomics` | 83-86, 94-99, 278-282, 300-303 |
| No fence on global memory every round | `fence` (report) | 282 |
| All threads of a group fill its SLM, not one | `fill` (report) | 68-69 |
| Count bins in registers where they fit, not by SLM atomics | `atomics` (report) | 68, 83-86 |
| Jump over a long predicated piece when no lane needs it | `skip` (report) | 123-124 |
| Step rows and pieces of block messages by multiples of 64 bytes, and keep rows a thread takes side by side off large powers of two (4,096 bytes) | `pitch` (report), `stride` (report) | 206-210 |
| Keep a third grid dimension free in matrix kernels, to take large inputs in passes | `passes` (report) | 111-113 |
| Do not let both threads of a pair fetch the same lines: split them, `dpasw`, or SLM | `shared` (report without a `dpas` in the loop) | 65, 70-72, 94-99 |
| No rows or pointers a large power of two apart; matrix rows a multiple of 64 bytes | `stride` (report), `lanes` | 206-210, 298-299 |
| Source registers of a `mad` in different banks | `banks` | 119 |
| One wide instruction for a run of narrow ones; pad an odd width instead of a chain of 4, 2 and 1 lanes | `widen` | 116-121 |
| One `bfn` for a three-input logic expression | `bfn` | 124 |
| `sel` or a predicate for a few instructions, not a jump; let the lanes of a loop finish together | `jumps`, `diverge` (report) | 19, 41-44, 123-124 |
| Pad buffers, so that edges need no predicated message | `edges` (report) | 41-43 |
| Index registers directly: unroll so that the index is known | `indirect` (report) | 121-123 |
| Compute a `math` once, not every round; math runs at a quarter of the `mad` rate | `math` | 17 |
| `math.inv` and `math.rsqt` unless correct rounding is needed (a numerics change) | `exactmath` (report) | 124-125, 183-193 |
| Unroll tiny loops; split large ones when registers or the instruction cache run out | `unroll` (report) | 49, 53, 73-75, 177-183 |
| Try several group sizes where a loop has a barrier; fewer lanes a thread may add one | `barrier` (report) | 61-64, 67-70 |
| Try cache settings on messages | `cache` (report) | 126 |
| Fuse a kernel so small that starting it dominates; batch in one submission | `tiny` (report) | 100-101, 202-206 |
| Use no instruction or message the chip lacks (float atomics, 2D block messages) | `forms` | 76-82, 125-126 |
| A matrix product belongs on the matrix unit | `matrix` (report) | 111-113 |
| Keep live ranges short, recompute a cheap value rather than keep it, unroll only as far as the registers go | `spills` | 49, 53 |
| A wider sub-group works like unrolling: fewer threads, more registers each | - | 21 |
| Tree or serial reduction has no rule: time both | - | 85-88 |
| Latency in clocks: SLM 30, L1 50, L2 150-200, memory 300-500, a TLB miss 50-150 more, a line just written 30 more. Walk memory in order, not from page to page | `latency`, `reload`, `stride` (report) | 298-301 |
| Keep a prefetch inside its buffer: an L1 prefetch past the end is not safe | - | 90-93, 272-278 |

Not from the guide: `baling` (report) lists a `mov` that only negates or takes the absolute value, where its one reader could do that
itself (the C-for-Metal paper, arXiv 2101.11049). Lane rearrangements are not listed, as this chip reads some regions another way.
`hoist` (report, from intel/skills `esimd-base`) lists, one line a loop, arithmetic that gives the same value every round: do it before
the loop. It stays silent where a round reads the result of the one before, or where a jump can skip the instruction.
`twice` (report, ours) lists arithmetic whose value a register still holds: drop the line, or read the other register. It looks only between
two labels or jumps. A dropped line may have carried a wait that its reader now needs.
`dead` (report, ours) lists arithmetic whose result nothing needs, chains and self-feeding counters included, and loads nobody reads. A load may
be a prefetch: its address lines are not listed, and it stays unless timing says otherwise. Read each line before dropping it: a zero or copy can
be there for a hazard, or for lanes that are off in a way the rule does not see, and `--renamed` does not see those lanes either.

Where our measurements differ from the guide, the measurements hold:

- Group size (86-88): the largest group does not always win. 512 rows sharing one load of the activations were 5-10 % slower than 256, and one
  group for all rows of an expert was up to 20 % slower. Eight threads and 64 channels in place of four and 32 were 0.93-0.95x at 1 token and
  0.996x at 512 in `moe_iq4xs_joint_rows` (2026-12-30), for all the `slots` report.
- Prefetch (90-93, 272-278): prefetch messages gained nothing here; a gather whose result is not used did (`dit_attn_pack`).
- Overlap (102-107): independent dispatches did not run side by side here.
- A pair sharing loads (`shared`, 65, 70-72): in vector kernels there was nothing to gain. An odd thread that loaded no activations at all was level
  (`dense_q6k`, `dense_proj_q8`, `dense_bf16_verify`), and a real exchange through SLM ran at 0.63x with the weights cached
  (`studio/dense_q6k/README.md`, 2026-12-31). Splitting lines among a group's threads did pay in matrix kernels (`dit_attn` 2.7x).
- Cache settings (126, the `cache` report): loads left out of the L1 (`uc.ca`) lost 6-35 % in `dflash2_attn_ze`'s keys and values and in
  `dflash2_conv_ze`; `ca.ca` was level with the default (2026-12-30). That is for loads. A store setting can cost: `.wt.wb` in place of the
  default was 0.94x in `vision_embed` at 1 GB (level in `q8_xmx_a16` and `q8_xmx_verify`, 2026-12-31), so time it per kernel.
- Clearing report findings does not by itself make a kernel faster. In `moe_iq4xs_joint_rows`, which waits for memory, removing a setup stall of
  81 clocks, 16 local loads waited for soon and an integer bank collision gave nothing from 64 tokens on (1.000-1.004x, 2026-12-30). Clear them
  when asked, under the no-regression rule, and do not promise speed.

Rules the assembly cannot show, to check in the host code:

- Buffers that kernels use belong in device memory; host and shared memory only for what the host touches each step (141-147, 239-255).
- One context; no queues, lists or buffers made per call; allocate once (107-111, 159-163).
- Ahead-of-time compiled binaries (174-177); recorded or immediate command lists for small, repeated kernels (371-372).
- No host round trip between kernels; copies beside compute, on the copy engine where it helps (147-150, 165-174, 292-297).
- Copy only what changed; host copies from host USM or imported memory, not `malloc` (150-158, 259-264).
- Group counts that fill the GPU and match what a thread computes (24-31, 227-229).
- Time kernels with device timestamps at a steady clock; long kernels may need a longer time slice (372-378).
- Keep work queued: the clock drops when the GPU runs dry and takes milliseconds to rise (384).
- A better type (BF16, FP16, relaxed math) changes numerics: only on the user's word (49-52, 139-141, 183-193).
- In OpenCL or SYCL sources: no `volatile`, no address of a private variable, no generic pointers (49-52, 126-127).
- Pass read-only scalars as arguments, declare what is only read as such, and say which way data is copied (159-163, 215-227).
- Let the host go on while the device works (235-239). No atomics on host memory, as the guide says of the Max series (250).
- A tuned library for standard mathematics (128-139).
- Not for this machine: several GPUs, stacks or command streamers, MPI, OpenMP settings, media pipelines (89-90, 282-292, 303-365, 378-404).

## Rules from Intel's skills

From github.com/intel/skills (commit 47ab94d, read 2026-12-28): the ESIMD skills and the performance patterns. The same
`build/asm-check FILE.asm` checks them; findings are leads, errors and warnings aside.

| Do | `asm-check` | Skill |
|---|---|---|
| Declare the SLM and the barrier a kernel uses in `.ze_info` | `slots` (error) | `esimd-lsc-slm` |
| Let every thread of a group reach each barrier | `barrier` (warning) | `esimd-lsc-slm` |
| Send global loads between a barrier's signal and its wait | `barrier` (report) | `xe2-nbarrier-pipelining` |
| Let independent `dpas` sums take turns. Never split one sum: that changes its bits | `chain` (report) | `performance-patterns`, parallel accumulator |
| One `(W)` `(16\|M0)` for two 8-lane instructions on 16-bit data of one kind | `widen` | `performance-patterns`, SIMD upconversion |
| Ask for all loads of a step before computing with any | `latency` | `esimd-base` |
| Block messages, not one element at a time | `lanes`, `merge` | `esimd-base`, `esimd-lsc-2d-gather-scatter` |
| Keep a thread's own data in registers, SLM for what threads share | `reload` | `esimd-base` |
| Keep SLM lanes off one bank | `slmbank` | `esimd-lsc-slm` |
| Compute what a loop does not change before it | `hoist` (report) | `esimd-base` |
| `sel` or a predicate rather than a short branch | `jumps`, `diverge` (report) | `esimd-base` |
| Start no register read before it is written; do not spill | `unset`, `spills` | `esimd-base` |
| No compare-exchange loop on global memory; keep shared counters out of loops | `atomics` | `performance-patterns`, per-CPU counters |
| A lock reads before it tries the atomic; a group updates a shared counter once | `contention` (report) | `performance-patterns`, TTAS and per-CPU counters |
| A barrier between one thread's write of SLM and another's read | `race` (warning) | `esimd-lsc-slm` |
| Whole 64-byte lines of global memory a thread | `lines` (report) | `performance-patterns`, false sharing |
| Block messages aligned to their elements, and to a line where they fill one | `align` (warning, report) | `esimd-base` |
| Rare code out of the hot path | `cold` (report) | `performance-patterns`, cold-path annotation |
| A scalar or a negated value taken straight by its reader | `baling` (report) | `esimd-base` |
| Put independent work between a result and its reader: sums in turns, waits from a few lines back, with the clocks it could save | `stall` (report) | `performance-patterns`, parallel accumulator; `studio/_opcodes/timing.md` |
| Bring data in the layout `dpas` reads, not shuffled there | `shuffle` (report) | `xe2-dpas-patterns` |

**A clean run proves little for `race`, `contention`, `lines` and `align`.** They work from addresses followed from the thread's start:
in shipped kernels 4,464 of 7,037 local and 4,426 of 8,725 global messages have one, and only the first round of a loop. `race` noticed 54 of
752 barriers when each was taken out in turn (2026-12-28). It reports none in `shaders/` or `studio/`. `cold`, `shuffle` and `chain` cannot
tell whether a change would pay: read the line and time it. `stall` counts the clocks for a thread alone on its EU (ALU 9, `mad`
11, `math` 18, issue 2.6), so it is an upper bound: other threads fill part of the waits, and it reports in most kernels. It leaves out work
of up to 300 clocks between a global load's send and the wait for its data: that runs while the load is under way, and moving such address
updates behind the wait made `dense_bf16_prefill` 1 % slower (2026-12-31). Tried once
(`attn_qsa_dual_nvfp4`, 715 to 196 clocks): 1.4 % at one query, nothing from 8 on (`studio/attn_qsa_dual_nvfp4`). Read the
loop findings first. It moves nothing across messages, `dpas`, jumps or labels.

The conditional-barrier rule sees a jump on a compare of values it can follow, with a barrier on one side. A split that comes from a loaded
value or a count passed by the host is not seen, so read those jumps by hand. A compare that is predicated itself is ignored (`sample` splits
its threads only in modes without a barrier).

Not for this chip or this code: named barriers (the driver aborts with more than one barrier), 2D block messages (Xe2), FP32 accumulators and
integer weights as a choice (numerics, only when the user says), the CPU-only patterns (`vzeroupper`, CRC32C, sorting, read-write locks,
library versions), and the deployment skills' environment variables (host settings).

## 3. Build variants

Build every reasonable variant without asking; guesses about speed are often wrong.
Vary the split of the work first: channels and tokens a thread, message size, group size. Then try 256 registers.
Also start from the shipped kernel and change one thing at a time. That shows which change helps: for `ple_accept` one edit to the start gave all of
the gain of a rewrite. With equal times prefer the smallest change.

### First check every matrix kernel for `dpasw`

`dpasw.8x8` does the same as `dpas.8x8`, but two neighbouring threads share the eight rows of the last operand (the activations). Threads 2n and 2n + 1 of a
group each load only four rows: the even thread rows 0-3, the odd one rows 4-7. The hardware passes them on. Each thread keeps its own weights and sums.

- It works on the Arc 140T, although Intel's driver does not offer it for this GPU (the OpenCL extension for split matrices is missing). Measured on 2026-12-24:
  no wrong value, and the same speed as `dpas`, 18.2 billion steps a second. `ocloc asm` accepts it.
- Use it wherever the threads of a group read the same activations with different weights. It halves those loads and the registers they need.
- `moe_iq4xs_joint` got 1.02x at 512 tokens, 1.07x at 1,024 and 1.13x at 2,048, with the same bits. Below 256 tokens memory sets the pace and nothing changed.
- The change is small: add `(thread & 1) * 128` to the address of the tile, load 128 bytes instead of 256 (`0x2280F500` becomes `0x2240E500`), and write
  `dpasw` instead of `dpas`. The first register may be odd.
- Both threads must run the same `dpasw` on the same tile at the same time. So the kernel needs threads in pairs (no `require_disable_eufusion`), an even number
  of threads a group, and jumps that go the same way in both.
- It halves only the loads of the shared operand, so look at `read MB` in the counters. `vae_attn_values` went from 2.35 to 1.23 GB a call and got 1.93x.
  In `vae_attn_scores` `dpasw` alone read more and lost 4 %, but the grid order was the fault: after blocking the grid it is part of the 16x winner.
  Count re-reads first. Time it at every engine shape: in `q8_xmx_verify` it gave 1.21-1.30x at 32-256 rows and 0.89x at 4,096 x 2,048. Where a shipped kernel runs without
  fusion, time fusion alone too: the vision projection was 1.55x with fusion and 1.91x with fusion and `dpasw`, at 4,096 patches.
- Use the freed registers to have the next tile under way. One tile less ahead cost `moe_iq4xs_joint` 23 % at 1,024 tokens.
- With eight tokens or fewer, let thread 2n convert the even tokens and 2n + 1 the odd ones: both then loop the same number of times, and token `t` is
  result row `4 * (t & 1) + t / 2`. A token past the count repeats the last one. Rows nobody converted may hold anything, as each result row is summed on
  its own. This gave the bits of `hc_down_prefill_long` at 1 to 8 tokens (2026-12-26).
- If the order of the tiles is free, put the four rows of a thread one after the other. Then one 512-byte load brings what took four.
- Rows 4-7 come from registers 0-3 of the odd thread's last operand, not from 4-7: each thread puts its four rows first (checked with `ze_opcodes`).
- Another instruction that the driver does not offer can hang the GPU and reset it for the whole desktop. Ask first, then run it once in a tiny kernel of
  its own and compare with the CPU.

### Which instructions the Arc 140T takes

Two levels of proof. Do not mix them up.

- **It assembles.** `scripts/studio_opcodes_forms.sh [category...]` gives each line of `studio/_opcodes/forms/*.asm` to `iga64` alone, for the Arc 140T
  (`12p71`), `12p72` and Xe2. Add a line to ask about a new form. For a whole kernel, `iga64 -a -p=12p71 FILE.asm -o OUT.bin` names the line and the reason
  of an error; it stops early in a file with many.
- **It works.** A probe kernel gives the CPU's values: `ze_opcodes` (`studio/_opcodes/README.md`, built with `ZERO_STUDIO`).
  Assembling proves nothing: `mad` with `:bf` as its third operand assembles and gives wrong values (`docs/kernel-studio.md`), and 64-bit register
  instructions assemble and have reset the GPU (below).

Right values on the GPU (probes, 2026-12-26):

- `dpas.8x1`: all 36 pairs of `b`, `ub`, `s4`, `u4`, `s2`, `u2`, and `hf*hf`, `bf*bf`, `hf*bf`, `bf*hf`. `dpas.8x8`: `b*b`, `bf*bf`.
- `dpasw.8x8`: `hf*hf`, `bf*bf`, `b*b`, `u4*b`, `s4*b`, `u2*b`, `u4*u4`.
- Packing: a lane takes 32 / (bits of the wider type) operands a depth step, at most 8, and the narrower side is packed tight (`u2` times `b`: one byte of
  `u2` a lane and step).
- Not probed: rounding of float sums, saturation, other result types than `:d` and `:f`, repeat counts other than 1 and 8.

Used by shipped kernels: `bfn`, `bfrev`, `cbit`, `fbl`, `lzd`, `rol`, `ror`, `add3`, `addc`, `subb`, `mach`, `rnde`, `rndu`, `rndd`, `rndz`,
`math.exp`, `log`, `sqt`, `rsqt`, `inv`, `sin`, `cos`.

Spec pages are not the reference: TechPowerUp greys out INT8 on the matrix unit (shipped kernels run it) and BF16 on the vector
side (see below), and gives 38.5 INT8 TOPS where 77 is reported elsewhere (not measured). Never probed: `:df` (FP64; Mesa says MTL has
it, on the math pipe).

`dpas` hides no format (`scripts/studio_opcodes_dpas.sh`, all type codes): only the top bit of a source's type code counts (`ub`/`b`,
`hf`/`bf`), the sub field gives 8, 4, 2 or again 4 bits, so there is no INT1, FP8 or NVFP4. With `:bf`, denormal operands count
as zero and subnormal sums come out as zero. The depth field is ignored: `dpas.1x8`, `2x8`, `4x8` assemble and run as `8x8` (they
read 8 src1 registers and 8 src2 dwords a row), so write `8x<rcount>` only; `check_ze_asm.sh` refuses the others in `shaders/`.

BF16 and FP16 beside `:f` (`ze_opcodes types`, the same in three runs). "Packed" is `<1;1,0>` or `<1;0>` and `<1>`:

- Right: `mov` packed `:bf` or `:hf` to `:f`, 8 lanes (lower and upper half) and 16; `:f` to `:bf` or `:hf`, 8 lanes, packed or `<2>`, rounding
  ties to even, denormals kept; `:hf<2;1,0>` to `:f`. `mad` with packed `:bf` as first or second source (the second also with 16 lanes), and with
  `:bf` results from `:f` sources.
- Wrong: `mov` from `:bf<2;1,0>` copies the whole dword. `mov (16|M0)` from `:f` to a packed (`<1>`) `:bf` or `:hf` gives lanes 8-15 twice and loses 0-7. `mad`
  with `:bf` as third source (`<1>` and `<2>`) or packed `:hf` as any source beside `:f`, and `mad` with an `:hf` result from `:f` sources.
  Where a source is wrong, its values look like what the `mad` before had in that position, as if it were not read at all (one order tried).
- Not in the vISA documentation, and none works (none hung): `mov` `:bf` to `:hf` or `:d` copies raw bits; `:hf` or `:d` to `:bf` gives garbage
  that differs between runs; `mad` with an `:hf` and a `:bf` source. They run only when named (`ze_opcodes bf_to_hf`).

Right in probes as well (2026-12-26): `bfe` (width, offset, value), `bfi1`, `bfi2`, `fbh`, `frc`, `add3` with `(ov)` (`:d` and `:ud`), `add` to `a0`
and a read through it, `dp4a`, `math.rsqtm`, `madm`, and the list above from `bfn` to `cos` except `rnd*` on denormals (not tried).

- `math.exp` and `math.log` are to base two. `exp` gave the same bits at 1, 8 and 16 lanes.
- Accuracy over all 2^32 inputs (`build/ze_opcodes_sweep`, 2026-12-26), none correctly rounded everywhere: `exp` at most 2.12 ulp, `log`
  55.7 ulp (next to 1, where the value is near 0), `sqt` 0.89, `rsqt` 0.98, `inv` 0.99.
- **`math.sin` and `math.cos` are right only up to |x| = 65536**: off by at most 3.4e-5 there (about 15 bits; `sin` of a tiny x returns 0),
  and anything up to 2 off above it. Reduce a larger argument first.
- `math.invm a b` approximates 1/a, the reverse of what Xe2's compiler assumes, and its flag was never set in 4.3e9 lanes. `rsqtm` gives
  `rsqt`'s values, but a number for a negative input. vISA lists both for Gen9 only, and the compiler for `arl-h` uses `math.inv`.
- The Xe2 division and square root (`invm` or `rsqtm` and seven `madm`, `ze_opcodes xe2_divide`), with `invm`'s operands swapped, were
  correctly rounded for 1.07e9 random quotients and for every float from 2^-64 to 2^64. Without the flag they are wrong for zeros,
  infinities, negative roots, and in part of the denormal and extreme ranges. Speed not measured.
- **For correct rounding, use `math.inv` or `math.rsqt` and seven ordinary `mad`** (`math_sweep/variants/inv-mad`): the same for ordinary
  values, NaN for negative roots, smaller errors in the extremes. `invm` and `madm` are not needed. Zero, infinity and overflow still need
  their own handling.
- A module built for another device still loads when the file carries SPIR-V: the driver rebuilds from it, without a word. A `bmg-g21`
  file loaded here; built with `ocloc compile -exclude_ir` it was refused.
- `dp4a` takes `:d` or `:ud` operands, which say how the four bytes are signed. With `:b` regions it assembles and computes something else.
- Integer `mad` with `:w` sources: packed (`<1;0>`) is right as the second source and wrong as the third (`<1>`), like `:bf`. Unpacked
  (`<4;2>` and `<2>`) is right.
- `add3` with a packed `:uw` as third source (`<1>`) gave wrong values too (`dflash2_conv_ze` `simd8-two-channels`, 2026-12-30).
- Integer `mad` with a `:ub` source gave wrong values, second (`<4;0>`) and third (`<4>`) alike; `shl` then `add` was right
  (`moe_iq4xs_joint`, 2026-12-28).
- SLM gathers with random indices lose to bank conflicts, which `asm-check` cannot see (it checks strided lanes only). Test by giving lane `l` the
  address `4l`. Copies of the table, one per lane or two, cure them (`moe_iq4xs_joint` arithmetic 1.16x); check what the larger `slm_size` costs:
  8 KB cost 0.3-0.9 % with memory, 16 KB halved the threads of a 4-thread group (`studio/moe_iq4xs_joint`). Where memory sets the pace the copies
  lose: `moe_iq4xs_joint_rows` got 0.96x at 2,048 tokens, 0.98x of it from `slm_size` 8192 alone, and at 1 token 8 KB cost about 10 %.
- The undocumented conversions fail while the same conversion through `:f`, in the same kernel, is right.

ALU (`ze_opcodes alu cmpn csel mac avg`), all right: `mov`, `sel.l` and `sel.ge` (`:d`, `:f`), `csel`, `cmp`, `cmpn`, `and`, `or`, `xor`, `not`,
`shl`, `shr`, `asr`, `add` (also `(sat)`), `mul :d <- :d*:w`, `avg`, `mac`.

`sel.ge` and `sel.l` on `:f` with NaNs: one NaN gives the number, two give the second source's (quieted). `-0` is below `+0`. `mov :d` from
a NaN gives 0 (`studio/_opcodes/probes/sel-nan`).

**These hang the GPU** (engine reset for the whole desktop). `ocloc` assembles all of them. Each was alone in its kernel, one run each:

| Instruction | Use instead |
|---|---|
| `mul :d <- :d * :d` | `:w` or `:uw` halves of one factor; `mul` + `mach` gave the high half |
| `mul :q <- :d * :d` | `mul` + `mach` |
| `add :q` | `addc` + `add` |
| `mad :q <- :q + :d * :d` | `mul` + `mach`, then `addc` + `add` |

`mov :uq` reset it too (below). None of the other 1,312 `.asm` files of `shaders/` and `studio/` has a `mul` with two 32-bit sources or a 64-bit
result. Their probes run only when named: do not run them again without the user's yes.

Refused for `12p71`: `srnd`, `madw`, `math.pow`, `math.fdiv`, `math.idiv`, `math.iqot`, `math.irem`, `math.sqtm`, `sync.fence` (a memory
fence is a `send`). A refusal is the assembler's word, not the chip's: force it in and run it (`ze_opcodes forced_*`). `srnd`, `pow`,
`fdiv`, `idiv`, `iqot` and `irem` do not hang and do not compute their function in the form tried (`srnd` and `fdiv` change from run to
run; math function 10 returns about `2^-x`). `madw` and `sqtm` have no encoding to force. To force one: a `splice.txt` with its four
words, encoded by `iga64` for a chip that has it; take this chip's header word (Xe-HPC keeps the execution size in other bits).
Three-source instructions (`dp4a`, `bfe`, `bfi2`, `bfn`) take regions like `<1;0>` and `<1>`; `<8;8,1>` gives "invalid region horizontal stride".

Messages, fences and barriers (`studio/_opcodes/README.md`):
- Right: LSC untyped gathers and scatters up to `d64x2`, `load_quad`/`store_quad`, SLM atomics `iadd umax icas fmax`, typed image
  access by `dc1` messages, barrier and split barrier, every `fence.slm` and `fence.tgm`, `fence.ugm` at group, local, tile and gpu.
- Wrong without an error: `atomic_fadd.slm.d32` computes `umax`; `atomic_iadd.slm.d64` loses the carry.
- Regions the chip does not have are read another way, without an error, and `iga64` accepts them (kernel `_opcodes/regions`).
  A `:v`/`:uv` immediate beside a dword gives lane `i` the nibble `2i` (`mov :d <- 0x76543210:v` is 0 2 4 6 0 2 4 6;
  `asr_decoder_head` relies on it): for lane numbers `mov` into words first. A packed word or byte source of a float is read at
  the float's stride (lane `i` takes word `2i`, byte `4i`): convert int to float from a dword. The same holds for `:hf`, where a subregister offset is ignored too
  and 16 lanes repeat the first 8 (`int-to-hf` variants). A `:b`/`:ub` second source of
  `add` is read as words. Bytes into `:w`/`:d` by `mov`, and a byte first source, are right.
- A register's even words followed by its odd words is one `mov (16|M0) :uw <- r<1;8,2>:uw`, also in place. The same with `:hf` copies
  the register unchanged.
- `mac :d <- :d, :d` does not hang (unlike `mul :d*:d`) and is not 32x32: `acc0 + src0 * src1[16:0]`, `src1` a 17-bit signed
  number (kernel `_opcodes/mac_dd`).
- Hangs: LSC typed (`load_quad.tgm`, `store_quad.tgm`), `fence.ugm.*.sysrel`, `load_block2d` (2026-12-28: one `d32.a64` 8x8 block of a
  128-byte-wide surface, beside a control with eight ordinary loads that was right; engine reset by timeout, no page fault reported),
  and, by elimination only, SLM gathers with 16-bit addresses (`load.slm.d32.a16`, `0x02200480`; kernel `_opcodes/slm_a16`,
  2026-12-28), which Intel's compiler lays out as 16 packed words.
- One barrier a thread group: with `barrier_count` 2 or more the driver aborts at dispatch, so there are no named barriers.
- Threads `2n` and `2n+1` run fused: they leave a spin loop together.
- Jumps: `if else endif`, `break cont while`, `goto join goto.b`, `call ret calla`, `jmpi` and `movi` are right. `brd`, `brc` and
  `halt` turn lanes off when the lanes differ, and a `join` tried behind them did not bring them back: use `goto`/`join`.
  `sync.host` hangs.
- The 66 opcode numbers without a name do not hang and compute nothing of their own (`scripts/studio_opcodes_numbers.sh`): in
  the words of an `add :d`, 64 copy the second source as `illegal` (0) does, 80 and 81 (Gen9 `sad2`, `sada2`) negate it; a float
  form reads `acc0` (`mov :f <- :hf` returns it, `add :f` gives values that change from run to run); a `mad` form writes nothing.
  None changes `acc0` or `f0.0`. An illegal opcode does not fault on this chip, so a kernel with a wrong opcode byte runs on and
  computes something else.
- Unnamed function codes (`scripts/studio_opcodes_codes.sh`): `sync` 1, 4-12 return without waiting for a load. `math` 8 is
  `math.inv` with `±0` for `±0`; `math` 0 is sqrt(|x|) or sqrt(2|x|) by the exponent's parity; both hold over all 2^32 inputs.
  No practical use: `ocloc` refuses them, so they can only be spliced into a binary.
- Evidence decides, not references: what runs right on the GPU is there, whatever the assembler, the docs or the compiler say, and
  "not in the reference" is no reason to skip a probe. Intel's compiler (`~/workspace/intel-graphics-compiler`, `Platform.hpp`,
  `visa/`) gives hints: by it a UGM fence with `evict`/`invalidate` needs `tile` scope or wider on ARL (not measured here).
- Cost (`studio/_opcodes/timing.md`, clocks at 8 lanes): latency `add mul` 9, `mad add3 bfn dp4a` 10-11, `math` 18; one thread
  issues an ALU instruction every 2.6 clocks and a `math` every 4. So `add3` and `bfn` save clocks over two instructions, a
  `:bf` operand of `mad` needs no `mov` first, and `invm`/`rsqtm` (22 clocks, one every 22) are no replacement for `inv`/`rsqt`.

### Ideas that paid (2026-12-27; each kernel's studio README has the numbers)

- Lanes as keys: one gather brings a thread's 8 bytes of each of eight value rows, not one key a gather (`attn_qsa_nvfp4` 1.27-1.73x).
- One reduction and one `store.slm.d32x8t` for eight head sums instead of eight scalar stores. For a few scalar words a thread, one predicated
  `(1|M0)` `d32x2t` store beat lane setup and a scatter (`q16_pack`).
- Transpose 8 x 8 registers with integer `mov`s, so that scalar float adds become SIMD8 adds (`vl_attention_packed_out`).
- A serial loop of waited gathers with mode tests inside: one loop per mode over 256-byte blocks loaded ahead (`dit_rows` 1.3-7x).
- State read and written whole at every step: log the update, store every N-th step, replay in registers in the same order of additions, and stagger
  the layers (`gdn_decode` 1.47x at N = 4). First show with copies without loads and without stores that each half is worth removing.
- More output rows a thread halves the traffic of shared activations from L1 (`dflash2_bf16`); small shapes can lose.
- The host's group count and grid (section 1): look at them before and after the kernel.
- Weights that one group reads once go past the L2 (`0x2282F500`, L1 and L3 uncached, where cached is `0x2284F500`), so that data read again by
  later groups stays there. In `moe_iq4xs_joint_rows` the 192 MB of weights a layer pushed the tokens' rows out of the 8 MB L2, about 25 MB of them
  read again. For experts of at most one group, the others staying cached, it gave up to 1.05x; for every expert it lost 4-9 % (2026-12-30).

### Then

1. Copy the shipped dump to `studio/<kernel>/variants/<name>/` and edit `.text.<kernel>.asm`. Name it after what it does,
   in technical terms (`no-local-ids`, `block-messages`), never after where it came from (`ship-...`). Drop combinations that show nothing
   new; the README keeps their result.
2. List it under `variants:` in the case files, with its grid and group. The group must equal `reqd_work_group_size` in the
   variant's `.ze_info`: `ple_gate`'s `t4-g256`, built for 32, ran with 64 without complaint and said `same` (2026-12-25).
3. `scripts/build-studio.sh` once, then `STUDIO_KERNEL=<kernel> scripts/studio_build.sh` after each edit.
4. Run a new hand-written variant alone first, as a broken one can hang the GPU for everyone: put its `.bin` into `<kernel>/<variant>/` under a fresh
   folder of your own (other sessions share `build/stage`), copy the cases with a `variants:` block that lists only this variant, with its grid and
   group (an unlisted variant runs with the shipped ones, out of bounds if they differ), run them with `--variants FOLDER` and stop at the first
   failure. `studio_bench.sh` rebuilds every variant folder, so keep a half-written one outside `studio/`.
   - Diff the variant against its parent before the first run: in an unrolled loop each change has two places.
   - `ocloc asm -dump DIR -file <kernel>.bin` takes the file name inside `DIR`: with an absolute `-file` it wrote nothing and returned 0. A copied
     folder brings the old `.bin`, so `cmp` the new one against it, and against the one you timed.

The `.cl` in the studio is a reference implementation and nothing more (the user, 2026-12-27): do not time it as a variant.
Time variants down to small token counts, as a kernel that takes more tokens a group pads more: a `hc_up_mix_batch16` with
16 tokens a group beat the one with 32 by 1.38x at 16 tokens, and is now `hc_up_mix_16` (2026-12-25).

Beyond the pitfalls in the docs:

- Write the assembly by hand, in a variant folder under `studio/`. No scripts that generate kernels: they left a `sync.nop {A@1}` after every address
  line of `q8_xmx_a16`. That includes the repeated blocks of an unrolled loop. Small programs in `build/` are only for checking bits and timing.
- A register written by an in-order instruction needs its wait (`I@n`, `F@n`, `A@1`) even 3 or 4 instructions later.
- A compressed instruction runs as two halves: a destination of two registers must not start where its second half still
  has to read (`math.exp (16|M0) r80 r79`). Use the same register as the source or one clear of it; `asm-check` warns
  (`forms`).
- A transposed load writes the whole register: wait for its `$n.dst` before writing another part of it.
- Check that setup code has not overwritten a payload register before reading it. `build/asm-check` cannot: kernels reuse argument
  registers and `r0` as scratch on purpose, so it reports only a thread or group id that is the header's on one way and
  overwritten on another.
- After moving registers to another use, search the file for the old numbers. A matrix-unit `hc_down` adapted from another one made `r96`-`r111` its
  `dpas` sums while the odd steps still loaded weights into `r100` and `r108`: every row was wrong, every norm right, and the wait, pointer and carry
  checks all passed.
- For a `stall` report, `build/asm-check --order LINE PATH` prints the stretch around `LINE` in the order that saves the clocks
  the report names. Move the lines by hand, then write the waits anew.
- Renaming registers by hand (bank findings, loading ahead) has two helpers that need no GPU:
  - Before: `build/asm-check --map FIRST-LAST PATH` shows what each register does on those lines and which are free, with their bank. Free
    means no value to keep, no message still reading it, no load still to write it and no access through `a0` that reaches it.
    A register marked `a` is named by no line there, but an `a0` access may read or write it: the map lists those lines by the registers
    they reach. Most ranges have a start and no end (a loop steps `a0`, or a load or the payload builds it), so read them before taking one.
    Two renames into such a register gave wrong output (`hc_up_mix_batch16`, `attn_qsa_prefill_nvfp4`, 2026-12-29).
  - After: `build/asm-check --renamed BEFORE PATH` shows that every message, jump and other effect still gets the values it got. A value is the
    expression that made it, so registers, plain `mov`s, the order of independent lines and the number of lines may differ, and code that
    computes a value nothing reads is not compared. A line may also move out of a loop, to before it, when nothing in the loop writes what
    it reads or writes. Another opcode, type or region is another value, but:
    - `and`, `or`, `xor`, `not` and `bfn` on integers of one width are the function of their inputs that they compute, so one `bfn` equals
      the two or three lines it replaces (without a condition flag or `AccWrEn`);
    - an `:f` minimum or maximum (`sel` `(lt)` or `(ge)`) may be bracketed and ordered any way, as long as the value that comes last stays
      (of two NaNs `sel` keeps the second);
    - `(f) sel a b` is `mov b` then `(f) mov a`;
    - integer `add`s and `add3`s are one sum: any order and bracketing, constants added up (without a condition flag or saturation).
    Messages and jumps must be the same ones in the same order, else it refuses. It follows each lane through `goto`, and `(W)` writes that run
    while a lane waits. Unlike `--map`, it does not follow registers named through `a0`, or `(W)` reads of lanes that are off.
  - Then run `build/asm-check PATH`: it compares no waits, and new names need new ones.
  - No rule checks a flag read as a register (`mov r73.0:uw f0.0`): `waits` leaves it out on purpose, as Intel's compiler tracks only general
    registers there. After reordering by hand, find each such read and keep it behind its `cmp` with a wait that reaches that `cmp`.
- Carry from `acc0.0` arrives only in the same lane (`.0`), and only if the `addc` wrote its sum to `.0` too: `addc (1|M0) r4.2` loses it. The address is
  then wrong only when the buffer crosses a 4 GiB boundary, so tests and most runs stay right. Run `build/asm-check` on every variant and
  `build/ze_studio CASE --kernels DIR --boundary 1` on the winner. Neither proves much alone:
  - The `carry` rule sees only scalar `addc`, not a carry made with `cmp` and `add`.
  - `--boundary` runs no variants. `DIR` is a copy of `build/ze` with the winner's `.bin` and `.asm` under the kernel's name; a winner with another
    grid or group needs a case whose stage has it. Without a `reference:` it only compares the binary with itself.
  - It splits each buffer once, at its middle rounded down to 256 bytes, with no view offset. A copy with all four +64 carries broken passed.
    Break each advance site by hand and see it fail; else sweep splits and view offsets with `ZeBoundaryMemory` in a check program
    (`studio/q8_xmx_verify/boundary-views/check.cpp`). A step that differs from round to round must be large enough to cross.
- Every variant folder runs in every case, listed or not, so all test shapes must fit all variants; an unlisted one gets the shipped grid and group.
  A variant moved or deleted leaves its binary in `build/studio/<kernel>/`, and that still runs: remove its folder there.
- Registers of a message are busy until it is waited for, payload too. Before anything writes a register that an earlier send, load or store takes
  as source or address, wait `$n.src` or `$n.dst`, in straight-line code as before a jump; before reading a result, `$n.dst`.
  The `waits` rule covers neither sends nor `dpas` tokens: a `gdn_decode` variant that rewrote the addresses of 10 of 16 state loads passed
  every static check of that time and 1,154 bit checks. The `tokens` rule of `build/asm-check` does (`--only tokens` for it alone).
  - An `error` is a missing wait: no route from the message to the use waits for it. It found one in the shipped `expert_lists` (a store's addresses
    overwritten by the next instruction, 2026-12-27).
  - A `warning` line waits on some route and not on another, so it depends on the jumps; the rule follows compares of a scalar with a constant
    and the values of loop counters whose bits are tested, not compares of one register with another. It does not fail `ctest`, so
    compare the variant's warnings with the shipped kernel's and read each new one. All lines of the shipped kernels were read on 2026-12-27:
    `expert_pool_plan` and `moe_q4k_f16` lacked waits; one of them, behind a loop's exit, would still only warn. Do not add `check-ok`
    comments to kernels.
  - So also read every `$n` of the kernel by hand, across labels and back edges. It does not check indirect operands, or loads whose result is never
    read (an end of a thread with a load open is a warning): see which instruction completes them before the token is reused.
  - It knows what Intel's compiler relies on: a later message of the same function that reads the same register covers the earlier one, and a fence's
    answer means the earlier messages to that memory are done.
  - Two warnings come from workarounds Intel's compiler applies for this chip (2026-12-31); no probe has seen either go wrong. A shared-memory
    fence waits for the loads from shared memory still open (`tokens`; a store does not). And no `send` answers over its own address or data
    (`forms`): give the response other registers.
  - One report comes from such a workaround too, with nothing seen to go wrong either (2026-12-31): before a read of another dword of a register
    that a `math` is writing, the compiler waits `$n.dst` (`tokens`). Cure it by giving the `math` a result register of its own, not by a wait.
    The compiler also puts `{A@1}` on every write of `a0`; that is not reported, so do not add those waits.
- A load moved above a jump that sends some threads to the end message leaves them ending with a load open. Issue it after the split.
- `:uw` subregisters count words: `r7.2:uw` is the second word of `r7.1`, not of `r7.2`. The `waits`, `pointer` and `carry` rules pass such a slip.
  The `unset` rule of `build/asm-check` finds it where nothing writes `r7.1`; where a `r7.2:ud` value is never read or only updated in place
  (and nothing else uses that name; a `rol` of a round's bit, `dflash2_topk_merge_ze`, 2026-12-30); and where the word is part of a pointer
  argument in the inline data (`r4.7:uw` for the group count `r4.7:ud`, `dflash2_topk_ze`, 2026-12-30; the low 16 bits only warn). Nothing
  sees it elsewhere, such as with both dwords in use.
- Give every `math` a token (`{@1,$n}`) and put `sync.nop {$n.dst}` before the first reader: its unit is out of order, and no `I@n` or
  `A@n` reaches it (`math.inv ... {A@1}` in `dflash2_topk_ze` was read unfinished, 2026-12-30). The `tokens` rule makes it an error where
  the result is used; a source overwritten behind such a `math` is not checked.
- A wrong stride hides behind an offset of zero: with one token (or row, or expert) every size gives the right address. Check the bits at two or
  more: `moe_iq4xs_joint_rows` took its row size from the wrong register, passed at 1 token and failed at 2.
- `mov (8|M0) r20.0<1>:f r[a0.0]<1,0>:f` (indirect per lane, float type) returned wrong values without an error; with `:ud` on both sides it was
  right (`sample`, one kernel, not probed in `ze_opcodes`). No shipped kernel uses the float form.
- Wider messages raise the alignment the arguments need (`d32x*t` 4 bytes, `d64` 8): compare with what the host's record function rejects.
- A kernel with other arguments is no variant. Give it its own folder with a check program (`studio/moe_q4k_f16/rounding-errors/`).
  - The build script skips it. Assemble a copy in `build/` with `ocloc asm -file <kernel>.bin -dump COPY -device arl-h`, which writes into COPY, and read what
    it prints: `ocloc` returns 0 and writes a file even when it rejected an instruction.
  - Every argument in `.ze_info` starts with its own `- arg_type:` line. Without it the entry overwrites the one before. In a test copy of `moe_q4k_f16` that
    was the output, and the kernel wrote nothing; `build/asm-check` calls such a file unreadable. A buffer used only as a surface needs a single
    `bindless` entry of 4 bytes.
  - Check that the start loads the new offset: `moe_iq4xs_joint` and `moe_q4k_f16` load the arguments up to byte 95.
  - `build/asm-check` takes the folder or the `.asm` file and needs the `.ze_info` beside it (exit 2 without).
- Convert FP32 to packed FP16 eight values at a time. `mov (16|M0) r48.0<1>:hf r16.0<1;1,0>:f` assembles, but its first eight results are wrong. No shipped
  kernel does it. The way back, FP16 to FP32, works with 16.
- No 64-bit register instructions. `ocloc` assembles `mov (1|M0) r28.0<1>:uq ...`, but with it in `moe_group` the GPU was reset. Move the two halves as `:ud`,
  as all shipped kernels do.
- A flag read as a register can be stale: after `cmp (lt)f1.0`, `cmp (eq)f1.1` and `(f1.1) cmp (lt)f1.1`, the instruction
  `or f1.0 f1.0 f1.1` read bit 0 of `f1.0` from before the first `cmp`, despite `{A@1}` (`expert_pool_plan`, 2026-12-26). It failed the
  same way every run only in the cases with that bit set before. Take minima with `sel`, or let the `cmp` write its mask into a register.
  `ze_opcodes flag_read` did not bring it back on one thread (2026-12-30), the two-flag `or` included: that does not show it safe.
- A predicated instruction reads one flag bit a lane: after `cmp (1|M0)`, a `(W&f0.0) mov (2|M0)` takes its second lane from a stale bit. Give the
  `cmp` the lanes of what it guards. Every result was wrong (`moe_iq4xs_joint_rows`, 2026-12-30). The `flags` rule of `asm-check` warns about it
  since; it stays silent where some way to the read never writes the flag, so it is not proof.
- Where lanes are made to leave a loop together (the `diverge` report), give a lane with nothing left an address that is cheap to read, such
  as the block's first element, not one of its own: `dflash2_attn_ze` reading each dead lane's own ring rows ran at 0.48-0.59x. Let threads with
  nothing skip the loop.
- There is no integer divide: `ocloc asm` rejects `math.iqot`.
- Degenerate arguments (0 tokens, 0 taps, width 0) must return at once: `count - 1` of 0 is a loop of 4 billion rounds.
- A compiler-made start loads each thread's local ids from memory. Working them out from the thread number (`r0.2 & 0xFF`) saved `ple_accept` 0.4 us a
  dispatch. Remove `per_thread_payload_arguments` and `offset_to_skip_per_thread_data_load` from `.ze_info` with it.
- Keep short dispatches short in code too: 240 instructions started 0.8 us later than 102, even with nothing to do.
  - What a thread jumps over counts: move rare paths behind the end message (`q16_pack`: 1.27x at one row against 1.00x with 65 `nop`s in the way),
    and let a group with nothing to do end with its own end message (`attn_g8` 1.29x at one key).
- Where code sits matters, without compaction too. Removing 63 unread `add3` made `asr_decoder_attention` 16-20 % slower, and 63 `nop` restored it.
  After removing dead code, or a block that a `jmpi` skips (delete it before shipping), prove and time again. Check a small gain against a copy
  shifted by `nop`s.
- Registers read by one instruction can collide. Measured on the Arc 140T with 640 instructions in a row, loop overhead included:

  | Reads of one `mul`, `mad` or `add` | Time |
  |---|---:|
  | two registers (the sum in `acc`), no collision | 1.43 |
  | two registers, collision | 1.92-2.48 |
  | three different registers, no collision, odd and even mixed | 2.00 |
  | three different registers, all odd or all even, or two of them colliding | 2.49-2.57 |
  | three different registers, all colliding | 3.68 |

  - `rA` and `rB` collide when `A / 2` and `B / 2` (rounded down) are equal mod 16: 32 or 64 apart, or the two halves of a pair such as `r34` and
    `r35`. A scalar such as `r35.3<0>` counts as its whole register. `dpas` hardly cares (up to 4 %).
  - Keep running sums in `acc0`-`acc7` (`acc0`-`acc3` with 128 registers), so that a `mad` reads two registers and not three.
  - `sel` (a minimum or maximum) and `cmp` collide like `add`, so a tree of maxima must not pair `r10` with `r11`. Clocks an instruction and EU,
    one bank against two (2026-12-28, `studio/_opcodes/timing.md`): `sel:f` 0.85 against 0.40, `cmp:f` 1.13 against 0.71, `add:f` 0.82 against
    0.48. Integer `add`, `mul`, `and`, `or`, `xor`, `shl`, `shr`, `asr`, `sel`, `add3`, `bfn` and `dp4a` lose a third of that
    (0.80-0.86 against 0.69-0.74).
  - `csel:f` with two sources on one bank takes 0.83 against 0.55. Three registers of one parity cost a `csel` nothing, unlike a `mad`.
    - To time a `cmp`, write the flags in turns (`f0.0`, `f0.1`, `f1.1`): writing one flag each time, every `cmp` waits for the one before and
      the collision hides.
  - Re-pairing a maximum tree changes which NaN survives: keep the first and last value where they were (0, 2 and 1, 3 for 0, 1 and 2, 3). Only
    an input of NaNs alone shows it, as noise and the case files never fill a block with them: `ctest` `qwen4_ze_pack_decode` holds such a block
    for `q16_pack`, and `NANS=1 build/q16_pack-chain` fills a whole input.
  - `build/asm-check --only banks FILE.asm` (`tools/asm-check/check_banks.cpp`) lists the float `add`, `mul`, `mad`, `sel`, `csel` and `cmp` that
    collide, and those with three registers of one parity (not `csel`). At level `report` it also lists integer collisions of eight lanes or more in
    loops. It does not know integer `mad`, `rol` or `ror`, which were not timed. It counts lines, not loop rounds. Three of one parity are as slow as a collision: in `dflash2_bf16` all 128 `mad` were in that class, and permuting the sum
    registers gave the arithmetic 6-9 % (`studio/dflash2_bf16`).
  - A speed finding names every register on the shared bank group, then where one of the values can go: registers that are free over its
    whole life (as `--map` counts free) and clear the instruction without costing another line more, or two moves where one does not do, or
    why none. Registers that an operand or a message takes together move together, by an even distance. A message is taken to read whole
    registers, so one filled in part can tie a value to a larger block. Rename by hand, then run `--renamed` and the rules.
  - Where none is free, move one side by 2 or 4 registers (channel `c` in register `c ^ 4`). That renaming alone gave `hc_down_prefill` 2-4 %.
  - It matters only where arithmetic sets the pace. At the memory limit it gives nothing.
  - `hc_up_mix_batch16` and `hc_up_mix_gdn`: 32 partial sums in registers became 8 at a time in `acc0`-`acc7`, 6-9 % faster with the same bits.
    Renaming the weights alone gave 0-1 % there.
- Time a version with `{Compacted}` on every instruction that allows it (`scripts/studio_add_compacted.sh IN.asm OUT.asm` adds the tags):
  8 bytes instead of 16. `ocloc asm` never does it by itself, so
  hand-written code silently grows. In a loop of about 3,000 instructions the code no longer fits close to the threads: the `acc` version above was 9 % *slower*
  until it was compacted, and the shipped kernel without its tags lost 10-13 %.
  - Do not compact blindly. Of 12 other shipped kernels (7-32 KB) 10 did not change, `moe_q4k_decode` gained 2 %, and `gdn_prefill` *lost* 8 % at
    1,024 tokens, every time, cause unknown.
  - 2026-12-28, automatic compaction, same bits: `shared_down_verify` 6-12 % *slower* (1-8 tokens), `ple_gate_prefill` (31 % less code) and
    `sample` (18 % less) unchanged, `sampler_shortlist` and `sampling_filter` could not be compacted further. Less code alone is no gain.
  - The sign is a low `act%` with a high `stall%` although the arithmetic got cheaper. Compare the size of the `.bin` files, not only the instruction count.
  - `ocloc asm` stops with "unable to compact instruction" and gives no line. `libiga64` can choose for you: assemble with
    `IGA_ENCODER_OPT_AUTO_COMPACT` for `XE_VER(1,2)`; bit 29 of an instruction's first word says whether it was compacted. `igacompact.cpp` in
    this folder does that (build line at its top).
  - A test loop of a few hundred instructions does not show this. Check a result from such a loop in the real kernel.
- Cheap to try on any kernel, same bits, one number each:
  - The cache setting of a message, bits 17-19 of its descriptor (0 = default). Writes set to 6 (stream past L1) gave `dense_q5k_prefill` 1-3 %; 4 and 2
    gave nothing, and no setting helped its reads. Elsewhere it did: setting 6 on weights read once gave 1.03-1.06x (`dflash2_bf16`), and setting 5 on
    whole-line stores of `attn_g8` took 1.42x to 1.89x, where setting 1 gave nothing.
    State that is stored once and next read a round later: setting 1 on its stores gave `gdn_prefill`, `gdn_decode` and `gdn_replay` 2-8 % in short
    dispatches (up to 128 tokens) and 0-1 % in long ones. Not a rule: the history of `conv` got 15 % slower at one token.
    Judge a store setting with the reader behind it: 5 on `hc_pack`'s stores of `x` was 1.10x alone at 512 tokens and 0.95x with
    `hc_down_prefill_long` (and 2.6-7x slower alone at 8-192 tokens).
  - The order of the grid. Tokens first, so that neighbouring groups share weights, is right for `dense_q5k_prefill`: rows first was up to 27 % slower.
    The other way round can read far less, but only while the data fits the cache: rows first gave `vl_mlp_up_fused` 22 MB of reads instead of 97 MB
    and 1.61x at 1,200 patches, and 0.90x at 4,096. Above that size take passes: rows first inside passes of 32 row blocks (grid `{32, chunks, passes}`)
    gave `vl_mlp_up_fused` 2.0-2.1x from 1,024 to 4,096 patches and `vl_qkv_packed64_slm` 1.6x. A fixed pass width leaves most groups idle for small
    inputs: at 32 patches the same form cost `vl_mlp_down` 12-30 %, and the other two nothing.
    In a compiled dump this is a few lines at the start, which pick the row block and the channels from the group ids `r0.1`, `r0.6`, `r0.7` (often moved
    to another register first). A group past the end jumps to the end message before any other load or barrier, with `sync.nop null {A@1}` at the target.
  - The group size, by changing `.ze_info` with it. 512 rows sharing one load of the activations were 5-10 % slower than 256.
    One group for all 512 rows of an expert in `moe_iq4xs_joint`, so that one Xe core loads each tile once, was up to 20 % slower: at the end the
    whole core waits for its last thread.
  - Fewer threads in flight: add `slm_size` to `.ze_info`, memory the kernel never uses. Same code, same bits. A kernel that reads its input, or a
    row it wrote, again finds it gone from the 8 MB L2 when all threads are at work. `dit_norm_pack` (three reads of a 16 KB row) went from 326 to
    263 ms a step with `slm_size: 8192`, and `vae_prep` gained from it too, beside 256 registers.
    - It cannot be predicted, so sweep the sizes (4096 to 65536): `dit_dense` got 3x slower, `vae_dup` up to 6x, and in the text encoder no
      kernel gained (`text_gemm` cost 24 % of the whole encode). The best size is sharp: `dit_norm_pack` lost at 32768.
    - It cannot help where one group already fills an Xe core (64 threads with 256 registers).
    - Start the sweep at 1024, and time every mode and row counts in small steps: one binary has one `slm_size`. 4096 gave `dit_rows` its best
      LayerNorm and made GELU at 512 rows 48 % slower than without. Raising a kernel's `slm_size` from 32 to 64 KB cost `sample` 20-35 %.
    - Sweep all kernels of a stage in one folder, as each is timed separately, then time the winner alone.
- Fewer instructions help only in the unit that is busy. Integer `mov`s run beside float work: dropping a tenth of all instructions gave 0-2 %.
- Put in the lanes what is summed separately (output rows), not what is summed together (channels). Then the sum needs no moves between lanes.
- Write SIMD8 first: it is the native width. Keep 16 lanes only when timed faster, and say so. A `(16|M0)` instruction runs as two halves, so eight
  lanes save no arithmetic. That holds for 32-bit data. 16-bit data (`:hf`, `:uw`) fills half a register at 8 lanes, so one `(W)` `(16|M0)`
  instruction does the work of two: same bits, up to 1.03x in five kernels and 1.10x in the small case of `moe_q4k_f16` (2026-12-26). For `dense_proj_q8` the rows that share one load of the activations and the early loads mattered more than the width:
  one row a thread lost 6 %, two or four rows with early loads up to 5 %.
- Count groups against the threads the GPU holds (512 with 256 registers, 1,024 with 128). One group too many runs alone: 33 groups of 16 threads
  were 10 % slower than 66 of half the length. Time every width the engine uses, not only the largest.
- Compare the engine's grid with what a thread really computes in each path. `q8_xmx_row` does eight rows a thread for one shape, and the engine started
  eight times too many groups for it.
- After a winning change, time the earlier losers and winners again with it: with shifted weights the 64-token groups were no longer worth it.
- `A@n` counts back in each unit separately: `A@4` waits for the fourth-last integer *and* the fourth-last float instruction, not for the last four.
  Name the unit instead (`I@3`). `{A@1}` on every conversion of a weight unpack costs 0.7 % of `hc_down_prefill`.
- A distance and a token in one `{}` go together in three forms only (every kind probed with `iga64`, 2026-12-30): `{A@n,$t}` on
  a `send` or `sendc`, `{@n,$t}` on `math`, `dpas` and `dpasw`, and `{@n,$t.dst}` on everything else. Never two tokens or two
  distances, never `M@`. The `forms` rule of `build/asm-check` names the line; else put a `sync.nop` with the other wait first.
  - A wait can sit on any earlier instruction without one, so most `sync.nop` lines of a loop fold away (`hc_pack`'s one-thread
    probe: 12 to 2 a turn, 2-5 % at 1-8 tokens, nothing at the memory limit).
- Hand-written code often has `{A@1}` on every instruction, which waits for everything before it. To find such kernels, count it on lines that are
  not a `send`. Then give each instruction only the wait its registers need:
  - Count back to the last instruction in the same unit that wrote a register it reads. A conversion from integer to float counts as float.
  - Later instructions without a wait may have relied on the `{A@1}` you loosen. Check every one up to the next full wait and give it its own.
  - Keep the first and the last `{A@1}` of a stretch between labels or jumps, so that loops and jumps still find the registers finished.
  - Keep it on loads and stores, whose address was usually computed just before.
  - An instruction that needs two results waits for the later one. Taking the older one broke half of the kernels.
  - `tighten_waits.py IN.asm OUT.asm` in this folder only lists what to change: write OUT to a scratch place, read its difference to IN and
    make the changes by hand. No script writes or patches a kernel's assembly (the user's rule, 2026-12-25). It first checks the untouched kernel,
    where it should flag no missing wait; the few flags left there involved `acc0` or flags.
  - A pointer counts as a register too. `add (1|M0) r[a0.4]:f ...` followed by `add a0.4 ...:uw` needs a wait: float and integer instructions run in
    different units, and the pointer can move before the write has used it. The script once dropped that wait in `attn_full_prefill_nvfp4`; one score
    landed in the wrong slot. It knows the case now, and the `pointer` rule of `build/asm-check` finds it. Run that on every variant.
  - The `waits` rule (`build/asm-check --only waits FILE.asm ...`; ctest `ze_asm_check` runs all rules) lists register uses that no wait covers. It must report 0. Add the wait even
    where many instructions lie in between: with the exact distance (`I@6`, `F@3`) it is practically free. Distances over 7 cannot be written;
    `@7` then waits for more than needed. An integer result of a float runs in the integer unit, and so does every jump: `join`, `goto` and
    `jmpi` take a place in the `I@n` count.
  - It counts as Intel's compiler does: in layout order, past labels and past jumps not taken. At level `report` it also follows each taken jump
    and lists what no wait covers there, such as a counter set just before the jump back and read behind the label. In a probe the jump gave
    the time (`ze_opcodes wait_jump`, 2026-12-28): the read was right behind a taken `jmpi`, `while` or `goto` with no wait, and stale with up to 4
    instructions and no jump between. That was one kernel alone on the GPU, so still add the wait in a hand-written loop. Compiled
    kernels list thousands. Reading a flag
    needs no wait from either pipe, as a register (`cmp` on `:f` then `mov r, f0.0:uw`) or as a predicate; a later write of
    that flag from the other pipe does (`(~f0.0) mov :f` then `cmp f0.0 :d`). An accumulator needs one from the other pipe, for reads too.
  - **A distance of 8 is not safe.** `dense_q5k_gdn_verify` and `dense_q5k_m8` read a register eight instructions after it was written, without a wait: 10 and
    6 wrong results in 105,000 runs, 0 in 150,000 with the waits, at the same speed (2026-12-24). The scan looks 11 instructions back, as far as Intel's
    compiler does: in 15 fresh listings it covered all of about 690 uses at a distance of 8-11, and from 12 on it leaves the wait out. Where the
    distance cannot be written, put `sync.nop null {A@1}` before the first reader.
  - Such an error shows only while other kernels run beside it: alone, 0 of 36,000. Stress a kernel with small dispatches beside it and no barrier between
    them, over 100,000 times: `stress_beside.cpp` in this folder, written for the split Q5_K projections; another kernel needs its own arguments there.
    Prove the old kernel wrong with the same test, or a pass says nothing.
  - To find the place, test copies that have one of the waits each.
  - Many correct runs of the kernel alone prove nothing about a wait. That kernel was right in 13,600 rounds alone and wrong in 12 of 80 in the model.
    Before shipping any change of waits or load order, soak it in the model (section 4).
  - It pays where unpacking weights is a real part of the work: `hc_up_mix_batch16` and `hc_up_mix_gdn` 2-3.5 %, `hc_down_prefill` 0.7 %.
    `attn_qsa_prefill_nvfp4` 3 %, `attn_full_prefill_nvfp4` 0.5-1 %.
    No difference beyond noise in `dense_bf16_prefill`, `dense_q5k_gdn`, `dense_q6k_head`, `gdn`, `gdn_decode`, `gdn_proj`, `hc_down_verify`,
    `hc_up_mix_row`, `moe_hc_pack`, `moe_iq4xs`, `moe_iq4xs_m8`, `moe_q4k_decode`, `moe_q4k_m8`, `moe_tile_a16` and `ple_gate`. `moe_iq4xs_a16`
    showed 1.7 % but jumped between two speeds; it runs only in the first layer and was left alone.
  - Time an unchanged copy beside the new version when the gain is this small.
- A `dpas` that adds to the result of the one before waits for it, and the whole thread waits with it. Alternate independent chains (`$8, $9, $8, $9`, not
  `$8, $8, $9, $9`) and put other work between the two. It gave `dense_q5k_prefill` about 1 %.
- Two independent `dpas` or `dpasw` next to each other can form a macro: the first gets `{Atomic}` and no token, the last keeps its token.
  - What it does: the EU switches to no other thread after that instruction (PRM vol. 2b, `AtomicCtrl`). Intel's compiler builds such macros for read
    suppression: the next `dpas` need not read the same operand registers again (`SWSB_G4IR.cpp`, rules above `isLastDpas`).
  - The PRM defines the macro for `dpas` and for `dpasw` alike (vol. 2a, both instruction pages): consecutive instructions of the same opcode and data
    types, the same register for `src1`, no producer-consumer relationship; all but the last carry `{Atomic}`, and `{Atomic}` must be followed by a
    `dpas`. Repeat counts may differ. Chains that depend on each other are regrouped as A1 B1 (macro), wait, A2 B2 (macro).
  - The Arc 140T does not need the `src1` rule (`ze_opcodes dpas_macro dpasw_macro`, 2026-12-26): the second instruction of a macro read its own `src1`
    at `8x1`, `8x2`, `8x4` and `8x8`, `dpas` and `dpasw`, FP16, the same in 11 runs. A comment in Intel's compiler warns of a reused `src1` below `8x8`;
    that did not happen here. Intel's compiler itself emits differing `src1`: the 15 such pairs in `dense_q5k_f16`, `vl_patch_conv_xmx32_128` and
    `vae_attn_values` are its output, and it gives the same pairs from their `.cl` today. Not probed: whether read suppression happens at all.
  - Measured on 2026-12-26, same bits: `dit_attn_pack` 1.05x at 4,096 image tokens (16 `dpasw` in four such blocks a step), no difference in
    `dense_q5k_row`, `dense_q5k_verify`, `vl_attn_projection_packed` and `hc_down_prefill_long`. Worth a variant where many `dpas` follow each other.
  - The removed token is the trap. Restate every wait that used it: `sync.nop null {$n.dst}` now names the last instruction's token, also for results
    of the first one. A first instruction that waited only by reusing its token (the previous round of a loop, `vl_attn_projection_packed`) needs an
    explicit `sync.nop null {$n.dst}` before the macro. Keep such waits outside the macro.
  - The `waits` rule does not check tokens: a copy without such a wait passed it. The `tokens` rule does, as far as it can follow the paths. Read every
    `$n` of the kernel by hand, then compare the bits.
- The PRM's other restrictions for `dpas` and `dpasw` (vol. 2a; all 1,232 such lines in `shaders/` kept them on 2026-12-26): `(8|M0)`, no
  predication, no indirect or accumulator operands, depth 8, `dst` and `src0` subregisters a multiple of 8, `src1` at `.0`, `src2` at a multiple of
  8 x the operands a step (`.0` for bytes), a signed source needs a signed result type.
  - `dpasw` alone: no partial fused thread groups and no divergence inside a pair ("undefined"). So an even number of threads a group, fusion on, and
    the same jumps in both threads. A jump before a `dpasw` may use the thread number only in a form that is equal in `2n` and `2n + 1`:
    the pair's first row (`& ~1`), `thread >> 1`, or `group + (thread & 15) >= bound` with an even bound. All 25 `dpasw` kernels kept this on
    2026-12-26 (the DiT's bound needs `n` a multiple of 128). After changing a jump run `build/asm-check --only pairs FILE.asm` and read what it
    reports: the message lists the lines the thread number came through. These are warnings: `ctest` passes with them.
  - The PRM forbids a `jmpi` with a non-uniform predicate in every fused kernel, not only before `dpasw` (the rule checks both). On
    2026-12-26, `hc_pack` and `moe_router_decode` broke it and were fixed, and on 2026-12-28 `typical_probe`, where the thread taken
    along read past its row. Other rules and speed leads from the PRM: `docs/references/README.md`.
  - A performance note, not measured here for `dpasw`: keep `src0` and `src2` out of the same register bank.
- A kernel for one token needs `dpas.8x1`, not `dpas.8x8` with seven unused rows. Same bits, 0-1 % faster in four kernels (2026-12-24); a scan of all
  other shipped kernels found no further unused rows. First check that the kernel is built (`build/ze/<kernel>.bin`): `shaders/` also holds unused ones.
- Write whole 64-byte lines where the results are contiguous: one store instead of two halves gave the same kernel another 1 %. Check every output
  stride: records of 1,032 bytes share lines, and storing whole lines through SLM, with the end pieces apart, gave `attn_g8` 1.41x.
- A `(16|M0)` instruction in a SIMD8 kernel needs `(W)`: without it lanes 8-15 stay off and half of the register keeps its old value.
- `F@n` counts back from the reader. In an unrolled loop the distance can shrink from one copy to the next: use the smallest.
- Wait for a store's source registers (`sync.allrd`) before a jump to code that loads into them.
- Look for loads that are waited for in the same step (`sync.allwr`, or `$n.dst` a few lines below the `send`). Ways to load the next step ahead:
  - Reuse the same registers: issue the next load right after the last instruction that reads the current values. No second set is needed. In the token loop of
    `hc_up_mix_batch16` and `hc_up_mix_gdn` this gave 2-4 % at 256 and 512 tokens.
  - A second set of registers, the loop unrolled twice. With 256 registers only half the threads fit: time the old code with 256 registers too, to see that
    cost alone. It was 0-2 % at the engine's shapes for some kernels, but 12 % at MTP and short prompts for `attn_qsa`: measure it, do not assume.
  - Wait ids run out before registers do. One message of 512 bytes instead of two of 256 frees one. An id also used by `math` inside the loop cannot
    stay open across it.
  - The last step must load nothing, or it reads past the buffer. Or predicate the address advance, so that the last load repeats a group in range
    and is never used: one loop body, no tail path.
  - Try one gather whose result is not used, a step or two ahead, before a second register set: it pulls the lines into L1. It also pays for lines a
    thread reads alone (`vl_attention_packed_out` 2.3x to 3.9x at 1,024 rows) and in plain `mad` kernels (`dflash2_bf16`), and a transposed block
    load does it too. It can lose at small counts, so time the smallest. Wrong addresses in such loads change no output: check their bounds by
    arithmetic over all counts.
  - A token that is busy can be taken over: giving it to a new instruction waits for the old one. Comment the places that rely on it.
  - Longer code can cost more than the wait: the short path of `q8_xmx_row` lost 1 %.
  - Ask for the next row as soon as the current one has been read, before unpacking it, not after: 2-4 % in `attn_full_prefill_nvfp4`, where the
    load used to be waited for at once, and 0.1-0.6 % in `attn_qsa_prefill_nvfp4`, which already loaded one row ahead. Two rows ahead gave nothing there.
  - A copy without the loads also saves sending them, so it shows more than any earlier load can gain. A small ceiling (2-3 %) is no reason to skip
    the variant: moving the message is free.
  - When there is nothing to load ahead, put other work of the step between the `send` and its use. `hc_down_prefill_long` asks for the norm weights,
    unpacks its matrix weights, then converts: 7-11 % of its time at 512 and 1,024 tokens. A flag and a few jumps reorder two long stretches
    without moving their lines.
  - Loading ahead costs where a loop usually runs one round: it prepares a round that never comes, and `ahead` cannot know how often a loop runs.
    Time single-round calls and, if they are the usual case, jump out before the next round is prepared: matches of `ngram_draft` were 2-4 % faster
    (2026-12-31).
- Several loads under way at once are not always faster: `ple_accept` took 12-14 us that way and 11 one row after the other.
- Threads that read the same line while it is not yet in L1 each fetch it from L2. Look for it wherever a group's threads share activations or keys:
  high `stall%`, little use of the matrix units and hardly any RAM traffic, whatever the kernel computes.
  - Split the lines among the threads and have each load its share once, a few steps ahead, with an ordinary gather whose result is not used.
    `dit_attn_pack` went from 32.8 to 12.0 ms with the same bits (`studio/dit_attn/README.md`). Prefetch messages did nothing.
  - An EU prefers its oldest thread, so threads drift apart and shared lines are evicted before the last thread reads them. A split barrier (signal,
    wait a step or more later) took `vae_conv` from 17.0 to 13.9 ms. Where instruction issue sets the pace it only costs: `dit_gemm` got 6.6 to
    9.6 ms with one every step, and was still slower with one every eight.
- The end message overwrites a register (`r112` or `r127`). Keep addresses and data of the last stores out of it: a store that had not read its address yet
  wrote elsewhere, at one token count only, and the small cases stayed exact. Count the wrong values per token to find such a thing. The `tokens`
  rule of `build/asm-check` reports a source still open there.
- After a loop with sums in `acc0`, a scalar `addc (1|M0)` left the old float in `acc0.0` in one kernel (cause open), so the high address half was garbage.
  Compute a scalar carry with a compare (`new low < step`), and print an address before a store uses it.
- An `:f` source of an `:f` instruction must lie lane for lane where the destination does, or be a scalar (`<0;1,0>`, `<0;0>`). Any other
  stride or offset assembles and gives wrong values: a `mov` from `<2;1,0>` and a `mad` from `<8;2>` (`dense_bf16_decode`), an `add` from
  `.4`, `.2` or a replicate `<0;4,1>`. Move the lanes into place with a `:ud` `mov`, which takes the same regions. The `forms` rule makes it
  an error (2026-12-31); it flags no shipped kernel, and every studio variant it flags was wrong or never run.
- The same holds for `:hf` in a narrower form: a float instruction writing `.0` reads a source at `.4` or `.2` from `.0`.
- A `d8u32` load leaves only the low byte of a lane defined. Read it with `<4;1,0>:ub`; the low 16 bits gave some rows a negative scale.
  The `bytes` rule of `build/asm-check` reports a wider read.
- An error the size of a denormal (5.0e-42) is usually an integer read as a float, from a register this path never wrote: divide by
  1.4e-45 to get the integer and find where it came from.
- Results that are exactly negated point to a stray sign bit, not to wrong data. A case with one key is right whatever the scores are, as its weight
  is 1: test two or three keys next.
- Offsets in an indirect operand (`r[a0.4,off]`) go from -512 to 511 bytes.
- `goto`/`join` on a condition that is the same in all lanes becomes `(W&f) jmpi`, but only if it is also the same in both threads of a pair (EU fusion,
  see the docs): the pair takes one way. k, m and loop counts qualify. "Row below n" does not: with an odd row count the thread without a row ran on
  and wrote to `z[0]` of `dense_q5k_m8`. Test an odd count of whatever the threads divide. Taking instructions out also changes what a later `I@n`
  counts back to.
- Look for `require_disable_eufusion: true` in `.ze_info` first. It roughly halves the arithmetic rate: `moe_q4k_f16` became 17 % faster at 1,024 tokens and
  23-26 % at 2,048 just by removing it, with the same bits. It is needed only if two threads of a pair can jump differently; check every jump before
  removing it, and never time a copy that fails that check. At the memory limit it changes nothing (`moe_hc_pack`).
  - Of 13 kernels checked, ten gained and lost the setting: `moe_iq4xs_joint` 1.39x at 1,024 tokens and 1.48x at 2,048, `moe_iq4xs_a16` 1.35x,
    `q8_xmx_a16` 1.14-1.28x, the others 1-12 %.
  - It is not always a gain. `q8_xmx_verify` got 12-14 % slower in two of four shapes and `q8_xmx_row` 1-2 % in all; `q8_xmx_a16` lost up to 12 % at
    64 tokens. Time small and large token counts and every shape before shipping. In `q8_xmx_verify` the arithmetic was 1.39x faster in pairs and the
    reads lost more: all threads load the same activations, and a pair asks the L1 cache for the same lines at once.
  - A jump on the thread's own rows ("row below n") can be made safe instead of keeping the setting. Decide with the pair's first row
    (`row & ~(2 * rows a thread - 1)`), so that both threads go the same way. A second thread without rows repeats its partner's rows: the same
    values are stored twice. In the tail store with a flag or a live count of 0 instead of jumping. A tail that handled only partial tiles now also
    gets the full tile of the partner: `q8_xmx_a16` needed a fourth vector there.
  - A split by thread number is safe between pairs (after thread 3), not inside one.
  - One-thread groups pair with the neighbouring group, so there a value of the group is not safe either (`vision_expert_rank`).
  - In compiled code, checking the jumps is not enough. Where only one thread of a pair takes a `goto` region, the other may run along with its lanes
    off, and then its `(W)` instructions execute. In `asr_decoder_attention` a marker set by `(W) mov` in such a region did not appear in the other
    threads (2026-12-27), so keep sends off `(W)` there, and probe (with a control) before calling either outcome a fact. Check every `(W) send` there (`build/asm-check --only pairs FILE.asm` lists them), and `(W)` writes of anything that
    thread needs later. In `vl_attention_packed_out` the ninth head's loop (threads with `thread % 4 == 0`) holds `(W)` key loads: the partner would
    load a tenth head, past the last key block. A one-lane load without `(W)` sends nothing there. What the partner loads is
    never used, so matching output bytes would not show it: this was found by reading, and the fault was not provoked (2026-12-26).
- To see whether arithmetic or memory sets the pace, time a copy without any loads and stores. Leaving out one part at a time showed only 5-16 % each for
  `moe_q4k_f16` and hid that the arithmetic alone took 87 % of the time.
- Try the order of the loads in a step. It costs nothing and keeps the bits. In `q8_xmx_verify` all threads read the same activations after their own weights;
  alternating the two gave 1.25x at 512 rows and 1-4 % in the other shapes. Loading all activations first gave only half of that.
- To find out why a version loses, sweep the thread count in small steps, also between the powers of two, then time copies with only the arithmetic, only the
  loads, and the loads without one buffer each. A try with another channel count (3,840 instead of 4,096) shows whether a bad stride is involved.
- `sync.allwr` waits for registers, not for stores. The barrier between kernels makes stores visible, so none is needed before the thread ends.
- `sync.allrd` waits only until the sends have read their sources. Before using what a load brings, pointers from the payload read included, wait with
  `sync.allwr` or `{$n.dst}`. With `allrd` there the probe kernels' stores went nowhere: the output kept its fill (2026-12-26).
- Contiguous data (`x[t][c]` over the lanes) needs one block message with a scalar pointer, not an address a lane: with the next token loaded ahead
  `conv` became 2-8 % faster at 1-4 tokens, 20 % at 64 and 6 % at 1,024. To see what a barrier costs, time the kernel on inputs that skip it.
- 64-bit pointers saved 4-5 us a dispatch in one kernel, with surfaces faster for long ones; in `q8_xmx_verify` pointers lost on a lone dispatch and
  won back to back, long ones too. Measure both, back to back as the engine records them (section 5). Such a change keeps the arguments, so it is
  an ordinary variant.
- The `pairs` rule proves a split between pairs (`thread >> 1`, `(thread & 3) < 2`) silent, but it also flags jumps that are safe: a bound
  the host passes that happens to be even, data picked through `a0`, or a count loaded from a per-thread place. Trace each report by hand; it
  is not yet a defect.

## 4. Prove the bits

    build/ze_studio studio/<kernel>/tests/<case>.yaml --kernels build/ze --variants build/studio

- The `shipped` column must say `same`. Run it several times: a missing wait can fail only now and then.
- `build/asm-check` prints findings also when a file passes: read its exit status, not
  through `| tail`. A case without `reference:` says `exact` when the output equals the shipped kernel's, so `exact` and `same` are then one
  comparison, not two.
- Random inputs cannot see two swapped neighbouring `mad`s behind a 16-bit output: a wrong copy said `exact` and `same`. Give each output row
  the terms 2^24, 1, -2^24 at chosen places (one result when in order, another when swapped), and see a deliberately wrong copy fail.
- A check that prints nothing has not passed. A case that names a variant which is not built stops before the first line; let scripts report "nothing ran".
- A variant that needs its input in another order shows `WRONG`, because all variants get the same input. Prove it in a small program: old kernel on the
  old order, new kernel on the repacked input, compare the bits.
- `WRONG` compares with the CPU reference. With `same` beside it, the shipped kernel differs equally, so it is not the variant's fault. Find the
  source: compare the GPU and the FP32 reference with the exact result in double. A function of one float can be tested for all 4.3 billion
  inputs in about 30 s.
- For kernels with an FP16 `dpas` the reference adds with `Dpas::add16`/`add32` from `src/studio/dpas.hpp`, which gives the matrix unit's bits. Adding
  the products one after the other shows `WRONG` although the kernel is right. Then no tolerance is needed.
- `exact` in a small case proves little: `moe_iq4xs_verify` was exact in its test and off by 3.1e-01 in the large case. Exchange two chained `dpas` in a
  copy of the kernel; the test must show `WRONG`. If it does not, use the engine's shape and inputs of different sizes (`fill: fp16_low` for
  rounding errors).
- Derive `tolerance` and `absolute` from those measured errors and keep them close to what is observed. Get the user's agreement, then
  confirm that a deliberately wrong kernel still shows `WRONG`.
  Try a coarse and a fine mistake, and note in the README what the limit misses.
  Put the wrong kernel in the shipped one's place (`--kernels` with a scratch folder). As a variant it is `WRONG` for any changed bit, which says
  nothing about the limit.
  Split a case by output, so that whatever can be exact stays exact (`studio/hc_pack/tests/`).
  To measure one step alone, feed the kernel inputs that make everything before it exact (`studio/hc_down_prefill/compare/silu.cpp`: one live
  channel), and keep one case exact for the part that is.
- A shortcut in the arithmetic (a dropped scaling, a clamp) needs the old kernel's bits for every float, not only for the test noise.
  Reading a value through a one-hot matrix product is no copy: a NaN in any other row arrives, and `-0` becomes `+0`.
- Make several wrong copies, one per kind of risk, and each must fail in every output path and mode. What the usual inputs miss:
  - Exact equality: `lt` turned to `le` passed 360 random seeds. Use ties, draws k/8 and limits 1/2^k beside the random ones.
  - Order of additions behind a BF16 output or an added residual: two keys swapped passed 12 tests. Use a cancellation fill (equal weights, a few
    values of +-2^20 among values in [1,2)). Some orders never show: then say that they are proven by reading only.
  - `dpasw`: rows 4-7 need more than 4 tokens. The odd thread's offset set to 0 was `exact` at 1 and 3 tokens.
  - Loops that load ahead need at least 4-5 rounds, grids with passes or blocks a case above each split with a short, odd last one, and a branch on a
    count tests at n-1, n and n+1.
  - `mad` keeps src1's NaN payload: a `:bf` source that swaps the operand order differs only where both are NaN with different payloads.
  - No fill gives BF16 or FP32 NaN, infinity or denormals except `bits`, by chance: list them in `words:`, and also run the wrong copy on noise, as
    special values can hide a defect.
- What `ze_studio` does and does not show:
  - It exits 1 on any `WRONG`, `same` or not. Judge each variant's result line, and count the lines: a missing one is a hang or a load failure, and
    later stages print as `kernel#2`.
  - `same` covers only the case's `outputs:`: list every buffer the kernel writes. A `WRONG` of denormal size is often a register never written.
  - A variant row replaces one stage at a time, so a fault that needs the variant in two stages shows nowhere.
  - `fill: zero` inputs are not passed to the CPU reference; use `words: [0]`. A case cannot pass a buffer at an offset, as the engine does: use a
    check program with `ZeBuffer::view`, and compare with `memcmp`.
  - A new mode value is not a variant: the shipped kernel runs it as another mode. Compare it with what it replaces; host and binary ship together.
- A second proof that costs no build: copy `build/ze`, swap in the `.bin`, and run the kernel's C++ tests on that folder.
- A buffer that one kernel writes and another reads (a log, a state, a packed tile) is tested in both directions.
- A kernel whose launch payload changed (inline data, no local ids, `group_count`) is also launched indirectly, as below for `group_count`.
- Soak in the model: `repeat.cpp` in this folder keeps the model loaded, repeats one prompt and compares the logits' bits.
  - At least 80 rounds a length, and the old build's hash as the reference. Choose lengths that reach every path of the kernel. It needs the GPU: ask first.
  - One run a prompt, as text and `--prompt-cache` comparisons do, misses an error that comes in 1 of 30 runs. Text can stay the same while the
    state is wrong, so one differing state is a bug until explained. Never put it down to chance.
  - Take the saved states of a wrong round apart: the first layer and the first token that differ name the kernel.
  - Then swap single `.bin` files in a copy of `build/ze` to find the variant. Prove a suspected line from both sides: restore it in the wrong version, and
    remove it alone from the right one. Without its wait, the right version was wrong in 41 of 80 rounds.
- Numerics changes need the user's agreement. Never loosen a tolerance to get a pass; find out where the error comes from.
- With an NVFP4 cache, generating gives the bits of prompts below 128 tokens; from there `hc_down_prefill_long` rounds differently (slightly less precise, which
  the KL does not show: `studio/hc_down_prefill_long`). The user wants the identity back by moving the other `hc_down` kernels onto the matrix unit, not by
  taking `long` off it (2026-12-26). So say before shipping a matrix-unit kernel for one phase that it breaks the identity: it rounds in FP16 and adds in
  another order. Elsewhere a change of the arithmetic keeps the identity only if it goes into every kernel of the step, and
  `prefill_record.cpp` picks others for one token, for MTP and for layer 0. For gate and up: `moe_iq4xs_joint`, `moe_iq4xs_row`, `moe_iq4xs_verify` and
  `moe_iq4xs_a16`; for down: `moe_q4k_f16` and `moe_q4k_row`.
- To say what a change of the arithmetic does to the model, take the KL against the CPU reference with the same cache, never between two GPU paths: a changed
  last digit alone tips near ties between experts and gave 0.005.
  - `reference_kl.cpp` in this folder measures it. The CPU needs about 4 s a token, so keep its logits (`build/tail/reference-256.bin`, not in Git).
    It processes prompts 8 tokens at a time and, from 128 tokens, also in one call, which is the only way to reach kernels picked by token count.
  - State of 2026-12-24, 256 tokens of two texts: 0.008 and 0.022 with NVFP4, 4.8e-4 and 6.2e-3 for FP32 prompts, 2.5e-11 and 2.0e-3 for FP32 generating. The
    NVFP4 format itself costs 0.021 and 0.039, measured in the reference.
  - `set_batched(false)` does not give the usual one-token path with NVFP4. It switches to the FP32 kernels.
- Soak a vision kernel with `vision_repeat.cpp` in this folder. It drives `vl::Pipeline` with generated PPM pictures (`32·w × 32·h` pixels make a grid of
  `w × h` cells, 4 rows each), from 32 to 4,096 rows, with partial 64-row blocks, more than 32 blocks and groups of pictures. Sizes are interleaved,
  outputs poisoned and guarded, and each case's hashes compared between old and new: 100 rounds take 5-7 minutes a build. Then run one prompt with
  `--image` through both `zero` binaries at `--temp 0` and compare the text.
  - Its `time` mode gives unprofiled wall time per case. For times per kernel, keep a `DispatchTrace` (`core/dispatch_trace.hpp`) alive around
    `encode_group`, which turns profiling on, and take medians of `costs()`. Do not use single `--trace vision` runs of the full model for this: with
    23 GiB free and swap in use one read 628 ms for a kernel that takes 50.
  - Qwen-Image's vision encoder uses the same kernels: run `qwen_image_vision_check` with both builds too.
- Cover edge values, 0 tokens, width 0, other head counts, and guards behind each output. An output that is also an input must be listed in
  `outputs:`, or it is not reset between variants. Where a check runs fewer tokens than its buffer holds, fill the rest with NaN: a row that used one
  shows.
- A throwaway copy with parts cut out can hang the GPU, which resets it for everyone. A copy of `hc_up_mix_batch16` without its token loads did, cause not
  found. Run each such copy first alone, in its own process with few rounds, and stop at the first failure. Never jump to the end of a kernel while loads
  are still open.
- When old and new differ, compare old with old first, and count the wrong values for each copy. 14 wrong values in `moe_iq4xs_verify` came from an input
  buffer in the test that was half as long as needed: the kernel read into its own output, and the old one differed from itself as well.
- A test with a tolerance that fails on new inputs may fail for the old kernel too. Run the old kernel on the same inputs before suspecting the
  new one, and keep the limit: give the test inputs that reproduce the old numbers. `hc_tiled_test` did that for a kernel that now multiplies by
  weights itself, with weights that are powers of two, so that the products are exact.
- Never run a kernel with arguments that would send it out of its buffers, also not the shipped one to show its bug: that can reset the GPU. Test the
  fixed kernel alone.
- A block message writes whole blocks, so it breaks counts that are no multiple of its size. If the shipped kernel takes such counts, test them with
  a separate `--variants` folder that holds only the variants that should.
- New arguments: a case passes the same arguments to every variant, so compare old and new in a small C++ check
  (`studio/gdn_replay/check.cpp` is an example).
  The same goes for one kernel that replaces two: run the old pair and the new one there, compare only the final output
  (`studio/attn_qsa_prefill_nvfp4/check.cpp`).
- A kernel that decides something by its token count can take it from `group_count` in `.ze_info` (`- arg_type: group_count`, size 12), with no new
  argument. The engine's any-length recordings launch indirectly, so test that path too: record through a base `ZeGate` at 1,024 tokens, `resize()`
  to the count and `open()`, and read the launch arguments back before the run, as a wrong count sends the kernel past its buffers
  (`studio/hc_pack/below-128/check.cpp`).
- A second input that is added to the first (values and their rounding errors): put the numbers into one and zeros into the other, then the other way round. Both
  must give the old kernel's bits. Then fill both and see results change, or the new buffer may not be read at all.
- Fill NVFP4 keys and values with `fill: nvfp4`. Random bytes hold scales above 126, which the encoder never writes, and give `inf`.

## 5. Time it

    scripts/studio_bench.sh studio/<kernel>/bench/<case>.yaml

- Studio timing needs no yes. `zero bench` and `--profile` on the model do: say the GPU is needed alone, wait for the yes, and say when
  it is free again.
- **Data that fits the L2 (8 MB): time on the engine's plain list, not in the studio.** `ze_studio`'s timed list and `ZeBatch`'s timed run signal a
  host-scope event after each dispatch, which writes the GPU's caches back; the plain list only has a barrier. `hc_pack` timed 3-5x too long in the
  studio and no variant looked faster there, while the plain list showed 1.16-1.58x (2026-12-28). `studio/hc_pack/chain/check.cpp` times the plain
  list and compares bits: copy it for another kernel. A "nothing faster" at small sizes in an older README may deserve a retest.
- One thing at a time. No build, test run or second model beside a timing, also not in a parallel tool call. If runs overlapped, discard
  the numbers and say so.
- Other sessions share the GPU. Hold their lock for every GPU run, bit checks of untested kernels included (a hang resets the GPU for everyone),
  and tell them first. Announce a timing window, so that they neither run nor compile in it, and say when it is over, above all when it ends early:
  a waiting session cannot see that. Checking for other users is no replacement: a check by
  process names missed another session's soak, and `hc_pack` read twice as slow. Two lock files are in use, `build/qwen-vl/gpu.lock` (vision and
  ASR scripts) and `build/decode-tune/gpu.lock`, and they do not exclude each other. Take both, `decode-tune` first and then `qwen-vl`, so that two
    sessions cannot lock each other out.
  - Ask every session that is working (`ListAgents`). One session's all-clear says nothing about another's window, and a lock that reports "alone" does
    not either: a bit check ran into a second session's timing that way (2026-12-26).
- The studio resets a buffer that is input and output before every run, which leaves the caches cold: four tokens of `ple_conv_batch` took
  55-90 us there and 16 in a loop without the reset. Time short dispatches in such a loop too, as the engine's inputs were just written.
- Read-only inputs stay in L2 between rounds, unlike the engine's weights. Put stages before the timed one: a read of 32-42 MB empties the L2, then
  rewrite or read the input that the engine has hot. With cold weights a rejected weight prefetch won (1.48x), and another variant's gain vanished.
  **Every stage runs its own kernel's variants too**, with the grid of your case: give such a case a `--variants` folder that holds only the timed
  kernel, or a variant of `read_bw`, `add` or a projection is dispatched with launch values it was not built for.
- The studio times one dispatch from idle. Back to back, with fresh weights and barriers, a ratio can change sides (`q8_xmx_verify`: 0.96x alone,
  1.06x in a batch), and the first dispatch of a submission carries a cost of its own. For a kernel recorded once per layer, time it in a chain
  between its real neighbours before calling a gain (`gdn_decode/scalars-late`: 1.03x alone, 1.00x in the chain).
- Times print in steps of 1 us: repeat the stage in the case and sum for short kernels. Two copies of one binary differed by 7 % within a run, so put
  an unchanged copy in every run and read smaller differences as noise.
- A variant's gain can depend on how many others run in the case: confirm short shapes with the variant alone. Time probe copies apart from real ones.
- Counters for a studio case: `studio_bench.sh` prints them where the Metrics Library is installed. `unitrace -q -g ComputeBasic` also runs on
  `ze_studio` (rows in order: shipped, then variants by name); its clock and times for dispatches of a few ten microseconds are no evidence.
- There are no per-instruction stall reasons here: `unitrace --stall-sampling` stops with "Metric group EuStallSampling is not found on device"
  (tried 2026-12-28; its help names Data Center GPU Max and later).
- A reset by another session need not fail your run. After each timing or proof window run
  `journalctl -k --since "YYYY-MM-DD HH:MM" | grep -E "Engine reset|Timedout job"` (it names program and pid) and repeat what overlapped. A loop
  stops on a reset, on `differs` or on a missing result line, not on the exit status of a `grep`.
- A kernel without a studio case can be timed in the engine's own recording: put the variant's `.bin` into a copy of `build/ze`, build the stage
  in a small program and sum `ZeBatch::timings()` by dispatch name. It gives the engine's shapes and real weights.
  - Keep only the one change in a folder whose step totals are compared. Two other throttled kernels left in one made a gain look like a
    step 0.5 s slower.
- Time the kernel with nothing to do (0 tokens) as well. That is its start; the rest is the work, to compare with the memory limit.
- Time the smallest size the engine takes (32 patches in the vision tower), not only the usual ones. A change that shows nothing at large sizes may be
  what keeps the small one level: `vl_attention_packed_out` with resident queries was 0.94x at 32 patches and 1.36x at 4,096; loading its values ahead
  gave nothing at the large size and 1.08x at 32 (2026-12-26).
- Compare only within one run. Between two runs of the same day shipped vision kernels moved by up to 20 %, and attention by 36 % in a disturbed run whose
  10th and 90th percentile were 40 and 61 ms (35.54 and 35.60 in a quiet one). The ratios to shipped agreed both times. A wide spread on the shipped
  kernel means the run was not alone.
- Repeat, interleave old and new, and give the range. Within the range of repeated runs is "no difference", not a gain.
  Interleaving can also mislead: a version that ran after a much slower one looked 1 ms slower than alone. Confirm a surprise with each version in
  its own process.
- For differences below 1 %, three runs say nothing. Take twelve processes each in alternating order and compare the means: that showed 0.1-0.6 % for a
  change first written off as noise. On a loaded machine (load 3-6) do the same for much larger ones: three runs each put a gain on a 50 us kernel at
  1-3 us, twelve alternating pairs at 5.1 us, faster in 11.
- Take test buffers from `ZeArena`, as the engine does. Separate buffers under 2 MB get small pages and read at 20-38 GB/s instead of 61-71. That
  gave two false results: a SIMD8 `dense_proj_q8` 1.06x faster (0.945-1.02x in truth) and a loss of 25 % for a small matrix.
- That holds for `ze_studio` too: the first variant after shipped timed up to 5 % slower than the same binary placed later, which looked like a
  real loss. Order them warm-up copy, new, old, new, old.
- To sweep grids or groups in one run, copy one `.bin` into variant folders (`g4`, `g8`, ...) and give each its grid under `variants:`.
- A host function that picks a grid often serves several kernels (`qwen4_qsa_groups`: E4M3 and FP32 scores). Time a new rule with every kernel
  behind it, at every row count its callers send and several positions. A rule that depends on the position cannot go into a recorded grid.
- In a program with several versions, compare only the same position in the run. With small shapes the version after one with other buffers looked up
  to 1.6x slower, even with the cache cleared in between.
- Use fresh weights for each dispatch, as the engine does (`gdn_proj`: 30 layers of them). Repeating one matrix reads it from the cache and hides the
  cost of the reads.
- Two dispatches without a wait between them still ran one after the other here. Do not count on overlap.
- A studio gain may not show in the model. Claim a speedup for the engine only from `zero bench`, for pp and tg, and MTP if touched.
- Old against new in the model: before the first change copy `build/zero` and the folder `build/ze`. `ZERO_KERNELS=<copy>` then runs the old
  kernels, so no second build of the old sources is needed. Run old, new, new, old, and compare the token ids and acceptance counts too.
- The model runs with all experts resident. Free memory is `MemAvailable` + `GPUReclaim`.
- In your own programs that time the model, drop the first run of each prompt. It was 30-160 ms slower at 40-1,016 tokens, at least partly because the
  engram rows come from disk.

## 6. Ship the winner

Every gain in the studio ships unless something gets slower (the user's rule, 2026-12-25). `zero bench` need not show the gain,
but it must show no loss. A loss there means the new kernel does not fit the ones around it: find which, instead of dropping the
gain. A gain at one shape with a loss at another ships only if the engine picks by shape.

1. Keep the old `zero` with its `ze` folder for step 3. If arguments change, keep `libqwen4_ze.a` too: `repeat.cpp` records through the engine, so
   the old side of the soak is a second program linked against the old library. Copy the variant over `shaders/<group>/<kernel>/` and
   update grid and arguments in every caller and test. Leave `studio/<kernel>/<kernel>.cl` alone: it is a reference for what the kernel
   computes, so change it only when the result itself changes, not for another work split, grid or load order.
2. Build with `--parallel 4` and search its output for `Error while assembling`: `ocloc` returns 0 on a rejected instruction, so the build and the
   `ze_asm` tests pass, and the kernel fails only when it is loaded. Then run the full `ctest`. Leave `ZERO_STUDIO` off for it.
   - The full `ctest` does not reach every kernel: the Qwen-VL GPU tests need `ZERO_BUILD_QWEN_VL_TESTS=ON` (off by default).
   - With `ZERO_STUDIO` on, `ze_studio_case_*` runs every `studio/<kernel>/tests/*.yaml` on `build/ze`, also with `--boundary 1`, with the yaml's grid
     and group. A new grid or group must reach every `tests/` and `bench/` case in the same step: the old grid can write out of bounds. The old
     side stays as `shipped-<what>` with the old launch.
   - A test there must pass for the shipped kernel. To keep the reference where the GPU uses `math.inv` and the CPU divides, choose inputs that make
     the step exact (power-of-two block peaks), and keep a second case on noise without `reference:`. Move proofs of new paths from scratch folders into `tests/` when they ship, so that each new loop
     runs past its ring, and check that a wrong copy fails there.
   - A dump's `.spv` is still the compiler's code, not the edited `.asm`: another device would be rebuilt from it (section 3).
     Remove a `.rel.text` that the new dump no longer has.
   - Read the winner's comments against its code; they go stale when sends move.
3. Soak the kernel in the model (section 4). If the engine changed, also compare real-model tokens and states with one-at-a-time decoding: greedy, sampled, `--draft`,
   `-md <DFlash 2 folder>` with `-ctk nvfp4 -ctv nvfp4`, f32 greedy, checkpoints. First check that the old and new kernel files differ. Say
   which paths were not run.
4. For a new "must call X first" rule, take the call out once and see a test fail, then restore it.
   After removing a buffer, check the scratch-memory test and the memory really allocated.
5. A kernel the engine no longer runs leaves `shaders/`: confirm its assembly is kept as a variant, move the tests to a simpler reference,
   and `git mv` its folder to `studio/_archive/`. A replaced kernel is archived as `<kernel>_old`.
   With the same arguments it stays a variant instead, `shipped-<what>`, so that every case keeps comparing the two.
   Then point every check program that took `build/ze` as the old side at that variant. Otherwise it compares the new kernel with itself and passes.

### Two kernels by token count

- Take the threshold from a sweep over token counts, not from the sizes of one bench case.
- In the graph that takes any length, record both: `ZeGate::Spread` has `.from` and `.below` (the dispatch runs when
  from <= live rows < below). `batch.follows_rows()` says this is that graph. In the other recordings `spread()` does nothing,
  so pick by `live` there. `gdn_out_q16` and `gdn_out_prefill` in `prefill_record.cpp` show it.
- Compare old and new in the model at lengths on both sides of every threshold, and at an odd count: `gdn_out_prefill`
  takes two tokens a thread and writes one more row then. The last piece of a long prompt crosses thresholds too: for one
  at 128 tokens, take 1,144 and 1,152 (1,024 and then 120 or 128).

### A kernel under a new name

- A dump copied from a variant: rename `.text.<name>.asm`, `.rel.text.<name>`, and the names in `sections.txt`, `.symtab` and
  both entries of `.ze_info`. From `studio/<name>/<name>.cl`, `scripts/ze_bootstrap.sh <group>/<name>` makes the folder.
- Add `zero_ze_kernel(<name>)` and the test's `add_dependencies` in `CMakeLists.txt`, the name in the engine's load list
  (`prefill.cpp`, `verify.cpp`) and the call. Give it a test against the kernel it stands beside. Other engines list their kernels elsewhere
  (`cmake/QwenAsr.cmake`, `qwen-asr/decoder_weights.cpp`): `grep -rn <old name> CMakeLists.txt cmake src`.
- A copy for one phase or token count keeps the other path as dead code, with its `barrier_count` and `slm_size`: remove them by hand, then prove
  and time again, and give the new phase a test of its own.

## 7. Record it

- Findings go to `studio/<kernel>/README.md`: what was tried, the numbers, what ships and why, including what lost. `docs/kernel-studio.md`
  holds only general rules.
- Keep losing variants. One that no longer runs gets a `BROKEN` file with the reason and the last commit where it worked.
- When a shipped kernel gets a correctness fix, or computes something new, give its older variants the change or a `BROKEN` file at once,
  and take broken ones out of the cases that list them, or those cases stop. Three `ple_gate` variants still lacked the address-carry fix
  and still said `same` (2026-12-25).
- Taking a variant out of `variants:` does not stop it: every built folder runs, with the shipped kernel's grid and group. Only `BROKEN`
  stops it. A new worktree has no `build/studio`, so its cases pass on the shipped kernel alone until `scripts/studio_build.sh` has run.

## 8. Report and commit

- Lead with the result in plain words, then a small table of before and after. Name what failed, what was not tested, and what is noise.
- The inventory's send count is lines in the file, not messages sent. Loops and unused paths distort it: compare messages a row.
- In a worktree: commit there, then rebase onto `master`, as it moves while you work, and rebuild and run `ctest` on the result. A session kept inside
  its worktree cannot run git in the main checkout, so say that the commits await a fast-forward. Set aside changes that are not yours by copying the
  file away and restoring it with `git show HEAD:FILE > FILE`, never with a stash, and put it back afterwards.
- Commit only when asked, on master, and leave the user's staged files alone until then. The user stages work in progress, so
  `git checkout FILE` can bring back temporary code: restore with `git show HEAD:FILE > FILE`, and search the diff for leftovers. Separate an engine change from a cleanup.
  Never push unasked.
