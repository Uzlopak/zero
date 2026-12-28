# What the oneAPI GPU Optimization Guide says about our kernels

`oneapi_optimization-guide-gpu_2025.0-771772-834474.pdf` beside this file (405 pages), read in full from 2026-12-28. It is written for
SYCL and OpenMP and mostly for Xe-LP and Xe-HPC, so a rule here is a lead and the GPU decides. Page numbers are the printed ones.

Columns: **check** names the `asm-check` rule that looks for a breach (`(report)`: listed only with `--report`, a place to
look at; `-`: the assembly and `.ze_info` carry no trace of it, the note says why), **skill** says whether
`.claude/skills/tune-kernel/SKILL.md` states it.

## Pages 1-6: the introduction

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 4-6 | Keep the units busy; few launches and transfers; use a whole line before moving on; no stride that puts all on one bank | slmbank, lanes, reload | yes | Launches and transfers are host code |

## Pages 7-33: architecture, execution model, occupancy

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 10, 22 | A group with a barrier or SLM runs on one Xe core | slots (error) | yes | More threads than slots, more than 64 KB of SLM |
| 17 | Extended math runs at a quarter of the `mad` rate (`sqrt` 2, `mad` 8 per EU and clock) | math | yes | `math` in a loop on values the loop does not change |
| 19 | Lanes that diverge run both paths | diverge (report) | yes | See page 41 |
| 20-23, 32 | Choose the group size so that its threads divide the thread slots of an Xe core; a barrier group cannot start in part | slots | yes | Arc 140T: 128 slots, 64 with 256 registers |
| 21 | A wider sub-group works like unrolling: fewer threads, more registers | - | yes | A choice of split: no breach to see |
| 24-31 | With few groups most threads stay idle; a barrier changes how threads are scheduled | - | yes | The group count is the host's, at run time; the skill has the sweeps |

## Pages 34-64: sub-groups, conditions, registers

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 37-38, 56-57 | Neighbouring lanes take neighbouring elements; one block message with one address then does what a gather does with an address a lane | lanes | yes |  |
| 38-39 | Move more in one message (longer vectors) to fill the bandwidth, as long as registers suffice | merge | yes | Block messages, and the lanes of gathers and scatters, in one straight stretch  |
| 41 | A group size that is no multiple of the sub-group size leaves lanes of the last thread idle | slots | yes |  |
| 39-40, 53-55 | Lanes of one thread share data in registers, which is cheaper than through SLM | reload | yes | SLM or global memory read back by the thread that wrote it |
| 41-44 | Divergence costs both paths; use `sel`, `min`, `max` or predication for short pieces | diverge (report), jumps | yes | Both paths of an `if` or `goto`, and loops that lanes leave at different times |
| 41-43 | Pad buffers so that edges need no test | edges (report) | yes | Predicated messages in loops |
| 44-45 | No spills and no private memory | spills | yes | `spill_size`, `private_size` in `.ze_info` |
| 45-49, 57-61 | 256 registers halve the threads; take them only under register pressure | registers, matrix (report) | yes |  |
| 49, 53 | Keep live ranges short, unroll only as far as the registers go, recompute cheap values, split big loops | spills, math, unroll (report) | yes | Live ranges themselves show only as spills |
| 49-52 | Small data types save registers; no `volatile`, no address of a private variable | - | yes | Source-level; a smaller type changes numerics |
| 61-64 | Fewer lanes a thread can turn one thread a group into several, which then need a barrier | barrier (report) | yes | The barrier it brings |

## Pages 65-93: local memory, aliasing, atomics, group size, prefetch

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 65, 70-72 | Load what a group reads again into SLM once | shared | yes | Only the fused pair is visible: whether a whole group reads it again is the host's grid |
| 65-66, 72 | A group's SLM has a limit, which bounds the group size | slots (error) | yes | The driver refuses the dispatch |
| 66 | SLM has 16 banks of 4 bytes: lanes on different addresses of one bank run one after the other | slmbank | yes |  |
| 68-69 | Let all work-items zero a group's SLM, not one; bins that fit in registers beat SLM | fill (report), atomics (report) | yes | `fill`: a store loop behind a test of the thread number for equality; SLM atomics in a loop are listed |
| 67-70 | A barrier costs more in a larger group; try several group sizes | barrier (report) | yes |  |
| 73-75 | Unroll to save compares and jumps; `restrict` lets the compiler move loads up | unroll (report), latency | yes | `restrict` is a compiler hint |
| 75 | Send all loads before the first use | latency | yes | In loops a speed finding, and for local memory one report a kernel; outside them a report: a load asked for only after another arrived |
| 76-82 | An atomic the hardware lacks is emulated or fails (no float atomics on Xe-LP) | forms | yes | `atomic_fadd` computes `umax` here |
| 83-86 | Global atomics on one address contend: add up in registers or SLM, then one atomic a group | atomics | yes |  |
| 85-88 | Tree or serial reduction, no rule: time both | - | yes | The guide gives no rule |
| 86-88 | With barriers or SLM the largest group usually wins; without them group size does not matter | slots (report) | yes | Not true here: the skill has counter-examples |
| 88 | Some chips schedule two sub-groups at a time: give a group at least two | slots (report) | yes | A group of one thread |
| 89-90 | OpenMP sizes by environment variable | - | yes | Host setting |
| 90-93 | Prefetch helps only with stalls and unused bandwidth, far enough ahead; L1 prefetch is not safe out of bounds | prefetch | yes | Measured: no gain here, unused gathers did |

