---
name: tune-kernel
description: Improve a Level Zero kernel of this repo through the kernel studio - check review claims, build assembly variants, prove the bits, time them, ship the winner, record the result. Use when the user pastes a review or profile of a kernel, asks to hand-tune, speed up, fuse, replace or remove a kernel in shaders/, or asks to measure a kernel variant.
---

# Tune a kernel

New code starts in `studio/`, never in `shaders/`. Only a measured winner is copied to `shaders/`, under the kernel's own name.
No second production kernel such as `<kernel>_log1p`.

Read first: `docs/kernel-studio.md` (layout, case format, assembly pitfalls), `studio/<kernel>/README.md` (what was already tried,
so it is not tried again), and the kernel's `.asm`, `.cl` and callers in `src/`.

## 1. Know where it runs

- Find which kernel the engine really picks for Qwen4 (16 key heads, 32 value heads), in which phase (prompt, plain decode, MTP verify)
  and at how many tokens. Bench cases must have those shapes; a `1g` case may match no engine shape.
- Say how much of a token or round the kernel takes. That bounds what tuning can give.
- Measure a baseline at the engine's shapes before building anything. `ple_conv_m`'s old `1g` case favoured `simd16` by 20 %; at 4 tokens it lost.
- Compare the bytes moved with the memory limit, about 69.5 GB/s. That shows the room left.
  At the limit, stop: rows that threads share already come from the cache, so keeping them in registers saved `ple_conv_m` nothing.
- Look at the kernels right before and after. Fusing `ple_gate` with its three norms gave far more than tuning it alone.
  Work moved into a kernel that reads its input many times is repeated as often: `hc_down_q8_m32` reads each token 33 times, so taking over the
  packing of `hc_pack` gained nothing.
- Below the memory limit, find what sets the pace: time throwaway copies in `build/`, one without the arithmetic and one without the loads (keep
  every address valid). Read `fpu%` and `stall%` in the counters. A full-looking instruction count proves nothing: `hc_down_q8_m32` seemed
  saturated and was stalled 22 % of the time.

## 2. Check every claim of a review

Look each claim up in the `.asm`. Fix the true ones without asking, build what is untested, and say which claims were wrong and why.
"Already tried" needs the README's number beside it.
Check the shapes a review assumes against the model file: one assumed dilation 1, the model has 3.

## 3. Build variants

Build every reasonable variant without asking; guesses about speed are often wrong.
Vary the split of the work first: channels and tokens a thread, message size, group size. Then try 256 registers.
Also start from the shipped kernel and change one thing at a time. That shows which change helps: for `ple_accept` one edit to the start gave all of
the gain of a rewrite. With equal times prefer the smallest change.

1. Copy the shipped dump to `studio/<kernel>/variants/<name>/` and edit `.text.<kernel>.asm`. Name it after what it does,
   in technical terms (`no-local-ids`, `block-messages`), never after where it came from (`ship-...`). Drop combinations that show nothing
   new; the README keeps their result.
2. List it under `variants:` in the case files, with its grid and group.
3. `scripts/build-studio.sh` once, then `STUDIO_KERNEL=<kernel> scripts/studio_build.sh` after each edit.

Beyond the pitfalls in the docs:

- A register written by an in-order instruction needs its wait (`I@n`, `F@n`, `A@1`) even 3 or 4 instructions later.
- A transposed load writes the whole register: wait for its `$n.dst` before writing another part of it.
- Check that setup code has not overwritten a payload register before reading it.
- Carry from `acc0.0` arrives only in the same lane (`.0`). A wrong lane fails only now and then, often after the GPU was idle.
- Every variant folder runs in every case, listed or not, so all test shapes must fit all variants.
- Degenerate arguments (0 tokens, 0 taps, width 0) must return at once: `count - 1` of 0 is a loop of 4 billion rounds.
- A compiler-made start loads each thread's local ids from memory. Working them out from the thread number (`r0.2 & 0xFF`) saved `ple_accept` 0.4 us a
  dispatch. Remove `per_thread_payload_arguments` and `offset_to_skip_per_thread_data_load` from `.ze_info` with it.
- Keep short dispatches short in code too: 240 instructions started 0.8 us later than 102, even with nothing to do.
- Two operands of one `mul` or `mad` in registers with equal low bits (`r35` and `r163`) share a bank, and the instruction stalls. Moving one side
  by 2 or 4 registers (channel `c` in register `c ^ 4`) gave `hc_down_q8_m32` 2-4 % for a renaming. A shift by 1 gave nothing.
- Fewer instructions help only in the unit that is busy. Integer `mov`s run beside float work: dropping a tenth of all instructions gave 0-2 %.
- Put in the lanes what is summed separately (output rows), not what is summed together (channels). Then the sum needs no moves between lanes.
- Count groups against the threads the GPU holds (512 with 256 registers, 1,024 with 128). One group too many runs alone: 33 groups of 16 threads
  were 10 % slower than 66 of half the length. Time every width the engine uses, not only the largest.
- After a winning change, time the earlier losers and winners again with it: with shifted weights the 64-token groups were no longer worth it.
- `F@n` counts back from the reader. In an unrolled loop the distance can shrink from one copy to the next: use the smallest.
- Wait for a store's source registers (`sync.allrd`) before a jump to code that loads into them.
- Several loads under way at once are not always faster: `ple_accept` took 12-14 us that way and 11 one row after the other.
- `sync.allwr` waits for registers, not for stores. The barrier between kernels makes stores visible, so none is needed before the thread ends.
- 64-bit pointers save 4-5 us a dispatch, which helps short dispatches; surfaces were faster for long ones. Measure both.

