# Arc 140T capabilities

What the target GPU can do, and how well each fact is known. Checked on
2026-12-23 with compute runtime 26.40.40196.8, IGC 2.42.6, Level Zero loader
1.28.2 and Linux 7.3.4 (`xe` driver).

Every number carries one of these marks:

| Mark | Meaning |
| --- | --- |
| **device** | reported by the driver or OS on this machine |
| **toolchain** | tried with `ocloc` on this machine |
| **measured** | timed on this machine |
| **external** | measured on another 140T, or taken from Intel or a third party |
| **estimate** | arithmetic only; do not rely on it for a decision |

## Device

| Property | Value | Mark |
| --- | --- | --- |
| Product | Core Ultra 7 265H (Arrow Lake-H), PCI `8086:7d51` rev 3 | device |
| Architecture, `ocloc` target | Xe-LPG+, `arl-h` | device, toolchain |
| Topology | 2 slices × 4 Xe cores × 16 EUs = 128 EUs | device |
| Matrix (XMX) engines | 128, 16 per Xe core, 1024 bits each | external |
| Maximum clock | 2300 MHz | device |
| Observed clock | 770–2298 MHz between runs (shared CPU/GPU power budget) | measured |
| Execution width | SIMD8 native; subgroup sizes 8, 16, 32 (16 and 32 are logical) | device |
| Register (GRF) size | 32 bytes, 8 FP32 values | external |
| Threads per EU | 8 with 128 GRFs, 4 with 256 GRFs | device (8), external (4) |
| Command queues | one compute, one compute without cooperative kernels, one copy | device |
| Timestamp resolution | 19.2 MHz, 36-bit global, 32-bit kernel | device |

## Memory

| Property | Value | Mark |
| --- | --- | --- |
| Installed | 32 GB unified DDR5-5600 (~30 GiB usable) | device, external |
| Theoretical bandwidth | 89.6 GB/s | estimate |
| Streaming read, this machine | ~69.5 GB/s (`ze_bandwidth`, device memory, mains power) | measured |
| GPU cache reported by the driver | 8 MiB (L2) | device |
| Shared local memory per work-group | 64 KiB maximum | device |
| Largest single allocation | 4 GiB − 8 KiB | device |
| Maximum work-group size | 1024 | device |

The streaming figure belongs to this machine and its RAM. Bandwidth measured on
another 140T does not apply here.

Buffers in `ZeMemory::device` are GPU-cached. Shared USM is CPU-coherent and
slower for the GPU.

## Compute rates

| Path | Peak at 2.3–2.35 GHz | Best known result | Mark |
| --- | ---: | ---: | --- |
| XMX, INT8 | 77 TOPS | 76.75 TOPS | external |
| XMX, FP16 | 38.5 TFLOPS | 38.38 external; ~35 here (~17 G `dpas.8x8`/s) | external, measured |
| XMX, BF16 | 38.5 TFLOPS | 37.56 TFLOPS | external |
| XMX, INT4 and INT2 | ~154 TOPS | none | estimate |
| Vector, FP32 | 4.8 TFLOPS | 4.70 TFLOPS | external |
| Vector, FP16 | 9.6 TFLOPS | 9.39 TFLOPS | external |
| Vector, INT8 DP4a | 19.25 TOPS | 15.07 TOPS | external |

The external results are `gpu_bench` from inferzero's `docs/xe2-tuning.md`
(2026-11-11). Peak figures assume the clock stays at maximum, which it often
does not here. Figures of 154 INT8 TOPS or 77 FP16 TFLOPS that appear in spec
databases are twice what was measured.

Real GEMMs reach much less than the matrix peak. The same source reports
31–35 % for its best 8-lane tiles and suspects operand bytes loaded per `dpas`
as the limit. That cause is a hypothesis, not a measurement here.

## Data types

### Matrix engine (`dpas.8x8`, SIMD8, depth 8)

Each row was assembled for `arl-h` and disassembled again. It counts as
accepted only if the instruction survives the round trip.

| Operands | Destination | Result | Mark |
| --- | --- | --- | --- |
| `hf`, `bf` (FP16, BF16) | `f` | accepted | toolchain |
| `b`, `ub` (INT8) | `d` | accepted | toolchain |
| `s4`, `u4` (INT4) | `d` | accepted | toolchain |
| `s2`, `u2` (INT2) | `d` | accepted | toolchain |
| `hf8`, `bf8` (FP8: E4M3, E5M2) | `f` | **encode error** | toolchain |

Acceptance says nothing about speed. Of the low-bit forms only `u2`×`b` runs in
a kernel today (the draft screen).

### FP8 and FP4 are not supported

Three independent checks agree:

