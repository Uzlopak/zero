# vl_rope_interleave

Vision rope and key/value packing. 10.6 ms of the 255 ms vision stage at 1,024 patches (`zero --trace vision`, 2026-12-26).
Studio, 2026-12-26, 20 rounds; every variant gives the shipped bytes. Shipped: 0.80 ms at 1,200 patches, 2.61 ms at 4,096.

| Variant | What it changes | 1,200 | 4,096 |
|---|---|---:|---:|
| `grf256`, `slm8k`, `slm16k`, `slm32k` | 256 registers, or `slm_size` | 1.00-1.01 | 0.98-0.99 |
| `slm64k` | | 0.80 | 0.83 |
| `loads-first` | the four K loads issued before `pow`, `cos` and `sin`, so that the maths covers their wait | 0.99-1.00 | 1.00-1.01 |
| `stores-l1-uncached`, `stores-l1-stream`, `stores-l1-writeback` | cache setting 2, 6 or 7 on every store | 0.98-1.01 | 1.00-1.02 |

Nothing ships.

## What its threads wait for (2026-12-26)

Memory traffic, not arithmetic. Copies of the shipped kernel with one part removed by hand (wrong results, only the time counts), ms:

| Copy | 1,200 | 4,096 |
|---|---:|---:|
| shipped | 0.81 | 2.65 |
| without `pow`, `cos`, `sin` | 0.81 | 2.64 |
| without the K loads | 0.67 | 2.11 |
| without any store | 0.45 | 1.48 |

In a second run (two builds going on beside it at the start, shipped 0.83-0.89 and 2.66-2.71) a copy without the Q stores took 0.67-0.72 and 2.30-2.38,
one without the packed K stores 0.69-0.73 and 2.37-2.40. Both kinds of store write parts of lines: the Q stores 32 bytes, the packed stores 2 bytes
a lane into four lines.

## rows-in-lanes: a thread for 8 rows (2026-12-26)

A K thread takes 8 rows (the lanes), 8 pairs and 4 heads, where the shipped one takes 8 pairs of one row and head. The shipped maths runs unchanged,
once per pair, and the 4 heads reuse its `cos` and `sin`. The packed K goes out in 128-byte block stores; Q is still read and written in 32-byte
pieces; the V part is the shipped one. It takes `padded rows * (20 + 576) / 128` groups instead of `* (640 + 576)`, so every case must list it with
that grid: at the shipped one its V part runs past the buffers.

**Not shipped** (2026-12-26): faster by itself, but the whole encode is slower with it from 1,024 patches on (below). Every case file has to list it
with its own grid, also a new one.

Bits: the shipped bytes in every case, 5 rounds of `tests/`, and the same across a 4 GiB boundary. `packed` is now filled with noise there, so that
a zero word left unwritten shows.

| Patches | 140 | 256 | 512 | 1,024 | 1,200 | 4,096 |
|---|---:|---:|---:|---:|---:|---:|
| shipped, ms | 0.229 | 0.211 | 0.361 | 0.714 | 0.826 | 2.71 |
| `rows-in-lanes`, ms | 0.189 | 0.190 | 0.332 | 0.717 | 0.824 | 2.74 |
| gain | 1.2-1.4x | 1.12x | 1.09x | 1.01x | 1.01x | 1.00x |

The 140 column comes from single rounds of the test case, the others from 20 rounds. It sends an eighth of the K part's messages, executes half the
instructions, and reads only the input (16.6 MB at 1,200 patches, shipped 19.9). From 1,024 patches on the time stays: read plus written runs at about
35 GB/s either way, of the 69.5 GB/s memory limit. Why is not known.

The two parts, timed by their grids (the V part with a copy whose K threads leave at once):

| ms | 1,200 | 4,096 |
|---|---:|---:|
| K part, shipped | 0.59 | 1.95 |
| K part, `rows-in-lanes` | 0.57 | 2.06 |
| V part (92,160 threads of 8 words at 1,200) | 0.24 | 0.75 |

What the access shape could still give, from copies of `rows-in-lanes` with wrong addresses (wrong results, only the time counts): all Q and K
transfers of a message in 256 contiguous bytes of one row, 0.77 ms at 1,200 and 2.55 at 4,096 (`rows-in-lanes` beside them 0.84 and 2.87); only the
Q stores, 0.79 and 2.78. So about 10 % at most, and it needs a transposition in registers.

## rows-in-lanes in the model (2026-12-26)

It was copied over the shipped kernel, with the group count `(kwords/32 + vwords)/128` in `src/qwen-vl/attention_interleaved.cpp`, tried, and taken
out again. `packed_attention_test` passed (and failed with the new grid and the old kernel), `ctest` 540 of 540, and the encoder's output had the same
hashes as before in 11 picture cases, 100 rounds each.

The kernel itself in the profiled encoder, ms per encode, old to new (mean of 3 runs' medians): 3.07 to 2.78 at 256 patches, 17.49 to 16.87 at 1,024,
42.5 to 41.7 at 4,096. No other kernel got slower there at 1,024 or 4,096; at 256 `vl_merger_matmul_slm` took 0.24 ms more.

The whole encode, unprofiled, six pairs of runs with the build that goes first alternating, 20 encodes a run, mean of the medians in ms:

| Patches | before | with `rows-in-lanes` | new faster in |
|---|---:|---:|---:|
| 256 | 38.29 | 38.05 | 5 of 6 |
| 1,024 | 220.52 | 225.85 | 0 of 6 |
| 1,200 | 251.04 | 254.62 | 0 of 6 |
| 1,024 and 1,200 (two pictures) | 437.57 | 442.40 | 0 of 6 |

At 4,096 patches three earlier pairs were too noisy to tell (1,139-1,165 both ways).

Why is not known. The builds differ in this kernel's binary and its group count only. A profiled run is not the same as a plain one: each kernel signals
an event at host scope, which, going by the note in `src/ze/batch.cpp`, writes the GPU's caches back. So the loss may sit in what the next kernel finds
in the caches. Next step, not run: the same trace with events that signal at no scope.

## Its time depends on who wrote the input (2026-12-26)

In the encoder this kernel reads what `vl_qkv_packed64_slm` just wrote. Since that kernel takes rows first, the same binary takes 17.5 ms instead of 11.7 at
1,024 patches; at 256 and 4,096 patches nothing changes. It reads the same bytes from memory at the same clock and only stalls more. Numbers and what
was tried: `studio/vl_qkv_packed64_slm/README.md`. A CPU memory load beside the encoder did not show whether the memory clock is the cause: the runs
were too noisy.
