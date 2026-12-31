# q8_xmx_verify

Q8_0 weights times INT16 activations for the MTP check, 2 to 8 tokens. A thread computes eight rows. Cases: `studio/q8_xmx/tests/q8_xmx_verify*.yaml`
and `q8_xmx_drafts.yaml`. Not compared with `dense_proj_q8_m8`, which takes FP32 activations.

Bench cases at the engine's shapes (k x rows, about 100, 40, 40 and 10 dispatches a round): `bench/k2048-n512.yaml`,
`k512-n2048.yaml`, `k4096-n2048.yaml`, `k2048-n8192.yaml`.

## 64-bit pointers (2026-12-27): `a64-running-pointers` shipped

Shipped in `2dc795f6`: the kernel in `shaders/` is `a64-running-pointers`. In this section `shipped` means the kernel before it. In the model, measured
together with that day's `dense_q5k_verify` change, `zero bench --generate` MTP decode went from 46.04 to 46.37 t/s (code) and from 25.95 to 26.16
(prose), about 0.7 %.

Same loop as before. The four buffers are stateless 64-bit pointers: weights, words, scales, k and n come in the 32-byte inline payload, y, step and live
in the cross-thread data, which one message loads in the background and the kernel waits for before its first `dpas`. No surfaces. Same bits: the four
`q8_xmx` studio tests, the four bench shapes, every live count from 2 to 8 at 256 x 8 to 4,096 x 2,048, and the boundary check below.
The host does not change: the arguments and their order are the same, only `.ze_info` and the `.asm` differ.

**`ze_studio --boundary` does not prove these carries.** It splits each buffer at its middle with no view offset, where the weights' +64 carry never
happens: a copy of `a64-running-pointers` with that carry broken passed it (found in review). `boundary-views/check.cpp` puts each of the four buffers
across a 4 GiB boundary at splits every 256 bytes (the first 80, then every 3,328 bytes from the middle) and at several view offsets. `a64-inline`,
`a64-running-pointers` and `a64-running-scales` give the shipped bits there: 8 live tokens at 512 x 40, 768 x 40, 1,024 x 64, 2,048 x 96 and
4,096 x 64, 5 at 512 x 40 and 1,024 x 64 (the two running variants), 1 at 256 x 8 and 1,024 x 64. It catches all six broken copies tried, each
without one kind of carry: weights +64, weights +960, weight scales even to odd, weight scales odd to even, activations, token scales. K must be at
least 768, or the weight scales never cross on their jump to the next group of four steps.