## Pages 94-127: reduction, launch, matrix unit, explicit SIMD

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 94 | Prefetched lines can be flushed by a fence | prefetch | yes |  |
| 94-99 | Give every thread its own part, reduce in registers or SLM, block-load the input; enough groups to fill all thread slots | atomics, shared, lanes, merge | yes | The atomic part; see 83-86 |
| 100-101 | Submitting and compiling cost more than a tiny kernel | tiny (report) | yes | Native binaries, recorded lists |
| 102-107 | An in-order queue runs independent kernels one after the other | - | yes | Host queues |
| 107-111 | One context, no queue made per call | - | yes | Host code |
| 111-113 | Keep the matrix unit fed: several `dpas` a thread, block for the cache in all three dimensions, more registers for matrix kernels | latency, matrix (report), passes (report) | yes | `passes`: no third grid dimension to block with. Whether the inputs are large enough is the host's |
| 113-116 | Printing from kernels | spills | yes | A `printf_buffer` argument |
| 116-118, 120-121 | Work on many elements with one instruction through register regions; share between lanes in registers | widen | yes |  |
| 119 | Source registers of one `mad` in different banks and bundles | banks | yes | Float instructions; an integer `mad` in a loop as a report, as its cost was not timed |
| 119-120 | Odd widths split into chains of 4, 2 and 1 lanes; use a full width | widen | yes | A chain of 4, 2, 1 is one run of narrow instructions |
| 121-123 | Indirect register access is slower than direct; unroll so that the index is known | indirect (report) | yes |  |
| 123-124 | Predicate or `sel` instead of jumps; skip work when no lane needs it | jumps, skip (report) | yes | `skip`: 16 instructions or more under one predicate with no jump over them |
| 124 | One `bfn` for a three-input logic expression | bfn | yes | Pairs in one straight stretch, whatever lies between |
| 124-125 | Native math functions, within their accuracy | exactmath (report) | yes | The skill has measured errors |
| 125-126 | Block messages: one address for a whole block, less address arithmetic; a layout the matrix unit reads as it lies | lanes, merge, forms | yes | 2D block messages hang this chip: `forms` |
| 126 | Cache hints on messages | cache (report) | yes | Skill: settings per kernel |
| 126-127 | Generic pointers make branchy code | - | yes | Gone by the time of the assembly |

## Pages 128-167: libraries, memory, transfers

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 128 | Walk memory contiguously; a matrix read across its rows loses the cache | lanes, stride (report) | yes | The lane-order rule, inside one message |
| 128-139 | Use a tuned library for standard mathematics | - | yes | No trace of a library call in our own kernels |
| 139-141 | BF16 matrix products run far above the FP32 peak | - | yes | A numerics change: only on the user's word |
| 141-147 | Device memory for what kernels use; host memory is read remotely, shared memory migrates | - | yes | Where a buffer lives is chosen by the host; the assembly reads it alike |
| 147-150 | No round trip to the host between kernels; fuse kernels that pass data through memory | - | yes | Host code; fusion needs both kernels and their buffers |
| 150-158 | Repeated copies are faster from host USM or imported memory than from `malloc` | - | yes | Host code |
| 159-163 | Allocate once, not in loops; declare what is only read as read-only | - | yes | Host code |
| 165-167 | Overlap transfers with computation | - | yes | Host code |