## 4. Prove the bits

    build/ze_studio studio/<kernel>/tests/<case>.yaml --kernels build/ze --variants build/studio

- The `shipped` column must say `same`. Run it several times: a missing wait can fail only now and then.
- `WRONG` compares with the CPU reference. With `same` beside it, the shipped kernel differs equally, so it is not the variant's fault. Find the
  source: compare the GPU and the FP32 reference with the exact result in double. A function of one float can be tested for all 4.3 billion
  inputs in about 30 s.
- Derive `tolerance` and `absolute` from those measured errors and keep them close to what is observed. Get the user's agreement, then
  confirm that a deliberately wrong kernel still shows `WRONG`.
  Try a coarse and a fine mistake, and note in the README what the limit misses.
  To measure one step alone, feed the kernel inputs that make everything before it exact (`studio/hc_down_q8_m32/compare/silu.cpp`: one live
  channel), and keep one case exact for the part that is.
- A shortcut in the arithmetic (a dropped scaling, a clamp) needs the old kernel's bits for every float, not only for the test noise.
- Numerics changes need the user's agreement. Never loosen a tolerance to get a pass; find out where the error comes from.
- Cover edge values, 0 tokens, width 0, other head counts, and guards behind each output. An output that is also an input must be listed in
  `outputs:`, or it is not reset between variants.
- Never run a kernel with arguments that would send it out of its buffers, also not the shipped one to show its bug: that can reset the GPU. Test the
  fixed kernel alone.
- A block message writes whole blocks, so it breaks counts that are no multiple of its size. If the shipped kernel takes such counts, test them with
  a separate `--variants` folder that holds only the variants that should.
- New arguments: a case passes the same arguments to every variant, so compare old and new in a small C++ check
  (`studio/gdn_replay/check.cpp` is an example).

## 5. Time it

    scripts/studio_bench.sh studio/<kernel>/bench/<case>.yaml

- Studio timing needs no yes. `zero bench` and `--profile` on the model do: say the GPU is needed alone, wait for the yes, and say when
  it is free again.
- One thing at a time. No build, test run or second model beside a timing, also not in a parallel tool call. If runs overlapped, discard
  the numbers and say so.
- The studio resets a buffer that is input and output before every run, which leaves the caches cold: four tokens of `ple_conv_m` took
  55-90 us there and 16 in a loop without the reset. Time short dispatches in such a loop too, as the engine's inputs were just written.
- Time the kernel with nothing to do (0 tokens) as well. That is its start; the rest is the work, to compare with the memory limit.
- Repeat, interleave old and new, and give the range. Within the range of repeated runs is "no difference", not a gain.
  Interleaving can also mislead: a version that ran after a much slower one looked 1 ms slower than alone. Confirm a surprise with each version in
  its own process.
- Two dispatches without a wait between them still ran one after the other here. Do not count on overlap.
- A studio gain may not show in the model. Claim a speedup for the engine only from `zero bench`, for pp and tg, and MTP if touched.
- The model runs with all experts resident. Free memory is `MemAvailable` + `GPUReclaim`.

## 6. Ship the winner

1. Keep the old `zero` with its `ze` folder for step 3. Copy the variant over `shaders/<group>/<kernel>/`, update the `.cl`, and update grid
   and arguments in every caller and test. Compile the `.cl` and check that it gives the assembly's bits.
2. Build with `--parallel 4`, then run the full `ctest`. Leave `ZERO_STUDIO` off for it.
3. If the engine changed, compare real-model tokens and states with one-at-a-time decoding: greedy, sampled, `--draft`,
   `-md <DFlash 2 folder>` with `-ctk nvfp4 -ctv nvfp4`, f32 greedy, checkpoints. First check that the old and new kernel files differ. Say
   which paths were not run.
4. For a new "must call X first" rule, take the call out once and see a test fail, then restore it.
   After removing a buffer, check the scratch-memory test and the memory really allocated.
5. A kernel the engine no longer runs leaves `shaders/`: confirm its assembly is kept as a variant, move the tests to a simpler reference,
   and `git mv` its folder to `studio/_archive/`. A replaced kernel is archived as `<kernel>_old`.
   With the same arguments it stays a variant instead, `shipped-<what>`, so that every case keeps comparing the two.

## 7. Record it

- Findings go to `studio/<kernel>/README.md`: what was tried, the numbers, what ships and why, including what lost. `docs/kernel-studio.md`
  holds only general rules.
- Keep losing variants. One that no longer runs gets a `BROKEN` file with the reason and the last commit where it worked.

## 8. Report and commit

- Lead with the result in plain words, then a small table of before and after. Name what failed, what was not tested, and what is noise.
- The inventory's send count is lines in the file, not messages sent. Loops and unused paths distort it: compare messages a row.
- Commit only when asked, on master, and leave the user's staged files alone until then. The user stages work in progress, so
  `git checkout FILE` can bring back temporary code: restore with `git show HEAD:FILE > FILE`, and search the diff for leftovers. Separate an engine change from a cleanup.
  Never push unasked.
