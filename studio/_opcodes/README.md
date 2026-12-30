# Opcode probes

Which instruction forms the Arc 140T takes, tried instead of assumed. A probe kernel runs one instruction a form on
fixed inputs and writes each result to its own slot; `ze_opcodes` compares the slots with the CPU.

```sh
scripts/studio_build.sh                                          # build/studio/_opcodes/<family>/<variant>/
cmake -S . -B build -DZERO_STUDIO=ON && cmake --build build --parallel 4 --target ze_opcodes
build/ze_opcodes [--show] [FAMILY...]                            # nothing else on the GPU: a probe may hang it
```

Without names it runs every family except the five undocumented conversions and `mul_dd`, `mul_q`, `add_q` and `mad_q`,
which **hang the GPU**. Those run only when named.

- `<family>/` is an `ocloc disasm` dump written by hand, `tool/` the CPU side.
- `<family>/variants/<name>/` is the whole dump again with other encodings for the same slots. It is run beside the base.
- A form is proven by all three: `ocloc asm` takes it (it exits 0 when it does not: read its log), the module loads,
  and the values are right. `ocloc` refusing a form says what the assembler knows, not what the hardware can do.
- `WRONG` may also mean that the expected packing is wrong. Look at the values before calling a form unsupported.

`--show` prints every dword of a `WRONG` row.

| Family | What | Result 2026-12-26 |
|---|---|---|
| `dpas` | every pair of `b ub s4 u4 s2 u2`, the `hf`/`bf` pairs, two 8x8 | 42 of 42 |
| `dpasw` | seven pairs on a fused thread pair | 7 of 7 |
| `types` | BF16 and FP16 to and from `:f`, `mad` with `:bf` or `:hf` | 22 of 33 |
| `mad` | `dp4a`, integer `mad` with `:w` sources | 5 of 7 (packed third source is wrong) |
| `rounding` | `rnde rndu rndd rndz frc` | 10 of 10 |
| `bits` | `bfn bfe bfi1 bfi2 bfrev cbit fbh fbl lzd rol ror` | 15 of 15 |
| `multiword` | `add3` (also `(ov)`), `addc`, `subb`, `mach`, `add` to `a0` | 9 of 9 |
| `math` | `exp log sqt rsqt inv sin cos invm rsqtm`, `madm`, width of `exp` | 13 of 13 |
| `alu` | the moves, selects, compares, logic, shifts and adds shipped kernels use | 15 of 15 |
| `cmpn csel mac avg` | one form a kernel | right |
| `bf_to_hf hf_to_bf d_to_bf bf_to_d mad_hf_bf` | not in the vISA documentation, each beside a control through `:f` | all wrong, controls right |
| `mul_dd mul_q add_q mad_q` | `mul :d <- :d*:d`, `mul :q`, `add :q`, `mad :q` | each hangs the GPU |
| `regions mac_dd` | source regions and a dword `mac` that are read another way than written | the rules hold: see below |
| `xe2_divide` | the Xe2 compiler's exact division and root (`invm`, `rsqtm`, `madm`), forced onto this GPU | right for ordinary values with `invm`'s operands swapped, wrong as written |
| `forced_mov forced_srnd forced_pow forced_fdiv forced_idiv forced_iqot forced_irem` | instructions this GPU's assembler refuses, spliced in as bytes (`splice.txt`, `scripts/studio_opcodes_splice.sh`, run by `studio_build.sh`); `forced_mov` is the control of the splicing | no hang; the control is right, none of the six computes what its name says |
| `forced_state forced_state_f` | `mac` spliced between filling `acc0`/`f0.0` and reading them back; the sweep over the unnamed numbers runs in them | the controls are right |
| `forced_smov` | a `mov` through `a0` as the control; its variants put number 106 (`smov` before Xe) and number 2 in its place | 106 does what 2 does: see below |
| `forced_sync` | a load under way, then `sync.nop` or what the script puts in its place, then the loaded register read at once | `nop` does not wait |
| `forced_dpas` | one `dpas.8x8`, whose type fields `scripts/studio_opcodes_dpas.sh` rewrites | 208 codes, none a new format |
| `dpas_1x8 dpas_2x8 dpas_4x8 dpas_8x8` | six forms at one systolic depth | all compute depth 8 |

The forced instructions, on the eight inputs of each:

- `pow` (math function code 10) gave `1 / (2^floor(x) * (1 + frac(x)))` bit for bit as far as printed, the same in three
  runs: about `2^-x` with a straight line between the integers. `y` did not show in any result.