* **Assembler.** For `arl-h`, `dpas` with `hf8` or `bf8` operands and a plain
  `mov` conversion to `hf8` fail to encode. As a control, the same `dpas`
  lines assemble and round-trip for the Xe3P targets `cri` and `nvl-p`.
* **Compiler source.** IGC's
  [`Platform.hpp`](https://github.com/intel/intel-graphics-compiler/blob/master/IGC/Compiler/CISACodeGen/Platform.hpp)
  defines `hasFP8Dpas()` as `isCoreChildOf(IGFX_XE3P_CORE)`. `hasFP4DPAS()`
  requires Xe3P too, excludes NVL and needs a debug flag. Arrow Lake is an
  older core family.
* **Driver.** The extensions for `arl-h` list BF16 conversion and subgroup
  matrix multiply, with nothing for FP8 or FP4.

FP4 has no assembler test of its own: plain `dpas` has no FP4 operand name to
try, so that result rests on the compiler source.

This concerns hardware FP8/FP4 operands only. A kernel can still store such
values and expand them to FP16 or FP32 with ordinary instructions, as the
NVFP4 KV cache does.

### Vector engine

FP32, FP16 and INT paths are available, with BF16 conversion (`srnd`, `bf`
operands). The driver reports FP16 and FP32 atomics. INT4 (`u4`, `s4`) is a
`dpas` operand type, not an arithmetic type for ordinary vector instructions.

## Exactness and speed behaviour

Zero requires bit-identical results until a numerics change is agreed, so these
limit which speedups are open.

| Behaviour | What it means | Mark |
| --- | --- | --- |
| Floating-point `dpas` on FP32 inputs split losslessly into three BF16 parts does not reproduce FP32 results. Even one `dpas` per multiply-add differed on 4,361,970 of 10,485,760 sampled 16-channel dots; the SIMD8 FP32 control matched every one ([details](simd8-performance.md)). | This route to exact FP32 on the matrix engine does not work. | measured |
| FP16 `dpas` products and sums are exact, with FP32 accumulation. | Reported by a 140T owner's probe; check it here before relying on it for bit-exactness. | external |
| IGC replaces an xor-butterfly subgroup sum with its own reduction order. | Read lanes by constant index (`sub_group_broadcast`) to keep the order fixed. | measured |
| A `dpas.8x8` takes about 16 clocks per EU (~17 G/s on the whole GPU, FP16). | The yardstick for how close a matrix kernel is to the peak. | measured |
| Kernels heavy in `dpas` run at a lower clock. `hc_up_mix_batch` on XMX took 22 % fewer cycles than in FP32, at 1522 instead of 1870 MHz, so the wall time was the same. | Judge XMX rewrites by time, not cycles. | measured |
| Activation reads seem to top out near 64 bytes per clock per Xe core of L1. This explained the stall in the 8-token check kernel (`dense_exact8`). | Share loaded activations across more work before trimming arithmetic. | inferred from kernel timings, not measured directly |

## Rules that follow

* Write `(8|M0)` and `dpas.8x8`. See [AGENTS.md](../AGENTS.md).
* 256 GRFs halve the threads per EU. A memory-bound kernel then has to keep
  more loads in flight itself, so measure both modes.
* Compare a streaming kernel's GB/s with the streaming figure before tuning it.
* Time candidates back to back in one batch and check the clock. Single runs
  can differ by 2×.
* IGC has miscompiled `sub_group_broadcast` inside a per-lane `if`. Hoist
  broadcasts into uniform control flow.
* `~/.local/bin/unitrace -q -g ComputeBasic -o DIR/q.txt CMD` gives clock, EU,
  XMX, send and SLM counters per kernel. `DIR` must exist.

## `ocloc asm` does not fail on encode errors

When an instruction cannot be encoded, `ocloc asm` prints `Error while
assembling with IGA!`, **exits 0 and still writes a binary** whose disassembly
has no kernel text. To test whether something assembles, read the output and
disassemble the result. The exit status and the file's existence prove nothing.

## Open questions

None of these is known well enough to design around. All but the first need
timing runs.

| Question | Why it matters |
| --- | --- |
| Total SLM and L1 per Xe core | Bounds concurrent work-groups and tile sizes. The driver gives only the per-group limit. |
| INT8, INT4 and INT2 `dpas` rates here | Decides whether integer paths are worth building. |
| L1 read bandwidth into registers | Would confirm or reject the suspected 33–50 % GEMM ceiling. |
| L2 and SLC bandwidth and latency | Needed to judge tile reuse. |
| Launch and barrier cost | Part of the decode gap is outside the large projections. |

Re-read this file after a driver or compiler upgrade: the toolchain and device
rows can change.
