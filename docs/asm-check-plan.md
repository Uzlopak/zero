# Plan: one checker for the Level Zero assembly (`asm-check`)

Status: built, 2026-12-27. The sections below are the plan as written; [Result](#result) says what came out and where the code
differs.

Goal: one C++ program that reads a kernel folder or `.asm` files and reports every mistake our scanners know, plus the known bad
instruction forms that no scanner looks for today.

## What exists

| Tool | Finds | Language | In `ctest` |
| --- | --- | --- | --- |
| `scripts/check_ze_asm.sh` | comments change the bytes; `dpas` below depth 8 | sh, `ocloc` | yes, per kernel |
| `scripts/check_ze_carry.sh` | address carry lost or read into the wrong element | sh, awk | yes |
| `scripts/check_ze_pointer.sh` | `a0.n` moved while a float instruction may still use it | sh, awk | yes |
| `check_ze_waits` (`tools/asm-check/asm_waits*`) | missing distance wait (`I@n`, `F@n`, `A@n`) | C++ | yes |
| `.claude/skills/tune-kernel/check_tokens.py` | missing `$n.src`/`$n.dst` wait of `send`, `math`, `dpas` | Python | no |
| `.claude/skills/tune-kernel/pair_jumps.py` | jumps that may differ in a fused pair (`jmpi`, around `dpasw`) | Python | no |
| `check_ze_banks` (`tools/asm-check/asm_banks*`) | register bank collisions: speed only | C++ | only its unit test |

Also in the skill folder: `find_missing_waits.py` (the same as `check_ze_waits`) and `tighten_waits.py` (suggests looser waits,
finds no errors). Both stay out.

State of the 280 `.asm` files under `shaders/` on 2026-12-27:

- The checks in `ctest` report nothing.
- `check_tokens.py`: 29 files with findings, none in straight code. Each depends on which way jumps go and has to be read.
- `pair_jumps.py --jmpi`: 178 of 993 conditional `jmpi` in 40 fused kernels depend on the thread number.
- `pair_jumps.py`: 16 of 28 `dpasw` kernels have such a jump. The tool cannot see that forms like `thread >> 1` are equal in a pair.

So the last three cannot become pass/fail tests as they are. The plan needs levels and recorded review results.

## Behaviour

    build/asm-check [--only RULE,...] [PATH...]

- `PATH` is an `.asm` file or a folder, which gives every `.text.<name>.asm` (with its `.ze_info`) in it and in the folders
  below it. Without a `PATH` it is `./shaders` (both since 2026-12-30).
- A kernel's `.ze_info` always lies beside its `.text.<name>.asm`. The checker reads it for every file and every rule; a missing
  one counts as a file that cannot be read (exit 2). The instruction lists in `studio/_opcodes/forms/` are not kernels and are
  not input.
- One line per finding: `file:line: rule: message`.
- Levels: **error** (a proven mistake, fails), **warning** (may be right, has to be read; printed, does not fail), **speed**
  (costs clocks, not results; printed, does not fail), **report** (what a rule could not check or notes on the side; printed,
  does not fail). All go to stdout (until 2026-12-30 `report` only with `--report`).
- A comment `// check-ok(rule): why` on a finding's line hides it. Comments never change the bytes. A mark of a rule that ran,
  without a matching finding, is an error, so that stale marks do not stay. The kernels carry none.
- Exit status: 0 no unmarked error, 1 an unmarked error, 2 a file cannot be read or understood.
- A line the parser does not understand is an error, never skipped.

## Viewer

    build/asm-check --view PATH...

A read-only terminal viewer of the findings, with no library: ANSI colours and raw terminal input. It needs a terminal, else
exit 2.

- Shows the file with line numbers and starts at the first finding. The message of the current finding stands in a bar below.
- Line background: red for error, yellow for warning, blue for report. A marked finding is dimmed and shows its reason.
- A finding that names a second line (the earlier instruction of `waits`) highlights that line too.
- Keys: `n` next finding, `p` previous, `f` next file, `e` open `$EDITOR +N file` and check again after it closes, `q` quit.
- It never writes an `.asm` file. Fixes and marks are written by hand in the editor.

## Rules

| Rule | Level | Source |
| --- | --- | --- |
| `forms` | error | new, table below; takes over the depth check |
| `entry` | error, speed | ours (2026-12-31): the second entry of a kernel with local IDs at a multiple of 64 and at an instruction (error), and no later than the first entry's code needs (speed) |
| `add3` | report | ours (2026-12-31): two integer `add`s where only the second reads the first's sum: one `add3`, or one `add` of two constants. `--renamed` proves the merge |
| `waits` | error | `asm_waits.cpp` |
| `flags` | warning | new: a predicate reads more flag bits than the flag's last write set, as after a 1-lane `cmp` |
| `pointer` | error | `check_ze_pointer.sh`; `a0` becomes one more register of `waits` |
| `carry` | error | `check_ze_carry.sh` |
| `tokens` | error if no route to the use waits, else warning | `check_tokens.py` |
| `pairs` | warning | `pair_jumps.py`; kernels without EU fusion are skipped |
| `bytes` | error | new: a `d8u32` load read wider than a byte |
| `unset` | error | new: a read of a register that cannot hold what the line names |
| `banks` | speed | `asm_banks.cpp` |
| `latency` | speed | new: a global load in a loop waited for before the thread has other work |
| `ahead` | speed | new: a loop that waits every turn for its own global loads, although the next turn's could be sent |
| `fusion` | speed | new: `.ze_info` switches EU fusion off |
| `serial` | speed | new: 3 in 5 of 200 or more instructions carry `{A@1}` |
| `jumps`, `bfn`, `widen` | speed | guide: a jump over three instructions, two logic instructions that are one `bfn`, narrow instructions on neighbours (two of 8 lanes too, on 16-bit data of one kind) |
| `math` | speed | guide: `math` in a loop on values the loop does not change |
| `lanes`, `slmbank`, `merge`, `reload`, `prefetch` | speed | guide: messages (lane order, SLM banks, neighbouring pieces, reading back a store, late prefetches) |
| `atomics`, `shared` | speed; report for any other global atomic in a loop, and for a shared load in a loop without a `dpas`, behind a predicate that may differ between the pair, below a cache line, or whose surface the loop also asks ahead for, split between the pair, with nothing reading the result | guide: one address for all lanes of an atomic; both threads of a pair loading the same global bytes |
| `registers`, `spills` | speed | guide: 256 registers unused; spills, private memory, `printf` |
| `slots` | error above the limits or where SLM or a barrier is not declared, else speed or report | guide: how the group fits an Xe core, and whether it fills its sub-groups; intel/skills `esimd-lsc-slm`: declare what the kernel uses |
| `indirect`, `unroll`, `edges`, `diverge`, `stride`, `cache`, `exactmath`, `matrix`, `fence`, `tiny`, `fill`, `skip`, `pitch`, `passes` | report | guide: places to look at. `diverge` also names a `goto` that takes lanes out of a loop early |
| `barrier` | warning, report | intel/skills `esimd-lsc-slm`: a barrier only part of the group reaches (warning). Report: guide, a barrier every round; intel/skills `xe2-nbarrier-pipelining`, a global load sent only after the wait |
| `chain` | report | intel/skills `performance-patterns` (parallel accumulator): `dpas` sums one after the other that could take turns |
| `stall` | report | the same for all other arithmetic, timed (`studio/_opcodes/timing.md`): clocks a straight stretch waits although independent instructions could fill them; reordering keeps the bits. `--order LINE` prints that order |
| `baling` | report | C-for-Metal paper (arXiv 2101.11049) and `esimd-base`: a `mov` of a negation or a scalar that its one reader could do itself |
| `race` | warning | intel/skills `esimd-lsc-slm`: local memory one thread reads and another writes with no barrier between |
| `contention`, `lines` | report | intel/skills `performance-patterns`: a lock tried without reading, one counter for a group, a 64-byte line two threads write |
| `align` | warning, report | intel/skills `esimd-base`: a block message not aligned to its elements (warning), or a long one starting inside a line; only the threads that run it are looked at |
| `cold`, `shuffle` | report | intel/skills `performance-patterns` (cold paths), `xe2-dpas-patterns` (data laid out for `dpas`) |
| `hoist` | report | intel/skills `esimd-base`: arithmetic of a loop that gives the same value every round |
| `twice` | report | ours (2026-12-31): arithmetic whose value a register still holds, between two labels or jumps. Into another register only where neither one moves on, or for `math` |
| `dead` | report | ours (2026-12-31): arithmetic whose result no message, jump or other effect gets, and loads nobody reads. A line over the lanes that are on does not end what a `(W)` line reads |

"Guide" is the oneAPI GPU Optimization Guide: [what it says about our kernels](references/oneapi-gpu-guide.md), page by page.

`forms` covers what the `tune-kernel` skill records as hanging or computing wrong values. All of it assembles:

| Form | Effect |
| --- | --- |
| `mul` with two 32-bit sources, `mul`/`mad` with a `:q` result, `add :q`, `mov :uq` | GPU reset |
| `send` LSC typed (`load_quad.tgm`, `store_quad.tgm`), `fence.ugm.*.sysrel`, `sync.host` | hang |
| `mad` with `:bf` as third source; packed `:hf` beside `:f`; `:hf` result from `:f` | wrong values |
| `mov` from `:bf<2;1,0>`; `mov (16\|M0)` from `:f` to `:bf`/`:hf` | wrong values |
| float `add` with `<2;1,0>:f` sources | wrong values |
| `dpas`/`dpasw` below depth 8, predicated, indirect, or with a subregister the PRM forbids | wrong or undefined |
| `brd`, `brc`, `halt` | lanes stay off |
| `(16\|M0)` without `(W)` in a SIMD8 kernel | half the register keeps old values |
| two flags read as registers by `or`, `and` or `xor` | a stale bit |
| a `send` that answers over its own address or data (warning: Intel's compiler emits none for this chip) | not seen |
| `srnd`, `madw`, `math.pow`, `fdiv`, `idiv`, `iqot`, `irem`, `sqtm`, `sync.fence` | the assembler refuses them |
| an indirect offset outside -512 to 511 bytes | no such operand |
| any instruction but a `send` with a `:q` or `:uq` operand | GPU reset |
| byte second source of `add`; `mac` with a dword second source; `dp4a` on bytes | wrong values |
| a float from a word or byte source that is not one lane a dword | wrong values |
| `:f` or `:hf` read through a pointer for each lane, `r[a0.n]<w,h>` | wrong values |
| packed `:w` third source of an integer `mad` | wrong values |
| SLM `atomic_fadd`; SLM `atomic_iadd` of 64 bits | wrong values |
| `dpas` not `(8\|M0)`, or a signed source with a result other than `:d` | wrong or undefined |
| `{Atomic}` without a `dpas` of the same kind behind it | broken macro |
| `M@`; two distance waits or two tokens; a distance beside a token other than `A@n,$t` on a `send`, `@n,$t` on `math` or `dpas`, `@n,$t.dst` elsewhere | the assembler refuses them |
| `dpasw` with EU fusion off or an odd number of threads a group | wrong or undefined |
| `barrier_count` above 1 | the driver aborts |
| `:v` or `:uv` immediate beside a dword | warning: lane `i` takes nibble `2i` |
| in a compressed instruction, a source of the second half in what the first half writes (`math.exp (16\|M0) r80:f r79:f`) | warning: the second half may read the result; the PRM forbids it |

Each row gets one test that fails and one close form that passes (`mul :d <- :d * :w` is fine).

The compressed case (2026-12-30, after `(W) math.exp (16|M0) r80.0<1>:f r79.0<1;1,0>:f` got no finding): an instruction with a
destination of two registers, or 16 lanes of which an operand holds dwords, runs as two halves. The PRM (vol. 9, register
region restrictions) forbids a second-half source in the register of the first-half destination, and Intel's compiler copies
such a source out of the way (`checkSrcDstOverlap`). It is a warning, as no probe has run it on the chip. Bytes are compared,
lane by lane: the same place for every lane passes (`add (16) r10 r10 r12`), and so does a source that starts above the
destination; a source one register below it, a scalar inside its first half, and a narrower source or destination that shares
a register (`mov (16) r10:f r10:hf`, `mov (16) r11:uw r10:ud`) are reported. The PRM's rule is one for ALU
instructions: `send` and `dpas` are not looked at, and an indirect operand names no register. None of the 2,013 files in `shaders/` and `studio/` has one.

An SLM fence sent while an SLM load is open is a `tokens` warning, as Intel's compiler waits for such loads first on this chip
(`hasSLMWARIssue`; a compiled test kernel showed the wait before a fence and none before a store). Where some route does wait it
is only a report: as a rule a loop's loads for the next round, which the last round skips.

The compiler also puts `{A@1}` on every write of `a0` on this chip (`hasA0WARHWissue`; its own code for the 216 studio
`.cl` sources that compiled has 3,204 writes, none without). This is **not** reported: only the case the `pointer` error
covers has been seen to go wrong, and a report would invite adding waits to 312 lines in 58 shipped kernels for no known
gain (2026-12-31).

A read of another dword of a register that a `math` is still writing is a `tokens` report (`hasRMWReadSuppressionIssue`: the
compiler compares whole registers there, for reads only; a write beside is left alone). It is made only where no route
waits; with that the compiler's own code has none. The shipped kernels had 39 in 7 files (2026-12-31).

A load still open at the end of a thread is a warning of `tokens`, one for each end message. It is no error: most are loads
ahead that the last round never needs, the shipped kernels have 91 such ends (64 with a load issued outside any loop), Intel's
compiler places no wait before the end message, and the PRM forbids only an acknowledgement for the end message itself.

A **source** still open in the end message's own register (`r127`, `r112`) when the thread ends is a `tokens` finding like any
other: an error when no route to the end waits for it, else a warning. A store that had not read its address there once wrote
elsewhere (`tune-kernel` skill). Where the kernel writes that register first, the write is the finding. No shipped kernel gets
a new line from it. `moe_iq4xs_m8` warns at the write before its end message about three loads; read on 2026-12-28, that is
a false alarm: each load and the `goto` that skips its wait hang on the same unchanged flag, so the jump is taken only when
the load was not sent.

A `math` without a `$n` token is a `tokens` **error** where its result is read or written, on any way and past any wait: the
unit runs out of order, so `I@n` and `A@n` do not reach it, and nothing else names the instruction. `math.inv ... {A@1}` in
`dflash2_topk_ze` was read before it had finished and gave wrong output (2026-12-30); the fix was `{@1,$n}` and
`sync.nop {$n.dst}` before the first reader. The instructions of a macro without a token are covered by its last one's.
None of the 32,190 `math` instructions in `shaders/` and `studio/` lacks a token. A write of its **source** behind it is
not looked at.

`unset` reports what a slip in a register name leaves behind:

- a one-lane instruction that reads an element no byte of which is written on any way there (`r7.2:uw` for a word of `r7.2`:
  it is a word of `r7.1`);
- a `rN.S:uw` read beside a `rN.S:ud` that is written and never read, or read only to update it in place (the round bit of
  `dflash2_topk_merge_ze`, 2026-12-30: `rol r7.3 r7.3`, then `r7.3:uw` for `r7.6:uw`, and the kernel wrote nothing). The same
  holds for any narrower type, as `:hf` beside a dword or `:ub` beside a word. An update that sets a flag or the carry counts as
  a read. It does not see the slip where the dword is also read for something else;
- a single value narrower than a dword that is part of a pointer argument on every way there (`dflash2_topk_ze`, 2026-12-30:
  `r4.7:uw` for the group count `r4.7:ud` is word 7, in the `cand_ids` pointer; the output was wrong). The pointers are those
  of `.ze_info` that lie in the 32 bytes of inline data, followed from `r1` through `mov` copies. Error; the low 16 bits of a
  pointer only warn, as an alignment check reads them. Not seen: a pointer behind the inline data, which a message loads, and
  a slip that lands in an argument that is no pointer;
- a read of a thread or group id (`r0.1`, `.2`, `.6`, `.7`) that is the header's on one way there and overwritten on another.

It stays narrow on purpose. Over all lanes, "reads a register nothing wrote" is reported in 85 shipped kernels (unused lanes,
message payloads, compiler idioms). A **payload register overwritten by setup code and then read** cannot be told from a
deliberate reuse: kernels reuse argument registers and all of `r0` as scratch (`hc_pack`, `moe_q4k_f16`), and "the value may be
the loaded one or a new one" is reported 487 times, being every argument replaced under a condition.

## Structure

All in `tools/asm-check/`, outside the engine's `src/`; the existing scanners are already there. Each file 60-180 lines,
`Result<T>` errors, a `*_test.cpp` beside it.

- `asm_program`: a file as instructions (predicate, opcode, lanes, operands with type and region, waits, token, message
  descriptor) and labels. Grows out of `asm_line`, which today leaves `send`, `dpas` and `sync` opaque.
- `asm_info`: the four `.ze_info` fields the rules need (`reqd_work_group_size`, `simd_size`, `require_disable_eufusion`,
  `per_thread_payload_arguments`), taken from the entry of the kernel that the `.asm` file is named after.
- `asm_cfg`: successors, blocks, loops. Replaces `asm_loops`.
- `asm_flow`: the forward may-analysis that `tokens` and `pairs` share.
- `check_<rule>`: one rule each, `(program, info) -> findings`. A finding is a line, a level, a message and, if the rule has
  one, a second line.
- `check_main`: files, marks, levels, output, exit status.
- `check_view`: the screen as text from a file and its findings, so that a test can compare it. `check_term`: raw mode, keys and
  the editor.

## Steps

Each step: tests first, then the code, build with `--parallel 4`, full `ctest`.

1. `asm_program` and `asm_info`. Done when all `.text.*.asm` files of `shaders/` and `studio/` (about 1,690) parse without an error.
2. `forms`, with `check_main`. It is new and covers the GPU resets, so it comes first. Read every finding on the existing files
   and fix or mark those of the built kernels. Then add a `ctest` `ze_asm_forms` (`--only forms`) over the built kernels, so
   that no new bad form gets in while the other rules are ported.
3. `check_view` and `check_term`. It comes this early so that the findings of the later steps can be read in it.
4. `carry`, `pointer`, `waits` on the new model. Write fixtures from the real bugs: the lost carry, the pointer of
   `attn_full_prefill_nvfp4`, the eight-instruction wait of `dense_q5k_gdn_verify`.
5. `asm_cfg`, `asm_flow`, `tokens`. Port the self-test cases of `check_tokens.py`.
6. `pairs`. Port the self-test cases of `pair_jumps.py`.
7. `banks` as a report.
8. Read the open review findings and mark or fix them. Then one `ctest` `ze_asm_check` over the built kernels replaces
   `ze_asm_forms`, `ze_asm_carry`, `ze_asm_pointer` and `ze_asm_waits`.

For steps 4 to 6, run the old and the new tool on all files and compare the findings line by line. Delete an old tool only
when both lists are equal or every difference is explained. Update `docs/kernel-studio.md` and the skill in the same step.

`check_ze_asm.sh` keeps the byte comparison, as it needs `ocloc` and runs per kernel.

## Later, not part of this plan

- `waits` across labels and jumps, and for flags and accumulators: both built the same day, see [Result](#added-after-the-plan).

## What it cannot find

A wrong register number after registers were moved, a wrong address or index, a race between kernels, or different bits. The
kernel tests, the CPU references and the model soaks stay necessary.

A race inside a kernel is found only in part. `race`, `contention`, `lines` and `align` follow addresses from the thread's start
(`check_affine.cpp`): what a message loads from a per-thread place is unknown, and so is what a loop writes, behind it. `race` also
stops at a jump back, as a later round may use another buffer. Of 752 barriers in `shaders/` taken out one at a time it noticed
54 (2026-12-28). For which lanes reach a barrier, a `goto` takes a lane to its second label and a `join` does nothing: the
first labels are only where a thread goes once it has no lane left.

## Result

All steps are done. `build/asm-check` passes on every `.asm` file under `shaders/`, and `ctest` `ze_asm_check` keeps it so;
`ze_asm_parse` reads all files of `shaders/` and `studio/`. `ze_asm_forms`, `ze_asm_carry`, `ze_asm_pointer`, `ze_asm_waits`, their
tools, `check_tokens.py` and `pair_jumps.py` are gone. On all 280 files the new rules and the two Python tools gave the same
findings (`tokens`: 6,204 lines each, no difference; `pairs`: the 178 of `--jmpi` and 2 `goto` of the default mode).

Five shipped kernels lacked a wait and were fixed: `expert_pool_plan`, `moe_q4k_f16`, `dit_attn_pack`, `hc_up_mix_gdn` and
`hc_up_mix_batch16`. Every other finding was read. The review of `pairs` found no jump that splits a pair.

**None of the added waits has been benchmarked or soaked in the model** (the `tune-kernel` skill asks for a soak before a change of
waits ships). That covers these five, those under "Added after the plan", and the fence waits of `hc_pack` and `moe_hc_pack`.

Differences from the text above:

- `waits` does not look at `a0`; `pointer` does.
- `forms` flags a 16-lane `mov` from `:f` to a 16-bit float only for a packed destination.
- A mark covers a finding on its own line or on the line the finding names, so one mark at a `send` covers all of its `tokens`
  findings.
- A load open at the end of a thread was a `report` note of `tokens` and is a warning since 2026-12-28.
- The viewer also scrolls with `j` and `k`.
- `asm-check` read the files of the folder it is given, not of the folders below. Since 2026-12-30 it reads both:
  `build/asm-check shaders` checks all kernels.
- `check_ze_asm.sh` keeps its depth check beside the byte comparison.

### Added after the plan

More `forms`, each from the `tune-kernel` skill: `mov` from `:bf` to `:hf` or a dword, or to `:bf` from them; `mad` with an `:hf`
and a `:bf` source; a `<1;8,2>` shuffle of 16-bit floats; a float instruction writing `.0` from a source at `.2` or `.4`; and
`or`, `and` or `xor` of two flags read as registers. An argument in `.ze_info` without its own `- arg_type:` line makes
the file unreadable (exit 2). No shipped kernel had any of these.

A new rule, `bytes`: after a `d8u32` load only the low byte of each dword is defined, so a read wider than a byte is
reported, unless an `and` keeps bits of that byte only. A copy of whole dwords is not a read; it carries the state on. No shipped
kernel is reported.

`waits` follows what Intel's compiler does on this chip (`SWSB_G4IR.cpp`), and the seven compiler-made variants in the studio
report nothing:

- The distance is counted in layout order, past labels and past jumps not taken. It stops at an unpredicated `jmpi` and at the end
  message. Such a finding is an error, also past a label or jump: it is the way the code runs on.
- The way of a taken jump is followed at level `report` (2026-12-28, after a missing wait across a jump back was found only by
  reading). Not higher: Intel's compiler puts no wait there, a probe (`ze_opcodes wait_jump`) read right behind a taken `jmpi`,
  `while` or `goto` without one, and the 1,701 files have 24,372 such places.
- A jump is an instruction of the integer pipe and takes a place in its count.
- What a `send` or `dpas` sends is read like any other register (first left out: found by a second session's review, which
  removed waits from those lines and saw nothing reported). It added two findings, the header of a fence in `hc_pack` and
  `moe_hc_pack`, both given the wait. These two are not fixed bugs: the wait was formally missing, but a fence is believed to
  ignore the data it is sent (not measured).
- Reading a flag needs no wait, from any pipe: the compiler tracks only general registers there (`Only need track GRF`), and
  what it makes of `gdn_out_prefill.cl` copies `f1.1` three instructions after a float `cmp` wrote it, without one. The rule
  first asked for one across pipes; a second session's review said otherwise, and the nine waits added for it were taken out.
- A later write that could overtake a read or a write of a flag from another pipe does need one. A write of the flag that guards
  the instruction itself cannot.
- An accumulator needs a wait only from another pipe, for reads too (the assembler's rule, not checked against compiler output).

`pairs` follows, for every value, which bits can differ between the two threads of a fused pair and which can be set, instead of
only whether it depends on the thread number (`check_pairs_values.cpp`). It takes the thread count and the local id layout from
`.ze_info`, tracks `a0` word by word, and knows loaded local ids. `thread >> 1`, `row & ~1`, `group << 7 | thread << 3` against a
multiple of 16 and loops over constant register addresses are now proven. What is still reported rests on a size the host
passes, on data picked through `a0` or SLM, or on per-thread data that happens to be equal.

`pairs` also lists, at level `report`, every `(W) send` in the region of a `goto` that may split a pair: 4,845 lines in 112
kernels, 1,490 of them stores or atomics. The fault behind it has not been provoked, Intel's compiler emits the same, and they are
not read.

The flag and accumulator rules found uses without a wait in two kernels, now waited for: 14 compares overtaking a predicated
`mov` in `attn_g8`, and an accumulator write overtaking a read in `screen`. None is known to have produced a wrong result. The
`attn_g8` ones rest on the compiler's source (`needPredicateWAR` below Xe3), not on its output or a probe. They sit inside its
loop, and what they cost is not measured.

### Warnings do not fail

Since 2026-12-28 the second level is a warning instead of a review that had to be marked, and the 253 `check-ok` marks are gone
from the kernels. On the shipped kernels `asm-check` prints 6,374 warnings: 6,295 `tokens` (91 of them loads open at an end),
77 `pairs` and 2 `forms`. A warning is left only where right code looks the same; `(16|M0)` without `(W)`, the wide `d8u32` read
and the flags read as registers have no such case and are errors.

Since 2026-12-28 `banks` findings are printed on a plain run too, as level `speed` (before: `report`, shown only when asked
for): 5,694 lines and a summary line for each of 197 of the 280 kernels, the kernels that lose most in loops first.

### The speed rules find places to look at

`latency` reports a `send.ugm` load in a loop whose result is waited for after fewer than 16 instructions, unless the thread
waits for another slow result (a global load, `dpas`, `math`) in between. Loads of one wait make one finding: 718 in 156
kernels on 2026-12-28. The limit of 16 comes from kernels before and after loading ahead (findings, old to new):
`dense_bf16_verify` 7 to 0, `asr_decoder_attention` 28 to 3, `sample` 8 to 3, `attn_qsa_nvfp4` 4 to 3,
`vl_attention_packed_out` 2 to 0. It does not see every such speedup: `attn_g8` stayed at 2, and `dit_rows` went from 12 to 15,
with more loops in the new kernel. Some findings cannot be fixed, as where the next address comes from the loaded value, and
at the memory limit other threads hide the wait. `fusion` reports 20 kernels, `serial` two (`sample`, `expert_pool_plan`).
None of the three says what a change would gain: that takes a timing.

`ahead` asks the same of a whole loop, and reports fewer places: 162 loops in 77 kernels on 2026-12-29. It takes an innermost
loop that waits, in every turn, for each global load it sent in that turn, does fewer than 100 instructions a turn (a load takes
300-500 clocks, a thread issues one every 2.6), takes no address and no way out from what it loads, has no barrier or fence, and
has registers and tokens free for the next turn's loads. It came from `dflash2_attn_ze`: its two-key loop (39 instructions a
turn) took 14 keys a turn instead and ran 1.4-1.6x faster. It does not know how often a loop turns, whether other threads fill
the wait, or how long the turn's `math` and `dpas` take.

The first cut between the two levels, straight code or not, left all five missing waits under "Result" as warnings. A
`tokens` finding is now an **error** when no route from the instruction to the use waits for it (`check_tokens_route.cpp`):

- The routes inside the smallest loop that holds both lines are asked first, so that a wait reached only by leaving the loop
  and coming back does not count. A loop ends at the last jump back to its top.
- A route stops where it first reaches the use. A predicated `send` is passed, as it may not run.

All five are errors with this before their fix, and none of the shipped kernels has one. What it gives up: a missing wait that
another route happens to wait for stays a warning, and passes `ctest`. One of the three in `expert_pool_plan` is such a case
(`$13`: the wait stands at the top of the loop's next round and the exit passes it, the shape of the harmless loops whose last
round sends nothing). And two lines that never run together, such as two modes, would be called an error. Before changing
waits or jumps in a kernel, keep the `asm-check` output of it and compare.