- `srnd` (PVC's words with this chip's header) gave halves unrelated to the inputs, and other ones in a third run. Whether
  the chip has no `srnd` or the encoding is off is not known.
- `fdiv` (function 9, the words of `pow`) wrote values that differ from run to run.
- `idiv iqot irem` (functions 11 to 13, as `iga64` encodes them for `12p5`) wrote the same values in three runs, into the
  even dwords only, 0 into the odd ones. Changing `y` from 3 to 5 changed nothing, `idiv` wrote nothing into a second
  register, and `irem` wrote what `idiv` wrote. No quotient and no remainder. Another operand form was not tried.

`ze_opcodes_sweep [--step N]` (kernel `math_sweep`) puts every FP32 bit pattern through the `math` forms and the two
forced sequences and reports, per kind of input, the share correctly rounded and the largest error. It takes about three
minutes. Its results: [math-accuracy.md](math-accuracy.md).

Which forms are wrong, what to use instead and what `iga64` refuses: `.claude/skills/tune-kernel/SKILL.md`.

What instructions cost (latency, issue distance, the undocumented `invm`, `rsqtm` and `madm` against their documented
counterparts): [timing.md](timing.md).

### Integer to FP16 (`regions/variants`, 2026-12-26)

A `mov` from `:uw` or `:ub` to `:hf` reads each lane at the start of its dword: a word source takes word `2i`, a byte source
byte `4i`, and a subregister offset such as `r16.1` is ignored. With 16 lanes, lanes 8-15 repeat 0-7. Nothing hangs and the
assembler takes every form (`int-to-hf`, `int-to-hf-strided`). Byte sources of a `:uw` destination are right, also
`<4;2,1>` with 8 and 16 lanes (`byte-to-word`). So `dense_q5k_row` cannot replace its `mul 257`, `bfn`, `add -1024` by `mov`s
(`studio/dense_q5k_row`).

### Even then odd words of a register (`regions/variants/interleaved-words`, 2026-12-27)

`mov (16|M0) :uw <- r<1;8,2>:uw` gives a register's even words in lanes 0-7 and its odd words in lanes 8-15, also onto the same
register. So one `mov` replaces a pair of 8-lane `mov`s from `.0<2;1,0>` and `.1<2;1,0>`. With `:hf` for both, the same region is
ignored without an error: the register comes out unchanged.

### NaN and zeros in `sel`, NaN to an integer (`probes/sel-nan`, 2026-12-28)

`alu` with chosen pairs, run once with denormals kept (`or cr0.0 0x4C0`) and once flushed (line 24 changed to
`and cr0.0 0xFFFFFB3F`). `:f` only, both `(ge)` and `(lt)`:

- One NaN: the number comes out. Two NaNs: the second source's, quieted, also for signalling NaNs.
- `-0` ranks below `+0`, whichever source it is in.
- So a chain or tree of `sel` gives the same bits for any bracketing and any order that keeps the last value.

`rnde` keeps a NaN, and `mov :d` from a NaN gives 0. So `q16_pack` stores a NaN activation as 0.

To run it: assemble into `DIR/alu/base/opcodes_alu.bin` and `build/ze_opcodes --kernels DIR --show alu`. The probes `sel.ge d`
(slot 2, `(ge)` of set A), `sel.l f` (3, `(lt)` of A), `cmp.l d` (5, `(ge)` of set B), `and` (7, `(lt)` of B), `or` (8, `rnde`) and
`xor` (9, `mov :d`) then report `WRONG`, and `--show` prints what they hold.

## Messages, fences and barriers (`tool/messages.cpp`)

All run only when named. 2026-12-26:

| Family | What | Result |
|---|---|---|
| `lsc` | UGM gathers and scatters `d8u32 d16u32 d32 d32x4 d64 d64x2`, `load_quad`/`store_quad`, SLM gathers, SLM atomics | loads and stores right; `atomic_iadd umax icas fmax` right; `atomic_fadd.d32` computes `umax` of the bit patterns; `atomic_iadd.d64` does not carry into the high dword |
| `lsc/uv-add` | `add` with a `:ud` source and a `0x10101010:uv` immediate | adds 0: beside a dword, lane `i` takes nibble `2i`, and the even nibbles are 0 |
| `typed` | typed read and write of an image by `dc1` messages | right |
| `lsc_typed lsc_typed_load lsc_typed_store` | LSC `load_quad.tgm`, `store_quad.tgm` | each hangs the GPU |
| `fence_slm fence_tgm` | 6 operations x 5 scopes each | all 30 return |
| `fence_ugm_group` `_local` `_tile` `_gpu` | the 6 operations at one scope | all return |
| `fence_ugm_sysrel`, `fence_ugm_none` .. `_flushl3`, `fence_ugm` | the kernels that contain an UGM `sysrel` fence | each hangs the GPU |
| `barrier split_barrier` | a group of 8 threads; signal and wait apart | right |
| `barrier_control` | the same without the barrier | reads early, as it must |
| `barrier_count2 named_barrier` | more than one barrier a group | the driver aborts at dispatch (`lookup_array.h`): one barrier a group |
| `slm_a16` | SLM gathers with 16-bit addresses (`load.slm.d32.a16`, 16 packed words) beside a 32-bit control | **reset the GPU** (2026-12-28, job timeout). The 16-bit gather is the one message in it that no shipped kernel sends, so it is the likely cause; not isolated |

A fence's ordering effect is not observed, only that it returns. Atomics on UGM and `atomic_iinc` have no probe (shipped
kernels use them). Threads `2n` and `2n+1` run fused: a test that delays one of them delays both, which is why the barrier
probes pair threads across fused pairs.

## Jumps and the rest (`tool/flow.cpp`)

The disassembler decodes 62 of the 128 opcode numbers for `12p71`; with these kernels each of the 62 has run at least
once. All run only when named. 2026-12-26:

| Family | What | Result |
|---|---|---|
| `flow_nop flow_sendc flow_movi flow_jmpi` | `nop`; `sendc` for a store and the end of thread; `movi` by 8 addresses in `a0`; `jmpi` taken, not taken, backward | right |
| `flow_if` | `if else endif`: diverging, nested, by no lane and by all | right |
| `flow_loop` | `break cont while` | right |
| `flow_goto` | `goto join`, `goto.b` | right |
| `flow_call flow_calla` | `call ret`; `calla` to `ip + 0x80` | right |
| `flow_halt`, `/join` | `halt` by the odd lanes | they skip and never run again; `join` does not bring them back, and a second `halt` without a predicate turns off the other lanes too |
| `flow_brd` and variants | `brd`, `brc` | right when all lanes or none take it. Mixed lanes: `brd` moves the taking lanes and turns the others off; `brc` turns the taking lanes off and runs on with the others. A `join` behind it brought none back |
| `flow_sync_host` | `sync.host` | hangs the GPU |
| `wait_jump` | a write and its read with no wait, 1,000 rounds, behind a taken jump or behind 0 to 10 other instructions | 2026-12-28, five runs: right behind a taken `jmpi` (back, forward; `:d`, `:f`, `:f` to `:d`), `while` and `goto`; stale with 0 to 4 instructions and no jump between, right with 5, 6, 8 and 10 |
| `flag_read`, `/read-before-cmp` | a flag written by `cmp`, read as a register: 1,000 rounds whose value changes every round, one thread | 2026-12-30: right in all 16 slots: `mov` back to back and behind 1, 2, 4, 6 and 10 instructions, with `A@1`, `I@1`, `sync.nop`, after a `:f` `cmp` and `cmp` of 1, 8, 16 lanes, and `expert_pool_plan`'s sequence with its `or` of two flags. The control reads before the `cmp` and counts 999 wrong rounds. Three runs, no reset |

The stale flag read of `expert_pool_plan` (2026-12-26) did not come back in `flag_read`. That is one thread with the GPU to itself,
so it does not show the read to be safe: `asm-check` (`forms`) still refuses an instruction that combines two flags.

`wait_jump`'s slots without a jump say `WRONG` on purpose: the stale value is the result. So it shows 10 of 16 as expected. It is
one kernel alone on the GPU; the distance-8 errors of the split Q5_K kernels appeared only with other kernels beside them
(`tune-kernel` skill), so this does not prove that a jump covers a wait under load.

Of the `math` functions the assembler takes (`inv log exp sqt rsqt sin cos invm rsqtm`) and of `sync.nop allrd allwr bar
host`, each has run. Messages to the sampler, the render cache, the URB and ray tracing have no probe.

Against the PRM's table `EU_OPCODE` (Alchemist, vol. 2b): 62 entries, the same numbers except two. It lists `illegal` (0),
which `iga64` does not decode, and lacks `dp4a` (0x58), which has its own page in vol. 2a and is right here (`mad`). So each
instruction of that table has run.