## Pages 366-378: Level Zero, profiling, device settings

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 366-371 | Terms | - | yes | No rule |
| 371-372 | Immediate command lists submit small, repeated kernels with less delay | - | yes | Host code |
| 372-375 | Device timestamps, not host clocks, for kernel time; `unitrace` shows stall reasons | - | yes | Measurement |
| 376-377 | Pin the GPU clock for comparable times | - | yes | System setting |
| 377-378 | A time slice of 5 ms; longer for long kernels | - | yes | System setting |
| 378-404 | Video and image pipelines | - | yes | Media units |
| 384 | Keep work queued: the clock drops when the GPU runs dry and takes milliseconds to rise | - | yes | Host code; stated for media, true of any kernel |

## Pages 168-193: overlap, compilation, floating point

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 168-170 | Reduce on the device and keep partial results there | atomics | yes | Partial results read by another kernel do not show |
| 170-174 | Run copies on the copy engine beside compute; split work between devices | - | yes | Host queues |
| 174-177 | Compile ahead of time | - | yes | Build |
| 177-183 | Fix loop counts at compile time so that loops unroll | unroll (report) | yes | By hand here: kernels per phase and count |
| 183-193 | Native math and relaxed floating point are faster and less exact | exactmath (report) | yes | A numerics change |

## Pages 194-230: OpenMP, matrix padding, data mapping

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 194-202 | OpenMP offload, libraries | - | yes | Host code |
| 202-206 | One batched submission for many matrix products; independent ones at once | tiny (report) | yes | Batching itself is host code |
| 206-210 | Matrix rows a multiple of 64 bytes apart, and not a large power of two apart (4,096 bytes) | pitch (report), stride (report), lanes | yes | Only steps that are constants in the assembly; a pitch passed as an argument does not show. A large power of two shows between two block messages of one thread (`pitch`), and where a loop advances an address or a counter shifted into it (`stride`) |
| 211-215 | Enough work-items to fill the GPU; the innermost loop with unit stride and at least a SIMD width long | lanes, slots | yes | Unit stride is the lane rule |
| 215-227 | Move data once; say which way it goes; pass read-only scalars as arguments | - | yes | Host code |
| 227-229 | Know the loop bounds on the host, so that the groups match the work | - | yes | The group count is the host's |

## Pages 231-264: device arrays, memory kinds, copies

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 231-235 | Allocate work arrays on the device without copying them | - | yes | Host code |
| 235-239 | Let the host go on while the device works (`nowait`) | - | yes | Host code |
| 239-255 | Device memory for what the device reads often, host memory only for little and rare access | - | yes | Where a buffer lives is chosen by the host |
| 250 | No atomics on host memory (on the Max series) | - | yes | Which buffer is host memory does not show; not this chip |
| 259-264 | Copy only what changed, between host memory and device memory | - | yes | Host code |

## Pages 265-297: prefetch, SLM atomics, interop

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 265-272 | Device pointers and `is_device_ptr` | - | yes | Host code |
| 272-278 | Prefetch a cache line ahead of its use, once a line, never past the buffer | prefetch | yes | Block prefetches, and lanes of a gather prefetch that share a line. Past the buffer does not show |
| 278-282 | Count in SLM, then add the group's result to global memory once; native atomics, not compare-exchange loops | atomics | yes | Any global atomic in a loop is reported; whether threads meet on an address does not show |
| 282 | Stronger memory order costs fences | fence (report) | yes | Fences on global memory in loops |
| 282-292 | OpenMP beside SYCL | - | yes | Host code |
| 292-297 | Copy in and out once around a series of loops, not at each | - | yes | Host code |

## Pages 298-332: stacks, memory system, scaling

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 298-299 | Bandwidth falls with hot spots, TLB misses and much spread-out traffic | stride (report), lanes, shared | yes |  |
| 299-301 | One port an Xe core. Latency in cycles: SLM 30, L1 50, L2 150-200, memory 300-500, TLB miss 50-150 more; reading a line just written 30 more | latency, reload, prefetch | yes | Load ahead |
| 300-303 | Atomics on one address run one after the other; use distinct addresses | atomics | yes | Same as 83-86 |
| 303-332 | Several stacks and cards: keep data in the stack that uses it | - | yes | One stack here |
| 326 | The innermost loop with unit stride, or loads become gathers | lanes | yes | The lane rule |

## Pages 333-365: several devices, MPI, command streamers

| Page | Rule | Check | Skill | Note |
|---|---|---|---|---|
| 333-340 | Split matrix products between devices | - | yes | One GPU |
| 340-353 | MPI on GPUs: reuse buffers, device-to-device transfers | - | yes | Host code; one GPU |
| 353-365 | Several command streamers, each with part of the EUs, for small concurrent kernels | - | yes | System setting |
