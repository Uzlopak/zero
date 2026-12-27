# Plan: one checker for the Level Zero assembly (`check_ze`)

Status: plan, 2026-12-27. Nothing of it is built.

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

    build/check_ze [--only RULE,...] [--report] PATH...

- `PATH` is a kernel folder (reads `.text.<name>.asm` and `.ze_info`) or an `.asm` file.
- One line per finding: `file:line: rule: message`.
- Levels: **error** (a proven mistake, fails), **review** (may be right, has to be read), **report** (speed only, shown with `--report`).
- A reviewed finding is marked in the assembly on that line: `// check-ok(pairs): thread >> 1 is equal in 2n and 2n+1`.
  Comments never change the bytes. A mark without a matching finding is an error, so that stale marks do not stay.
- Exit status: 0 clean, 1 findings at error or unmarked review level, 2 a file cannot be read or understood.
- A line the parser does not understand is an error, never skipped.

## Rules

| Rule | Level | Source |
| --- | --- | --- |
| `forms` | error | new, table below; takes over the depth check |
| `waits` | error | `asm_waits.cpp` |
| `pointer` | error | `check_ze_pointer.sh`; `a0` becomes one more register of `waits` |
| `carry` | error | `check_ze_carry.sh` |
| `tokens` | error in straight code, else review | `check_tokens.py` |
| `pairs` | review | `pair_jumps.py`; kernels without EU fusion are skipped |
| `banks` | report | `asm_banks.cpp` |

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
| `(16\|M0)` without `(W)` in a SIMD8 kernel | review: half the register may keep old values |

Each row gets one test that fails and one close form that passes (`mul :d <- :d * :w` is fine).

## Structure

All in `tools/asm-check/`, outside the engine's `src/`; the existing scanners are already there. Each file 60-180 lines,
`Result<T>` errors, a `*_test.cpp` beside it.

- `asm_program`: a file as instructions (predicate, opcode, lanes, operands with type and region, waits, token, message
  descriptor) and labels. Grows out of `asm_line`, which today leaves `send`, `dpas` and `sync` opaque.
- `asm_info`: the four `.ze_info` fields the rules need (`reqd_work_group_size`, `simd_size`, `require_disable_eufusion`,
  `per_thread_payload_arguments`).
- `asm_cfg`: successors, blocks, loops. Replaces `asm_loops`.
- `asm_flow`: the forward may-analysis that `tokens` and `pairs` share.
- `check_<rule>`: one rule each, `(program, info) -> findings`.
- `check_main`: files, marks, levels, output, exit status.

## Steps

Each step: tests first, then the code, build with `--parallel 4`, full `ctest`.

1. `asm_program` and `asm_info`. Done when all `.asm` files of `shaders/` and `studio/` (about 1,690) parse without an error.
2. `forms`. It is new and covers the GPU resets, so it comes first. Read every finding on the existing files.
3. `carry`, `pointer`, `waits` on the new model. Write fixtures from the real bugs: the lost carry, the pointer of
   `attn_full_prefill_nvfp4`, the eight-instruction wait of `dense_q5k_gdn_verify`.
4. `asm_cfg`, `asm_flow`, `tokens`. Port the self-test cases of `check_tokens.py`.
5. `pairs`. Port the self-test cases of `pair_jumps.py`.
6. `banks` as a report.
7. Read the open review findings and mark or fix them. Then one `ctest` `ze_asm_check` over the built kernels replaces
   `ze_asm_carry`, `ze_asm_pointer` and `ze_asm_waits`.

For steps 3 to 5, run the old and the new tool on all files and compare the findings line by line. Delete an old tool only
when both lists are equal or every difference is explained. Update `docs/kernel-studio.md` and the skill in the same step.

`check_ze_asm.sh` keeps the byte comparison, as it needs `ocloc` and runs per kernel.

## Later, not part of this plan

- `waits` across labels and jumps, using `asm_cfg`. It stops at them today. Expect new findings to read.
- `waits` for flags and accumulators.

## What it cannot find

A wrong register number after registers were moved, a wrong address or index, a race between kernels, or different bits. The
kernel tests, the CPU references and the model soaks stay necessary.