## The 66 opcode numbers without a name (`scripts/studio_opcodes_numbers.sh`)

Each number as the opcode of the words of an instruction, put where the control `mac` is in the built `forced_state`
(integer forms) and `forced_state_f` (float forms) kernels. The kernels fill `acc0` (`0x20000000+0x100*lane`, or
`500000.0+lane`) and zero `f0.0` before and read both back. 726 runs on 2026-12-26, no hang and no reset. None of the
66 changed `acc0` or `f0.0`. An illegal opcode does not fault on this chip, and number 0, `illegal`, is one of the 66.

| Words | What `r40` got |
|---|---|
| `add :d <- :d, :d` and `add :w <- :w, :w` | 64 numbers: the second source. 80 and 81: its negation |
| `mov :f <- :hf` | all 66: `acc0` of the lane, whatever the source |
| `add :f <- :f, :f` | values that change from run to run; lane 0 is the first source's sign and exponent with `acc0.0`'s mantissa |
| `mov :hf <- :f` | the same kind, in half precision |
| `mad :d` and `mad :f` | all 66: nothing, `r40` stayed 0 |

So a float form of such a number reads the accumulator, an integer form passes its second source on, and none of them
computed anything of its own. The `:f` values depend on what ran before: with `mul r16 <- r16*4.0` just before, number 2
returned `r16` in every lane and every run; with `3.0*r16` into another register, the changing values came back. Not
explained.