Harness numbers below: 48 layers with their own weights a batch (as in the model, where each layer's weights come from memory), 5 live tokens, shipped kernel
against the variant in one run. An unchanged copy measures 0.999-1.001x.

| k x rows | shipped | `a64-inline` |
|---|---:|---:|
| 2,048 x 512 | 20.0 us | 1.060-1.064x |
| 512 x 2,048 | 19.2 us | 1.053-1.057x |
| 4,096 x 2,048 | 136 us | 1.025-1.038x |
| 2,048 x 8,192 | 259 us, 69 GB/s | 0.998-1.002x (memory limit) |
| 2,048 x 32 to 384 | 18-24 us | 1.09-1.20x |
| 4,096 x 512 | 42 us | 1.10-1.11x |

**A dispatch alone, from idle, is slower.** With one dispatch a submission and the weights in the cache (also what `bench/*.yaml` times), `a64-inline`
gives 0.92-0.96x at 2,048 x 512 and 512 x 2,048 (33-37 us against 19 us back to back), 1.02x at 4,096 x 2,048, 0.99x at 2,048 x 8,192. The loop builds its
address payloads each step (about 24 instructions more than shipped), which probably shows at the low clock. The clock was not measured.

### `a64-running-pointers`: the shipped variant

`a64-inline` with the address payloads moved on in place (carry by compare) after the first step; only the weight-scale address is still built anew. About
half of the extra instructions gone. Same bits, its carries included (boundary check above). Back to back it equals `a64-inline` (1.058x, 1.053x,
1.034x, 0.998x at the four shapes above); alone from idle 0.951x at 2,048 x 512 and 0.972x at 512 x 2,048, against 0.930x and 0.957x for `a64-inline` in
the same run. The engine records about 190 such dispatches a round back to back, which is the first measurement, not the second.

### `a64-running-scales`: the weight-scale address moves on too, not faster

`a64-running-pointers` with the weight-scale pointer advanced in place: 4 bytes from an even step to the odd one, 4 and 116 by turns from an odd one
to the even one (the increment is a register toggled with `xor 0x70`). 372 instead of 396 instructions in the file, same bits. Harness, against
`a64-running-pointers`, an identical copy of which measures 0.999-1.001x from 128 rows on:

| k x rows | back to back | | k x rows | back to back |
|---|---:|---|---|---:|
| 2,048 x 512 | 0.973-0.974x (4 runs) | | 2,048 x 128 / 384 | 0.951x / 0.967x |
| 512 x 2,048 | 1.004-1.006x | | 2,048 x 1,024 | 0.972x |
| 4,096 x 2,048 | 0.997-0.998x | | 4,096 x 512 | 0.982x |
| 2,048 x 8,192 | 0.999x | | 512 x 40, 2,048 x 32 | 1.01x, 0.97x (the copy varies as much) |

The first dispatch of a submission (median of 200, its copy in brackets): 23.2 against 23.0 (23.1) us at 2,048 x 512, 20.8 against 21.1 (21.2) at
512 x 2,048, 135.7 against 135.8 (135.8) at 4,096 x 2,048, 17.7 against 16.6 (16.5) at 512 x 40. One dispatch a submission: no difference within a wide
spread. So it stays a variant. Why it is 3-5 % slower at K = 2,048 with 128 to 1,024 rows (2 % at 4,096 x 512) is not known: the loads are the same
and the instructions fewer. Placing the scale advance after the other addresses was not tried.

## What sets the pace (2026-12-27)

- At the engine's shapes, memory: 56-69 GB/s of at most about 69.5. A copy without loads takes 6.4 us of 2,048 x 512, 17 of 136 us at 4,096 x 2,048
  (wrong results, time only).
- Below 512 rows the threads wait for their loads: time does not depend on the rows. The copy without loads is 2.8-3.5x faster there.
- Loading further ahead did not help:
  - `loads-two-ahead` (on `a64-inline`): each set's loads go out right after its own block, about two steps ahead with the same registers. Equal to
    `a64-inline` in every shape (0.99-1.01x against it).
  - `weights-three-ahead` (on `a64-inline`): four weight register sets, the loop four steps a round, weight scales one `d32x4` gather a round. Worse:
    0.81x at 2,048 x 512, 0.83x at 2,048 x 384, 0.79x at 4,096 x 512, 1.06x at 512 x 2,048, 1.01x at 4,096 x 2,048 (against shipped). Copies of it without
    the activation loads or without the weight loads in the loop are 1.4-1.9x faster at 2,048 x 32, so neither half alone explains it. Cause not found;
    the activations are asked for after that step's weights, unlike in the shipped order.

## `dpasw` in pairs (2026-12-27): `dpasw-pairs`, not shipped

EU fusion on; threads 2n and 2n + 1 each load tokens 4p..4p+3 of each activation half (four 128-byte messages a step instead of two of 512 bytes) and
`dpasw` gives each the eight rows. The guard uses the pair's first row and a second thread past n repeats its partner's rows. Same bits (studio tests, and
2, 3, 5 and 8 live tokens at 256 x 8 to 56, 512 x 40, 768 x 72, 2,048 x 512 and 512 x 2,048). Against shipped:

| k x rows | speed | | k x rows | speed |
|---|---:|---|---|---:|
| 2,048 x 32 to 256 | 1.21-1.30x | | 2,048 x 8,192 | 1.017x |
| 2,048 x 512 | 1.011x | | 4,096 x 512 / 1,024 | 1.07x / 1.11x |
| 512 x 2,048 | 1.04x | | 4,096 x 1,920 / 2,048 | 0.96x / 0.89x |
| 2,048 x 2,048 / 4,096 | 1.03x / 1.05x | | 4,096 x 2,560 / 3,072 | 1.02x / 1.05x |

It loses against `a64-inline` where the engine spends its time (4,096 x 2,048, 2,048 x 512), so it stays here. Fusion itself is the costly part:
`paired-threads` in the same run gave 0.69x at 2,048 x 512 and 0.83x at 4,096 x 2,048.

## `wide-alu` (2026-12-27): no difference

The shifts, conversions and `mad`s of the eight token rows as `(16|M0)` pairs, on `a64-inline`: 0.97-1.01x against it. Kept; arithmetic is
not what sets the pace.

## Loads ahead (2026-12-24): `loads-in-step` replaced

The kernel loaded 64 channels and waited for them in the same step. Now two sets of registers take turns: the next 64 channels load while the current ones are
multiplied. That needs 256 registers. An activation tile comes with one message of 512 bytes instead of two of 256. Same bits.

Two runs of 24 rounds at 2, 5 and 8 tokens each, fresh weights every dispatch, the order of the versions changed between the runs. An unchanged copy varies
0.994-1.007x (one outlier of 0.880x at 2,048 x 128 with 2 tokens; the first run of that case is left out below):

| Channels x rows | `loads-in-step` | **shipped** | `weights-ahead` | `group-of-sixteen-threads` |
|---|---:|---:|---:|---:|
| 4,096 x 2,048 | 159 us, 56 GB/s | 1.160-1.168x | 1.009-1.020x | 1.013-1.024x |
| 2,048 x 512 | 20.6 us, 54 GB/s | 1.109-1.114x | 1.104-1.108x | 0.937-0.941x |
| 2,048 x 128 | 19-22 us | 1.485-1.512x | 1.440-1.444x | 0.902-0.914x |
| 512 x 2,048 | 18.4-19.5 us, 57-61 GB/s | 0.989-0.998x | 0.992-1.001x | 0.993-1.001x |
| 2,048 x 8,192 | 261-271 us, 66-68 GB/s | 0.986-0.994x | 0.991-1.006x | 0.997-1.002x |

- `weights-ahead`: only the weights and their scales have a second set, in the registers that were free with 128.
- `group-of-sixteen-threads`: 16 threads a group instead of 4.
- The last two shapes were already near the memory limit.
- Guards: nothing is written for 0 tokens, one row for 1 token (`loads-in-step` always writes two; `q8_xmx_verify_one.yaml` shows it as `WRONG`), and `k` = 0
  returns at once. The engine sends 2 to 8 tokens. 0 tokens and `k` = 0 were not run.
- Not measured in the model yet. An earlier trial that loaded ahead with 128 registers, on the old weight order, saved 0.7 % of this kernel's time there and no
  measurable throughput (`docs/SyclKittens-new.md`).

### Why 1.5x on small shapes and nothing on large ones

2,048 channels, 8 tokens, fresh weights, one run of 16 rounds. `old` is `loads-in-step`; "256" is the same code with 256 registers:

| Rows | Threads | `old` | `old` 256 | `weights-ahead` | shipped |
|---:|---:|---:|---:|---:|---:|
| 8 | 1 | 21.8 us, 1 GB/s | 0.995x | 1.581x | 1.696x |
| 128 | 16 | 18.8 us, 15 GB/s | 0.996x | 1.412x | 1.486x |
| 512 | 64 | 20.8 us, 54 GB/s | 0.999x | 1.110x | 1.113x |
| 1,024 | 128 | 34.9 us, 64 GB/s | 1.000x | 1.001x | 0.994x |
| 4,096 | 512 | 132 us, 68 GB/s | 0.982x | 0.994x | 0.974x |
| 8,192 | 1,024 | 268 us, 67 GB/s | 0.990x | 1.009x | 0.998x |

- Up to 512 rows the time does not depend on the rows: every thread makes 32 steps one after the other and waits for memory in each. Loading ahead hides
  part of that wait.
- From about 1,024 rows the memory is busy all the time. While one thread waits, others load, so there is no wait left to hide.
- With 256 registers only 512 threads fit instead of 1,024. That alone costs 0-2 % here, and 4-12 % at 4,096 channels with 4,096 or 8,192 rows, which the
  engine does not have. It is the loss seen at 2,048 x 8,192, not the loading ahead.
- With all weights in the cache 2,048 x 8,192 cannot be tested: 17 MB do not fit.
- Not explained: 4,096 x 2,048 gains 16 % although its neighbours with 1,024 and 4,096 rows gain nothing. `old` reaches only 56 GB/s there, the shipped kernel 65.

## Alternating loads (2026-12-24): `weights-first-loads` replaced

Each step sends six loads. The two for the weights came first, then the activations. Now they alternate: high-address half of the activations, first weights, low-address half,
token scales, second weights, weight scales (`a0.0` and `a0.1` in turn in the `.asm`). Only the order of the lines changed. Same bits at 2, 3, 5 and 8 tokens, 80 compares a case.
15 rounds each, layers with their own weights, an unchanged copy 0.994-1.002x:

| Channels x rows | old | shipped | speed |
|---|---:|---:|---:|
| 4,096 x 2,048 | 142.6 us | 137.3 us | 1.04 |
| 2,048 x 8,192 | 265.2 us | 261.5 us | 1.01-1.02 |
| 2,048 x 512 | 26.5 us | 21.2 us | 1.25 |
| 512 x 2,048 | 21.8 us | 21.0 us | 1.04 |

Ten orders were tried. Both activation loads first: 1.14x at 2,048 x 512; alternating ones 1.20-1.26x. In the model: `studio/moe_iq4xs_joint/README.md`.

## Threads in pairs (2026-12-24): `paired-threads` not shipped, and why it loses

Without `require_disable_eufusion: true`, and with a guard for an odd number of eight-row tiles, the bits are the same. Against the old load order:
0.86-0.88x (4,096 x 2,048), 1.02x (2,048 x 8,192), 0.88x (2,048 x 512), 1.00-1.02x (512 x 2,048). It wins up to 1.31x at 48 threads or fewer and loses
at 64, 128 and 256 threads, whatever the group size (2 to 16 threads). Copies with parts left out, 4,096 channels:

| Copy | 64 threads | 256 threads |
|---|---:|---:|
| whole kernel | 0.90 | 0.86 |
| arithmetic only | 1.04 | 1.39 |
| loads only | 0.90 | 0.86 |
| loads without the activations | 0.94 | 0.99 |

- So the arithmetic is faster in pairs, and the reads lose. All threads read the same activations. That costs about 7 us unpaired and 29 us in
  pairs at 256 threads.
- With the activation loads past the L1 cache (setting 3) the paired version needs 141 us instead of 166 at 256 threads. So the L1 cache is where it happens,
  probably because both threads of a pair ask for the same lines at once. That setting loses 4-10 % at 1,024 threads.
- 4,096 channels are also a bad stride: at 256 threads the loss is 14 % there and 4 % at 3,840 and 4,352.
- With alternating loads pairs still lose: 0.90x (4,096 x 2,048), 0.93-0.96x (2,048 x 512); they win 1.03x and 1.05-1.06x in the other two shapes.

## Back-to-back programs

`back-to-back/check.cpp` (bits, 4 GiB boundaries, times back to back and mixed) and `back-to-back/bench.cpp` (cached weights, live counts) are the
checks behind the numbers above that `ze_studio` cannot give. Build commands are at their tops.

## `value-registers-cached` (2026-12-31): shipped, `asm-check` findings

`value-registers` (kept, without the cache change): the FP32 values converted from the two `dpas` results go to `r193`-`r200` and
`r201`-`r208`. In `r72`-`r87` they had the parity of their sum and product (16 findings) or its bank (16). `value-registers-cached` adds
`.ca.ca` to the global loads and `.wt.wb` to the stores (`cache`). Both are exact on `studio/q8_xmx/tests` (verify and drafts) and level at
the four bench shapes on the plain list (0.993-1.005x, control copy 0.999-1.003); the shipped one also passes across a 4 GiB boundary.

Left: `fusion` (off on purpose, see `dpasw-pairs` and `paired-threads` above), `lanes` 4 (each lane reads its own scale line: the packed layout),
and two `stall` reports (176 clocks once a thread, 196 a loop turn: a reorder not tried).

## `stall-order` (2026-12-31): shipped

The address chains of the setup and of both loop ends take turns (`asm-check`, `stall`: 176 clocks a thread once and 196 in one turn of
each loop, now none reported). `asm-check --renamed` finds no value changed; the verify tests and bench shapes are exact, also with each
buffer split at a 4 GiB boundary (the three verify tests). Two rounds: 2,048 x 512 1.104-1.113x, 4,096 x 2,048 1.012-1.016x,
512 x 2,048 and 2,048 x 8,192 0.998-1.005x.
