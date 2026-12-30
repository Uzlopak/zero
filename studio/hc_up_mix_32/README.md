# hc_up_mix_32

Up projection and stream mix of a prompt piece: 32 tokens and 64 channels a group, 8 threads, 256 registers. It replaces
`hc_up_mix_batch16` and `hc_up_mix_gdn` (`studio/_archive/hc_up_mix_*_old`). Unpacked pieces below 49 tokens stay with
`hc_up_mix_16` (16 tokens a group). Times below are microseconds a layer (2048 channels, 256 rank rows, 40 layers),
2026-12-30, from `check.cpp` with the engine's one recording for any count (`FLEX=1`). Speed is old/new.

This kernel was called `hc_up_mix_prefill` while `variants/` and `probes/` were made. They keep that name inside, so
`check.cpp` and `studio_build.sh` do not take them as they are.

## Against the old kernels

| Tokens | 16 | 24-48 | 64 | 72-80 | 96-1024 |
|---|---|---|---|---|---|
| Against `hc_up_mix_16` | 0.76 | 0.96-0.97 | 1.09 | 0.97 | 1.05-1.17 |

This kernel is slower than `hc_up_mix_16` at 16-48 tokens, mostly at 16, so the engine keeps that one there, for the
unpacked mix (50 of the 80 mixes of a piece). The packed mix takes this kernel at every size, as it is level with or
faster than `hc_up_mix_gdn` (16 tokens 1.11, 24-32 1.00, 40-48 1.08). The short design is no base to unify on, as it
loses from 96 tokens up. `zero bench` has not been run. Answers and saved state are byte-identical to the kernels before
(14 runs, prompts of 24-1228 tokens, plain and `--draft`).

## Where a 16-token piece spends its time

One channel group (8 threads) alone on the GPU, `BLOCKS=1`: 50.5 us, against 55.5 for the old kernel's whole layer.

| One group, 16 tokens | us |
|---|---|
| Kernel | 50.5 |
| Without the mix (`probes/no-mix`) | 39.2 |
| Without the sum loop (`probes/no-sums`, wrong values go into the mix) | 14.4 |
| Every step reads the same input tiles (`probes/one-tile`) | 45.7 |
| Every step reads the same weight lines (`probes/one-weight`) | 49.1 |

A pass of the sum loop is about 1,600 instructions, 1,160 of them `mad` and `mul`, and a thread runs 16 passes.

With more groups each thread gets slower: 16 tokens take 50.5 us with one group and 75 with all 32. Each thread wrote
its start and end time and its execution unit (`probes/thread-stamps`, `STAMPS=1`), in timestamp ticks, about one a
clock:

| 16 tokens, average thread lifetime | Threads on an execution unit | Kernel | No loads in the sum loop |
|---|---|---|---|
| 1 group | 1 | 84k | 68k |
| 16 groups | 1 | 97k | 73k |
| 32 groups | 2 | 126k | 85k |

- All threads start within about 110 ticks, and they spread evenly: nothing waits for a slot.
- Two threads on a unit slow each other down, by 16 % in pure arithmetic (`probes/thread-stamps-no-loads`, wrong
  values) and by 30 % with the loads. So the second thread of a unit adds about half of what the first does.
- One thread alone takes about 2.7 ticks an instruction without loads, which is the rate at which this chip issues
  from one thread. Its loop is a long serial job.
- `hc_up_mix_16` cuts 16 tokens into 1,024 threads at 128 registers, 8 a unit; this kernel makes 256 threads at 256
  registers, 2 a unit. That this is why it loses is a reading of the counts: the old kernel was not stamped, and
  `split-streams`, with 512 threads, gained only 10 %.
- Why two threads of a unit slow even pure arithmetic is not known. By the thread lifetimes a unit's `mad`s and
  `mul`s fill under half of its clocks.

Other timings, us:

| 16 tokens | 1 group | 16 groups | 32 groups |
|---|---|---|---|
| Kernel | 50.5 | 56.5 | 75.0 |
| Same input tiles and weight lines at every step (`probes/one-weight-one-tile`) | 44.7 | 50.6 | 67.5 |
| `no-skip` (about half as many more instructions) | 61.1 | 67.1 | 82.2 |

- `WARM=1`, every dispatch reading one layer's weights, changes nothing.
- 16 groups run twice (`Z=2 BLOCKS=16`: the threads and arithmetic of 32 groups, half the distinct data) take 61 us:
  part of what the loads cost comes with distinct data. How much is which is not settled.
- It is not the weights crowding L1: `one-weight` leaves a few lines of them a thread and takes 73.1 us of 75.0.
- With all groups, the kernel without the mix took longer than the whole kernel at 32 and 48 tokens (97 against 83 us at
  32), so differences between these probes cannot be added up.

## Variants

| Variant | Result |
|---|---|
| `no-skip` | The kernel as first unified. |
| `skip-past-16` | No mads for tokens 16-31 when `m` leaves them dead. Helps only recordings of exact width. |
| `skip-live` | The same from the live count (argument 11), waited for before the sums: about 2 % slower everywhere. |
| `skip-live-late` | Waits after the first weights are in: free. Exact 65-80 tokens lost 5 %. |
| `skip-live-late-not-65-80` | Against `no-skip`, reused recording: 16 tokens 1.09, 40 and 48 1.08, none below 0.995. |
| `skip-loads-too` | **Shipped.** Also leaves the input tiles of tokens 16-31 unloaded: 16, 40 and 48 tokens 1.01, none below 0.994. |
| `split-streams` | 32 channels a group, two of the four streams a thread, the pairs exchanging sums through 8 KB of SLM. Against `skip-live-late-not-65-80` 16 tokens 1.10, 24-32 1.05-1.07, but 48 0.98, 112-256 0.97-0.98, 512 0.95, 1024 0.97-1.02 over three runs. Same bits. Not shipped: long pieces matter more. |
| `split-streams-mix-tiles` | `split-streams` with the mix split by token tiles (pair 0 tiles 0 and 2, pair 1 tiles 1 and 3) and no register moves. No gain at 16 tokens (67.2 against 67.3), long sizes the same within run spread. |

`split-streams` needs grid y = width/32: run `check.cpp` with `SPLIT=1`. At 16 tokens one group of it takes 31.8 us, 16
groups 33.5, 32 groups 43.2 and all 64 (the whole layer) 67.4.

## Other probes

| Probe | Asked | Result |
|---|---|---|
| `grid-swap` | Channel blocks going by fastest | Exact recordings: 40 tokens 1.29, 48 1.25, 72-80 1.2, 112 1.14, but 512 0.984 and 1024 0.979. Not shipped. |
| `split-no-mix` | What the mix costs in `split-streams` | 54 us of 71 remain at 16 tokens, 66 of 75 at 32. |
| `split-no-sums` | `split-streams` without the sum loop | 22.9 us at 16 and at 32 tokens. |
| `thread-stamps` | When each thread starts and ends, and on which unit | See above. Bits unchanged. |
| `thread-stamps-no-loads` | The same without the loads of the sum loop | See above. |