80 and 81 are the Gen9 numbers of `sad2` and `sada2` (0x50 and 0x51 in IGA's `ModelGen9.hpp`), which take `:b`/`:ub`
sources and a `:w` destination. With byte sources they still wrote `-src1`, a word at a time: no absolute value, no sum
of pairs, no `src0`, and with `acc0` filled `sada2` added nothing to it. `sad2` cannot be fed here anyway: a byte second
source is read as words (below). 92 (`lrp`) in the words of a `mad` wrote nothing, and 84 to 87 (`dp4 dph dp3 dp2`)
behaved as the other numbers.

By hand, with the same kernels: `add` itself (64) with `null` as the second source of a `:f` add gives `x + acc0.0`
in every lane, with `:d` it gives `x`.

## The function codes without a name (`scripts/studio_opcodes_codes.sh`)

The top four bits of the third word select the function of `sync` and of `math`. Named `sync` functions are 0 `nop`,
2 `allrd`, 3 `allwr`, 13 `fence`, 14 `bar`, 15 `host`; `math` has no name for 0 and 8. Run on 2026-12-26, three times
each, no hang and no reset.

- `sync` 1 and 4 to 12: all return, and none waits for a load under way (`forced_sync`: the register read right after
  still holds 0, as after `nop` and `allrd`; after `allwr` it holds the loaded value). Nothing else was observed.
- `math` 8 is `math.inv` except for `±0`, where it gives `±0` instead of `±inf`.
- `math` 0 is the root of `|x|`, of `2|x|` where the exponent of `x` is even (`sqrt(2)` for 1, `sqrt(2)` for 2);
  `±0` gives `+0`, infinity counts as `2^128`, NaN stays NaN. It looks like the root unit without its parity step.

Intel's manual for Alchemist (vol. 2b, `MathFC` and `SyncFC`) has 8 reserved (9 and 10 were `fdiv` and `pow`), does not
list 0, and names no `sync` function beyond ours.

Both `math` rules hold over all 2^32 inputs (`ze_opcodes_sweep --variant codes`, kernel `math_sweep/variants/codes`):
function 8 has the bits of `math.inv` everywhere but at `±0`; function 0 is within 0.88 ulp of the rule, 91.7 % correctly
rounded (`math.sqt`: 0.89 ulp, 91.8 %). With `:d` operands both write only the even dwords. `iga64` and `ocloc` refuse both
codes, so a kernel could only get them spliced into its binary.

## Read another way than written (`tool/region.cpp`: `regions`, `mac_dd`)

`iga64` and `ocloc` take these, nothing faults, and the values are not the ones written.

| Written | What the GPU does |
|---|---|
| `mov r40:f <- r16.0<8;8,1>:ub` | lane `i` takes byte `4*i`: the source is read at the destination's stride |
| `mov r41:f <- r16.0<8;8,1>:uw` | lane `i` takes word `2*i`, likewise |
| `add r42:d <- r16:d, r17.0<8;8,1>:ub` | the second source is read as words: lane `i` adds word `i` of `r17` |
| `mov r43:d <- 0x76543210:v` | lane `i` takes nibble `2*i` mod 8: 0 2 4 6 0 2 4 6 (`asr_decoder_head` uses this) |
| `mac r40:d <- r16:d, r17:d` | `acc0 + r16 * r17[16:0]`, the second source a 17-bit signed number; `acc0` is kept |

`mov` from bytes into `:w` or `:d` and a byte first source of `add` are right (seen by hand, not in a kernel).

## What the compiler source says about the failures

Hints, not verdicts: what runs on the GPU decides, whatever a reference says. A failure above shows that the form tried
failed, not that the chip lacks the instruction.

From `~/workspace/intel-graphics-compiler` (dc90fedc4, 2026-12-24), for ARL (core `XE_HPG`, `XeLPGPlus`):

| Finding | Source |
|---|---|
| UGM `sysrel` fence hangs | `EmitPass::getSystemFenceScope`: "DG2, MTL, ARL: no system scope"; the compiler sends `.gpu`, raised or lowered to `tile` |
| LSC typed load and store hang | `hasLSCTypedMessage` is `XE_HPC` and later; earlier chips get the `dc1` messages |
| SLM `atomic_fadd` computes `umax` | `hasFP32LocalAtomicAdd` is `XE3P` and later |
| SLM `atomic_iadd.d64` loses the carry | 64-bit SLM atomics: `hasInt64SLMAtomicCAS` is PVC B and Xe2 and later |
| named barriers abort | `FeatureHasNamedBarriers` starts at `XeHPC` |
| `brd`, `brc`, `halt`, `sync.host` | encoded, but no pass creates them; a comment in `SWWA.cpp` names `sync.host` as a way to trap a thread |

On DG2, PVC, MTL and ARL the compiler also raises a UGM fence with `evict` or `invalidate` to at least `tile` scope ("cache
is not flushed for scope < tile"). The kernels in `shaders/` only use `fence.ugm.none.group`.

From Mesa (83f308a, 2026-12-26, `src/intel/compiler`), which forbids or avoids the forms measured above as read another
way; it does not say what the chip does with them:

| Finding | Source |
|---|---|
| byte second source read as words | `gen_validate.cpp`: "Byte data type is not supported for src1 regioning." (Gen11 on) |
| packed word or byte source of a float read at its stride | `gen_validate.cpp`, `verx10 >= 125`: "Float and 64-bit source regions must preserve the LSB channel bit location unless using scalar broadcast." |
| `:v` beside a dword takes even nibbles | `gen_validate.cpp`: "Destination stride must be word-equivalent for V/UV immediate types." |
| `mac :d` takes 17 bits of the second source | ARL has `has_integer_dword_mul = false` (`intel_device_info.c`): a dword multiply is lowered to `mul acc, src0, src1:uw` and `mach`. No source for the 17th bit |

Of the 66 unnamed numbers, Mesa's table (`gen_opcodes.py`) names 48 `wait` (Gen9 and 11), 51 and 52 `sendg`/`sendgc`
(Xe3P), 83 `macl` (Xe2), 84 `srnd` (Xe2), 95 `mullh` (Xe3P) and 106 `smov`.

`smov`, a `mov` through `a0` whose lane mask is an immediate (`smov r[a0.0] src 0x55`), which Intel's compiler emits only
before Xe (`hasSmov`), has run in that form too (`forced_smov`, no hang): number 106 wrote the immediate to all 8 lanes,
masking nothing and ignoring `src`, exactly as number 2 in the same words did. With a direct destination 106 did the
same. So 106 passes its second source on like the other unnamed numbers.

## The `dpas` type codes without a name (`scripts/studio_opcodes_dpas.sh`)

`dpas` names a source's type by a 3-bit code, a 2-bit field for the narrow integers and one float bit. The script
rewrites these fields in the one `dpas.8x8` of `forced_dpas` to every value, for `src1`, `src2`, both and the
destination: 208 codes, 224 runs with the documented forms, each twice (2026-12-26, no hang, no reset).

No format is hidden there. `build/ze_opcodes_dpas_codes` finds all 224 runs bit for bit as this rule:

- Only the top bit of a type code counts: integers are unsigned (`ub`) or signed (`b`), floats `hf` or `bf`. The other
  codes, those of `uw`, `d`, `q`, `f`, `df`, `hf8` and `bf8` among them, do what `ub`, `b`, `hf` or `bf` do.
- The sub field takes 8, 4, 2 bits, and its fourth value 4 bits again: no 1-bit operands. On floats it does nothing.
- The destination's type code does nothing: the result is `:d`, or `:f` with the float bit.
- A denormal BF16 operand counts as zero, and a subnormal BF16 sum comes out as zero.

Intel's manual for Alchemist (PRM in `docs/references/`; vol. 2a `dpas`, vol. 2b `SubBytePrecision`) states the
BF16 flushing, calls the fourth sub value reserved and allows a depth of 8 only, though its `SystolicFC` table has codes
for 1, 2 and 4, which `iga64` assembles.

So INT1, FP8, MXFP4 and NVFP4 are not reachable through these fields. Not probed: the reserved bits of the two words,
and `dpasw`.

**The GPU ignores the depth field** (`ze_opcodes dpas_1x8 dpas_2x8 dpas_4x8 dpas_8x8`, twice each on 2026-12-26, no hang,
no reset): `dpas.1x8`, `2x8` and `4x8` give all 384 words of six forms (`b*b`, `ub*u4`, `s4*s4`, `hf*hf`, `bf*bf`, `u2*b`)
as `8x8` does. So they read 8 registers of `src1` and 8 dwords a row of `src2`, whatever the instruction says. `dpasw` was
not tried at these depths.

## Macros with different `src1` (`tool/macro.cpp`: `dpas_macro`, `dpasw_macro`)

The PRM (vol. 2a, `dpas` and `dpasw`) asks for the same `src1` register in all instructions of a macro (`{Atomic}`), and a comment in Intel's
compiler says that below `8x8` the hardware may reuse the first one's `src1` for the next. Each kernel runs pairs with two different `src1`, with
and without `{Atomic}`, at `8x1`, `8x2`, `8x4` and `8x8` (FP16, `src0` null, two threads). Run by name only:

    build/ze_opcodes dpas_macro dpasw_macro

2026-12-26, 11 runs: the second instruction read its own `src1` in all eight forms; in no case the first one's. Not covered: other precisions,
macros of more than two, and whether the hardware suppresses any read at all (the probe cannot show that).

## Against the spec page

[TechPowerUp on the Arc 140T](https://techpowerup.com/gpu-specs/arc-140t-mobile.c4268), read 2026-12-26, marks the number
formats green (there) or grey (not there). The grey does not survive copying the page as text.

| The page says | Here |
|---|---|
| matrix INT8 grey | wrong: `dpas` with `b` and `ub` is right (`dpas` above), and 15 kernels in `shaders/` use it |
| vector BF16 grey | wrong in part: `mov` converts `:bf` to and from `:f`, and `mad` takes it as first or second source (`types`); other arithmetic on `:bf` was not probed |
| INT8 38.5 TOPS, FP16 38.5 TFLOPS | the INT8 figure is halved: Intel's manual (PRM vol. 4, 128 EUs) gives 32768 INT8 and 16384 FP16 `dpas` operations a clock, 77 TOPS and 38.5 TFLOPS at 2.35 GHz, and [Notebookcheck](https://www.notebookcheck.net/Intel-Arc-Graphics-140T-analysis-Arrow-Lake-H-iGPU-gains-frame-generation-support.960242.0.html) gives 77 TOPS. Peak rates were not measured |
| matrix INT2, INT4, FP16, BF16 green; vector INT4 grey; 8 MB L2 | agrees |
| vector FP64 green (1:16) | not probed; Mesa sets `has_64bit_float` and `has_64bit_float_via_math_pipe` for MTL and so for ARL-H |
| matrix INT1, MXFP4, NVFP4, MXFP6, FP8, MXFP8, FP32, TF32, FP64 grey | agrees: no `dpas` type code gives one of them (above) |

## Results (2026-12-26, Arc 140T, `arl-h`)

All 42 `dpas` forms and all 7 `dpasw` forms are taken by `ocloc` and give the expected values, the same on repeated runs.
That includes `hf*bf`, `bf*hf` and every pair with `s2` or `u2`.

- A channel takes 32 / (the wider type's bits) operands a depth step, at most 8. The narrower side is packed tight: `u2`
  against `b` takes one byte a channel a step.
- `dpasw`: result rows 0-3 use `src2` registers 0-3 of the even thread, rows 4-7 registers 0-3 (not 4-7) of the odd one.
- Not probed: rounding of float sums (the inputs are whole numbers that add exactly), saturation, `dst` types other
  than `d` and `f`, and repeat counts other than 1 and 8.
